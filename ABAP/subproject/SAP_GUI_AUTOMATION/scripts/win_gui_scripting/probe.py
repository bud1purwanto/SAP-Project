"""SAP GUI Scripting probe (read-only).

Jalan di laptop Windows, di sesi desktop interaktif (via schtasks /IT).
- Daftar semua sesi SAP GUI terbuka (SID, client, user, tcode, judul).
- HardCopy PNG hanya untuk sesi dengan SID di whitelist (TRD/TRQ).
- TRP (Production) dan SID lain tidak pernah disentuh selain dibaca Info-nya.
Tidak ada input/klik/perintah ke SAP.
"""
import json
import sys
import time
import traceback
from pathlib import Path

ALLOWED_SID = {"TRD", "TRQ"}
OUT = Path(__file__).resolve().parent / "out"


def main():
    OUT.mkdir(exist_ok=True)
    result = {"time": time.strftime("%Y-%m-%d %H:%M:%S"), "sessions": [], "error": None}
    try:
        import pythoncom
        import win32com.client

        pythoncom.CoInitialize()
        sap_gui = win32com.client.GetObject("SAPGUI")
        app = sap_gui.GetScriptingEngine
        for ci in range(app.Children.Count):
            conn = app.Children(ci)
            for si in range(conn.Children.Count):
                sess = conn.Children(si)
                info = sess.Info
                sid = str(info.SystemName).strip().upper()
                row = {
                    "conn": ci,
                    "sess": si,
                    "conn_desc": str(conn.Description),
                    "sid": sid,
                    "client": str(info.Client),
                    "user": str(info.User),
                    "tcode": str(info.Transaction),
                    "title": "",
                    "hardcopy": None,
                }
                if sid not in ALLOWED_SID:
                    row["skipped"] = "SID tidak di whitelist"
                    result["sessions"].append(row)
                    continue
                wnd = sess.findById("wnd[0]")
                row["title"] = str(wnd.Text)
                # ImageType 1 = JPEG (terbukti 10 Des 2026; skill asal salah menyebut PNG)
                png = OUT / f"hardcopy_{sid}_{row['client']}_c{ci}s{si}.jpg"
                wnd.HardCopy(str(png), 1)
                row["hardcopy"] = str(png)
                result["sessions"].append(row)
    except Exception:
        result["error"] = traceback.format_exc()
    (OUT / "probe_result.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    (OUT / "probe_done.txt").write_text(result["time"], encoding="utf-8")
    (OUT / "probe_result.done").write_text(result["time"], encoding="utf-8")  # untuk run_remote.sh


if __name__ == "__main__":
    sys.exit(main())
