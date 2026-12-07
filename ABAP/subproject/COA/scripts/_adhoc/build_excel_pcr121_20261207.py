from pathlib import Path
from PIL import Image
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.drawing.image import Image as XLImage

BASE = Path('/data/Projects/SAP/ABAP/subproject/COA/outputs/live_gui_pcr121_20261207')
MT_FILE = Path('/data/Projects/SAP/ABAP/subproject/COA/outputs/MT_20261207_dev_after_perf_cache.txt')
OUT_XLSX = BASE / 'LIVE_TEST_PCR121_ZQM002_ZQM003_20261207.xlsx'

# Crop status bar bawah (y=850..900, x=0..1050) untuk highlight Loading Indicator
CROPS = [
    ('04_zqm002_ind_02.png', 'crop_zqm002_ind1.png'),
    ('04_zqm002_ind_07.png', 'crop_zqm002_ind2.png'),
    ('06_zqm002_exec_ind.png', 'crop_zqm002_ind3.png'),
    ('09_zqm003_ind_01.png', 'crop_zqm003_ind1.png'),
    ('09_zqm003_ind_07.png', 'crop_zqm003_ind2.png'),
    ('09_zqm003_ind_09.png', 'crop_zqm003_ind3.png'),
]
for src_name, dst_name in CROPS:
    im = Image.open(BASE / src_name)
    bar = im.crop((0, 852, 900, 900))
    bar = bar.resize((900, 72), Image.Resampling.LANCZOS)
    bar.save(BASE / dst_name)

# Parse 23 DO & jumlah MIC dari MT_20261207_dev_after_perf_cache.txt
do_rows = []
cur_do = None
cur_mat = ''
cur_cnt = 0
for line in MT_FILE.read_text(encoding='utf-8').splitlines():
    if line.startswith('### '):
        if cur_do is not None:
            do_rows.append((cur_do, cur_mat, cur_cnt))
        cur_do = line[4:].strip()
        cur_mat = ''
        cur_cnt = 0
    elif line.startswith('|'):
        parts = line.split('|')
        if len(parts) >= 3 and not cur_mat:
            cur_mat = parts[2].strip()
        cur_cnt += 1
if cur_do is not None:
    do_rows.append((cur_do, cur_mat, cur_cnt))

wb = openpyxl.Workbook()
# Styles
f_title = Font(name='Calibri', size=14, bold=True, color='1F4E79')
f_hdr = Font(name='Calibri', size=11, bold=True, color='FFFFFF')
f_bold = Font(name='Calibri', size=11, bold=True)
f_body = Font(name='Calibri', size=11)
fill_hdr = PatternFill('solid', fgColor='1F4E79')
fill_sub = PatternFill('solid', fgColor='D9E1F2')
thin = Side(style='thin', color='BFBFBF')
border = Border(left=thin, right=thin, top=thin, bottom=thin)

def style_header(ws, row, cols):
    for c in range(1, cols + 1):
        cell = ws.cell(row=row, column=c)
        cell.font = f_hdr
        cell.fill = fill_hdr
        cell.alignment = Alignment(horizontal='center', vertical='center', wrap_text=True)
        cell.border = border

def add_img(ws, path, anchor, width=920):
    im = Image.open(path)
    w, h = im.size
    xl_im = XLImage(str(path))
    xl_im.width = width
    xl_im.height = int(h * (width / w))
    ws.add_image(xl_im, anchor)
    return xl_im.height

# 1. Ringkasan
ws1 = wb.active
ws1.title = 'Ringkasan'
ws1['A1'] = 'LIVE TEST GUI PCR (:121) — ZQM002 & ZQM003 (23 DO Skenario COA)'
ws1['A1'].font = f_title
meta = [
    ('Tanggal / Waktu', '2026-12-07 19:29–19:42 WIB'),
    ('Server SAP', 'Development AIX (TRD Client 130, 192.168.2.8)'),
    ('Display GUI', 'DISPLAY=:121 (https://pcr.abap.web.id, user TRSTDEV)'),
    ('Objek Diuji', 'ZQMI_COA_F01 (7.225L), ZQMI_COA_F02 (1.302L), ZQMI_COA_ALV (635L) — CR TRDK924983'),
    ('Cakupan Uji', '23 Delivery Order (247 baris MIC) di ZQM002 & ZQM003'),
    ('Status ST22 (SNAP)', '0 Short Dump baru selama pengujian (entri terakhir 15:37:48)'),
]
for idx, (k, v) in enumerate(meta, start=3):
    ws1.cell(idx, 1, k).font = f_bold
    ws1.cell(idx, 2, v).font = f_body
    ws1.cell(idx, 1).border = border
    ws1.cell(idx, 2).border = border

ws1.cell(11, 1, 'Transaksi').value = 'Transaksi'
ws1.cell(11, 2, 'Status')
ws1.cell(11, 3, 'Loading Indicator Tertangkap (Status Bar)')
ws1.cell(11, 4, 'Hasil Layar')
style_header(ws1, 11, 4)

rows_sum = [
    ('ZQM002 (23 DO)', 'LULUS (~3–4 dtk)', '1) Tracing Inspection Lot & MIC...\n2) Collecting Inspection Results...\n3) Preparing COA Detail...', 'Screen 0100 tampil penuh 23 DO tanpa error'),
    ('ZQM003 (23 DO)', 'LULUS (~4 dtk)', '1) Tracing Inspection Lot & MIC...\n2) Collecting Inspection Results...\n3) Applying Limits, Logs & Sorting...', 'ALV Grid ZQM003 tampil penuh 23 DO tanpa error'),
]
for r_idx, row_vals in enumerate(rows_sum, start=12):
    for c_idx, val in enumerate(row_vals, start=1):
        c = ws1.cell(r_idx, c_idx, val)
        c.font = f_body
        c.alignment = Alignment(vertical='top', wrap_text=True)
        c.border = border
ws1.row_dimensions[12].height = 54
ws1.row_dimensions[13].height = 54
ws1.column_dimensions['A'].width = 24
ws1.column_dimensions['B'].width = 20
ws1.column_dimensions['C'].width = 45
ws1.column_dimensions['D'].width = 48

# 2. ZQM002_Indicator
ws2 = wb.create_sheet('ZQM002_Indicator')
ws2['A1'] = 'ZQM002 — Bukti Loading Indicator di Status Bar (23 DO)'
ws2['A1'].font = f_title
items_z2 = [
    ('Step 3/6 — Tracing Inspection Lot & MIC...', 'crop_zqm002_ind1.png', '04_zqm002_ind_02.png'),
    ('Step 4/6 — Collecting Inspection Results...', 'crop_zqm002_ind2.png', '04_zqm002_ind_07.png'),
    ('EXEC Step 1/3 — Preparing COA Detail...', 'crop_zqm002_ind3.png', '06_zqm002_exec_ind.png'),
]
cur_r = 3
for label, crop_f, full_f in items_z2:
    ws2.cell(cur_r, 1, label).font = f_bold
    ws2.cell(cur_r, 1).fill = fill_sub
    add_img(ws2, BASE / crop_f, f'A{cur_r+1}', width=760)
    add_img(ws2, BASE / full_f, f'A{cur_r+6}', width=900)
    cur_r += 38

# 3. ZQM002_Hasil
ws3 = wb.create_sheet('ZQM002_Hasil')
ws3['A1'] = 'ZQM002 — Input 23 DO & Hasil Screen 0100'
ws3['A1'].font = f_title
ws3['A3'] = '1. Selection Screen ZQM002 (23 DO ter-load)'
ws3['A3'].font = f_bold
add_img(ws3, BASE / '03_zqm002_23do_loaded.png', 'A4', width=920)
ws3['A36'] = '2. Hasil Screen 0100 (23 DO tampil penuh)'
ws3['A36'].font = f_bold
add_img(ws3, BASE / '05_zqm002_screen0100.png', 'A37', width=920)

# 4. ZQM003_Indicator
ws4 = wb.create_sheet('ZQM003_Indicator')
ws4['A1'] = 'ZQM003 — Bukti Loading Indicator di Status Bar (23 DO)'
ws4['A1'].font = f_title
items_z3 = [
    ('Step 4/8 — Tracing Inspection Lot & MIC...', 'crop_zqm003_ind1.png', '09_zqm003_ind_01.png'),
    ('Step 5/8 — Collecting Inspection Results...', 'crop_zqm003_ind2.png', '09_zqm003_ind_07.png'),
    ('Step 7/8 — Applying Limits, Logs & Sorting...', 'crop_zqm003_ind3.png', '09_zqm003_ind_09.png'),
]
cur_r = 3
for label, crop_f, full_f in items_z3:
    ws4.cell(cur_r, 1, label).font = f_bold
    ws4.cell(cur_r, 1).fill = fill_sub
    add_img(ws4, BASE / crop_f, f'A{cur_r+1}', width=760)
    add_img(ws4, BASE / full_f, f'A{cur_r+6}', width=900)
    cur_r += 38

# 5. ZQM003_Hasil
ws5 = wb.create_sheet('ZQM003_Hasil')
ws5['A1'] = 'ZQM003 — Input 23 DO & Hasil ALV Grid'
ws5['A1'].font = f_title
ws5['A3'] = '1. Selection Screen ZQM003 (23 DO ter-load)'
ws5['A3'].font = f_bold
add_img(ws5, BASE / '08b_zqm003_23do_loaded.png', 'A4', width=920)
ws5['A36'] = '2. Hasil ALV Grid ZQM003 (23 DO tampil penuh)'
ws5['A36'].font = f_bold
add_img(ws5, BASE / '10_zqm003_alv_result.png', 'A37', width=920)

# 6. Daftar_23_DO
ws6 = wb.create_sheet('Daftar_23_DO')
ws6['A1'] = 'Daftar 23 DO Skenario COA (DEV TRD 130)'
ws6['A1'].font = f_title
headers6 = ['No', 'Nomor DO', 'Material COA', 'Jumlah MIC']
for c, h in enumerate(headers6, start=1):
    ws6.cell(3, c, h)
style_header(ws6, 3, 4)

total_mic = 0
for idx, (do_num, mat, cnt) in enumerate(do_rows, start=1):
    r = idx + 3
    total_mic += cnt
    vals = [idx, do_num, mat, cnt]
    for c, v in enumerate(vals, start=1):
        cell = ws6.cell(r, c, v)
        cell.font = f_body
        cell.border = border
        cell.alignment = Alignment(horizontal='center' if c in (1, 2, 4) else 'left')
tot_r = len(do_rows) + 4
ws6.cell(tot_r, 1, 'TOTAL').font = f_bold
ws6.cell(tot_r, 3, f'{len(do_rows)} DO').font = f_bold
ws6.cell(tot_r, 4, total_mic).font = f_bold
for c in range(1, 5):
    ws6.cell(tot_r, c).border = border
    ws6.cell(tot_r, c).fill = fill_sub
ws6.column_dimensions['A'].width = 8
ws6.column_dimensions['B'].width = 16
ws6.column_dimensions['C'].width = 18
ws6.column_dimensions['D'].width = 14

wb.save(OUT_XLSX)

# Verifikasi load_workbook
wb2 = openpyxl.load_workbook(OUT_XLSX)
print('SAVED_OK:', OUT_XLSX)
print('SHEETS:', wb2.sheetnames)
print('TOTAL_DO:', len(do_rows), 'TOTAL_MIC:', total_mic)
