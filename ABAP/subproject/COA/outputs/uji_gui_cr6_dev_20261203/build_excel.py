# Generator Excel hasil uji GUI DEV CR TRDK924975 (3 Des 2026)
# Jalankan: <venv>/bin/python build_excel.py
# PERHATIAN (4 Des): workbook sekarang punya sheet 7-8 Barrier (dibuat di luar script ini) dan sheet 9 (add_sheet9_blperf.py).
# Jangan jalankan ulang script ini ke file yang sama: sheet 7-9 akan hilang. Tambah sheet baru dengan load_workbook.
import json, datetime, os
from openpyxl import Workbook
from openpyxl.drawing.image import Image as XLImage
from openpyxl.styles import Font, Alignment, Border, Side, PatternFill
from PIL import Image

D = os.path.dirname(os.path.abspath(__file__))
G = os.path.join(D, 'gui')
TMP = os.path.join(D, '_img')
os.makedirs(TMP, exist_ok=True)
OUT = os.path.join(D, 'UJI_GUI_CR_TRDK924975_DEV_20261203.xlsx')

thin = Side(style='thin', color='000000')
BRD = Border(left=thin, right=thin, top=thin, bottom=thin)
HF = PatternFill('solid', fgColor='D9E1F2')
OK = PatternFill('solid', fgColor='C6EFCE')
BOLD = Font(bold=True)

wb = Workbook()


def title(ws, text, sub=None):
    ws['A1'] = text
    ws['A1'].font = Font(bold=True, size=14)
    if sub:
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
    xi = XLImage(p)
    ws.add_image(xi, f'A{r + 1}')
    return r + 2 + int(h / 20) + 1


def S(name):
    return os.path.join(G, name)


# ---------------- Ringkasan
ws = wb.active
ws.title = 'Ringkasan'
r = title(ws, 'Uji GUI DEV - CR TRDK924975 (revisi QA COA)',
          'Sistem DEV AIX (TRD) client 130, SAP GUI Java di server (sesi PCR TRST-BUDI :120), 3 Des 2026. '
          'Objek terpasang 15:36 dan tervalidasi (source = patch, syntax RC 0). Satu sheet per permintaan.')
rows = [
    ['1', 'DO 2000-an tidak urut item -> MIC ZQM002 urut per item DO', 'DO 0085006288 (item 10, 20, 30)',
     'Screen 0100 urut item 10 -> 20 -> 30 (dulu 10, 30, 20)', 'SESUAI'],
    ['2', 'Validasi out limit di screen awal (0100), screen 2 pasti OK', 'DO 6234 (kosong), 6235 (out limit), 6277 (OK)',
     '6234 dan 6235 diblok di 0100 dengan pesan yang sama dengan screen 2; 6277 masuk screen 0200', 'SESUAI'],
    ['3', 'Hari di Print COA domestik diganti Surabaya', 'DO 6272 (domestik), 6277 (export)',
     'Domestik: "Surabaya, 03 Desember 2026". Export tetap "Thursday, December 03, 2026" (perubahan hanya domestik)', 'SESUAI'],
    ['4', 'Ukuran title COA 14, subtitle 12', 'DO 6272 dan 6277 (PDF dari spool)',
     'Tinggi teks title 12,6 = 14pt; teks header/subtitle 10,8 = 12pt; domestik dan export sama', 'SESUAI'],
    ['5', 'ZZEXPIREDLIVE langsung dari karakteristik di Batch List dan header ("180 Days")', 'DO 6201 (DOM-01), 6087 (DOM-02), 6277 (header export)',
     'Batch List Expired Date "180 Days"/"365 Days" = ZZEXPIREDLIVE per batch; popup header Shelf Life terisi "180 Days" (terkecil) dan tercetak di COA export', 'SESUAI'],
    ['6', 'Batch List TOTAL ROLL default 1, Total Weight per pallet kosong', 'DO 6277 (EXP-01), 18 baris',
     'Total Rol = 1 dan Total Weight per palet kosong di 18/18 baris', 'SESUAI'],
]
r = table(ws, r, ['No', 'Permintaan', 'Data uji (DEV)', 'Hasil', 'Status'], rows, status_col=4,
          widths=[5, 45, 34, 70, 12])
notes = [
    'Catatan uji:',
    '- Download Batch List (OLE Excel) tidak bisa jalan di SAP GUI Java Linux: muncul "XLSX gagal disimpan; workbook tetap dibuka" (sheet 5 dan 6). '
    'Isi Batch List diambil lewat RFC dengan memanggil FORM program DEV yang sama (GET_DATA -> PREPARE_DYNAMIC_ROLL_COLUMNS -> GET_COA_COL_VALUE).',
    '- Print preview macet di GUI Java (JxBrowser). COA dicetak dari GUI ke spool saja (Print immediately tidak dicentang), lalu spool 24693 dan 24694 diubah ke PDF lewat RFC.',
    '- Efek uji di DEV: 2 log cetak baru di ZLOG_PRT_COA (DO 6277 dan 6272, NIK 943) dan 2 spool (tidak dikirim ke printer). Tidak ada data transaksi yang diubah.',
]
for n in notes:
    ws.cell(r, 1, n).alignment = Alignment(wrap_text=True, vertical='top')
    ws.merge_cells(start_row=r, start_column=1, end_row=r, end_column=5)
    ws.row_dimensions[r].height = 32
    r += 1

# ---------------- 1 Urut Item
ws = wb.create_sheet('1 Urut Item')
r = title(ws, 'Permintaan 1 - Urutan MIC ZQM002 per item DO',
          'DO 0085006288 punya 3 item (10 SRA9JI, 20 SRAABI, 30 SRAAAI). Dulu urutan ikut abjad material: 10, 30, 20, dan 12 baris MIC SRA9JI salah label. '
          'Sekarang urut item 10 -> 20 -> 30.')
r = table(ws, r, ['Item', 'Material', 'Contoh MIC', 'Posisi di screen 0100', 'Status'], [
    ['10', 'SRA9JI', 'SA9JSTMZ Surface Tension Metz Side ... SA9JDING Bonding', 'Paling atas (halaman 1)', 'SESUAI'],
    ['20', 'SRAABI', 'PAABTH00 Thickness ... PAABFDNT COF Untreated Side Dyn', 'Setelah item 10 (halaman 1-2)', 'SESUAI'],
    ['30', 'SRAAAI', 'PAAAELMD Elongation MD ... SAAASTTR Surface Tension Treated Side', 'Setelah item 20 (halaman 2-3)', 'SESUAI'],
], status_col=4, widths=[8, 12, 60, 34, 12])
r = img(ws, r, S('11_DO6288_screen0100.png'), 'Screen 0100 halaman 1: item 10 lalu mulai item 20')
r = img(ws, r, S('12_DO6288_hal2.png'), 'Halaman 2: item 20 lalu mulai item 30')
r = img(ws, r, S('13_DO6288_hal3.png'), 'Halaman 3: akhir item 20, item 30')

# ---------------- 2 Validasi 0100
ws = wb.create_sheet('2 Validasi Screen 0100')
r = title(ws, 'Permintaan 2 - Validasi kosong / out limit di screen awal (0100)',
          'Tombol Print di screen 0100 sekarang memakai validasi yang sama dengan screen 2 (FORM CHECK_DETAIL_PRINT). Data tidak valid tidak bisa masuk screen 0200.')
r = table(ws, r, ['DO', 'Material', 'Kondisi data', 'Harapan', 'Hasil GUI', 'Status'], [
    ['0085006234', 'SRCADI', 'Elongation MD/TD = 0, Tensile MD/TD = 0.00 (belum di-record)', 'Diblok, pesan belum di-record',
     'Popup "Ada hasil MIC yang belum di-record, COA tidak bisa dicetak. Silakan hubungi Tim QA.", tetap di 0100', 'SESUAI'],
    ['0085006235', 'SRAABI', 'COF Untreated Side Dyn 0.265 (limit 0.300-0.500)', 'Diblok, pesan out limit',
     'Popup "Ada value MIC di luar Lower/Upper Limit. Ubah value & Save sebelum Print, atau hubungi Tim QA.", tetap di 0100', 'SESUAI'],
    ['0085006277', 'SRACBI', '14 MIC dalam limit', 'Masuk screen 0200', 'Masuk screen 0200 (Certificate of Analysis)', 'SESUAI'],
], status_col=5, widths=[13, 10, 40, 26, 60, 12])
for f, c in [('22_DO6234_screen0100.png', 'DO 6234 screen 0100 (nilai kosong, ikon merah)'),
             ('23_DO6234_print_diblok.png', 'DO 6234 klik Print -> diblok'),
             ('25_DO6235_screen0100.png', 'DO 6235 screen 0100 (COF 0.265 out limit)'),
             ('26_DO6235_print_diblok.png', 'DO 6235 klik Print -> diblok'),
             ('31_DO6277_screen0100.png', 'DO 6277 screen 0100 (semua dalam limit)'),
             ('32_DO6277_masuk_0200.png', 'DO 6277 klik Print -> masuk screen 0200')]:
    crop = (0, 0, 470, 90) if 'diblok' in f else None
    r = img(ws, r, S(f), c, scale=1.0 if crop else 0.55, crop=crop)

# ---------------- 3 Surabaya
ws = wb.create_sheet('3 Surabaya')
r = title(ws, 'Permintaan 3 - Nama hari di Print COA domestik diganti Surabaya',
          'Cetak dari ZQM002 -> Print COA -> NIK -> dialog Print (spool saja). Spool diambil lewat RFC dan diubah ke PDF.')
r = table(ws, r, ['DO', 'Jenis', 'Form', 'Teks tanggal tercetak', 'Harapan', 'Status'], [
    ['0085006272', 'Domestik (ZDLF)', 'ZQMF_COA', 'Surabaya, 03 Desember 2026', 'Surabaya, dd Bulan yyyy (bahasa Indonesia)', 'SESUAI'],
    ['0085006277', 'Export (ZELF)', 'ZQMF_COA_EXPORT', 'Thursday, December 03, 2026', 'Tidak berubah (Surabaya hanya domestik)', 'SESUAI'],
], status_col=5, widths=[13, 16, 18, 30, 40, 12])
r = img(ws, r, os.path.join(D, 'pdf_domestik-1.png'), 'COA domestik DO 6272 (spool 24694)', scale=0.8, crop=(0, 0, 909, 820))
r = img(ws, r, S('43_DO6272_dialog_cetak.png'), 'Dialog Print dari GUI')
r = img(ws, r, S('45_DO6272_setelah_print.png'), 'Setelah Print: "Log cetak COA tersimpan"')

# ---------------- 4 Title 14
ws = wb.create_sheet('4 Title 14pt')
r = title(ws, 'Permintaan 4 - Ukuran title COA 14, subtitle 12',
          'Diukur dari PDF spool (pdftotext -bbox, tinggi kotak teks = 0,9 x ukuran font). Smartstyle ZQMF_COA: T1 = 14pt, D2 = 12pt.')
r = table(ws, r, ['DO', 'Teks', 'Tinggi kotak teks', 'Ukuran font', 'Harapan', 'Status'], [
    ['6272 domestik', 'CERTIFICATE OF ANALYSIS (title)', '12,60', '14pt', '14pt', 'SESUAI'],
    ['6272 domestik', 'Customer (header)', '10,80', '12pt', '12pt', 'SESUAI'],
    ['6272 domestik', 'Surabaya, ... (tanggal)', '10,80', '12pt', '12pt', 'SESUAI'],
    ['6277 export', 'CERTIFICATE OF ANALYSIS (title)', '12,60', '14pt', '14pt', 'SESUAI'],
    ['6277 export', 'Customer Name (header)', '10,80', '12pt', '12pt', 'SESUAI'],
    ['6277 export', 'Thursday, ... (tanggal)', '10,80', '12pt', '12pt', 'SESUAI'],
], status_col=5, widths=[16, 34, 18, 14, 12, 12])
r = img(ws, r, os.path.join(D, 'pdf_domestik-1.png'), 'COA domestik DO 6272', scale=0.8, crop=(0, 0, 909, 820))
r = img(ws, r, os.path.join(D, 'pdf_export-1.png'), 'COA export DO 6277', scale=0.8, crop=(0, 0, 909, 1000))

# ---------------- 5 Shelf Life
ws = wb.create_sheet('5 Shelf Life ZZEXPIREDLIVE')
r = title(ws, 'Permintaan 5 - Expired Date Batch List dan Shelf Life header = ZZEXPIREDLIVE',
          'Batch List kolom Expired Date sekarang "N Days" dari karakteristik batch ZZEXPIREDLIVE (dulu tanggal = tanggal produksi + N hari). '
          'Header export Shelf Life = nilai terkecil dari batch DO.')
liv = json.load(open(os.path.join(D, 'data', 'live_chk.json')))


def old_date(prod, days):
    try:
        d = datetime.datetime.strptime(prod, '%d.%m.%Y') + datetime.timedelta(days=int(days))
        return d.strftime('%d.%m.%Y')
    except Exception:
        return ''


rows = []
b = json.load(open(os.path.join(D, 'data', 'bl_85006201.json')))
h = b['hdr']; iE = h.index('Expired Date'); iP = h.index('Production Date'); iB = h.index('Batch Number')
m = {c: v for c, _, v in liv['85006201']}
for x in b['rows']:
    z = m.get(x[iB], '')
    rows.append(['0085006201 (DOM-01)', x[iB], x[1], x[iP], z, old_date(x[iP], z), x[iE],
                 'SESUAI' if x[iE] == f'{z} Days' else 'BEDA'])
b = json.load(open(os.path.join(D, 'data', 'bl_85006087.json')))
h = b['hdr']; iE = h.index('Expired Date'); iP = h.index('Production Date'); iR = h.index('Roll Number')
lv = sorted(liv['85006087'])  # baris Batch List urut CHARG
for x, (c, mat, z) in zip(b['rows'], lv):
    rows.append(['0085006087 (DOM-02)', c, x[iR], x[iP], z, old_date(x[iP], z), x[iE],
                 'SESUAI' if x[iE] == f'{z} Days' else 'BEDA'])
r = table(ws, r, ['DO (grup)', 'Batch', 'Roll Number', 'Production Date', 'ZZEXPIREDLIVE batch',
                  'Tampilan lama: Production Date + hari', 'Expired Date Batch List (DEV)', 'Status'], rows, status_col=7,
          widths=[22, 13, 30, 15, 14, 16, 20, 12])
mins = min(int(v) for _, _, v in liv['85006277'])
r = table(ws, r, ['DO', 'Jumlah batch', 'ZZEXPIREDLIVE batch', 'Terkecil', 'Popup header Shelf Life (GUI)', 'Tercetak di COA export', 'Status'], [
    ['0085006277 (EXP-THK-GRM)', len(liv['85006277']), ', '.join(sorted({v for _, _, v in liv['85006277']})),
     f'{mins} Days', '180 Days (terisi otomatis, bisa diubah)', 'Shelf Life : 180 DAYS', 'SESUAI'],
], status_col=6)
ws.cell(r - 1, 1, 'Catatan: smartform export mencetak nilai header dengan huruf kapital ("180 DAYS"), sama seperti field header lain.')
r += 1
r = img(ws, r, S('62_DO6277_popup_header_export.png'), 'Popup Export COA Header DO 6277: Shelf Life = 180 Days', crop=(0, 0, 640, 500), scale=0.9)
r = img(ws, r, os.path.join(D, 'pdf_export-1.png'), 'COA export DO 6277: baris Shelf Life', scale=0.8, crop=(0, 60, 909, 330))
r = img(ws, r, S('73_DO6201_batchlist_popup.png'), 'DO 6201 tombol Batch List (pilihan Open/Save As)', crop=(0, 0, 400, 200), scale=1.0)
r = img(ws, r, S('53_DO6277_batchlist_hasil.png'), 'Batch List di GUI Java Linux: OLE Excel tidak tersedia', crop=(0, 0, 470, 60), scale=1.0)

# ---------------- 6 Total Roll
ws = wb.create_sheet('6 Total Roll & Weight')
r = title(ws, 'Permintaan 6 - Batch List Total Roll = 1, Total Weight per pallet kosong',
          'DO 0085006277, customer grup EXP-01 (kolom Total Rol dan Total Weight per palet aktif di mapping). Isi Batch List dari FORM program DEV.')
b = json.load(open(os.path.join(D, 'data', 'bl_6277.json')))
h = b['hdr']; iT = h.index('Total Rol'); iW = h.index('Total Weight per palet')
rows = [[i + 1] + x + ['SESUAI' if x[iT] == '1' and x[iW] == '' else 'BEDA'] for i, x in enumerate(b['rows'])]
r = table(ws, r, ['No'] + h + ['Status'], rows, status_col=len(h) + 1,
          widths=[5, 9, 9, 24, 12, 8, 8, 10, 7, 10, 9, 12, 10])
ok = sum(1 for x in rows if x[-1] == 'SESUAI')
ws.cell(r - 1, 1, f'Hasil: {ok}/{len(rows)} baris Total Rol = 1 dan Total Weight per palet kosong.').font = BOLD
r += 1
r = img(ws, r, S('51_DO6277_batchlist_klik.png'), 'Klik Batch List', crop=(0, 0, 400, 200), scale=1.0)
r = img(ws, r, S('52_DO6277_batchlist_saveas.png'), 'Save As: COA_BATCH_LIST_85006277_20261203_154925.XLSX')
r = img(ws, r, S('53_DO6277_batchlist_hasil.png'), 'Hasil: OLE Excel tidak tersedia di GUI Java Linux', crop=(0, 0, 470, 60), scale=1.0)

wb.save(OUT)
print(OUT)
