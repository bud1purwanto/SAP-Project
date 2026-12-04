# Tambah sheet "9 Batch List Performa" ke workbook yang SUDAH ADA (tidak generate ulang).
# Sheet 1-8 (termasuk 7-8 Barrier yang dibuat di luar build_excel.py) tidak disentuh.
# Jalankan: <venv>/bin/python add_sheet9_blperf.py
import json, os
from openpyxl import load_workbook
from openpyxl.drawing.image import Image as XLImage
from openpyxl.styles import Font, Alignment, Border, Side, PatternFill
from PIL import Image

D = os.path.dirname(os.path.abspath(__file__))
G = os.path.join(D, 'gui')
TMP = os.path.join(D, '_img')
os.makedirs(TMP, exist_ok=True)
OUT = os.path.join(D, 'UJI_GUI_CR_TRDK924975_DEV_20261203.xlsx')
SHEET = '9 Batch List Performa'

thin = Side(style='thin', color='000000')
BRD = Border(left=thin, right=thin, top=thin, bottom=thin)
HF = PatternFill('solid', fgColor='D9E1F2')
OK = PatternFill('solid', fgColor='C6EFCE')
BOLD = Font(bold=True)

wb = load_workbook(OUT)
if SHEET in wb.sheetnames:
    del wb[SHEET]


def title(ws, text, sub):
    ws['A1'] = text
    ws['A1'].font = Font(bold=True, size=14)
    ws['A2'] = sub
    ws['A2'].alignment = Alignment(wrap_text=True, vertical='top')
    ws.merge_cells('A2:J2')
    ws.row_dimensions[2].height = 48
    return 4


def table(ws, r, head, rows, status_col=None, widths=None):
    for j, h in enumerate(head, 1):
        c = ws.cell(r, j, h)
        c.font = BOLD; c.fill = HF; c.border = BRD
        c.alignment = Alignment(wrap_text=True, vertical='center')
    for row in rows:
        r += 1
        for j, v in enumerate(row, 1):
            c = ws.cell(r, j, v)
            c.border = BRD
            c.alignment = Alignment(wrap_text=True, vertical='top')
            if status_col is not None and j - 1 == status_col and str(v).startswith('SESUAI'):
                c.fill = OK
    if widths:
        for j, w in enumerate(widths, 1):
            ws.column_dimensions[chr(64 + j)].width = w
    return r + 2


def img(ws, r, path, caption, scale=0.55, crop=None):
    im = Image.open(path)
    if crop:
        im = im.crop(crop)
    w, h = int(im.width * scale), int(im.height * scale)
    p = os.path.join(TMP, os.path.basename(path).replace('.png', f'_{w}.png'))
    im.resize((w, h)).save(p)
    ws.cell(r, 1, caption).font = BOLD
    ws.add_image(XLImage(p), f'A{r + 1}')
    return r + 2 + int(h / 20) + 1


def note(ws, r, text, ncol, height=32):
    ws.cell(r, 1, text).alignment = Alignment(wrap_text=True, vertical='top')
    ws.merge_cells(start_row=r, start_column=1, end_row=r, end_column=ncol)
    ws.row_dimensions[r].height = height


ws = wb.create_sheet(SHEET)
r = title(ws, 'Kasus 9 - Performa Batch List XLSX DO besar (4 Des 2026)',
          'Laporan Aisyah: Batch List DO 2.300 batch (DO 0085006288) belum terbuka setelah 7 menit. Penyebab: FORM DOWNLOAD_BATCH_LIST_XLSX menulis Excel '
          'sel per sel dengan 7-8 perintah OLE per sel tanpa NO FLUSH. Patch ZQMI_COA_F01: per sel hanya Cells + Value diantre NO FLUSH (kirim per 200 baris), '
          'rata tengah + border sekali per range. Sudah di DEV (deploy user 4 Des), source DEV = patch.')
r = table(ws, r, ['Langkah uji GUI (DEV 130, display :121)', 'Hasil', 'Status'], [
    ['ZQM002 DO 0085006288, F8', 'Tampil 3 item (10 SRA9JI, 20 SRAABI, 30 SRAAAI)', 'SESUAI'],
    ['Print semua baris', 'Popup "Tipe film tidak boleh berbeda!" (validasi lama: 3 item beda film)', 'SESUAI'],
    ['Deselect all, centang 16 MIC item 10, Print', 'Masuk screen 0200 (Customer HERI SUTRISNO SE, Product KSZ-20)', 'SESUAI'],
    ['Batch List -> Open + Tampilkan Header -> OK', 'Proses selesai ±5,8 dtk (indikator sibuk 0,5-5,3 dtk), kembali ke screen 0200 tanpa dump/pesan error', 'SESUAI'],
], status_col=2, widths=[45, 80, 12])
note(ws, r - 1, 'Catatan: GUI Java Linux tidak punya Excel, jadi waktu di atas = proses SAP + kiriman OLE ke GUI, belum termasuk Excel mengisi sel. '
     'Waktu riil di Windows perkiraan ±25-40 dtk total (termasuk ambil data ZQM002). Versi lama (laporan user): >7 menit.', 3)
r += 1
hs = json.load(open(os.path.join(D, 'data', 'blfast_hasil.json')))
cmp_txt = open(os.path.join(D, 'data', 'blfast_compare_dev_after.txt')).read().strip()
note(ws, r, f'Regresi 24 DO skenario (§0.1 + PERF-DO-BESAR). Isi Batch List DEV setelah patch vs baseline sebelum patch: {cmp_txt}. '
     'Format sel lama vs baru diemulasi per sel (nilai, format teks, rata, border).', 11)
r += 1
rows = [[x[0], x[1], x[2], x[3], x[4], x[5], x[8], x[10], round(x[11], 1), round(x[12], 1), 'SESUAI' if x[6] == 0 else 'BEDA'] for x in hs]
r = table(ws, r, ['Skenario', 'DO', 'Group', 'Kolom', 'Baris', 'Sel', 'Round trip OLE lama', 'Round trip OLE baru',
                  'GET_DATA (dtk)', 'Siapkan BL (dtk)', 'Status'], rows, status_col=10,
          widths=[18, 13, 9, 8, 8, 9, 14, 14, 11, 11, 10])
for f, c, kw in [('81_DO6288_zqm002.png', 'ZQM002 DO 6288 (item 10, 20, 30)', {}),
                 ('82_DO6288_tipe_film.png', 'Print semua item -> "Tipe film tidak boleh berbeda!"', {'crop': (0, 0, 470, 60), 'scale': 1.0}),
                 ('83_DO6288_pilih_item10.png', 'Pilih 16 MIC item 10', {}),
                 ('84_DO6288_detail.png', 'Screen 0200 DO 6288', {}),
                 ('85_DO6288_popup_batchlist.png', 'Popup Batch List: Open + Tampilkan Header', {'crop': (0, 0, 400, 200), 'scale': 1.0}),
                 ('86_DO6288_batchlist_proses.png', 'Batch List diproses (2,6 dtk)', {}),
                 ('87_DO6288_batchlist_selesai.png', 'Batch List selesai (5,8 dtk), kembali ke screen 0200', {})]:
    r = img(ws, r, os.path.join(G, f), c, **kw)

# Ringkasan: tambah baris 9 setelah baris No 8, catatan di bawahnya digeser 1 baris.
rs = wb['Ringkasan']
last = max(i for i in range(1, rs.max_row + 1) if str(rs.cell(i, 1).value or '').strip() in {str(n) for n in range(1, 20)})
if str(rs.cell(last, 1).value) != '9':
    notes = []
    for i in range(last + 1, rs.max_row + 1):
        notes.append((rs.cell(i, 1).value, rs.row_dimensions[i].height))
    for m in [m for m in list(rs.merged_cells.ranges) if m.min_row > last]:
        rs.unmerge_cells(str(m))
    for i in range(last + 1, rs.max_row + 2):
        rs.cell(i, 1).value = None
    row9 = ['9', 'Batch List DO besar lambat (laporan Aisyah 4 Des: DO 2.300 batch, 7 menit belum terbuka)', 'DO 0085006288 (2.300 batch) + 24 DO skenario',
            'Patch OLE NO FLUSH di DEV (4 Des). GUI :121: Batch List DO 6288 selesai ±5,8 dtk. Isi Batch List 24 DO = baseline sebelum patch (24/24 identik)', 'SESUAI (DEV)']
    for j, v in enumerate(row9, 1):
        c = rs.cell(last + 1, j, v)
        src = rs.cell(last, j)
        c.border = src.border.copy(); c.alignment = src.alignment.copy(); c.font = src.font.copy(); c.fill = src.fill.copy()
    rs.row_dimensions[last + 1].height = rs.row_dimensions[last].height
    for k, (v, h) in enumerate(notes):
        i = last + 2 + k
        rs.cell(i, 1).value = v
        rs.cell(i, 1).alignment = Alignment(wrap_text=True, vertical='top')
        rs.row_dimensions[i].height = h
        if v:
            rs.merge_cells(start_row=i, start_column=1, end_row=i, end_column=5)

wb.save(OUT)
print(OUT, wb.sheetnames)
