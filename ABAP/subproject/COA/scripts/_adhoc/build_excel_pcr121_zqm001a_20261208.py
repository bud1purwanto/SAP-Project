from pathlib import Path
from PIL import Image
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.drawing.image import Image as XLImage

BASE = Path('/data/Projects/SAP/ABAP/subproject/COA/outputs/live_gui_pcr121_zqm001a_20261208')
OUT_XLSX = BASE / 'LIVE_TEST_PCR121_ZQM001A_20261208.xlsx'

wb = openpyxl.Workbook()

# Styles
font_title = Font(name='Calibri', size=14, bold=True, color='1F4E79')
font_sub = Font(name='Calibri', size=10, italic=True, color='595959')
font_hdr = Font(name='Calibri', size=10, bold=True, color='FFFFFF')
font_cell = Font(name='Calibri', size=10)
font_bold = Font(name='Calibri', size=10, bold=True)
font_pass = Font(name='Calibri', size=10, bold=True, color='006100')
font_fail = Font(name='Calibri', size=10, bold=True, color='9C0006')

fill_hdr = PatternFill('solid', fgColor='1F4E79')
fill_pass = PatternFill('solid', fgColor='C6EFCE')
fill_fail = PatternFill('solid', fgColor='FFC7CE')
fill_zebra = PatternFill('solid', fgColor='F2F6FA')

thin = Side(border_style='thin', color='D9D9D9')
border = Border(left=thin, right=thin, top=thin, bottom=thin)

def style_header(ws, row_idx, headers, widths):
    for col_idx, (h, w) in enumerate(zip(headers, widths), 1):
        c = ws.cell(row=row_idx, column=col_idx, value=h)
        c.font = font_hdr
        c.fill = fill_hdr
        c.alignment = Alignment(horizontal='center', vertical='center', wrap_text=True)
        c.border = border
        col_letter = openpyxl.utils.get_column_letter(col_idx)
        ws.column_dimensions[col_letter].width = w
    ws.row_dimensions[row_idx].height = 24

def add_img(ws, img_name, cell_anchor, max_w=1050):
    p = BASE / img_name
    im = Image.open(p)
    w, h = im.size
    scale = min(1.0, max_w / w)
    xl_img = XLImage(str(p))
    xl_img.width = int(w * scale)
    xl_img.height = int(h * scale)
    ws.add_image(xl_img, cell_anchor)

# 1. Sheet Ringkasan
ws1 = wb.active
ws1.title = 'Ringkasan'
ws1['A1'] = 'LIVE TEST REPORT — ZQM001A (ZMAP_COA_MIC Opsi 3) via PCR 121'
ws1['A1'].font = font_title
ws1['A2'] = 'Server: Sandbox New Company (TRS 130) | Display: :121 | Program: ZMAP_COA_MIC (1592L) | ST22 Dump: 0'
ws1['A2'].font = font_sub

meta = [
    ('Tanggal Test', '2026-12-08 (Server date TRS: 2029-07-15)'),
    ('T-Code / Program', 'ZQM001A / ZMAP_COA_MIC (Opsi 3: tanpa ITAB-SAVED, pesan 3-key + cek SY-SUBRC INSERT)'),
    ('Material Uji', 'SRKPNI (padanan identik SRAB4I yang tersedia di MARA/MARC/QPMK TRS 130)'),
    ('Customer Uji', 'Kosong (Umum), 1141000026 (ATLANTIC BIRURAYA, PT.), 1141000223 (PHILIP MORRIS INDONESIA, PT.)'),
    ('Dump ST22 (SNAP)', '0 dump baru'),
    ('Kesimpulan', 'ALL PASS (5/5 Skenario lulus 100%)'),
]
for idx, (k, v) in enumerate(meta, 4):
    c1 = ws1.cell(row=idx, column=1, value=k)
    c2 = ws1.cell(row=idx, column=2, value=v)
    c1.font = font_bold
    c2.font = font_pass if k == 'Kesimpulan' else font_cell
    c1.border = border
    c2.border = border

headers1 = ['No', 'Kategori', 'Skenario', 'Input / Aksi', 'Hasil Aktual di GUI & DB', 'Status']
widths1 = [6, 16, 30, 42, 54, 10]
style_header(ws1, 11, headers1, widths1)

scenarios = [
    (1, 'Case Sukses', 'Upload SRKPNI Umum (KUNNR kosong)',
     'Upload case1_sukses_umum.txt (3 MIC: PCDRTSMD, PCDRTSTD, PCDRELMD; Limit 11/18, 22/40, 120/240; UoM kg/mm2, %; Seq 1..3)',
     '3 baris sukses masuk ZMAP_COA; Remarks: "SRKPNI : Mapping JR Base Film Successfully added...!"; kg/mm2 ternormalisasi jadi kg/mm2',
     'PASS'),
    (2, 'Case Sukses', 'Upload SRKPNI khusus Customer baru (1141000026)',
     'Upload case2_sukses_customer.txt (3 MIC sama dengan Skenario 1 + Customer 1141000026, padahal SRKPNI Umum sudah ada)',
     '3 baris sukses masuk ZMAP_COA untuk KUNNR 1141000026 dengan Limit & Seq 1..3; Remarks: "Successfully added...!"',
     'PASS'),
    (3, 'Case Gagal', 'Upload ulang key yang sama (SRKPNI + 1141000026)',
     'Upload ulang case2_sukses_customer.txt setelah data 1141000026 sudah tersimpan di Skenario 2',
     '3 baris MERAH (C600); Remarks 3-key: "SRKPNI / 1141000026 / PCDRTSMD..PCDRELMD : is exist, use Edit to change...!"; DB tidak tertimpa',
     'PASS'),
    (4, 'Case Gagal', 'Upload variasi Duplikat Umum, Customer Existing, & Deletion Flag',
     'Upload case4_gagal_variasi.txt (3 baris: Umum duplikat, 1141000223 duplikat, 1141000223 DELETION=X)',
     '3 baris MERAH (C600): "SRKPNI / Umum / PCDRTSMD : is exist...", "SRKPNI / 1141000223 / PCDRSHMD : is exist...", "SRKPNI / 1141000223 / PKPNFDMZ : is mark for deletion, use Edit/Undelet..."',
     'PASS'),
    (5, 'Verifikasi', 'Display Master Data COA (SRKPNI)',
     'ZQM001A mode Display -> Material SRKPNI -> F8',
     '18 baris tampil lengkap (12 baris 1141000223 lama + 3 baris Umum baru Seq 1..3 + 3 baris 1141000026 baru Seq 1..3) dengan Limit & UoM akurat',
     'PASS'),
]
for r_offset, row_vals in enumerate(scenarios, 12):
    for c_idx, val in enumerate(row_vals, 1):
        c = ws1.cell(row=r_offset, column=c_idx, value=val)
        c.border = border
        c.alignment = Alignment(vertical='top', wrap_text=True, horizontal='center' if c_idx in (1, 6) else 'left')
        if c_idx == 6:
            c.font = font_pass
            c.fill = fill_pass
        else:
            c.font = font_bold if c_idx == 3 else font_cell
            if r_offset % 2 == 1:
                c.fill = fill_zebra
    ws1.row_dimensions[r_offset].height = 42

# 2. Sheet Case_Sukses
ws2 = wb.create_sheet('Case_Sukses')
ws2['A1'] = 'BUKTI LIVE GUI — CASE SUKSES (Upload Umum, Upload Customer Baru, & Display)'
ws2['A1'].font = font_title
ws2['A3'] = '1. Skenario 1 — Upload SRKPNI Umum (KUNNR kosong, Limit & Sequence 1..3 terisi):'
ws2['A3'].font = font_bold
add_img(ws2, '02_case1_sukses_umum.png', 'A4', max_w=1000)
ws2['A38'] = '2. Skenario 2 — Upload SRKPNI khusus Customer 1141000026 (SRKPNI sudah ada sebelumnya):'
ws2['A38'].font = font_bold
add_img(ws2, '03_case2_sukses_customer.png', 'A39', max_w=1000)
ws2['A73'] = '3. Skenario 5 — Verifikasi Mode Display ZQM001A untuk SRKPNI (Umum + 1141000026 tersimpan lengkap):'
ws2['A73'].font = font_bold
add_img(ws2, '06_case5_display_verify.png', 'A74', max_w=1000)

# 3. Sheet Case_Gagal
ws3 = wb.create_sheet('Case_Gagal')
ws3['A1'] = 'BUKTI LIVE GUI — CASE GAGAL (Pesan Error 3-Key & Deletion Flag)'
ws3['A1'].font = font_title
ws3['A3'] = '1. Skenario 3 — Upload ulang key yang sama (SRKPNI / 1141000026 / MIC : is exist, use Edit to change...!):'
ws3['A3'].font = font_bold
add_img(ws3, '04_case3_gagal_create2x.png', 'A4', max_w=1000)
ws3['A38'] = '2. Skenario 4 — Upload variasi Umum duplikat, Customer 1141000223 duplikat, & Deletion Flag X:'
ws3['A38'].font = font_bold
add_img(ws3, '05_case4_gagal_variasi.png', 'A39', max_w=1000)

# 4. Sheet Data_Upload
ws4 = wb.create_sheet('Data_Upload')
ws4['A1'] = 'DATA FILE UPLOAD & HASIL AKHIR TABEL ZMAP_COA (SANDBOX-NEW)'
ws4['A1'].font = font_title
headers4 = ['Skenario / File', 'MATNR', 'MIC', 'MIC_DESC', 'LOWER_LIMIT', 'UPPER_LIMIT', 'UOM', 'KUNNR', 'METHOD', 'MAPPING', 'SEQ_NO']
widths4 = [26, 10, 12, 22, 12, 12, 10, 14, 14, 15, 8]
style_header(ws4, 3, headers4, widths4)

row_ptr = 4
for fname in ['case1_sukses_umum.txt', 'case2_sukses_customer.txt', 'case4_gagal_variasi.txt']:
    for line in (BASE / fname).read_text(encoding='utf-8').splitlines():
        if not line.strip():
            continue
        cols = line.split('\t')
        vals = [fname] + cols
        for c_idx, v in enumerate(vals, 1):
            c = ws4.cell(row=row_ptr, column=c_idx, value=v)
            c.font = font_cell
            c.border = border
        row_ptr += 1

wb.save(OUT_XLSX)
print('Saved:', OUT_XLSX)
