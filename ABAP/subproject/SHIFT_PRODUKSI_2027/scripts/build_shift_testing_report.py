"""Build the Excel test report. The dry run simulates the draft rules locally."""
from collections import Counter
from csv import DictReader
from datetime import datetime, time, timedelta
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "outputs" / "Laporan_Testing_Shift_Produksi_Jan2027.xlsx"
FIRST_CUTOVER = datetime(2026, 12, 31, 23)
SECOND_CUTOVER = datetime(2027, 1, 1, 7)
SCHEDULE = ((0, 25199, "A"), (25200, 53999, "B"), (54000, 82799, "D"), (82800, 86399, "A"))


def classify(moment, cutover):
    if moment < cutover:
        return "LEGACY"
    if moment.time() < time(7) or moment.time() >= time(23):
        shift = "I"
    elif moment.time() < time(15):
        shift = "II"
    else:
        shift = "III"
    production_date = moment.date() + timedelta(days=(moment.time() >= time(23)))
    return f"{shift} / {production_date.isoformat()}"


def group_at(second, schedule, inclusive):
    if inclusive:
        return tuple(group for start, end, group in schedule if start <= second <= end)
    return tuple(group for start, end, group in schedule if start < second < end)


def run_dry_cases():
    rows = []

    def add(case, area, scenario, expected, actual, evidence="Model lokal"):
        rows.append((case, area, scenario, str(expected), str(actual),
                     "PASS" if expected == actual else "FAIL", evidence))

    moments = [
        ("2026-12-31 22:59:59", "LEGACY"),
        ("2026-12-31 23:00:00", "I / 2027-01-01"),
        ("2026-12-31 23:59:59", "I / 2027-01-01"),
        ("2027-01-01 00:00:00", "I / 2027-01-01"),
        ("2027-01-01 06:59:59", "I / 2027-01-01"),
        ("2027-01-01 07:00:00", "II / 2027-01-01"),
        ("2027-01-01 07:00:01", "II / 2027-01-01"),
        ("2027-01-01 14:59:59", "II / 2027-01-01"),
        ("2027-01-01 15:00:00", "III / 2027-01-01"),
        ("2027-01-01 15:00:01", "III / 2027-01-01"),
        ("2027-01-01 15:10:00", "III / 2027-01-01"),
        ("2027-01-01 22:59:59", "III / 2027-01-01"),
        ("2027-01-01 23:00:00", "I / 2027-01-02"),
        ("2027-01-01 23:00:01", "I / 2027-01-02"),
        ("2027-01-31 23:00:00", "I / 2027-02-01"),
    ]
    for i, (timestamp, expected) in enumerate(moments, 1):
        add(f"DR-A{i:02}", "Cutover A", timestamp, expected,
            classify(datetime.fromisoformat(timestamp), FIRST_CUTOVER))

    alternative = [("2026-12-31 23:30:00", "LEGACY"),
                   ("2027-01-01 06:59:59", "LEGACY"),
                   ("2027-01-01 07:00:00", "II / 2027-01-01")]
    for i, (timestamp, expected) in enumerate(alternative, 1):
        add(f"DR-B{i:02}", "Cutover B", timestamp, expected,
            classify(datetime.fromisoformat(timestamp), SECOND_CUTOVER))

    inclusive_counts = Counter(len(group_at(sec, SCHEDULE, True)) for sec in range(86400))
    strict_counts = Counter(len(group_at(sec, SCHEDULE, False)) for sec in range(86400))
    add("DR-G01", "ZGROUP", "Satu Group di setiap detik dengan interval inklusif",
        {1: 86400}, dict(inclusive_counts), "Enumerasi 86.400 detik")
    add("DR-G02", "ZPP060", "Jumlah detik celah dengan pembaca strict pada interval yang sama",
        8, strict_counts[0], "PASS mengonfirmasi celah As-Is, bukan kelulusan ZPP060")
    add("DR-G03", "ZPP060", "Tepat 00:00:00 dengan predikat strict",
        (), group_at(0, SCHEDULE, False), "PASS mengonfirmasi celah pada tengah malam")
    add("DR-G04", "ZGROUP", "Tepat 07:00, 15:00, 23:00 dengan predikat inklusif",
        ("B", "D", "A"), tuple(group_at(sec, SCHEDULE, True)[0] for sec in (25200, 54000, 82800)))
    add("DR-G05", "ZGROUP", "Jadwal tumpang tindih harus dapat dideteksi",
        ("A", "B"), group_at(25200, ((0, 25200, "A"), (25200, 53999, "B")), True))
    add("DR-G06", "ZGROUP", "Jadwal kosong harus dapat dideteksi",
        (), group_at(54000, (), True))
    add("DR-G07", "ZGROUP", "23:59:59 dan 00:00:00 pada dua baris Shift I",
        ("A", "A"), (group_at(86399, SCHEDULE, True)[0], group_at(0, SCHEDULE, True)[0]),
        "Fixture dua tanggal dengan Group A; bukan roster produksi")
    add("DR-G08", "ZGROUP", "Format upload lama dengan akhir 23:59:00",
        (), group_at(86399, ((82800, 86340, "A"),), True), "PASS mengonfirmasi celah upload As-Is")
    historical_schedule = ((0, 25200, "A"), (25200, 55800, "B"), (55800, 86340, "C"))
    transition_schedule = ((0, 25200, "A"), (25200, 55800, "B"),
                           (55800, 82799, "C"), (82800, 86399, "D"))
    mismatches = sum(
        group_at(sec, historical_schedule, False) != group_at(sec, transition_schedule, sec == 82799)
        for sec in range(82800)
    )
    add("DR-G09", "ZPP060", "Cutover A: kesetaraan Group lama sebelum 31 Des 23:00",
        0, mismatches, "Enumerasi 82.800 detik. Transisi menangani 22:59:59 secara inklusif.")
    valid_after_cutover = sum(len(group_at(sec, transition_schedule, True)) == 1
                              for sec in range(82800, 86400))
    add("DR-G10", "ZPP060", "Cutover A: detik 31 Des sesudah pergantian dengan satu Group",
        3600, valid_after_cutover, "Enumerasi 3.600 detik")

    group = group_at(15 * 3600 + 45 * 60, SCHEDULE, True)[0]
    add("DR-L01", "ZPP_RE", "15:45 dan Group D, target label lengkap",
        "IIID", classify(datetime(2027, 1, 1, 15, 45), FIRST_CUTOVER).split(" / ")[0] + group)
    add("DR-L02", "ZSF_SCARP", "Lebar CHAR3 lama memotong kode III + D",
        "III", "IIID"[:3], "PASS mengonfirmasi keterbatasan interface form lama")
    finish = datetime(2026, 12, 31, 23, 30)
    posting = datetime(2027, 1, 1, 0, 10)
    add("DR-J01", "ZPP011 family", "Group tanggal finish 31 Des, report Posting Date 1 Jan",
        "2026-12-31 / I / 2027-01-01 / 2027-01-01",
        f"{finish.date()} / {classify(finish, FIRST_CUTOVER)} / {posting.date()}")
    roll_entries = [
        (datetime(2027, 1, 1, 6, 59, 59), 10),
        (datetime(2027, 1, 1, 7), 20),
        (datetime(2027, 1, 1, 15), 30),
        (datetime(2027, 1, 1, 23), 40),
    ]
    aggregate = Counter()
    for moment, qty in roll_entries:
        aggregate[classify(moment, FIRST_CUTOVER).split(" / ")[0]] += qty
    add("DR-S01", "Slitting", "Qty setelah pembagian shift dan total lintas tanggal",
        (50, 20, 30, 100), tuple(aggregate[key] for key in ("I", "II", "III")) + (sum(aggregate.values()),))
    return rows


def read_label_baseline():
    with (ROOT / "outputs" / "QA_label_ZPP_RE_20261215.tsv").open(newline="") as file:
        rows = list(DictReader(file, delimiter="\t"))
    return [
        (row["MBLNR"], row["MJAHR"], row["WERKS"], row["CPUDT"], row["CPUTM"],
         row["Label_sekarang"], row["Seharusnya_jadwal_lama"],
         "Cocok" if row["Label_sekarang"] == row["Seharusnya_jadwal_lama"] else "Selisih As-Is")
        for row in rows
    ]


def regression_cases():
    cases = [
        ("RG01", "ZPP_RE", "ZMMF_SCARP", "Preview GR lama, label historis dan alignment", "Sama dengan baseline yang disetujui; dokumen dan spool tercatat"),
        ("RG02", "ZPP_RE", "ZMMF_SCARP / ZSF_SCARP", "Preview GR baru pada 14:59:59, 15:00:00, 23:00:00", "Kode Roman utuh sampai III + 1 Group, nominal dan tanggal cetak sesuai"),
        ("RG03", "ZPP_RE", "ZMMF_SCARP / ZSF_SCARP", "Report Table Log dan Print Label untuk GR yang sama", "Preview cetak ulang sama dengan label sesuai kebijakan historis"),
        ("RG04", "ZPP_RE", "ZMMF_SCARP", "Group kosong, overlap, dan GR reversal", "Sesuai keputusan Group kosong; hasil lama/reversal sesuai baseline; tidak membuat dokumen baru pada preview"),
        ("RG05", "ZPP011", "ZPPR_JR_DAILY_F01", "ALV produksi lama dan tanggal cutoff", "Jumlah, key GR, nilai bisnis, seleksi tanggal, dan Group lama terjaga"),
        ("RG06", "ZEPP011", "ZPPR_JR_DAILY_TTE_F01", "Plant TTE, roll selesai 23:30 pada hari D, GR 00:10 hari D+1", "Shift I, Group dari tanggal finish sesuai keputusan, posting date tetap dapat ditelusuri"),
        ("RG07", "ZPP011 / ZEPP011 / ZTPP011", "Keluarga JR", "Konfirmasi hilang, valid 00:00:00, dan multiple match", "Tengah malam valid dibedakan dari konfirmasi hilang; kebijakan pemilihan deterministik"),
        ("RG08", "ZPP011", "WRITE_DATA / XZPP011", "Bentuk payload OLAP tanpa menjalankan export", "Pastikan kontrak field Shift/Group dan key; tidak menghapus tabel OLAP"),
        ("RG09", "ZTPP011", "ZTPPR_JR_DAILY_PROCESS_CV_TH", "Dry run payload TMP.RPT_ZPP011 dan simulasi retry", "Shift/Group benar dan retry tidak diuji dengan insert ke SQL aktif"),
        ("RG10", "ZPP016N", "ZPPR_SLITTING_REKAP_PC_V2_F01", "Global by Shift lama dan baru, semua batas per detik", "Tepat satu bucket per roll dan total Qty/Roll seimbang"),
        ("RG11", "ZPP016A", "ZPPR_SLITTING_REKAP_PC_V2_F01", "Varian TTA, filter plant dan line", "Varian menampilkan data yang benar dan memakai aturan yang sama"),
        ("RG12", "ZPP016NN", "ZPPR_SLITTING_REKAP_PC_V2_F01", "Periksa role/otorisasi dan varian PP_PROD di TRS", "Hubungan T-code ke program sama; catat bila role tidak tersedia"),
        ("RG13", "ZEPP016N", "ZPPR_SLITTING_REKAP_PC_TTE_F01", "Production Date, Entry Time, Global by Shift dan TTE_DEFAULT", "Tanggal dan shift sesuai keputusan, total Qty/Roll seimbang"),
        ("RG14", "ZPP016N / ZEPP016N", "Keluarga Slitting", "GR/reversal 101/102, transfer V2 531/532, qty pecahan dan line kosong", "Hasil neto, detail, traceability, grouping, dan penjagaan histori sesuai baseline"),
        ("RG15", "ZPP016N / ZEPP016N", "Keluarga Slitting", "Rentang satu hari / dua hari sekitar 23:00", "Roll lintas tanggal terhitung sekali dan bukti window seleksi tersedia"),
        ("RG16", "SE16 / SM30", "ZGROUP", "Jadwal dua tanggal, overlap, gap, Group kosong, validasi detik", "Tepat satu Group per detik dan roster disetujui; upload dibuktikan secara terpisah"),
        ("RG17", "ZPP060 dan varian", "Feeding / BC / ZTPP060 / AGS", "Kedua jalur feeding pada batas serta konfirmasi kosong setelah konfirmasi valid", "Fallback kode line sesuai scope, Group tidak terbawa antar baris, Qty/GI tetap"),
        ("RG18", "ZTPP_RE", "ZTPPR_REC_EXEC_REPORT", "Bentuk payload Group tanpa INSERT, termasuk MBLNR sama pada MJAHR berbeda", "Tanggal/jam kalender, Group, dan payload sesuai roster serta key dokumen"),
        ("RG19", "OLAP / UXTOOL", "XZPP011 / TMP.RPT_ZPP011 / rekap slitting", "Periksa konsumsi jam mentah, jam job, atau aturan 15:30", "PIC dan perubahan yang dibutuhkan tercatat; histori tanpa replay tak terotorisasi"),
        ("RG20", "SE38 / SE80", "Semua objek push", "Pull ulang, hash/diff, syntax root dan include, status aktif", "Source cocok, syntax/aktivasi sukses, log objek dan bukti tersimpan"),
    ]
    return [case + ("", "NOT RUN", "Menunggu brief AGREED dan konfirmasi push TRS") for case in cases]


def make_sheet(workbook, name, headers, rows, widths, status_index=None):
    sheet = workbook.create_sheet(name)
    sheet.append(headers)
    for row in rows:
        sheet.append(row)
    for cell in sheet[1]:
        cell.fill = PatternFill("solid", fgColor="17365D")
        cell.font = Font(name="Calibri", bold=True, color="FFFFFF")
    sheet.row_dimensions[1].height = 26
    sheet.freeze_panes = "A2"
    sheet.auto_filter.ref = sheet.dimensions
    sheet.sheet_view.showGridLines = False
    for index, width in enumerate(widths, 1):
        sheet.column_dimensions[get_column_letter(index)].width = width
    colors = {"PASS": "E2F0D9", "WARN": "FFF2CC", "FAIL": "FCE4D6", "NOT RUN": "E7E6E6"}
    for row in sheet.iter_rows(min_row=2):
        row[0].font = Font(name="Calibri", bold=True, color="17365D")
        for cell in row:
            cell.alignment = Alignment(vertical="top", wrap_text=True)
            cell.font = Font(name="Calibri", size=11, bold=cell.column == 1, color="17365D" if cell.column == 1 else "222222")
            if cell.row % 2 == 0:
                cell.fill = PatternFill("solid", fgColor="F3F7FB")
        sheet.row_dimensions[row[0].row].height = 38
        if status_index:
            status_cell = row[status_index - 1]
            if status_cell.value in colors:
                status_cell.fill = PatternFill("solid", fgColor=colors[status_cell.value])
                status_cell.font = Font(name="Calibri", bold=True)
    return sheet


def main():
    dry = run_dry_cases()
    baseline = read_label_baseline()
    regressions = regression_cases()
    dry_pass = sum(row[5] == "PASS" for row in dry)
    differences = sum(row[-1] == "Selisih As-Is" for row in baseline)
    summary = [
        ("Project", "47 • Shift Produksi Januari 2027", "ACTIVE", "Sandbox New Company / TRS 130"),
        ("Design Brief", "DRAFT, putaran 1", "WARN", "../docs/BRIEF_SHIFT_PRODUKSI_2027.md"),
        ("Baseline sandbox ID 14", "6 source program dapat dibaca", "PASS", "Read-only via ABAP Git; verifikasi source terbaru dan backup diulang sebelum edit/push"),
        ("Identitas target", "Alias TRS / RFC_SYSTEM_INFO TRD", "WARN", "Nama Sandbox New Company dan host cocok dengan konfigurasi. Pastikan SID backend dan client sebelum write."),
        ("Dry run lokal", f"{dry_pass}/{len(dry)} lulus", "PASS" if dry_pass == len(dry) else "FAIL", "Simulasi aturan draf dan pemeriksaan celah As-Is"),
        ("Baseline label QA", f"{len(baseline)} baris; {differences} selisih As-Is", "WARN", "TSV bukti historis; sheet Baseline Label QA"),
        ("Push TRS", "Menunggu persetujuan", "NOT RUN", "Perlu brief AGREED, daftar objek final, backup, diff, dan konfirmasi push"),
        ("Regresi SAP", f"{len(regressions)} skenario", "NOT RUN", "Kolom hasil aktual diisi setelah eksekusi di TRS"),
        ("QA gate", "NOT READY", "WARN", "Scope form, keputusan cutover dan Group, serta hasil uji SAP perlu ditutup"),
    ]
    workbook = Workbook()
    workbook.remove(workbook.active)
    make_sheet(workbook, "Ringkasan", ("Item", "Hasil", "Status", "Bukti dan catatan"), summary, (23, 38, 16, 85), 3)
    make_sheet(workbook, "Dry Run", ("ID", "Area", "Skenario", "Expected", "Actual", "Status", "Bukti dan catatan"),
               dry, (13, 23, 62, 32, 32, 14, 60), 6)
    make_sheet(workbook, "Regresi SAP", ("ID", "T-code", "Objek", "Skenario", "Expected", "Actual", "Status", "Bukti"),
               regressions, (11, 30, 42, 58, 64, 35, 15, 54), 7)
    make_sheet(workbook, "Baseline Label QA", ("Dokumen", "Tahun", "Plant", "Entry Date", "Entry Time", "Label As-Is",
               "Expected jadwal lama", "Temuan"), baseline, (16, 12, 11, 16, 16, 17, 23, 22))
    workbook.save(OUTPUT)
    reopened = load_workbook(OUTPUT, read_only=True)
    assert reopened["Dry Run"].max_row == len(dry) + 1
    assert reopened["Regresi SAP"].max_row == len(regressions) + 1
    assert reopened["Baseline Label QA"].max_row == len(baseline) + 1
    reopened.close()
    print(f"Dry run {dry_pass}/{len(dry)} PASS, baseline QA {len(baseline)} baris dengan {differences} selisih, "
          f"regresi SAP {len(regressions)} NOT RUN")
    if dry_pass != len(dry):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
