"""Dump layar seleksi ZQM002 di sesi baru (baca saja, tidak F8)."""
import sapgs


def run():
    conn, base = sapgs.attach("TRD", "130")
    s = sapgs.new_session(conn, base)
    try:
        sapgs.goto(s, "ZQM002")
        return {
            "title": str(s.findById("wnd[0]").Text),
            "tcode": str(s.Info.Transaction),
            "hardcopy": sapgs.hardcopy(s, "zqm002_selscreen"),
            "tree": sapgs.dump_tree(s.findById("wnd[0]/usr")),
            "popups": s.Children.Count,
        }
    finally:
        try:
            s.findById("wnd[0]/tbar[0]/okcd").Text = "/i"
            s.findById("wnd[0]").sendVKey(0)
        except Exception:
            pass


if __name__ == "__main__":
    sapgs.guarded("zqm002_screen", run)
