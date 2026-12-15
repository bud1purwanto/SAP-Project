"""Build the SAP GUI evidence workbook from verified screenshots."""
import json
from collections import Counter
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.drawing.image import Image
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter

ROOT = Path(__file__).resolve().parents[1] / "outputs"
GUI = ROOT / "gui_semua_tcode_20261215"
REBASE = ROOT / "regresi_gui_rebase_20261215"
OUTPUT = ROOT / "Laporan_Testing_GUI_Shift_Produksi_Jan2027_per_Tcode.xlsx"
STATUS = {"PASS": "DDEEDF", "WARN": "FFF0CA", "SMOKE": "DDEBFA", "NOT RUN": "E5E9EF", "FAIL": "FCE0DE"}
BLUE = "17365D"


def evidence(folder, *files):
    return [folder / (name + ".png") for name in files]


def build_cases():
    ret = []
    def add(tcode, status, mode, fixture, result, *images):
        ret.append((tcode, status, mode, fixture, result, images))

    add("ZPP_RE", "PASS", "Print Preview LOCL", "Plant 1000, 29.04.2027, GR 5000070048/0049",
        "Jam 22:59:26 tampil III dan 23:00:14 tampil I. Kedua label mempertahankan tanggal posting. Group empat karakter belum diuji ulang dengan roster terisi.",
        *evidence(REBASE, "04_label_rows", "07_label_full", "18_label_shift1_row", "19_label_shift1_preview"))
    add("ZEPP_RE", "WARN", "Report Table Log → Screen", "Plant TTE, 29.09.2027",
        "Report terbuka dan menampilkan tabel kosong; belum ada label hasil dari fixture ini.",
        *evidence(GUI, "ZEPP_RE_01_layar", "ZEPP_RE_03_fixture", "ZEPP_RE_04_hasil"))
    add("ZPP011", "PASS", "Display to screen", "Plant 2000, Posting Date 22.01.2027",
        "Empat roll, 1.524,600 kg. Finish 19:15–19:21 semuanya Shift3. Group kosong dan warning tampil.",
        *evidence(REBASE, "10_jr_plant2000", "12_jr_shift"))
    add("ZEPP011", "PASS", "Report TTE", "Plant TTE, Posting Date 29.09.2027",
        "Satu roll, 1.680,000 kg. Finish 22:12:05 tampil Shift3. Group kosong dan warning tampil.",
        *evidence(REBASE, "16_zepp011_fixture", "17_zepp011_shift"))
    for tcode, fixture, result, detail, total in [
        ("ZPP016N", "Plant 2000, 09.05.2027", "Dua roll 15:34:19 tercatat di Shift 3, 91,000 kg. Total sama.",
         "ZPP016N_05_detail", "ZPP016N_06_global"),
        ("ZPP016A", "Varian TTA, plant 2000, 09.05.2027", "Dua baris agregat, empat roll Shift 3, total 549,640 kg. Percobaan plant 1000 tidak mengembalikan data.",
         "ZPP016A_04_detail", "ZPP016A_06_qty"),
        ("ZPP016NN", "Varian PP_PROD, 09.05.2027", "Dua roll dan 91,000 kg di Shift 3. Total sama.",
         "ZPP016NN_02_detail", "ZPP016NN_04_qty"),
        ("ZEPP016N", "Plant TTE, 30.07.2028", "Detail Entry Time dan Global by Shift tampil untuk Coating dan Evaporation. Kolom kuantitas dan roll terlihat di rekap.",
         "ZEPP016N_02_hasil", "ZEPP016N_06_qty_shift"),
    ]:
        add(tcode, "PASS", "Display → Global by Shift", fixture, result, *evidence(GUI, detail, total))

    add("ZPP016", "PASS", "Display to screen", "Plant 2000, 09.05.2027",
        "Rekap harian menampilkan dua baris untuk KR BOPP line 6 dan material SRAABI.",
        *evidence(GUI, "ZPP016_02_fixture", "ZPP016_03_hasil"))
    add("ZPP016CX", "WARN", "Display to screen", "Plant 2000, 01–31.10.2027",
        "SAP menampilkan 'No data selected'. Hasil dengan data scrap belum terverifikasi.",
        *evidence(GUI, "ZPP016CX_08_fixture", "ZPP016CX_09_hasil"))
    add("ZEPP016CX", "PASS", "Display to screen", "Plant TTE, 07.08.2028",
        "Tiga baris Scrap tampil untuk TTE Evaporation 1, masing-masing 54,300 kg.",
        *evidence(GUI, "ZEPP016CX_07_fixture", "ZEPP016CX_08_hasil"))
    add("ZPP060", "PASS", "Display hasil seleksi", "GR 02.03.2020, line W",
        "PO 100000060236 dan 100000060238 tampil dengan Group C. Kasus historis.",
        *evidence(GUI, "ZPP060_10_fixture", "ZPP060_11_hasil"))
    add("ZPP060N1", "PASS", "Display hasil seleksi", "PO 100000067304, 22.01.2027",
        "Detail dua GR 5000068834 dan 5000068835 tampil, masing-masing 338,800 kg. Pengujian mencakup display varian BC.",
        *evidence(GUI, "ZPP060N1_07_fixture", "ZPP060N1_08_hasil"))

    for tcode, payload in {
        "ZTPP_RE": "Report Recycle Execution ke SQL",
        "ZTPP011": "Jumbo Roll ke SQL; seleksi Batch",
        "ZTPP016N": "Rekap Slitting Harian ke SQL",
        "ZTPP016CX": "Rekap Slitting Harian CX ke SQL",
        "ZTPP060": "Goods Issue Process Order JR ke SQL",
    }.items():
        add(tcode, "NOT RUN", "Layar seleksi", "Target staging SQL terisolasi belum ditetapkan",
            f"Layar {payload} terbuka. Execute belum diuji karena menjalankan export SQL.",
            *evidence(GUI, tcode + "_01_layar"))
    add("ZTPP060_AGS", "WARN", "Cek transaksi", "T-code dari matriks IT",
        "SAP GUI menampilkan 'Transaction ZTPP060_AGS does not exist' pada sandbox.",
        *evidence(GUI, "ZTPP060_AGS_01_layar"))
    add("ZGROUP", "WARN", "SE16 dan SM30 Display", "01–31.01.2027 dan roster historis",
        "Jadwal Januari 2027 kosong pada seleksi SE16. SM30 Display membuka roster historis.",
        *evidence(GUI, "SE16_05_roster_jan", "SM30_02_display"))
    add("SE16", "PASS", "Data Browser", "ZGROUP, 01–31.01.2027",
        "Seleksi berjalan. SAP menampilkan 'No table entries found for specified key'.",
        *evidence(GUI, "SE16_05_roster_jan"))
    add("SM30", "PASS", "Display", "View ZGROUP",
        "Display View Group memuat roster historis dengan jam masuk, jam keluar dan Group.",
        *evidence(GUI, "SM30_02_display"))
    add("SE38", "WARN", "Display source", "ZMMF_SCARP melalui SAP GUI for Java",
        "Front-end ABAP Editor menghasilkan GUI_TYPE_NOT_SUPPORTED. Syntax program lulus pada log deployment rebase.",
        *evidence(GUI, "SE38_02_layar", "SE38_04_syntax"))
    add("SE80", "PASS", "Object Navigator", "ZPPR_SLITTING_REKAP_PC_V2",
        "Program project terbuka. Tree menampilkan folder Transactions dan Includes.",
        *evidence(GUI, "SE80_03_project_program"))

    for row in json.loads((GUI / "zpp060_sandbox_inventory.json").read_text()):
        tcode = row["TCODE"]
        if tcode == "ZPP060":
            continue
        selected = tcode + ("_02_layar" if tcode == "ZPP060Q" else "_01_layar")
        status = "WARN" if tcode == "ZPP060P" else "SMOKE"
        result = ("Transaksi terdaftar, tetapi GUI menampilkan 'Variant ZPP060P does not exist'."
                  if status == "WARN" else "Layar seleksi Change Goods Issue Process Order terbuka. Uji sampai parameter line bawaan.")
        if tcode == "ZPP060W":
            add(tcode, "PASS", "Display hasil seleksi", "Varian line W, GR 02.03.2020",
                "Varian menetapkan line W. PO 100000060236 dan 100000060238 tampil dengan Group C.",
                *evidence(GUI, "ZPP060W_02_fixture", "ZPP060W_03_hasil"))
        else:
            add(tcode, status, "Cek varian feeding", row["param"], result, *evidence(GUI, selected))
    for tcode in ("ZPP060L3", "ZPP060P1"):
        add(tcode, "WARN", "Cek transaksi lintas landscape", "Alias dari inventaris DEV",
            "SAP GUI sandbox menampilkan 'Transaction does not exist'.",
            *evidence(GUI, tcode + "_01_layar"))
    return ret


def header(sheet, row, cells):
    for i, value in enumerate(cells, 1):
        c = sheet.cell(row, i, value)
        c.fill = PatternFill("solid", fgColor=BLUE)
        c.font = Font(name="Calibri", bold=True, color="FFFFFF")
        c.alignment = Alignment(vertical="center")
    sheet.row_dimensions[row].height = 27


def build(cases):
    book = Workbook()
    index = book.active
    index.title = "Ringkasan"
    index.sheet_view.showGridLines = False
    index.merge_cells("A1:E1")
    header(index, 1, ["Regresi SAP GUI | Shift Produksi Januari 2027"])
    index.merge_cells("A2:E2")
    index["A2"] = "ABAP Git 47 · Sandbox New Company client 130 · PCR :120 · Eksekusi display dan preview"
    index.merge_cells("A3:E3")
    index["A3"] = "Cakupan = T-code bernama di Excel testing dan matriks IT rev1, ditambah alias ZPP060 yang ditemukan di sandbox."
    index.merge_cells("A4:E4")
    index["A4"] = "PASS = hasil kasus tercapai · SMOKE = layar terbuka · WARN = kendala data/varian/landscape · NOT RUN = eksekusi belum diuji"
    totals = Counter(case[1] for case in cases)
    index.merge_cells("A5:E5")
    index["A5"] = " · ".join([f"{len(cases)} sheet bukti"] + [f"{status} {totals[status]}" for status in STATUS if totals[status]])
    header(index, 6, ["T-code / objek", "Status", "Cakupan uji", "Fixture", "Hasil aktual"])
    index.freeze_panes = "C7"
    for i, width in enumerate((22, 15, 32, 53, 96), 1):
        index.column_dimensions[get_column_letter(i)].width = width

    for row_idx, (name, status, mode, fixture, result, images) in enumerate(cases, 7):
        for col_idx, value in enumerate((name, status, mode, fixture, result), 1):
            c = index.cell(row_idx, col_idx, value)
            c.alignment = Alignment(wrap_text=True, vertical="top")
        index.cell(row_idx, 1).hyperlink = f"#'{name}'!A1"
        index.cell(row_idx, 1).style = "Hyperlink"
        index.cell(row_idx, 2).fill = PatternFill("solid", fgColor=STATUS[status])
        index.row_dimensions[row_idx].height = 34

        sheet = book.create_sheet(name)
        sheet.sheet_view.showGridLines = False
        sheet.sheet_view.zoomScale = 85
        sheet.column_dimensions["A"].width = 22
        for letter in "BCDEFGHIJ":
            sheet.column_dimensions[letter].width = 16
        sheet.merge_cells("A1:J1")
        header(sheet, 1, [name + "  |  SAP GUI Sandbox New Company"])
        sheet["A2"] = "Kembali ke Ringkasan"
        sheet["A2"].hyperlink = "#'Ringkasan'!A1"
        sheet["A2"].style = "Hyperlink"
        for n, (label, val) in enumerate((("Status", status), ("Uji", mode), ("Fixture", fixture), ("Hasil aktual", result)), 4):
            sheet.cell(n, 1, label).font = Font(name="Calibri", bold=True, color=BLUE)
            sheet.merge_cells(start_row=n, start_column=2, end_row=n, end_column=10)
            cell = sheet.cell(n, 2, val)
            cell.alignment = Alignment(wrap_text=True, vertical="center")
            sheet.row_dimensions[n].height = 34 if n == 7 else 23
        sheet["B4"].fill = PatternFill("solid", fgColor=STATUS[status])
        for i, path in enumerate(images):
            if not path.is_file():
                raise FileNotFoundError(path)
            caption = 9 + i * 37
            sheet.merge_cells(start_row=caption, start_column=1, end_row=caption, end_column=10)
            c = sheet.cell(caption, 1, "Bukti GUI " + str(i + 1) + " · " + path.name)
            c.hyperlink = str(path.relative_to(ROOT))
            c.style = "Hyperlink"
            photo = Image(path)
            photo.height = round(photo.height * 1100 / photo.width)
            photo.width = 1100
            sheet.add_image(photo, f"A{caption + 1}")
        sheet.freeze_panes = "B4"
    index.auto_filter.ref = f"A6:E{index.max_row}"
    book.save(OUTPUT)
    reopened = load_workbook(OUTPUT)
    assert len(reopened.worksheets) == len(cases) + 1
    assert sum(len(s._images) for s in reopened.worksheets) == sum(len(case[-1]) for case in cases)
    print(OUTPUT.name, len(cases), dict(Counter(row[1] for row in cases)), sum(len(row[-1]) for row in cases), "screenshots")


if __name__ == "__main__":
    build(build_cases())
