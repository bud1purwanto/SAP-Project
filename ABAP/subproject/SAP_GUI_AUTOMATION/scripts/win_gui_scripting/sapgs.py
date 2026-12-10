"""Helper SAP GUI Scripting (laptop Windows). Baca saja, whitelist TRD/TRQ.

Dijalankan di sesi desktop interaktif lewat schtasks /IT (lihat memory
sap-gui-scripting-laptop). Tidak pernah menyentuh sistem di luar ALLOWED_SID.
"""
import json
import time
import traceback
from pathlib import Path

ALLOWED_SID = {"TRD", "TRQ"}
OUT = Path(__file__).resolve().parent / "out"  # sama di laptop (via SSH) dan di PC lokal


def wait_ready(session, timeout=60.0):
    start = time.time()
    while session.Busy:
        if time.time() - start > timeout:
            break
        time.sleep(0.2)
    time.sleep(0.4)


def attach(sid="TRD", client="130"):
    import pythoncom
    import win32com.client

    pythoncom.CoInitialize()
    app = win32com.client.GetObject("SAPGUI").GetScriptingEngine
    for ci in range(app.Children.Count):
        conn = app.Children(ci)
        for si in range(conn.Children.Count):
            sess = conn.Children(si)
            s = str(sess.Info.SystemName).strip().upper()
            if s not in ALLOWED_SID:
                continue
            if s == sid.upper() and str(sess.Info.Client) == client:
                return conn, sess
    raise RuntimeError(f"Sesi {sid}/{client} tidak ditemukan")


def new_session(conn, base):
    """Buka sesi baru (/o) supaya sesi kerja user tidak terganggu."""
    before = {conn.Children(i).Id for i in range(conn.Children.Count)}
    base.createSession()
    for _ in range(40):
        time.sleep(0.5)
        for i in range(conn.Children.Count):
            if conn.Children(i).Id not in before:
                s = conn.Children(i)
                wait_ready(s)
                return s
    raise RuntimeError("Sesi baru tidak muncul")


def goto(session, tcode):
    session.findById("wnd[0]/tbar[0]/okcd").Text = f"/n{tcode}"
    session.findById("wnd[0]").sendVKey(0)
    wait_ready(session)


def dump_tree(node, depth=0, maxdepth=8, rows=None):
    rows = [] if rows is None else rows
    try:
        txt = str(node.Text)
    except Exception:
        txt = ""
    rows.append({"id": node.Id, "type": node.Type, "name": node.Name, "text": txt[:80]})
    if depth < maxdepth:
        try:
            n = node.Children.Count
        except Exception:
            n = 0
        for i in range(n):
            dump_tree(node.Children(i), depth + 1, maxdepth, rows)
    return rows


def hardcopy(session, name, wnd="wnd[0]"):
    p = OUT / f"{name}.jpg"
    session.findById(wnd).HardCopy(str(p), 1)
    return str(p)


def write_result(name, data):
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f"{name}.json").write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")
    (OUT / f"{name}.done").write_text(time.strftime("%H:%M:%S"), encoding="utf-8")


def guarded(name, fn):
    res = {"error": None}
    try:
        res.update(fn())
    except Exception:
        res["error"] = traceback.format_exc()
    write_result(name, res)
