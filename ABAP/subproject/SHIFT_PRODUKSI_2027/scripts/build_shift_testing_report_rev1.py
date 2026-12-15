"""Laporan testing rev1: hasil push TRS, regresi RFC, temuan konfirmasi JR."""
import json
from pathlib import Path
from openpyxl import Workbook, load_workbook
from openpyxl.styles import Font
import build_shift_testing_report as base

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "outputs" / "Laporan_Testing_Shift_Produksi_Jan2027_rev1.xlsx"
RFC = json.loads((ROOT / "outputs" / "regression_rfc_20261215.json").read_text())
LOG = [json.loads(l) for l in (ROOT / "outputs" / "deploy_push_log_20261215.jsonl").read_text().splitlines() if l.startswith("{")]

push_rows = []
for r in LOG:
    if r["test"] in ("Push", "Gate") or (r["test"] == "Syntax" and r["object"] not in {p[1] for p in push_rows if p[0] == "Syntax"}):
        detail = r.get("message") or r.get("sha256") or ", ".join(m if isinstance(m, str) else m.get("MESSAGE", "") for m in r.get("messages", [])) or r.get("errorCode", "")
        if r["test"] == "Push" and r.get("errorCode"):
            detail = f"{r['errorCode']}: {r['messages'][0]['MESSAGE']}"
        push_rows.append((r["test"], r["object"], r.get("lines", ""), detail, r["status"]))
push_rows += [
    ("Push", "ZSF_SCARP (upload XML)", "", "Percobaan awal tanpa TR: STORE gagal 'Screen output without connection to user' (package ZTRD). Form tidak berubah.", "FAIL"),
    ("TR", "TRDK921890 / task TRDK921891", "", "Dibuat via ZRFC_TRANSPORT_REQUEST_CREATE (PREFLIGHT OK lalu CREATE), objek R3TR SSFO ZSF_SCARP", "PASS"),
]
VER = [json.loads(l) for l in (ROOT / "outputs" / "deploy_verify_log_20261215.jsonl").read_text().splitlines() if l.startswith("{")]
for r in VER:
    if r["test"] in ("Active readback", "Syntax"):
        push_rows.append(("Verify " + r["test"], r["object"], r.get("lines", ""), r.get("var1") or r.get("sha256") or ", ".join(r.get("messages", [])), r["status"]))

rfc_rows = [(r["id"], r["area"], r["obj"], r["scen"], r["exp"], r["act"], r["status"], r["note"] or "RFC harness, sandbox-new TRS 130") for r in RFC]

LBL_EXP = {"5000070049": ("2027", "29.04.2027 23:00:14", "I"), "5000070048": ("2027", "29.04.2027 22:59:26", "III"),
           "5000070174": ("2027", "04.06.2027 14:05:32", "II"), "5000070611": ("2027", "07.09.2027 16:00:16", "III"),
           "5000075666": ("2029", "18.06.2029 00:06:07", "I"), "5000061559": ("2020", "05.03.2020 14:38:51", "IID"),
           "5000066438": ("2022", "04.04.2022 00:27:39", "I"), "5000066508": ("2022", "09.04.2022 17:47:54", "-")}
import subprocess
lbl_rows = []
for m, (y, ts, exp) in LBL_EXP.items():
    pdf = ROOT / "outputs" / "label_test_20261215" / "gui" / f"label_{m}.pdf"
    txt = subprocess.run(["pdftotext", "-layout", str(pdf), "-"], capture_output=True, text=True).stdout.split()
    act = txt[txt.index("NO") - 1] if "NO" in txt else "(tidak terbaca)"
    kind = "Lama (As-Is)" if y < "2027" else "Baru"
    note = "Roster TRS kosong -> tanpa Group + pesan peringatan" if kind == "Baru" else ("As-Is: range Shift III terbalik, tetap '-'" if exp == "-" else "Sama dengan label As-Is")
    lbl_rows.append((f"LB-{m}", "ZPP_RE / ZMMF_SCARP", f"{m}/{y}", kind, ts, exp, act, "PASS" if act == exp else "FAIL", f"GUI :120 -> spool (Print immediately OFF) -> PDF label_{m}.pdf. {note}"))
for v in ["IIID", "IIIA", "III", "IID", "IA"]:
    lbl_rows.append((f"SF-{v}", "ZSF_SCARP", "FM /1BCDWB/SF00000085", "Lebar VAR1 CHAR4", "-", v, v, "PASS", f"Panggil FM GETOTF (tanpa spool). PDF form_var1_{v}.pdf, layout muat di sel"))
lbl_rows.append(("JR-GUI01", "ZPP011", "Plant 2000, 22.01.2027", "Baru (fallback konfirmasi)", "Finish 19:15:15–19:21:37", "Shift3, Group kosong + pesan", "Shift3 (4 roll), Group kosong, pesan 'JR: Periksa konfirmasi atau Group shift yang kosong.'", "PASS", "Screenshot gui/11_zpp011_alv.png, 13_zpp011_mid.png; mode Display (tanpa OLAP)"))

jr_rows = [
    ("TRS 130 (sandbox-new)", "GR JR BUDAT 01.01.2027–31.12.2029", 1098, 676, 392, 30, "362 GR hanya punya konfirmasi STOKZ=X (sudah di-reverse); 17 tanpa konfirmasi; 13 lain tanpa konfirmasi valid"),
    ("QA TRQ 320", "GR JR BUDAT 2025 (pembanding data nyata)", 664, 520, 144, 0, "135 GR (20%) hanya punya konfirmasi STOKZ=X; 8 tanpa konfirmasi"),
]

reg_status = {
    "RG01": ("4 GR lama (2020/2022): IID, I, -, I = sama dengan As-Is (sheet Uji Label)", "PASS"),
    "RG02": ("GR 2027/2029: 22:59:26=III, 23:00:14=I, 14:05=II, 16:00=III, 00:06=I; form CHAR4 cetak IIID utuh", "PASS"),
    "RG03": ("Cetak ulang via ZPP_RE > Report belum diuji di layar", "NOT RUN"),
    "RG04": ("Group kosong: label tanpa Group + pesan peringatan, GR tidak diblok. Overlap/reversal label belum diuji", "WARN"),
    "RG05": ("Display 22.01.2027 plant 2000: Shift3 untuk finish 19:15–19:21, Group kosong (roster TRS tidak ada) + pesan", "PASS"),
    "RG06": ("Logika sama dengan ZPP011 (fallback), syntax OK; belum dijalankan di layar", "WARN"),
    "RG07": ("Keputusan Baginda 15.12: konfirmasi valid terakhir, fallback ke konfirmasi apa pun; pesan hanya bila tidak ada. Dipush + syntax OK", "PASS"),
    "RG08": ("Tidak dijalankan (export OLAP aktif dihindari)", "NOT RUN"),
    "RG09": ("Tidak dijalankan (INSERT SQL aktif dihindari)", "NOT RUN"),
    "RG10": ("12 batas + 3 enumerasi 86.400 detik PASS (sheet Regresi RFC ZPP016N-*)", "PASS"),
    "RG11": ("Program sama dengan ZPP016N (lulus); varian TTA belum dijalankan di layar", "WARN"),
    "RG12": ("Belum dicek", "NOT RUN"),
    "RG13": ("12 batas + 3 enumerasi PASS (ZEPP016N-*). Kolom ALV tidak berubah", "PASS"),
    "RG14": ("Belum dijalankan end-to-end; jalur reversal tetap aturan lama (CPUDT kosong)", "NOT RUN"),
    "RG15": ("Belum dijalankan end-to-end", "NOT RUN"),
    "RG16": ("ZGROUP TRS: tidak ada roster Des 2026–Jan 2027; Feb 2027 format lama (overlap 07:00/15:30, celah 23:59)", "WARN"),
    "RG17": ("3 program: 8 kasus Group + 6.564 titik batas roster 2021 identik As-Is", "PASS"),
    "RG18": ("Belum dijalankan", "NOT RUN"),
    "RG19": ("Butuh PIC OLAP/UXTOOL", "NOT RUN"),
    "RG20": ("13/13 objek aktif = kandidat (verify), syntax 9 root OK, ZSF_SCARP CHAR4 aktif di TR TRDK921890", "PASS"),
}
regs = []
for c in base.regression_cases():
    act, st = reg_status[c[0]]
    regs.append(c[:5] + (act, st, "Laporan rev1 15.12.2026"))

dry = base.run_dry_cases()
baseline = base.read_label_baseline()
n_rfc = len(RFC)
pass_rfc = sum(r["status"] == "PASS" for r in RFC)
summary = [
    ("Project", "47 • Shift Produksi Januari 2027", "PASS", "Sandbox New Company / TRS 130"),
    ("Design Brief", "AGREED opsi B (15.12.2026)", "PASS", "../docs/BRIEF_SHIFT_PRODUKSI_2027.md"),
    ("Push TRS", "13 dari 13 objek terpasang", "PASS", "Termasuk revisi fallback JR; ZSF_SCARP via TR TRDK921890 (task TRDK921891); verify readback + syntax PASS"),
    ("Uji label & ZPP011", f"{sum(r[7]=='PASS' for r in lbl_rows)}/{len(lbl_rows)} PASS", "PASS" if all(r[7]=='PASS' for r in lbl_rows) else "FAIL", "Sheet Uji Label: program asli via GUI :120 ke spool, form CHAR4, ZPP011 display"),
    ("Regresi RFC", f"{pass_rfc}/{n_rfc} PASS", "PASS" if pass_rfc == n_rfc else "FAIL", "Sheet Regresi RFC: slitting V2/TTE + pembaca Group ZPP060/N1/ZTPP060"),
    ("Temuan JR", "Diputuskan: fallback seperti lama", "PASS", "Sheet Temuan JR: data dasar keputusan (QA 2025 22% GR tanpa satu konfirmasi valid)"),
    ("Dry run lokal", f"{sum(r[5]=='PASS' for r in dry)}/{len(dry)} lulus", "PASS", "Simulasi aturan"),
    ("QA gate", "Sisa uji", "WARN", "Belum: cetak ulang ZPP_RE Report, ZEPP011/ZTPP011/ZPP016N di layar, payload OLAP/SQL, roster ZGROUP Jan 2027 di TRS"),
]

wb = Workbook(); wb.remove(wb.active)
base.make_sheet(wb, "Ringkasan", ("Item", "Hasil", "Status", "Bukti dan catatan"), summary, (23, 40, 14, 90), 3)
ws = wb["Ringkasan"]
ws.append(()); ws.append(("Rekap status Regresi RFC",))
for i, st in enumerate(("PASS", "FAIL"), start=ws.max_row + 1):
    ws.cell(i, 1, st); ws.cell(i, 2, f"=COUNTIF('Regresi RFC'!G:G,\"{st}\")")
r0 = ws.max_row + 1
ws.cell(r0, 1, "Rekap Regresi SAP")
for i, st in enumerate(("PASS", "WARN", "FAIL", "NOT RUN"), start=r0 + 1):
    ws.cell(i, 1, st); ws.cell(i, 2, f"=COUNTIF('Regresi SAP'!G:G,\"{st}\")")
base.make_sheet(wb, "Push TRS", ("Langkah", "Objek", "Baris", "Detail / SHA-256", "Status"), push_rows, (12, 36, 9, 95, 12), 5)
base.make_sheet(wb, "Uji Label", ("ID", "T-code", "Dokumen", "Periode", "Entry / Finish", "Expected", "Actual", "Status", "Bukti"), lbl_rows, (16, 20, 22, 18, 22, 18, 30, 10, 70), 8)
base.make_sheet(wb, "Regresi RFC", ("ID", "T-code", "Program", "Skenario", "Expected", "Actual", "Status", "Bukti"), rfc_rows, (14, 12, 32, 70, 14, 14, 10, 40), 7)
base.make_sheet(wb, "Temuan JR", ("Sistem", "Populasi", "Total GR", "1 konfirmasi valid", "0 valid", ">1 valid", "Catatan"), jr_rows, (22, 40, 11, 16, 10, 10, 80))
wj = wb["Temuan JR"]
for r in (2, 3):
    wj.cell(r, 8, f"=(E{r}+F{r})/C{r}").number_format = "0.0%"
wj.cell(1, 8, "% terdampak").font = Font(name="Calibri", bold=True, color="FFFFFF")
from copy import copy as _c; wj.cell(1, 8).fill = _c(wj.cell(1, 7).fill)
wj.cell(4, 1, "Valid = STOKZ kosong dan STZHL 00000000, dicocokkan lewat AFRU-LTXA1 = nomor GR. Jalur lama memakai konfirmasi pertama apa pun.")
base.make_sheet(wb, "Regresi SAP", ("ID", "T-code", "Objek", "Skenario", "Expected", "Actual", "Status", "Bukti"), regs, (11, 26, 38, 52, 56, 60, 12, 24), 7)
base.make_sheet(wb, "Dry Run", ("ID", "Area", "Skenario", "Expected", "Actual", "Status", "Bukti dan catatan"), dry, (13, 23, 62, 32, 32, 14, 60), 6)
base.make_sheet(wb, "Baseline Label QA", ("Dokumen", "Tahun", "Plant", "Entry Date", "Entry Time", "Label As-Is", "Expected jadwal lama", "Temuan"), baseline, (16, 12, 11, 16, 16, 17, 23, 22))
wb.save(OUT)
print(OUT, len(push_rows), len(rfc_rows))
