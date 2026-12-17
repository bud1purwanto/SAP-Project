import os, shutil, math
from openpyxl import Workbook
from openpyxl.drawing.image import Image as XImg
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from PIL import Image

SP = '/tmp/claude-1000/-data-Projects-SAP-ABAP/abf85e8c-81cd-4f05-a709-76e6f516abf6/scratchpad'
COA = '/data/Projects/SAP/ABAP/subproject/COA'
OUT = f'{COA}/outputs/uji_gui_functional_3case_20261217'
SS = f'{OUT}/screenshot'
os.makedirs(SS, exist_ok=True)

# ---- copy screenshots ---------------------------------------------------
SRC = {
 # case 1
 'C1-01_ZQM001A_menu.png': f'{SP}/gui/c1_01_sel1000.png',
 'C1-02_UploadEdit_pilih_file.png': f'{SP}/gui/c1_02_sel_upload_edit.png',
 'C1-03_UploadEdit_preview.png': f'{SP}/gui/c1_03_preview.png',
 'C1-04_kembali_tanpa_save.png': f'{SP}/gui/c1_04_back.png',
 'C1-05_Display_pilih_SRVC2I.png': f'{SP}/gui/c1_05b_display_mat.png',
 'C1-06_Display_SRVC2I_tidak_berubah.png': f'{SP}/gui/c1_06_display_srvc2i.png',
 # case 2
 'C2-01_PRD_sebelum_hal1.png': f'{COA}/outputs/zqm002_do85461246_prd_20261216/01_ZQM002_PRD_hal1.png',
 'C2-02_PRD_sebelum_hal2.png': f'{COA}/outputs/zqm002_do85461246_prd_20261216/02_ZQM002_PRD_hal2.png',
 'C2-03_DEV_sesudah_hal1.png': f'{SP}/gui/c2_01_dev_hal1.png',
 'C2-04_DEV_sesudah_hal2.png': f'{SP}/gui/c2_02_dev_hal2.png',
 # case 3
 'C3-00_judul_sebelum_sandbox.png': '/home/abap/.t3/userdata/attachments/0462185f-201a-4a9e-97ea-5f6ae107c694-28d3b79b-4a5c-4f84-a4b3-6ff0059327f5.png',
 'C3-01_ZQM003_judul_baru.png': f'{SP}/gui/c3_01_sel.png',
 'C3-02_ZQM003_sel_DO6289.png': f'{SP}/gui/c3_02_sel_do6289.png',
 'C3-03_ZQM003_ALV_DO6289.png': f'{SP}/gui/c3_03_alv6289.png',
 'C3-04_ZQM002_judul_tetap.png': f'{SP}/gui/c3_04_zqm002sel.png',
 'C3-05_ZQM002_DO6289.png': f'{SP}/gui/c3_05_zqm002_6289.png',
 'C3-06_ZQM003_ALV_DO6286.png': f'{SP}/gui/c3_06_alv6286.png',
 'C3-07_ZQM002_DO6286.png': f'{SP}/gui/c3_07_zqm002_6286.png',
 'C3-08_ZQM003_sel_DO6288.png': f'{SP}/gui/c3_08_sel6288.png',
 'C3-09_ZQM003_ALV_DO6288_hotspot.png': f'{SP}/gui/c3_09_alv6288.png',
 'C3-10_popup_log_NewValue.png': f'{SP}/gui/c3_10_popup_newval.png',
 'C3-11_NewValue_1x_tanpa_popup.png': f'{SP}/gui/c3_11_click_1x.png',
 'C3-12_kolom_LastPrintedBy.png': f'{SP}/gui/c3_12_alv_kanan.png',
 'C3-13_popup_log_print.png': f'{SP}/gui/c3_13_popup_prtlog.png',
 'C3-14_popup_lot_value.png': f'{SP}/gui/c3_14_popup_lot.png',
}
for k, v in SRC.items():
    shutil.copy2(v, f'{SS}/{k}')

# ---- styles -------------------------------------------------------------
thin = Side(style='thin', color='000000')
BD = Border(left=thin, right=thin, top=thin, bottom=thin)
HF = PatternFill('solid', fgColor='1F4E78')
HFONT = Font(bold=True, color='FFFFFF', name='Calibri', size=11)
TF = Font(bold=True, size=14, name='Calibri', color='1F4E78')
SF = Font(bold=True, size=12, name='Calibri')
PASS = PatternFill('solid', fgColor='C6EFCE')
WARN = PatternFill('solid', fgColor='FFEB9C')
NOTR = PatternFill('solid', fgColor='D9D9D9')
CHG = PatternFill('solid', fgColor='FCE4D6')
WRAP = Alignment(wrap_text=True, vertical='top')



from openpyxl.utils import get_column_letter
def fit_row(ws, r, ncol, merged_to=None):
    lines = 1
    for j in range(1, ncol + 1):
        v = ws.cell(r, j).value
        if v is None or (isinstance(v, str) and v.startswith('=')):
            continue
        if merged_to and j == 2:
            w = sum((ws.column_dimensions[get_column_letter(k)].width or 10) for k in range(2, merged_to + 1))
        else:
            w = ws.column_dimensions[get_column_letter(j)].width or 10
        cap = max(1, int(w * 1.05))
        n = sum(max(1, math.ceil(len(part) / cap)) for part in str(v).split('\n'))
        lines = max(lines, n)
    ws.row_dimensions[r].height = 15 * lines + 3

def title(ws, r, text, font=TF):
    ws.cell(r, 1, text).font = font
    return r + 1


def table(ws, r, headers, rows, status_col=None, fills=None):
    for j, h in enumerate(headers, 1):
        c = ws.cell(r, j, h)
        c.fill, c.font, c.border, c.alignment = HF, HFONT, BD, Alignment(wrap_text=True, vertical='center')
    for i, row in enumerate(rows, 1):
        for j, v in enumerate(row, 1):
            c = ws.cell(r + i, j, v)
            c.border, c.alignment = BD, WRAP
            if status_col and j == status_col:
                c.font = Font(bold=True)
                c.fill = {'PASS': PASS, 'NOT RUN': NOTR, 'CATATAN': WARN}.get(str(v), PatternFill())
            if fills and (i - 1) in fills and j in fills[i - 1]:
                c.fill = CHG
        fit_row(ws, r + i, len(row))
    fit_row(ws, r, len(headers))
    return r + len(rows) + 2


def kv(ws, r, pairs):
    for k, v in pairs:
        a = ws.cell(r, 1, k); a.font = Font(bold=True); a.border = BD; a.alignment = WRAP
        b = ws.cell(r, 2, v); b.border = BD; b.alignment = WRAP
        ws.merge_cells(start_row=r, start_column=2, end_row=r, end_column=7)
        fit_row(ws, r, 2, merged_to=7)
        r += 1
    return r + 1


def shot(ws, r, fname, caption, width=860):
    ws.cell(r, 1, caption).font = Font(bold=True, color='1F4E78')
    p = f'{SS}/{fname}'
    w, h = Image.open(p).size
    img = XImg(p)
    img.width = width
    img.height = int(h * width / w)
    ws.add_image(img, f'A{r + 1}')
    return r + 1 + math.ceil(img.height / 20) + 2


def widths(ws, ws_):
    for col, w in ws_.items():
        ws.column_dimensions[col].width = w


wb = Workbook()

# ======================= RINGKASAN =======================================
ws = wb.active
ws.title = 'Ringkasan'
widths(ws, {'A': 22, 'B': 34, 'C': 30, 'D': 16, 'E': 12, 'F': 12, 'G': 46})
r = title(ws, 1, 'Dokumentasi Testing COA – 3 Case (untuk Functional QM)')
r = kv(ws, r + 1, [
    ('Tanggal uji', '17 Desember 2026'),
    ('Sistem', 'Development AIX (TRD), client 130, host trsteccdev'),
    ('Klien', 'SAP GUI for Java di server (PCR :121), user TRST-ABAP'),
    ('Transport', 'CR TRDK925089 / task TRDK925090 (GLPI #20558); objek ZQMI_COA_F01, ZQMI_COA_ALV, ZQMI_COA (CUA), ZMAP_COA_MIC'),
    ('Sifat uji', 'Baca saja. Tidak ada Save, Print, atau posting. Upload Edit hanya sampai Preview.'),
    ('Penguji', 'J. Budi (SAP ABAP)'),
])
r = title(ws, r, 'Ringkasan hasil', SF)
r = table(ws, r, ['Case', 'Requester / Transaksi', 'Ruang lingkup', 'Jumlah langkah', 'PASS', 'NOT RUN', 'Kesimpulan'], [
    ['1. ZQM001A Upload Edit (panel klasik)', 'Pak Mugi / ZQM001A', 'Upload Edit: preview perubahan, tolak Lower > Upper, tolak MIC hapus', 7, 6, 1,
     'Preview benar (1 berubah, 1 sama, 2 ditolak). Data tidak berubah tanpa Save. Save tidak dijalankan (uji baca saja).'],
    ['2. Alias base film MZOB-18 (DO 0085461246)', 'Pak Yopi / ZQM002', 'COA alias: semula 3 kelompok item, seharusnya 2', 4, 4, 0,
     'DEV sesudah fix: 2 kelompok (item 10 SRGA1I + item 30 SREAII, 23 baris MIC). Item 40 SRE1AI tidak lagi jadi kelompok sendiri.'],
    ['3. ZQM003 Limit/Method ikut mapping + judul + popup New Value', 'QA / ZQM003', 'Limit & Method = ZQM002, judul "Report Certificate of Analysis", hotspot New Value bila override > 1', 12, 12, 0,
     'Regresi 27 DO: hanya Lower/Upper Limit di 2 DO yang berubah (target fix). Limit/Method = ZQM002 di 33.597/33.597 baris.'],
], status_col=None)
r = title(ws, r, 'Keterangan status', SF)
r = table(ws, r, ['Status', 'Arti'], [
    ['PASS', 'Hasil aktual sesuai hasil yang diharapkan'],
    ['NOT RUN', 'Sengaja tidak dijalankan karena mengubah data DEV (perlu izin)'],
    ['CATATAN', 'Sesuai fungsi, ada catatan tampilan minor'],
], status_col=1)
r = title(ws, r, 'Daftar sheet', SF)
table(ws, r, ['Sheet', 'Isi'], [
    ['Case1_ZQM001A', 'Langkah uji, isi file upload, hasil preview, screenshot'],
    ['Case2_DO85461246', 'Sebelum (PRD) vs sesudah (DEV), tabel 23 MIC, screenshot'],
    ['Case3_ZQM003', 'Langkah uji, tabel limit per MIC, regresi 27 DO, screenshot'],
    ['Temuan', 'Catatan dan tindak lanjut'],
])

# ======================= CASE 1 ===========================================
ws = wb.create_sheet('Case1_ZQM001A')
widths(ws, {'A': 13, 'B': 34, 'C': 34, 'D': 40, 'E': 44, 'F': 11, 'G': 34})
r = title(ws, 1, 'Case 1 – ZQM001A panel klasik: Upload Edit Master Data COA (Pak Mugi)')
r = kv(ws, r + 1, [
    ('Tujuan', 'Upload Edit menampilkan preview perubahan sebelum Save. Baris dengan Lower > Upper dan MIC bertanda hapus ditolak.'),
    ('Material uji', 'SRVC2I (DEV, client 130)'),
    ('File upload', 'uji_upload_edit_srvc2i.txt (tab-delimited, 4 baris)'),
])
r = title(ws, r, 'Isi file upload', SF)
hdr = ['No', 'Material / MIC', 'Deskripsi', 'Lower / Upper di file', 'Method / Mapping', 'Kondisi di DEV', 'Hasil yang diharapkan']
r = table(ws, r, hdr, [
    [1, 'SRVC2I / PVC2TSMD', 'Tensile Strength MD', '11 / 18', 'ASTM D 882 / JR Base Film', 'Lower/Upper kosong', 'Berubah: sel Lower/Upper kuning'],
    [2, 'SRVC2I / PVC2TSTD', 'Tensile Strength TD', '(kosong)', 'ASTM D 882 / JR Base Film', 'Lower/Upper kosong', 'No change'],
    [3, 'SRVC2I / PVC2ELMD', 'Elongation MD', '150 / 100', 'ASTM D 882 / JR Base Film', 'Lower/Upper kosong', 'Ditolak: Lower > Upper'],
    [4, 'SRVC2I / SVC2STSS', 'Surface Tension', '(kosong)', 'ASTM D 2578 / SR Base Film', 'Del-Flag = X', 'Ditolak: MIC bertanda hapus'],
])
r = title(ws, r, 'Langkah uji', SF)
r = table(ws, r, ['No', 'Langkah', 'Input', 'Hasil yang diharapkan', 'Hasil aktual', 'Status', 'Screenshot'], [
    [1, 'Buka ZQM001A', 'Tcode ZQM001A', 'Menu "Mapping COA" tampil (Tambah / Ubah / Lihat Data)', 'Menu tampil lengkap', 'PASS', 'C1-01'],
    [2, 'Pilih Upload Edit Master Data COA dan isi file', 'File uji_upload_edit_srvc2i.txt', 'Radio Upload Edit aktif, path file terisi', 'Sesuai', 'PASS', 'C1-02'],
    [3, 'Execute (F8)', '-', 'Layar "Mapping COA - Edit" berisi preview 4 baris', 'Status: "Preview: 4 baris dibaca, 1 berubah, 1 tidak berubah, 2 ditolak. Cek lalu Save."', 'PASS', 'C1-03'],
    [4, 'Cek baris per baris di preview', '-', 'PVC2TSMD kuning 11/18; PVC2TSTD No change; PVC2ELMD merah Lower > Upper; SVC2STSS merah mark for deletion',
     'PVC2TSMD sel Lower/Upper kuning 11/18 "Akan diubah"; PVC2TSTD "No change"; PVC2ELMD "Lower Limit 150 is greater than Upper Limit 100!"; SVC2STSS "mark for deletion"', 'PASS', 'C1-03'],
    [5, 'Kembali (F3) tanpa Save', '-', 'Kembali ke menu, tidak ada data tersimpan', 'Kembali ke menu Mapping COA', 'PASS', 'C1-04'],
    [6, 'Display Master Data COA material SRVC2I', 'Material SRVC2I, F8', 'PVC2TSMD Lower/Upper tetap kosong (preview tidak menyimpan)', '14 baris SRVC2I (12 aktif + 2 Del-Flag); PVC2TSMD Lower/Upper tetap kosong', 'PASS', 'C1-05, C1-06'],
    [7, 'Save hasil Upload Edit', '-', 'PVC2TSMD tersimpan 11/18, baris ditolak tidak tersimpan', 'Tidak dijalankan: uji GUI baca saja, Save mengubah data DEV', 'NOT RUN', '-'],
], status_col=6)
r = title(ws, r, 'Screenshot', SF)
for f, c in [('C1-01_ZQM001A_menu.png', 'C1-01  Menu ZQM001A (Mapping COA)'),
             ('C1-02_UploadEdit_pilih_file.png', 'C1-02  Upload Edit + file uji'),
             ('C1-03_UploadEdit_preview.png', 'C1-03  Preview Upload Edit: 1 berubah, 1 tidak berubah, 2 ditolak'),
             ('C1-04_kembali_tanpa_save.png', 'C1-04  Kembali ke menu tanpa Save'),
             ('C1-05_Display_pilih_SRVC2I.png', 'C1-05  Display Master Data COA, material SRVC2I'),
             ('C1-06_Display_SRVC2I_tidak_berubah.png', 'C1-06  Display SRVC2I: PVC2TSMD Lower/Upper tetap kosong')]:
    r = shot(ws, r, f, c)

# ======================= CASE 2 ===========================================
ws = wb.create_sheet('Case2_DO85461246')
widths(ws, {'A': 13, 'B': 14, 'C': 14, 'D': 30, 'E': 26, 'F': 12, 'G': 12, 'H': 10, 'I': 16})
r = title(ws, 1, 'Case 2 – COA alias base film MZOB-18, DO 0085461246 (Pak Yopi)')
r = kv(ws, r + 1, [
    ('Masalah', 'ZQM002 PRD DO 0085461246 (customer PRIMAPLAS) mencetak 3 kelompok item. Seharusnya 2 kelompok.'),
    ('Penyebab', 'Pencarian MIC mapping SREAII di plan roll alias SRE1AI/JRE1AI gagal (7 MIC base film PW18* tidak ada di plan SR/JR), sehingga status alias NONE dan item 40 dicetak sendiri.'),
    ('Perbaikan', 'Logic alias (ALIAS_TRANSLATE_GROUP) + cek ZMAP_COA material batch di ZQMI_COA_F01. DO 0085461246 di DEV adalah replika data PRD.'),
])
r = title(ws, r, 'Sebelum vs sesudah', SF)
r = table(ws, r, ['Kondisi', 'Sistem', 'Pesan status', 'Kelompok item', 'Jumlah baris MIC'], [
    ['Sebelum fix', 'PRD (TRP 999)', '"Alias MZOB-18 dicetak per tipe produksi: NONE"', 'Item 10 SRGA1I (11 MIC); item 30 SREAII (12 MIC); item 40 SRE1AI (12 MIC) = 3 kelompok', 35],
    ['Sesudah fix', 'DEV (TRD 130)', '"COA gabungan alias MZOB-18 SREAII 1 tipe produksi"', 'Item 10 SRGA1I (11 MIC); item 30 SREAII + roll alias item 40 (12 MIC) = 2 kelompok', 23],
])
r = title(ws, r, 'Langkah uji', SF)
r = table(ws, r, ['No', 'Langkah', 'Input', 'Hasil yang diharapkan', 'Hasil aktual', 'Status', 'Screenshot'], [
    [1, 'Bukti kondisi awal di PRD', 'ZQM002 DO 0085461246 (16 Des, baca saja)', '-', '3 kelompok, status alias NONE', 'PASS', 'C2-01, C2-02'],
    [2, 'ZQM002 di DEV sesudah fix', 'DO 0085461246, F8', 'Status COA gabungan alias MZOB-18', '"COA gabungan alias MZOB-18 SREAII 1 tipe produksi"', 'PASS', 'C2-03'],
    [3, 'Cek kelompok item', '-', '2 kelompok: item 10 SRGA1I dan item 30 SREAII', 'Hanya item 10 dan item 30; tidak ada kelompok item 40', 'PASS', 'C2-04'],
    [4, 'Regresi 25 DO skenario standar', 'Harness DEV, baca saja', 'DO lain tidak berubah', '23 DO standar identik dengan sebelum patch; DO 0085461246 23 baris, DO 0085006290 7 baris (sesuai tujuan)', 'PASS', 'REGRESI_FIX_MZOB18.md'],
], status_col=6)
r = title(ws, r, 'Value MIC ZQM002 DEV sesudah fix (DO 0085461246, 23 baris)', SF)
rows = []
for ln in open(f'{COA}/outputs/test_data_mzob18_20261216/fix/REG_dev_live.txt', encoding='utf-8'):
    p = ln.rstrip('\n').split('|')
    if len(p) > 10 and p[1] == '0085461246':
        rows.append([int(p[4]), p[2], p[5], p[6], p[7], p[8], p[9], p[10], p[11]])
r = table(ws, r, ['Seq', 'Material', 'MIC', 'Deskripsi', 'Method', 'Lower', 'Upper', 'Value', 'Insp. Lot'], rows)
r = title(ws, r, 'Screenshot', SF)
for f, c in [('C2-01_PRD_sebelum_hal1.png', 'C2-01  SEBELUM (PRD): status alias NONE'),
             ('C2-02_PRD_sebelum_hal2.png', 'C2-02  SEBELUM (PRD): 3 kelompok item (10, 30, 40)'),
             ('C2-03_DEV_sesudah_hal1.png', 'C2-03  SESUDAH (DEV): COA gabungan alias MZOB-18'),
             ('C2-04_DEV_sesudah_hal2.png', 'C2-04  SESUDAH (DEV): 2 kelompok (item 10 + item 30)')]:
    r = shot(ws, r, f, c)

# ======================= CASE 3 ===========================================
ws = wb.create_sheet('Case3_ZQM003')
widths(ws, {'A': 14, 'B': 32, 'C': 26, 'D': 36, 'E': 44, 'F': 11, 'G': 20, 'H': 12, 'I': 12, 'J': 12})
r = title(ws, 1, 'Case 3 – ZQM003: Limit & Method ikut mapping (sama dengan ZQM002), judul, popup New Value')
r = kv(ws, r + 1, [
    ('Masalah', 'ZQM003 mengambil Lower/Upper Limit dan Method langsung dari inspection lot, sedangkan ZQM002 memakai mapping ZMAP_COA (prioritas mapping customer, lalu umum, lalu SAP). Hasilnya beda antara report dan cetakan COA.'),
    ('Perbaikan', '1) Limit & Method ZQM003 = nilai ZQM002. 2) Judul ZQM003 "Report Certificate of Analysis" (ZQM002 tetap "Print Certificate of Analysis & Batch List"). 3) New Value bisa diklik bila override > 1 kali, popup menampilkan log override.'),
])
r = title(ws, r, 'Langkah uji', SF)
r = table(ws, r, ['No', 'Langkah', 'Input', 'Hasil yang diharapkan', 'Hasil aktual', 'Status', 'Screenshot'], [
    [1, 'Buka ZQM003', 'Tcode ZQM003', 'Judul "Report Certificate of Analysis"', 'Judul sesuai (sebelumnya "Print Certificate of Analysis & Batch List")', 'PASS', 'C3-00, C3-01'],
    [2, 'ZQM003 DO 0085006289 (mapping customer 1141000506)', 'DO 0085006289, F8', 'Limit ikut mapping customer', 'TS MD 11/18, TS TD 22/35, El MD 120/240, El TD 30/90, Shr MD 3.0/5.0, Shr TD 0.0/2.0, Haze 1.5/3.5, Gloss 85/95, ST 38/42, COF 0.20/0.35', 'PASS', 'C3-02, C3-03'],
    [3, 'Judul ZQM002 tidak ikut berubah', 'Tcode ZQM002', '"Print Certificate of Analysis & Batch List"', 'Sesuai', 'PASS', 'C3-04'],
    [4, 'Bandingkan dengan ZQM002 DO 0085006289', 'DO 0085006289', 'Limit sama dengan ZQM003', 'Sama', 'PASS', 'C3-05'],
    [5, 'ZQM003 DO 0085006286', 'DO 0085006286', 'PEYATH00 11.64/12.35, PEYAHZ00 1.50/2.50, PEYASHTD 0.00/0.50', 'Sesuai', 'PASS', 'C3-06'],
    [6, 'Bandingkan dengan ZQM002 DO 0085006286', 'DO 0085006286', 'Limit sama dengan ZQM003', 'Sama', 'PASS', 'C3-07'],
    [7, 'ZQM003 DO 0085006288 material SRA9JI', 'DO 0085006288 + material', 'ALV tampil', 'Sesuai', 'PASS', 'C3-08'],
    [8, 'Cek tampilan New Value', '-', 'New Value override 2x bergaris bawah (hotspot), override 1x tidak', 'SA9JO2TR New Value 40 bergaris bawah; 39 / 115 / 1600 tidak', 'PASS', 'C3-09'],
    [9, 'Klik New Value 40 (SA9JO2TR)', 'Klik hotspot', 'Popup log override: siapa, kapan, nilai lama/baru', 'Popup "Log Override New Value - DO 85006288 / SA9JO2TR": Seq 2 Aktif 40, Seq 1 Diganti 20, TRST-AISYAH 03.12.2026', 'PASS', 'C3-10'],
    [10, 'Klik / double-klik New Value override 1x (39)', 'Klik', 'Tidak ada popup', 'Tidak ada popup', 'PASS', 'C3-11'],
    [11, 'Hotspot lama tetap jalan: Last Printed By', 'Klik Last Printed By', 'Popup Log Print COA', 'Popup Log Print COA (Mugi, 04.12.2026)', 'PASS', 'C3-12, C3-13'],
    [12, 'Hotspot lama tetap jalan: Insp. Lot', 'Klik Insp. Lot DO 0085006286 PEYATH00', 'Popup lot penyusun Value', 'Popup Lot Value = 12.00, lot 40000015885 Z02 JRSEFI', 'PASS', 'C3-14'],
], status_col=6)
r = title(ws, r, 'Limit per MIC yang berubah (regresi DEV sebelum vs sesudah deploy)', SF)
lim = [['0085006286', 'PEYAHZ00', 2, '2 / 3', '1.50 / 2.50', '1.50 / 2.50'],
       ['0085006286', 'PEYASHTD', 2, '0 / 1', '0.00 / 0.50', '0.00 / 0.50'],
       ['0085006286', 'PEYATH00', 2, '12 / 12', '11.64 / 12.35', '11.64 / 12.35'],
       ['0085006289', 'PAABELMD', 4, '0 / 0', '120 / 240', '120 / 240'],
       ['0085006289', 'PAABELTD', 4, '0 / 0', '30 / 90', '30 / 90'],
       ['0085006289', 'PAABFDNT', 4, '0.000 / 0.000', '0.20 / 0.35', '0.20 / 0.35'],
       ['0085006289', 'PAABG400', 4, '0 / 0', '85 / 95', '85 / 95'],
       ['0085006289', 'PAABHZ00', 4, '0.00 / 0.00', '1.5 / 3.5', '1.5 / 3.5'],
       ['0085006289', 'PAABSHMD', 4, '0.00 / 0.00', '3.0 / 5.0', '3.0 / 5.0'],
       ['0085006289', 'PAABSHTD', 4, '0.00 / 0.00', '0.0 / 2.0', '0.0 / 2.0'],
       ['0085006289', 'PAABTSMD', 4, '0.00 / 0.00', '11 / 18', '11 / 18'],
       ['0085006289', 'PAABTSTD', 4, '0.00 / 0.00', '22 / 35', '22 / 35']]
hdr = ['DO', 'MIC', 'Baris ZQM003', 'Lower / Upper SEBELUM', 'Lower / Upper SESUDAH', 'ZQM002', 'Sesudah = ZQM002']
rows = [x + [f'=IF(E{0}=F{0},"SAMA","BEDA")'] for x in lim]
start = r + 1
for i, x in enumerate(rows):
    x[6] = f'=IF(E{start + i}=F{start + i},"SAMA","BEDA")'
r = table(ws, r, hdr, rows, fills={i: [4] for i in range(len(rows))})
ws.cell(r - 1, 1, 'Catatan: DO 0085006286 juga punya 6 baris (PEYASHMD, PEYATSMD, PEYATSTD) yang nilainya sama, hanya format desimal menyesuaikan ZQM002 (mis. 1 / 3 menjadi 1.00 / 3.00).').font = Font(italic=True)
r += 1
r = title(ws, r, 'Regresi 27 DO di DEV (jumlah baris berbeda per kolom, sebelum vs sesudah deploy)', SF)
rows, fills = [], {}
for i, ln in enumerate(open(f'{SP}/reg27.md', encoding='utf-8')):
    p = [x.strip().strip('`') for x in ln.strip().strip('|').split('|')]
    rows.append([p[0], p[1]] + [int(x) for x in p[2:]])
    if any(int(x) for x in p[2:]):
        fills[i] = list(range(1, 11))
r = table(ws, r, ['DO', 'Baris ZQM003 sebelum → sesudah', 'Kunci ALV', 'Limit', 'Method', 'Value / New Value', 'Lot / detail lain', 'ZQM002', 'Log override', 'Style'], rows, fills=fills)
ws.cell(r - 1, 1, 'Kesimpulan: dari 27 DO, yang berubah hanya Lower/Upper Limit di 2 DO (0085006286 dan 0085006289), keduanya target perbaikan. Limit & Method ZQM003 = ZQM002 di 33.597/33.597 baris.').font = Font(bold=True)
r += 1
r = title(ws, r, 'Screenshot', SF)
for f, c in [('C3-00_judul_sebelum_sandbox.png', 'C3-00  SEBELUM: judul ZQM003 masih sama dengan ZQM002'),
             ('C3-01_ZQM003_judul_baru.png', 'C3-01  SESUDAH: judul ZQM003 "Report Certificate of Analysis"'),
             ('C3-02_ZQM003_sel_DO6289.png', 'C3-02  ZQM003 selection DO 0085006289'),
             ('C3-03_ZQM003_ALV_DO6289.png', 'C3-03  ZQM003 DO 0085006289: limit ikut mapping customer'),
             ('C3-04_ZQM002_judul_tetap.png', 'C3-04  ZQM002 judul tetap "Print Certificate of Analysis & Batch List"'),
             ('C3-05_ZQM002_DO6289.png', 'C3-05  ZQM002 DO 0085006289: limit sama dengan ZQM003'),
             ('C3-06_ZQM003_ALV_DO6286.png', 'C3-06  ZQM003 DO 0085006286'),
             ('C3-07_ZQM002_DO6286.png', 'C3-07  ZQM002 DO 0085006286: limit sama'),
             ('C3-08_ZQM003_sel_DO6288.png', 'C3-08  ZQM003 selection DO 0085006288 + SRA9JI'),
             ('C3-09_ZQM003_ALV_DO6288_hotspot.png', 'C3-09  New Value 40 (override 2x) bergaris bawah'),
             ('C3-10_popup_log_NewValue.png', 'C3-10  Popup Log Override New Value'),
             ('C3-11_NewValue_1x_tanpa_popup.png', 'C3-11  New Value override 1x: tidak ada popup'),
             ('C3-12_kolom_LastPrintedBy.png', 'C3-12  Kolom Last Printed By'),
             ('C3-13_popup_log_print.png', 'C3-13  Popup Log Print COA'),
             ('C3-14_popup_lot_value.png', 'C3-14  Popup Lot Value (Insp. Lot)')]:
    r = shot(ws, r, f, c)

# ======================= TEMUAN ===========================================
ws = wb.create_sheet('Temuan')
widths(ws, {'A': 6, 'B': 16, 'C': 60, 'D': 14, 'E': 50})
r = title(ws, 1, 'Temuan dan tindak lanjut')
table(ws, r + 1, ['No', 'Case', 'Temuan', 'Status', 'Tindak lanjut'], [
    [1, 'Case 1', 'Save hasil Upload Edit tidak dijalankan di uji GUI ini (uji baca saja). Fungsi Save sudah diuji sebelumnya pada uji simpan + restore SRKPNI (17 Des).', 'NOT RUN', 'Bila functional perlu bukti Save di dokumen ini, bisa dijalankan di DEV dengan restore data setelahnya (perlu izin).'],
    [2, 'Case 3', 'Popup Log Override New Value: kolom "Jam Diganti" di baris aktif tampil 00:00:00 (baris aktif belum pernah diganti).', 'CATATAN', 'Kosmetik. Bisa dikosongkan untuk baris aktif bila diminta.'],
    [3, 'Case 2', 'DO 0085461246 di DEV adalah replika data PRD. Bukti "sebelum" diambil dari PRD (16 Des), bukti "sesudah" dari DEV.', 'CATATAN', 'Uji ulang di QA / PRD setelah transport.'],
], status_col=4)

for s in wb.worksheets:
    s.sheet_view.showGridLines = False
    s.freeze_panes = None
    s.page_setup.orientation = 'landscape'
    s.page_setup.paperSize = s.PAPERSIZE_A4
    s.sheet_properties.pageSetUpPr.fitToPage = True
    s.page_setup.fitToWidth = 1
    s.page_setup.fitToHeight = 0
fn = f'{OUT}/Dokumentasi_Testing_COA_3Case_20261217.xlsx'
wb.save(fn)
print(fn)
