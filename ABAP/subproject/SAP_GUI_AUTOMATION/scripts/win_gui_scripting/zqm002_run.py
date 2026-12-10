"""ZQM002 untuk satu DO di sesi baru: F8 lalu baca ALV (baca saja, tanpa Print).

Argumen: nomor ODO (default 0085006285).
"""
import sys

import sapgs

DO = sys.argv[1] if len(sys.argv) > 1 else "0085006285"


def find_grids(node, found, depth=0):
    try:
        t = node.Type
    except Exception:
        return
    if t == "GuiGridView":
        found.append(node)
    if depth < 10:
        try:
            n = node.Children.Count
        except Exception:
            n = 0
        for i in range(n):
            find_grids(node.Children(i), found, depth + 1)


def read_grid(g):
    cols = list(g.ColumnOrder)
    rows = []
    for r in range(g.RowCount):
        rows.append({c: str(g.GetCellValue(r, c)) for c in cols})
    titles = {}
    for c in cols:
        try:
            titles[c] = str(g.GetColumnTitles(c)[0])
        except Exception:
            titles[c] = c
    return {"id": g.Id, "rowcount": g.RowCount, "cols": cols, "titles": titles, "rows": rows}


def read_table(tbl, s):
    """Baca GuiTableControl penuh (scroll per halaman), tanpa mengubah sel."""
    cols = [(str(tbl.Columns.ElementAt(i).Name), str(tbl.Columns.ElementAt(i).Title))
            for i in range(tbl.Columns.Count)]
    total, vis = tbl.RowCount, tbl.VisibleRowCount
    rows, pos = {}, 0
    while pos < total:
        tbl.verticalScrollbar.position = pos
        sapgs.wait_ready(s, 30)
        for r in range(vis):
            idx = pos + r
            if idx >= total or idx in rows:
                continue
            row = {}
            for c, (name, _) in enumerate(cols):
                try:
                    row[name] = str(tbl.GetCell(r, c).Text).strip()
                except Exception:
                    row[name] = None
            rows[idx] = row
        pos += vis
    return {"cols": cols, "rowcount": total, "rows": [rows[k] for k in sorted(rows)]}


def run():
    conn, base = sapgs.attach("TRD", "130")
    s = sapgs.new_session(conn, base)
    out = {"do": DO}
    try:
        sapgs.goto(s, "ZQM002")
        s.findById("wnd[0]/usr/ctxtP_VBELN-LOW").Text = DO
        out["hardcopy_input"] = sapgs.hardcopy(s, "zqm002_input")
        s.findById("wnd[0]").sendVKey(8)  # F8 Execute
        sapgs.wait_ready(s, 90)
        # query ZQM005/SR bisa lambat; tunggu sampai tidak Busy dan layar stabil
        import time
        time.sleep(3)
        sapgs.wait_ready(s, 90)
        out["popups"] = s.Children.Count
        out["status"] = str(s.findById("wnd[0]/sbar").Text)
        out["title"] = str(s.findById("wnd[0]").Text)
        out["hardcopy_result"] = sapgs.hardcopy(s, "zqm002_result")
        grids = []
        find_grids(s.findById("wnd[0]"), grids)
        out["grids"] = [read_grid(g) for g in grids]
        try:
            out["table"] = read_table(s.findById("wnd[0]/usr/tblZQMI_COATCERTI"), s)
        except Exception as e:
            out["table_error"] = repr(e)
        out["tree_types"] = [r["type"] + " " + r["id"].split("wnd[0]")[-1]
                             for r in sapgs.dump_tree(s.findById("wnd[0]/usr"), maxdepth=4)][:80]
        return out
    finally:
        try:
            # keluar tanpa menyimpan apa pun; tutup sesi uji
            s.findById("wnd[0]/tbar[0]/okcd").Text = "/i"
            s.findById("wnd[0]").sendVKey(0)
        except Exception:
            pass


if __name__ == "__main__":
    sapgs.guarded("zqm002_run", run)
