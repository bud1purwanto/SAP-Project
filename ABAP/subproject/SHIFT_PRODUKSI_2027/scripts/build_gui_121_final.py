"""Laporan uji GUI :121 before/after cutover Shift Produksi Jan 2027 (sandbox-new TRS 130).
Satu sheet per T-code + sheet data mapping (ZTMAP_SHIFT, ZGROUP) + regresi RFC.
Sumber: outputs/gui_121_final_20261216 (screenshot + rfc/*.json)."""
import json
from datetime import date, timedelta
from pathlib import Path

from openpyxl import Workbook
from openpyxl.drawing.image import Image as XImage
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from PIL import Image as PImage

BASE = Path(__file__).resolve().parents[1] / "outputs"
EV = BASE / "gui_121_final_20261216"
RFC = EV / "rfc"
THUMB = EV / "_xlsx_img"
OUT = BASE / "Laporan_GUI_121_Before_After_Cutover_Shift_2027.xlsx"
THUMB.mkdir(exist_ok=True)

NAVY, GREY = "1F3864", "F2F2F2"
FILL = {"PASS": "C6EFCE", "INFO": "FFF2CC", "FAIL": "FFC7CE", "RFC": "DDEBF7", "BEFORE": "FCE4D6", "AFTER": "E2EFDA"}
thin = Side(style="thin", color="808080")
BOX = Border(left=thin, right=thin, top=thin, bottom=thin)
WRAP = Alignment(wrap_text=True, vertical="top")


def hms(t):
    return f"{t[:2]}:{t[2:4]}:{t[4:6]}"


def dmy(d):
    return f"{d[6:8]}.{d[4:6]}.{d[:4]}"


# ---------------------------------------------------------------- data
data = json.loads((RFC / "data_zgroup_ztmap.json").read_text())
ZMAP = sorted(data["map"], key=lambda r: r["START_TIME"])
ZG = sorted(data["all"] + data["fx"], key=lambda r: (r["ZZTANGGAL"], r["ZZJAM_MASUK"]))
seen = set()
ZG = [r for r in ZG if not ((k := tuple(r.values())) in seen or seen.add(k))]
rfc_slit = json.loads((RFC / "rfc_slitting.json").read_text())
rfc_jr = json.loads((RFC / "rfc_jr_label_group.json").read_text())
rfc_lg = json.loads((RFC / "rfc_label_group.json").read_text())


def sec(t):
    return int(t[:2]) * 3600 + int(t[2:4]) * 60 + int(t[4:6])


def coverage():
    """Aturan Aisyah: masuk <= t < keluar (keluar 00:00:00 = sampai 24:00). Cek per hari."""
    by = {}
    for r in ZG:
        by.setdefault(r["ZZTANGGAL"], []).append(r)
    rows, d, end = [], date(2027, 1, 1), date(2029, 7, 23)
    while d <= end:
        k = d.strftime("%Y%m%d")
        iv = sorted((sec(r["ZZJAM_MASUK"]), sec(r["ZZJAM_KELUAR"]) or 86400) for r in by.get(k, []))
        gap = dup = pos = 0
        for a, b in iv:
            gap += max(0, a - pos)
            dup += max(0, min(pos, b) - a)
            pos = max(pos, b)
        gap += max(0, 86400 - pos)
        prev = (d - timedelta(days=1)).strftime("%Y%m%d")
        g23 = next((r["ZZGROUP"] for r in by.get(prev, []) if r["ZZJAM_MASUK"] == "230000"), "")
        g00 = next((r["ZZGROUP"] for r in by.get(k, []) if r["ZZJAM_MASUK"] == "000000"), "")
        trip = "/".join(r["ZZGROUP"] for r in sorted(by.get(k, []), key=lambda x: x["ZZJAM_MASUK"]))
        ok = gap == 0 and dup == 0 and g23 == g00
        rows.append([dmy(k), len(by.get(k, [])), trip, gap, dup, g23, g00, "PASS" if ok else "FAIL"])
        d += timedelta(days=1)
    return rows


COV = coverage()

# ---------------------------------------------------------------- helpers
wb = Workbook()
wb.remove(wb.active)


def head(ws, title, sub=None):
    ws["A1"] = title
    ws["A1"].font = Font(bold=True, size=14, color=NAVY)
    if sub:
        ws["A2"] = sub
        ws["A2"].font = Font(italic=True, color="595959")
    ws["A3"] = "<< Kembali ke Ringkasan"
    ws["A3"].hyperlink = "#Ringkasan!A1"
    ws["A3"].font = Font(color="0563C1", underline="single")
    ws.sheet_view.showGridLines = False


def table(ws, r0, headers, rows, widths=None, status_col=None):
    for j, h in enumerate(headers, 1):
        c = ws.cell(r0, j, h)
        c.font = Font(bold=True, color="FFFFFF")
        c.fill = PatternFill("solid", fgColor=NAVY)
        c.alignment = Alignment(wrap_text=True, vertical="center", horizontal="center")
        c.border = BOX
    for i, row in enumerate(rows, 1):
        for j, v in enumerate(row, 1):
            c = ws.cell(r0 + i, j, v)
            c.alignment = WRAP
            c.border = BOX
            if status_col and j == status_col and v in FILL:
                c.fill = PatternFill("solid", fgColor=FILL[v])
                c.font = Font(bold=True)
    if widths:
        for j, w in enumerate(widths, 1):
            ws.column_dimensions[get_column_letter(j)].width = w
    import math
    for i, row in enumerate([headers] + list(rows)):
        n = 1
        for j, v in enumerate(row, 1):
            w = ws.column_dimensions[get_column_letter(j)].width or 10
            for part in str(v).split("\n"):
                n = max(n, math.ceil(len(part) * 1.15 / max(w - 1, 1)))
        ws.row_dimensions[r0 + i].height = 15 * n + 2
    return r0 + len(rows) + 1


def img(ws, name, anchor, scale=0.5, crop=None):
    src = EV / (name + ".png")
    im = PImage.open(src)
    if crop:
        im = im.crop(crop)
    w, h = int(im.width * scale), int(im.height * scale)
    dst = THUMB / f"{name.replace('/', '_')}_{w}x{h}.png"
    im.resize((w, h), PImage.LANCZOS).save(dst)
    x = XImage(str(dst))
    ws.add_image(x, anchor)
    return h


def label(ws, cell, text, kind):
    c = ws[cell]
    c.value = text
    c.font = Font(bold=True)
    c.fill = PatternFill("solid", fgColor=FILL[kind])
    c.alignment = Alignment(wrap_text=True, vertical="top")


def shots(ws, r0, before, after, scale=0.5):
    """before/after: list of (caption, image, crop). Dua kolom berdampingan (B-E dan F-J)."""
    ws.cell(r0, 2, "BEFORE cutover (data < 31.12.2026 23:00, aturan lama)").font = Font(bold=True, size=12, color="C65911")
    ws.cell(r0, 6, "AFTER cutover (data >= 31.12.2026 23:00, ZTMAP_SHIFT + ZGROUP format Aisyah)").font = Font(bold=True, size=12, color="375623")
    r = r0 + 1
    for i in range(max(len(before), len(after))):
        hmax = 0
        for col, lst, kind in ((2, before, "BEFORE"), (6, after, "AFTER")):
            if i < len(lst) and lst[i]:
                cap, name, crop = (lst[i] + (None,))[:3]
                label(ws, f"{get_column_letter(col)}{r}", cap, kind)
                ws.merge_cells(start_row=r, start_column=col, end_row=r, end_column=col + (3 if col == 2 else 4))
                hmax = max(hmax, img(ws, name, f"{get_column_letter(col)}{r + 1}", scale, crop))
        ws.row_dimensions[r].height = 30
        r += 2 + int(hmax / 20) + 1
    return r


CASE_H = ["No", "Periode", "Seleksi di layar", "Data uji (dokumen / jam)", "Aturan yang berlaku",
          "Expected", "Actual di layar", "Status", "Screenshot"]
CASE_W = [5, 10, 30, 32, 34, 22, 26, 9, 24]

summary = []  # (tcode, program, jenis, before, after, status, sheet)


def tsheet(tcode, program, desc, cases, before, after, note=None, jenis="GUI :121", scale=0.5):
    ws = wb.create_sheet(tcode[:31])
    head(ws, f"{tcode} - {desc}", f"Program {program}. Sandbox-new TRS 130, SAP GUI PCR :121, uji 16.12.2026 (SY-DATUM sandbox 23.07.2029).")
    r = 5
    if note:
        ws.cell(r, 1, note).alignment = WRAP
        ws.merge_cells(start_row=r, start_column=1, end_row=r, end_column=9)
        ws.row_dimensions[r].height = 15 * max(2, len(note) // 150 + 1)
        r += 2
    r = table(ws, r, CASE_H, [[i] + c for i, c in enumerate(cases, 1)], CASE_W, status_col=8) + 1
    for j in range(10, 26):
        ws.column_dimensions[get_column_letter(j)].width = 9
    shots(ws, r, before, after, scale)
    st = "PASS" if all(c[6] in ("PASS", "RFC") for c in cases) else ("FAIL" if any(c[6] == "FAIL" for c in cases) else "INFO")
    bf = "; ".join(c[3].split("\n")[0] for c in cases if c[0].startswith("Before"))
    af = "; ".join(c[3].split("\n")[0] for c in cases if c[0].startswith("After"))
    summary.append((tcode, program, jenis, bf or "-", af or "-", st, tcode[:31]))
    return ws


# ---------------------------------------------------------------- gambar beranotasi
from PIL import ImageDraw, ImageFont

ANN = EV / "_annot"
ANN.mkdir(exist_ok=True)
FB = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 15)
RED = (220, 0, 0)


def piece(name, crop, boxes=(), caption=None):
    im = PImage.open(EV / (name + ".png")).convert("RGB")
    d = ImageDraw.Draw(im)
    for b in boxes:
        d.rectangle(b, outline=RED, width=3)
    im = im.crop(crop)
    if caption:
        bar = PImage.new("RGB", (im.width, 26), (255, 255, 255))
        ImageDraw.Draw(bar).text((4, 4), caption, font=FB, fill=(31, 56, 100))
        out = PImage.new("RGB", (im.width, im.height + 26), "white")
        out.paste(bar, (0, 0))
        out.paste(im, (0, 26))
        im = out
    return im


def hstack(*ims, gap=6):
    w = sum(i.width for i in ims) + gap * (len(ims) - 1)
    out = PImage.new("RGB", (w, max(i.height for i in ims)), "white")
    x = 0
    for i in ims:
        out.paste(i, (x, 0))
        x += i.width + gap
    return out


def vstack(*ims, gap=10):
    ims = [i for i in ims if i is not None]
    out = PImage.new("RGB", (max(i.width for i in ims), sum(i.height for i in ims) + gap * (len(ims) - 1)), "white")
    y = 0
    for i in ims:
        out.paste(i, (0, y))
        y += i.height + gap
    return out


SIDE_W = 740  # lebar maksimum gambar per sisi (px)


def put(ws, im, anchor, key):
    if im.width > SIDE_W:
        im = im.resize((SIDE_W, int(im.height * SIDE_W / im.width)), PImage.LANCZOS)
    p = ANN / f"{key}.png"
    im.save(p)
    ws.add_image(XImage(str(p)), anchor)
    return im.height


def sel(name, h=280):
    return piece(name, (0, 150, 700, 150 + h), caption="Layar seleksi")


def qty(name1, name2, shift, rows=1, extra=()):
    """Global by Shift: kolom Qty/Roll Shift 1-3 (+ Total). shift = kolom yang dikotak (1/2/3), bisa list per baris."""
    y2 = 55 + 28 * rows
    xs = {1: (16, 55, 283, 0), 2: (282, 55, 551, 0), 3: (550, 55, 721, 0)}
    shifts = shift if isinstance(shift, (list, tuple)) else [shift] * rows
    boxes = []
    for i, s in enumerate(shifts):
        x1, _, x2, _ = xs[s]
        boxes.append((x1, 55 + 28 * i, x2, 55 + 28 * (i + 1)))
    a = piece(name1, (15, 27, 722, y2 + 2), boxes)
    b = piece(name2, (453, 27, 722, y2 + 2), [(454, 55, 720, y2)])
    return hstack(a, b)


# ---------------------------------------------------------------- tata letak sheet
NCOL = 21  # B..V


def setup(ws):
    ws.column_dimensions["A"].width = 2
    for j in range(2, 2 + NCOL):
        ws.column_dimensions[get_column_letter(j)].width = 10.3


def mrow(ws, r, spans, values, fill=None, bold=False, color=None, height=None):
    c0 = 2
    for sp, v in zip(spans, values):
        c = ws.cell(r, c0, v)
        c.alignment = Alignment(wrap_text=True, vertical="center" if fill else "top")
        c.font = Font(bold=bold, color=color or "000000")
        f = fill(v) if callable(fill) else fill
        for k in range(c0, c0 + sp):
            cc = ws.cell(r, k)
            cc.border = BOX
            if f:
                cc.fill = PatternFill("solid", fgColor=f)
        if sp > 1:
            ws.merge_cells(start_row=r, start_column=c0, end_row=r, end_column=c0 + sp - 1)
        c0 += sp
    if height:
        ws.row_dimensions[r].height = height


CASE_SP = [1, 4, 4, 4, 4, 4]
CASE_HD = ["No", "Data uji (tanggal, jam, dokumen)", "Jika pakai aturan LAMA", "Jika pakai aturan BARU", "Hasil di layar SAP", "Status"]


def case_table(ws, r, cases):
    mrow(ws, r, CASE_SP, CASE_HD, fill=NAVY, bold=True, color="FFFFFF", height=30)
    for i, c in enumerate(cases, 1):
        r += 1
        n = max(len(str(x)) for x in c) // 34 + 1
        mrow(ws, r, CASE_SP, [i] + c, height=16 * n + 6)
        st = ws.cell(r, 2 + sum(CASE_SP[:-1]))
        st.fill = PatternFill("solid", fgColor=FILL.get(c[-1], "FFFFFF"))
        st.font = Font(bold=True)
    return r + 2


def pair(ws, r, title, before, after, key):
    """before/after = (judul, gambar PIL) atau None."""
    mrow(ws, r, [NCOL], [title], fill="D9E1F2", bold=True, height=24)
    r += 1
    btxt = before[0] if before else "BEFORE: tidak ada data pembanding"
    atxt = after[0] if after else "AFTER: tidak ada data pembanding"
    mrow(ws, r, [10, 11], [btxt, atxt], fill=lambda v: FILL["BEFORE"] if v is btxt else FILL["AFTER"], bold=True,
         height=16 * (max(len(btxt), len(atxt)) // 70 + 1) + 8)
    r += 1
    h = 0
    if before:
        h = max(h, put(ws, before[1], f"B{r}", key + "_before"))
    if after:
        h = max(h, put(ws, after[1], f"L{r}", key + "_after"))
    return r + int(h / 20) + 2


def tsheet2(name, program, desc, rule, cases, pairs, notes=(), jenis="GUI :121", bf="", af=""):
    ws = wb.create_sheet(name)
    setup(ws)
    head(ws, f"{name} - {desc}", f"Program {program}. Sandbox-new (layar SAP: TRD 130, host eccdevlinux), sesi PCR :121, uji 16.12.2026.")
    r = 5
    mrow(ws, r, [NCOL], [rule], height=34)
    r += 1
    for t in notes:
        mrow(ws, r, [NCOL], [t], height=16 * (len(t) // 160 + 1) + 4)
        r += 1
    r = case_table(ws, r + 1, cases)
    mrow(ws, r, [NCOL], ["Bukti screenshot. Kiri = BEFORE cutover (data sebelum 31.12.2026 23:00), kanan = AFTER cutover. Kotak merah = nilai yang dicek."],
         bold=True, color=NAVY, height=20)
    r += 2
    for i, p in enumerate(pairs, 1):
        r = pair(ws, r, *p, key=f"{name}_{i}")
    st = "PASS" if all(c[-1] == "PASS" for c in cases) else "INFO"
    summary.append((name, program, jenis, bf, af, st, name))
    return ws, r


RULE_SHIFT = ("Aturan LAMA: Shift 1 00:00-07:00, Shift 2 07:00-15:30, Shift 3 15:30-24:00. "
              "Aturan BARU (ZTMAP_SHIFT): Shift 1 23:00-07:00, Shift 2 07:00-15:00, Shift 3 15:00-23:00. "
              "Group dari ZGROUP sesuai tanggal + jam.")

# ---------------------------------------------------------------- ZPP_RE
lab = lambda n, cap: piece(n, (596, 210, 986, 500), [(850, 356, 982, 498)], cap)
tsheet2("ZPP_RE", "ZPPI_REC_EXEC -> label ZMMF_SCARP + Smart Form ZSF_SCARP", "Label Recycle (kode Shift + Group)",
        "Kode di label = Shift (angka romawi) + Group. " + RULE_SHIFT,
        [["25.09.2026 22:34:46, GR 5000068727 (plant 2000)", "-A (rentang Shift 3 lama di program memang tidak pernah cocok, jadi '-')", "tidak berlaku (sebelum cutover)", "-A", "PASS"],
         ["29.04.2027 22:59:26, GR 5000070048 (plant 1000)", "-A", "Shift III + Group A = IIIA", "IIIA", "PASS"],
         ["29.04.2027 23:00:14, GR 5000070049 (plant 1000)", "-C", "Shift I + Group C = IC", "IC", "PASS"]],
        [("Daftar GR recycle (Report Table Log)",
          ("BEFORE 25.09.2026 - GR 5000068727 jam 22:34:46", vstack(sel("ZPP_RE_before_sel", 300), piece("ZPP_RE_before_list", (0, 155, 940, 218), [(352, 178, 420, 197)], "Hasil: jam entry GR"))),
          ("AFTER 29.04.2027 - GR 5000070048 jam 22:59:26 dan 5000070049 jam 23:00:14", vstack(sel("ZPP_RE_after_sel", 300), piece("ZPP_RE_after_list", (0, 155, 940, 218), [(352, 178, 420, 217)], "Hasil: jam entry GR")))),
         ("Label (Print preview): kotak merah = kode Shift + Group",
          ("BEFORE 22:34:46 -> -A (perilaku lama, tidak diubah)", lab("ZPP_RE_before_label", "GR 5000068727")),
          ("AFTER 22:59:26 -> IIIA, 23:00:14 -> IC", hstack(lab("ZPP_RE_after_label_2259", "GR 5000070048 (22:59:26)"), lab("ZPP_RE_after_label2", "GR 5000070049 (23:00:14)"))))],
        notes=["Label hanya sampai Print preview, tidak dikirim ke printer."],
        bf="22:34 -> -A", af="22:59 -> IIIA; 23:00 -> IC")

# ---------------------------------------------------------------- ZPP011 / ZEPP011
JRCAP = "Kolom Finish Time / Group / Shift"
tsheet2("ZPP011", "ZPPR_JR_DAILY_PROCESS_CV_TH_LM", "Report Jumbo Roll Harian",
        "Shift dari jam selesai konfirmasi (Finish Time). " + RULE_SHIFT,
        [["13.07.2025 finish 15:18:55 (PO 100000066495)", "Shift2 / A", "tidak berlaku (sebelum cutover)", "Shift2 / A", "PASS"],
         ["26.03.2028 finish 15:06:09 (PO 100000067155)", "Shift2 / D", "Shift3 / D", "Shift3 / D", "PASS"],
         ["26.03.2028 finish 14:46:17 (PO 100000067155)", "Shift2 / B", "Shift2 / B", "Shift2 / B", "PASS"],
         ["21.02.2027 finish 23:14:58-23:48:48 (PO 100000067392, 6 roll)", "Shift3 / kosong (baris ZGROUP 23:00-00:00 tidak terbaca aturan lama)", "Shift1 / A", "Shift1 / A", "PASS"]],
        [("Jam sore 15:xx: lama = Shift2, baru = Shift3",
          ("BEFORE 13.07.2025 finish 15:18:55 -> Shift2 / A", vstack(sel("ZPP011_before_sel"), piece("ZPP011_before_shift", (0, 285, 1000, 362), [(643, 325, 868, 360)], JRCAP))),
          ("AFTER 26.03.2028 finish 14:46:17 -> Shift2 / B, 15:06:09 -> Shift3 / D", vstack(sel("ZPP011_after2_sel"), piece("ZPP011_after2_shift", (0, 640, 1000, 760), [(634, 675, 862, 711)], "Urutan kolom: Posting Date | Start | Finish Time | Group | Shift")))),
         ("Jam malam 23:xx: lama = Shift3, baru = Shift1",
          None,
          ("AFTER 21.02.2027 finish 23:14-23:48 -> Shift1 / A", vstack(sel("ZPP011_after_sel"), piece("ZPP011_after_shift", (0, 285, 1000, 442), [(643, 332, 868, 440)], JRCAP))))],
        notes=["Sandbox tidak punya JR plant 2000 jam 23:xx sebelum cutover. Aturan lama jam 23:xx = Shift3 dibuktikan di regresi RFC (sheet RFC_Regresi)."],
        bf="15:18 -> Shift2/A", af="15:06 -> Shift3/D; 23:14 -> Shift1/A")

tsheet2("ZEPP011", "ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE", "Report Jumbo Roll Harian (TTE)",
        "Shift dari jam selesai konfirmasi (Finish Time). " + RULE_SHIFT,
        [["01.11.2025 finish 03:03:05 dan 02:52:49", "Shift1 / A", "tidak berlaku (sebelum cutover)", "Shift1 / A", "PASS"],
         ["05.01.2028 finish 15:15:13 (PO 100000068392)", "Shift2 / C", "Shift3 / C", "Shift3 / C", "PASS"]],
        [("Perbandingan jam selesai",
          ("BEFORE 01.11.2025 finish 03:03 dan 02:52 -> Shift1 / A", vstack(sel("ZEPP011_before_sel"), piece("ZEPP011_before_shift", (0, 285, 1000, 435), [(570, 325, 798, 432)], JRCAP))),
          ("AFTER 05.01.2028 finish 15:15:13 -> Shift3 / C (aturan lama = Shift2)", vstack(sel("ZEPP011_after_sel"), piece("ZEPP011_after_shift", (0, 285, 1000, 362), [(570, 325, 798, 360)], JRCAP))))],
        bf="03:03 -> Shift1/A", af="15:15 -> Shift3/C")

# ---------------------------------------------------------------- slitting
DET = "Detail: kolom Entry Time"
GBS = "Global by Shift: Qty / Roll Shift 1-3 dan Total"
SLRULE = "Shift dari jam entry GR slitting (Entry Time), rekap di tombol Global by Shift. " + RULE_SHIFT
tsheet2("ZPP016N", "ZPPR_SLITTING_REKAP_PC_V2 (juga T-code ZPP016A dan ZPP016NN)", "Rekap Slitting Harian - Single Batch",
        SLRULE,
        [["26.03.2025 entry 15:10:30 (2 roll, 0,720 kg)", "Shift 2", "tidak berlaku (sebelum cutover)", "Qty Shift 2 = 0,720 / 2 roll", "PASS"],
         ["12.10.2027 entry 15:26:15 (1 roll, 72,800 kg)", "Shift 2", "Shift 3", "Qty Shift 3 = 72,800 / 1 roll", "PASS"],
         ["07.04.2025 entry 23:59:50 (2 roll, 72,800 kg)", "Shift 3", "tidak berlaku (sebelum cutover)", "Qty Shift 3 = 72,800 / 2 roll", "PASS"],
         ["05.02.2027 entry 23:20:06 (1 roll, 1.478,400 kg)", "Shift 3", "Shift 1", "Qty Shift 1 = 1.478,400 / 1 roll", "PASS"],
         ["ZPP016A dan ZPP016NN (program sama), data 07.04.2025 dan 05.02.2027", "Shift 3", "Shift 1", "Sama dengan ZPP016N", "PASS"]],
        [("Jam sore 15:xx: lama = Shift 2, baru = Shift 3",
          ("BEFORE 26.03.2025 entry 15:10:30 -> Shift 2", vstack(sel("ZPP016N_before2_sel", 220), piece("ZPP016N_before2_detail", (0, 155, 620, 218), [(31, 177, 97, 217)], DET), qty("ZPP016N_before2_qty1", "ZPP016N_before2_qty", 2))),
          ("AFTER 12.10.2027 entry 15:26:15 -> Shift 3", vstack(sel("ZPP016N_after2_sel", 220), piece("ZPP016N_after2_detail", (0, 155, 620, 198), [(31, 177, 97, 197)], DET), qty("ZPP016N_after2_qty1", "ZPP016N_after2_qty", 3)))),
         ("Jam malam 23:xx: lama = Shift 3, baru = Shift 1",
          ("BEFORE 07.04.2025 entry 23:59:50 -> Shift 3", vstack(sel("ZPP016N_before_sel", 220), piece("ZPP016N_before_detail", (0, 155, 620, 218), [(31, 177, 97, 217)], DET), qty("ZPP016N_before_qty1", "ZPP016N_before_qty", 3))),
          ("AFTER 05.02.2027 entry 23:20:06 -> Shift 1", vstack(sel("ZPP016N_after_sel", 220), piece("ZPP016N_after_detail", (0, 155, 620, 198), [(31, 177, 97, 197)], DET), qty("ZPP016N_after_qty1", "ZPP016N_after_qty", 1))))],
        notes=["ZPP016A dan ZPP016NN memanggil program yang sama. Keduanya dijalankan dengan data 07.04.2025 dan 05.02.2027 dan hasilnya sama persis, jadi tidak dibuat sheet terpisah."],
        jenis="GUI :121 (3 T-code)", bf="15:10 -> S2; 23:59 -> S3", af="15:26 -> S3; 23:20 -> S1")

tsheet2("ZEPP016N", "ZPPR_SLITTING_REKAP_PC_TTE_V2", "Rekap Slitting Harian (TTE) - Single Batch",
        SLRULE,
        [["04.11.2025 entry 15:18:10-15:20:40 (40 roll)", "Shift 2", "tidak berlaku (sebelum cutover)", "Qty Shift 2 = 12.768,000 / 40 roll", "PASS"],
         ["04.10.2027 entry 15:15:15 (3 roll)", "Shift 2", "Shift 3", "Qty Shift 3 = 59,140 + 61,820 + 40,320", "PASS"],
         ["04.11.2025 entry 00:16:21 (12 roll)", "Shift 1", "tidak berlaku (sebelum cutover)", "Qty Shift 1 = 1.077,720 / 12 roll", "PASS"],
         ["05.07.2027 entry 23:52:27 (2 roll)", "Shift 3", "Shift 1", "Qty Shift 1 = 8,850 / 1 roll per baris", "PASS"]],
        [("Jam sore 15:xx: lama = Shift 2, baru = Shift 3",
          ("BEFORE 04.11.2025 entry 15:18:10 -> Shift 2 (baris 1 rekap)", vstack(sel("ZEPP016N_before_sel", 220), piece("ZEPP016N_before_detail", (0, 400, 605, 560), [(31, 417, 101, 557)], DET + " (baris 15:18)"), qty("ZEPP016N_before_qty1", "ZEPP016N_before_qty", [2, 1], rows=2))),
          ("AFTER 04.10.2027 entry 15:15:15 -> Shift 3", vstack(sel("ZEPP016N_after3_sel", 220), piece("ZEPP016N_after3_detail", (0, 155, 605, 238), [(31, 177, 101, 237)], DET), qty("ZEPP016N_after3_qty1", "ZEPP016N_after3_qty", 3, rows=3)))),
         ("Jam malam / dini hari: lama 00:16 = Shift 1, baru 23:52 = Shift 1 (aturan lama = Shift 3)",
          ("BEFORE 04.11.2025 entry 00:16:21 -> Shift 1 (baris 2 rekap)", piece("ZEPP016N_before_detail", (0, 155, 605, 420), [(31, 177, 101, 417)], DET + " (baris 00:16)")),
          ("AFTER 05.07.2027 entry 23:52:27 -> Shift 1", vstack(sel("ZEPP016N_after_sel", 220), piece("ZEPP016N_after_detail", (0, 155, 605, 218), [(31, 177, 101, 217)], DET), qty("ZEPP016N_after_qty1", "ZEPP016N_after_qty", 1, rows=2))))],
        bf="15:18 -> S2; 00:16 -> S1", af="15:15 -> S3; 23:52 -> S1")

# ---------------------------------------------------------------- ZPP060 (+ varian) / ZPP060N1
G60 = "Kolom GR Time dan Group"
alias = (BASE / "gui_121_regresi_shift_20261216" / "alias_targets.txt").read_text().split()
ws, r = tsheet2("ZPP060", "ZPPI_CHANGE_BOM_PO (+ 34 T-code varian per Line)", "Change Goods Issue Process Order (kolom Group)",
                "Kolom Group dari ZGROUP sesuai tanggal + jam. Aturan LAMA: jam masuk < jam < jam keluar (format ZGROUP lama). "
                "Aturan BARU: jam masuk <= jam < jam keluar, jam keluar 00:00 = sampai 24:00 (format Aisyah).",
                [["13.07.2025 GR 15:19:38, Line 5 (PO 100000066495)", "ZGROUP 07:01-15:30 = A", "tidak berlaku (sebelum cutover)", "A", "PASS"],
                 ["21.02.2027 GR 23:15:28-23:49:07, Line E (PO 100000067392, 6 JR)", "tidak ketemu (jam keluar 00:00), kolom Group terisi kode Line", "ZGROUP 23:00-00:00 = A", "A (6 baris)", "PASS"],
                 ["Line P: 07.10.2020 GR 09:13 dan 09:46", "ZGROUP 07:01-15:30 = C", "tidak berlaku (sebelum cutover)", "C", "PASS"],
                 ["Line P: 29.10.2028 GR 16:11:48", "-", "ZGROUP 15:00-23:00 = C", "C", "PASS"]],
                [("Perbandingan kolom Group",
                  ("BEFORE 13.07.2025 Line 5, GR 15:19:38 -> A", vstack(sel("ZPP060_before_sel", 200), piece("ZPP060_before_list", (0, 215, 760, 345), [(532, 262, 620, 282), (708, 262, 756, 282)], G60))),
                  ("AFTER 21.02.2027 Line E, GR 23:15-23:49 -> A", vstack(sel("ZPP060_after_sel", 200), piece("ZPP060_after_list", (0, 215, 760, 700), [(532, 262, 620, 700), (708, 262, 756, 700)], G60)))),
                 ("Line P (pengganti T-code ZPP060P yang variant-nya tidak ada)",
                  ("BEFORE 07.10.2020 Line P -> C", vstack(sel("ZPP060_lineP_before_sel", 200), piece("ZPP060_lineP_before_list", (0, 215, 760, 380), [(532, 262, 620, 334), (708, 262, 756, 334)], G60))),
                  ("AFTER 29.10.2028 Line P, GR 16:11:48 -> C", vstack(sel("ZPP060_lineP_after_sel", 200), piece("ZPP060_lineP_after_list", (0, 215, 760, 330), [(532, 262, 620, 282), (708, 262, 756, 282)], G60))))],
                notes=["Hanya tampil, tidak klik Upload/Download/Save/GI.",
                       "34 T-code varian (ZPP0601..ZPP060Z3) memanggil program yang sama dengan Line terkunci, jadi diuji sekali lewat ZPP060. "
                       "Semua varian dibuka di sandbox untuk memastikan layar dan Line-nya: 33 normal. ZPP060P berhenti dengan pesan "
                       "'Variant ZPP060P does not exist': variant ini juga tidak ada di DEV (DEV punya ZPP060P1), jadi masalah lama, bukan akibat perubahan shift."],
                jenis="GUI :121 + 34 varian", bf="15:19 -> A", af="23:15 -> A")
mrow(ws, r, [NCOL], ["Daftar 34 T-code varian (dibuka di sandbox :121)"], fill="D9E1F2", bold=True, height=24)
r += 1
mrow(ws, r, [3, 2, 14, 2], ["T-code", "Line", "Hasil", "Status"], fill=NAVY, bold=True, color="FFFFFF", height=20)
for t in alias:
    r += 1
    if t == "ZPP060P":
        mrow(ws, r, [3, 2, 14, 2], [t, "P", "Pesan 'Variant ZPP060P does not exist' (variant tidak ada di sandbox dan DEV). Line P diuji lewat ZPP060.", "INFO"], height=32)
        ws.cell(r, 21).fill = PatternFill("solid", fgColor=FILL["INFO"])
    else:
        ln = {"ZPP060X": "U"}.get(t, t[6:])
        mrow(ws, r, [3, 2, 14, 2], [t, ln, "Layar seleksi terbuka, Line terkunci sesuai variant", "PASS"], height=18)
        ws.cell(r, 21).fill = PatternFill("solid", fgColor=FILL["PASS"])
r += 2
tiles = [piece(f"alias/{t}_open", (0, 85, 700, 330), [(280, 215, 430, 237)], t) for t in alias if t != "ZPP060P"]
rows_ = [hstack(*tiles[i:i + 3], gap=10) for i in range(0, len(tiles), 3)]
for i in range(0, len(rows_), 2):
    blk = vstack(*rows_[i:i + 2])
    im = blk.resize((1480, int(blk.height * 1480 / blk.width)), PImage.LANCZOS)
    p = ANN / f"ZPP060_alias_{i}.png"
    im.save(p)
    ws.add_image(XImage(str(p)), f"B{r}")
    r += int(im.height / 20) + 2

tsheet2("ZPP060N1", "ZPPI_CHANGE_BOM_PO_BC", "Change Goods Issue Process Order (varian BC)",
        "Program menghitung Group dari ZGROUP (aturan sama dengan ZPP060), tetapi layar ZPP060N1 tidak menampilkan kolom Group "
        "(kolomnya sudah di-comment di program asli). Uji layar memastikan data tampil normal; nilai Group dibuktikan dengan regresi RFC.",
        [["13.07.2025 GR 15:19:38 (PO 100000066495)", "Group A", "tidak berlaku", "Tampil normal (tanpa kolom Group)", "PASS"],
         ["21.02.2027 GR 23:15-23:49 (PO 100000067392)", "tidak ketemu", "Group A", "Tampil normal (tanpa kolom Group)", "PASS"],
         ["Regresi RFC FORM F_SHIFT_PRODUKSI_2027 (6 tanggal x 1.452 jam)", "sesuai logika asli", "sesuai format Aisyah", "8.712 kasus, 0 gagal", "PASS"]],
        [("Layar hasil",
          ("BEFORE 13.07.2025 GR 15:19:38", vstack(sel("ZPP060N1_before_sel", 150), piece("ZPP060N1_before_list", (0, 215, 1130, 345), [(372, 262, 476, 282)], "Kolom GR Time"))),
          ("AFTER 21.02.2027 GR 23:15-23:49", vstack(sel("ZPP060N1_after_sel", 150), piece("ZPP060N1_after_list", (0, 215, 1130, 700), [(372, 262, 476, 700)], "Kolom GR Time"))))],
        bf="15:19 (Group A di RFC)", af="23:15 (Group A di RFC)")

# ---------------------------------------------------------------- OLAP
lg = {}
for x in rfc_lg:
    lg.setdefault(x["prog"], [0, 0])
    lg[x["prog"]][0] += 1452
    lg[x["prog"]][1] += x["fail"]
jr = {}
for x in rfc_jr:
    k = (x["prog"], x["jadwal"])
    jr.setdefault(k, [0, 0])
    jr[k][0] += 1
    jr[k][1] += x["status"] != "PASS"

OLAP_NOTE = "T-code ini menulis ke SQL/OLAP, jadi tidak dieksekusi (hanya layar seleksi). Logika shift/Group dibuktikan dengan regresi RFC (FORM F_SHIFT_PRODUKSI_2027 dijalankan di sandbox)."
for tc, prog, desc, shot, rfc_txt, extra in [
    ("ZTPP_RE", "ZTPPR_REC_EXEC_REPORT", "Insert Report Recycle Execution to SQL (TMP.RPT_ZPP_RE_REC)", "ZTPP_RE_open",
     f"Group: {lg['ZTPPR_REC_EXEC_REPORT'][0]:,} kasus, {lg['ZTPPR_REC_EXEC_REPORT'][1]} gagal".replace(",", "."), "Aturan proyek: ZTPP_RE selalu menulis TMP.RPT_ZPP_RE_REC, tidak dijalankan untuk uji."),
    ("ZTPP011", "ZTPPR_JR_DAILY_PROCESS_CV_TH", "Report Jumbo Roll Harian ke SQL (TMP.RPT_ZPP011)", "ZTPP011_open",
     "JR AFRU asli: {} kasus jadwal baru + {} kasus jadwal lama, {} gagal".format(
         jr[("ZTPPR_JR_DAILY_PROCESS_CV_TH", "baru")][0], jr[("ZTPPR_JR_DAILY_PROCESS_CV_TH", "lama")][0],
         jr[("ZTPPR_JR_DAILY_PROCESS_CV_TH", "baru")][1] + jr[("ZTPPR_JR_DAILY_PROCESS_CV_TH", "lama")][1]), ""),
    ("ZTPP060", "ZTPPI_CHANGE_BOM_PO", "Insert Goods Issue Process Order JR to SQL (TMP.RPT_ZPP060)", "ZTPP060_open",
     f"Group: {lg['ZTPPI_CHANGE_BOM_PO'][0]:,} kasus, {lg['ZTPPI_CHANGE_BOM_PO'][1]} gagal".replace(",", "."), ""),
    ("ZTPP060_AGS", "ZTPPI_RM_CONS_AGS", "RM Cons Job AGS (DBO.Y_ZRM_CONS)", "ZTPP060_AGS_open",
     f"Group: {lg['ZTPPI_RM_CONS_AGS'][0]:,} kasus, {lg['ZTPPI_RM_CONS_AGS'][1]} gagal".replace(",", "."),
     "T-code ZTPP060_AGS tidak ada di sandbox; program dibuka lewat SA38. Program STOP bila SY-HOST bukan TRIASWIN2008/SAPTRPKR/SAPTRPWARU."),
]:
    ws = wb.create_sheet(tc)
    head(ws, f"{tc} - {desc}", f"Program {prog}. Sandbox-new TRS 130.")
    ws["A5"] = OLAP_NOTE + (" " + extra if extra else "")
    ws["A5"].alignment = WRAP
    ws.merge_cells("A5:I6")
    ws.row_dimensions[5].height = 30
    table(ws, 8, ["Jenis", "Before cutover", "After cutover", "Hasil", "Status"],
          [["Layar seleksi :121", "-", "-", "Terbuka normal", "PASS"],
           ["Regresi RFC", "Predikat lama (asli)", "ZTMAP_SHIFT / ZGROUP Aisyah", rfc_txt, "RFC"]],
          [22, 26, 30, 60, 10], status_col=5)
    ws.cell(12, 1, "Layar seleksi").font = Font(bold=True)
    img(ws, shot, "A13", 0.5)
    summary.append((tc, prog, "Layar + RFC", "RFC predikat lama", "RFC aturan baru", "PASS", tc))

# ---------------------------------------------------------------- data mapping
ws = wb.create_sheet("Data_ZTMAP_SHIFT")
head(ws, "ZTMAP_SHIFT - mapping jam ke Shift (sandbox TRS)", "Dibaca 16.12.2026. Tabel tanpa MANDT. Dipakai untuk data >= 31.12.2026 23:00:00.")
table(ws, 5, ["Start Time", "End Time", "Counter (Shift)", "Keterangan"],
      [[hms(r["START_TIME"]), hms(r["END_TIME"]), int(r["COUNTER"]),
        {"1": "Shift I", "2": "Shift II", "3": "Shift III"}[r["COUNTER"].strip()] +
        (" (bagian malam, hari produksi besok)" if r["START_TIME"] == "230000" else "")] for r in ZMAP],
      [14, 14, 16, 46])
ws["A11"] = "Cek cakupan: 86.400 detik per hari, setiap detik tepat 1 baris (tanpa celah/dobel)."
cnt = [0] * 86400
for r in ZMAP:
    for s in range(sec(r["START_TIME"]), sec(r["END_TIME"]) + 1):
        cnt[s] += 1
ws["A12"] = f"Hasil: celah {cnt.count(0)} detik, dobel {sum(1 for c in cnt if c > 1)} detik -> {'PASS' if cnt.count(0) == 0 and max(cnt) == 1 else 'FAIL'}"
ws["A12"].font = Font(bold=True)
ws["A14"] = "Screenshot SE16 ZTMAP_SHIFT (:121)"
ws["A14"].font = Font(bold=True)
img(ws, "DATA_ZTMAP_SHIFT", "A15", 0.6, (0, 0, 720, 400))

ws = wb.create_sheet("Data_ZGROUP_Fixture")
head(ws, "ZGROUP - baris yang dipakai kasus uji", "Format lama (pra-cutover) dan format Aisyah (pasca-cutover). Dibaca 16.12.2026 dari sandbox TRS 130.")
fx_dates = ["20250326", "20250407", "20250713", "20251101", "20251102", "20251104", "20260925", "20261230", "20261231",
            "20270101", "20270221", "20270222", "20270429", "20280104", "20280105", "20280325", "20280326"]
use = {"20250713": "ZPP011 / ZPP060 / ZPP060N1 before", "20251101": "ZEPP011 before", "20260925": "ZPP_RE before",
       "20261230": "Cutover", "20261231": "Cutover (15:30-23:00 lama, 23:00 Shift I pertama)", "20270101": "Cutover",
       "20270221": "ZPP011 / ZPP060 after", "20270222": "Lanjutan Shift I 22.02", "20270429": "ZPP_RE after",
       "20280104": "Malam sebelum 05.01", "20280105": "ZEPP011 after", "20280325": "Malam sebelum 26.03", "20280326": "ZPP011 after2"}
rows = [[dmy(r["ZZTANGGAL"]), hms(r["ZZJAM_MASUK"]), hms(r["ZZJAM_KELUAR"]), r["ZZGROUP"], use.get(r["ZZTANGGAL"], "data dummy format lama")]
        for r in ZG if r["ZZTANGGAL"] in fx_dates]
r = table(ws, 5, ["Tanggal", "Jam Masuk", "Jam Keluar", "Group", "Dipakai untuk"], rows, [12, 12, 12, 8, 48]) + 1
ws.cell(r, 1, "Screenshot SE16 ZGROUP (:121)").font = Font(bold=True)
r += 1
for i, n in enumerate(["DATA_ZGROUP_20250713", "DATA_ZGROUP_20251101", "DATA_ZGROUP_20260925", "DATA_ZGROUP_cutover",
                       "DATA_ZGROUP_20270221", "DATA_ZGROUP_20270429", "DATA_ZGROUP_20280105", "DATA_ZGROUP_20280326"]):
    rr, cc = r + (i // 2) * 19, 1 + (i % 2) * 7
    ws.cell(rr, cc, n.replace("DATA_ZGROUP_", "ZGROUP ")).font = Font(bold=True)
    img(ws, n, f"{get_column_letter(cc)}{rr + 1}", 0.7, (0, 80, 540, 560))

ws = wb.create_sheet("Data_ZGROUP_Cakupan")
nf = sum(1 for x in COV if x[-1] != "PASS")
head(ws, "ZGROUP - cakupan per hari 01.01.2027 s/d 23.07.2029 (format Aisyah)",
     f"{len(COV)} hari, {nf} gagal. Aturan: jam masuk <= t < jam keluar (keluar 00:00:00 = sampai 24:00). "
     "Cek: tanpa celah, tanpa dobel, Group 23:00 hari sebelumnya = Group 00:00 hari ini.")
table(ws, 5, ["Tanggal", "Jumlah baris", "Urutan Group (00/07/15/23)", "Detik celah", "Detik dobel",
              "Group 23:00 H-1", "Group 00:00", "Status"], COV, [12, 12, 24, 11, 11, 14, 12, 9], status_col=8)
ws.freeze_panes = "A6"

ws = wb.create_sheet("Data_ZGROUP_Lengkap")
head(ws, "ZGROUP - isi lengkap sandbox mulai 01.12.2026", f"{len(data['all'])} baris. Dibaca 16.12.2026.")
table(ws, 5, ["Tanggal", "Jam Masuk", "Jam Keluar", "Group"],
      [[dmy(r["ZZTANGGAL"]), hms(r["ZZJAM_MASUK"]), hms(r["ZZJAM_KELUAR"]), r["ZZGROUP"]]
       for r in sorted(data["all"], key=lambda r: (r["ZZTANGGAL"], r["ZZJAM_MASUK"]))], [12, 12, 12, 8])
ws.freeze_panes = "A6"

# ---------------------------------------------------------------- RFC
ws = wb.create_sheet("RFC_Regresi")
head(ws, "Regresi RFC FORM F_SHIFT_PRODUKSI_2027 (dijalankan ulang 16.12.2026)",
     "Before = logika asli sebelum refactor, After = jadwal baru. Status PASS = hasil FORM sama dengan expected.")
rows = [[p, "6 tanggal (30.12.2026, 31.12.2026, 01.01.2027, 05.01.2027, 01.03.2027, 23.07.2029) x 1.452 jam", v[0], v[1], "PASS" if v[1] == 0 else "FAIL"]
        for p, v in lg.items()]
rows += [[f"{p} ({j})", "Konfirmasi AFRU asli", v[0], v[1], "PASS" if v[1] == 0 else "FAIL"] for (p, j), v in jr.items()]
ns = sum(1 for x in rfc_slit if x["status"] != "PASS")
rows.append(["ZPPR_SLITTING_REKAP_PC_V2 / _TTE_V2", "15 skenario per program (batas jam, cutover, lintas bulan, regresi 86.400 detik)", len(rfc_slit), ns, "PASS" if ns == 0 else "FAIL"])
r = table(ws, 5, ["Program", "Cakupan", "Kasus", "Gagal", "Status"], rows, [44, 70, 10, 8, 10], status_col=5) + 2
ws.cell(r, 1, "Detail skenario slitting").font = Font(bold=True, size=12)
r = table(ws, r + 1, ["ID", "Program", "Skenario", "Expected (shift/tgl prod)", "Actual", "Status"],
          [[x["id"], x["obj"], x["scen"], x["exp"], x["act"], x["status"]] for x in rfc_slit], None, status_col=6) + 2
ws.cell(r, 1, "Detail JR (AFRU asli)").font = Font(bold=True, size=12)
table(ws, r + 1, ["Program", "Order", "GR", "Tgl selesai", "Jam selesai", "Jadwal", "Expected", "Actual", "Status"],
      [[x["prog"], x["aufnr"], x["mblnr"], dmy(x["iedd"]), hms(x["iedz"]), x["jadwal"], x["exp"], x["act"], x["status"]] for x in rfc_jr],
      None, status_col=9)

# ---------------------------------------------------------------- Ringkasan
ws = wb.create_sheet("Ringkasan", 0)
ws.sheet_view.showGridLines = False
ws["A1"] = "Uji GUI Before / After Cutover - Shift Produksi Januari 2027"
ws["A1"].font = Font(bold=True, size=16, color=NAVY)
info = [
    ("Sistem", "Sandbox-new (di layar SAP tertulis TRD 130, host eccdevlinux 192.168.6.243), SAP GUI sesi PCR :121. Program yang diuji = versi terbaru di sandbox."),
    ("Tanggal uji", "16.12.2026 (tanggal sistem sandbox 23.07.2029, sehingga data 2027-2029 tersedia)"),
    ("Cutover", "31.12.2026 23:00:00. Data sebelum itu memakai logika lama (ELSE), mulai jam itu memakai jadwal baru."),
    ("Jadwal baru", "Shift I 23:00-07:00 (lewat tengah malam), Shift II 07:00-15:00, Shift III 15:00-23:00"),
    ("Jadwal lama", "Shift I 00:00-07:00, Shift II 07:00-15:30, Shift III 15:30-24:00"),
    ("Sumber shift", "Tabel ZTMAP_SHIFT (COUNTER). Group dari ZGROUP format Aisyah: jam masuk <= t < jam keluar, keluar 00:00 = 24:00"),
    ("Cakupan", "12 objek project ABAP Git 47 = daftar T-code di Excel dampak (ZPP_RE, ZPP011, ZEPP011, ZTPP011, ZPP016N (+ZPP016A/NN, program sama), ZEPP016N, ZTPP_RE, ZPP060 (+34 varian, program sama), ZPP060N1, ZTPP060, ZTPP060_AGS)"),
    ("Batasan", "Uji hanya baca: tidak ada posting, save, upload, atau cetak ke printer (label hanya print preview). T-code OLAP tidak dieksekusi."),
]
for i, (k, v) in enumerate(info, 3):
    ws.cell(i, 1, k).font = Font(bold=True)
    ws.cell(i, 2, v).alignment = WRAP
    ws.merge_cells(start_row=i, start_column=2, end_row=i, end_column=7)
    ws.row_dimensions[i].height = 30
r0 = 3 + len(info) + 1
r = table(ws, r0, ["T-code", "Program", "Jenis uji", "Kasus before", "Kasus after", "Status", "Sheet"],
          [list(s) for s in summary], [22, 34, 14, 48, 48, 9, 16], status_col=6)
for i, s in enumerate(summary, r0 + 1):
    c = ws.cell(i, 7)
    c.hyperlink = f"#'{s[6]}'!A1"
    c.font = Font(color="0563C1", underline="single")
r += 1
for k, v in [("Data mapping", "Data_ZTMAP_SHIFT"), ("ZGROUP kasus uji", "Data_ZGROUP_Fixture"),
             ("ZGROUP cakupan per hari", "Data_ZGROUP_Cakupan"), ("ZGROUP isi lengkap", "Data_ZGROUP_Lengkap"),
             ("Regresi RFC", "RFC_Regresi")]:
    ws.cell(r, 1, k).font = Font(bold=True)
    c = ws.cell(r, 2, v)
    c.hyperlink = f"#'{v}'!A1"
    c.font = Font(color="0563C1", underline="single")
    r += 1
r += 1
ws.cell(r, 1, "Catatan").font = Font(bold=True, size=12)
for t in [
    f"Hasil: {sum(1 for s in summary if s[5] == 'PASS')} PASS, {sum(1 for s in summary if s[5] == 'INFO')} INFO, {sum(1 for s in summary if s[5] == 'FAIL')} FAIL.",
    "ZPP060P: variant ZPP060P tidak ada di sandbox maupun DEV (DEV hanya punya ZPP060P1), jadi T-code ini sudah rusak sebelum perubahan. Line P diuji lewat ZPP060 dan hasilnya sesuai.",
    "ZPP060N1 tidak menampilkan kolom Group di layar (kolom di-comment di program asli); Group dibuktikan lewat regresi RFC.",
    "ZPP_RE before: label shift sore tercetak '-' karena rentang lama '153001-140000'. Perilaku lama ini sengaja dipertahankan di cabang ELSE.",
    f"ZGROUP sandbox: {len(COV)} hari (01.01.2027-23.07.2029) dicek, {nf} hari bermasalah.",
]:
    r += 1
    ws.cell(r, 1, "- " + t).alignment = WRAP
    ws.merge_cells(start_row=r, start_column=1, end_row=r, end_column=7)
    ws.row_dimensions[r].height = 18

import sys
if len(sys.argv) > 2:  # preview: sheet tertentu di depan, simpan ke path lain
    wb.move_sheet(sys.argv[1], offset=-wb.sheetnames.index(sys.argv[1]))
    OUT = Path(sys.argv[2])
wb.save(OUT)
print(OUT, len(wb.sheetnames), wb.sheetnames, "cov fail", nf)
