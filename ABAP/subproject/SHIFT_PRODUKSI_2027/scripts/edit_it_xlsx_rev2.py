"""Excel IT rev2 (16 Des 2026): format upload ZGROUP versi Aisyah + program pembaca ZGROUP yang perlu ubah lookup.
Input IT_rev1 -> output IT_rev2. rev1 tidak diubah."""
import math
from copy import copy
import openpyxl
from openpyxl.drawing.image import Image as XLImg
from openpyxl.styles import Font, Alignment, PatternFill, Border, Side

B = '/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/'
QA = B + 'screenshot_qa_20261215/'
AIS = B + 'screenshot_aisyah_20261216/format_zgroup_aisyah.png'
w = openpyxl.load_workbook(B + 'Dampak_Shift_Produksi_Jan2027_IT_rev1.xlsx')

RED = PatternFill('solid', fgColor='FCE4E4')
YEL = PatternFill('solid', fgColor='FFF2CC')
HDR = PatternFill('solid', fgColor='1F3864')
THIN = Side(style='thin')
BOX = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)
WRAP = Alignment(wrap_text=True, vertical='top')

RULE = ("ZZJAM_MASUK <= jam AND ( ZZJAM_KELUAR > jam OR ZZJAM_KELUAR = '000000' )")
LOOKUP = 'Ubah lookup ZGROUP ke format Aisyah'
F_NEW = ("Ubah WHERE ZGROUP menjadi: " + RULE + ". Berlaku untuk kejadian mulai 31.12.2026 23:00; "
         "data sebelumnya tetap aturan lama.")
E_INCL = ("Format Aisyah: jam tepat 07:00:00 dan 15:00:00 cocok 2 baris (Group bisa salah). "
          "Jam 23:00:01-23:59:59 tidak cocok baris 23:00-00:00 (Group kosong).")
E_STRICT = ("Format Aisyah: jam tepat 00:00, 07:00, 15:00, 23:00 dan seluruh 23:00:00-23:59:59 tidak dapat Group; "
            "kolom Group berisi kode line.")


def hdr(ws, r, vals):
    for i, v in enumerate(vals, 1):
        c = ws.cell(r, i, v)
        c.font = Font(bold=True, color='FFFFFF', size=10)
        c.fill = HDR
        c.border = BOX
        c.alignment = WRAP


def row(ws, r, vals, fill=None):
    for i, v in enumerate(vals, 1):
        c = ws.cell(r, i, v)
        c.font = Font(size=10)
        c.border = BOX
        c.alignment = WRAP
        if fill:
            c.fill = fill


# ---------- Ringkasan
s = w['Ringkasan']
s['A2'] = (str(s['A2'].value) + ' Revisi 16 Des 2026: format upload ZGROUP mengikuti file Aisyah '
           '(jam pulang = jam masuk shift berikutnya, baris 23:00-00:00).')
tindakan = {
    'ZGROUP': ('Upload jadwal Jan 2027 dengan format Aisyah. Program upload ZGROUP tidak diubah. '
               'Tanggal 31.12.2026: baris lama 15:30-23:59 diganti 15:30-23:00 dan tambah 23:00-00:00.', YEL),
    'ZPP_RE': ('Ubah ZMMF_SCARP: shift ikut jadwal To-Be + lookup ZGROUP format Aisyah. '
               'Smart Form ZSF_SCARP: kode Shift+Group jadi 4 karakter (contoh IIID).', RED),
    'ZTPP_RE': (LOOKUP + ' (ZTPPR_REC_EXEC_REPORT)', RED),
    'ZPP011': ('Ubah program: shift hardcode + lookup ZGROUP format Aisyah', RED),
    'ZEPP011': ('Ubah program: shift hardcode + lookup ZGROUP format Aisyah', RED),
    'ZTPP011': ('Ubah program: shift hardcode + lookup ZGROUP format Aisyah', RED),
    'ZPP060': (LOOKUP + ' (ZPPI_CHANGE_BOM_PO_F01, 2 titik)', RED),
    'ZPP060N1': (LOOKUP + ' (ZPPI_CHANGE_BOM_PO_BC_F01, 2 titik)', RED),
    'ZTPP060': (LOOKUP + ' (ZTPPI_CHANGE_BOM_PO, 2 titik)', RED),
    'ZTPP060_AGS': (LOOKUP + ' (ZTPPI_RM_CONS_AGS, 1 titik)', RED),
}
for r in range(12, 24):
    t = s.cell(r, 1).value
    if t in tindakan:
        s.cell(r, 7).value, fill = tindakan[t]
        for c in range(1, 11):
            s.cell(r, c).fill = copy(fill)
s['A24'] = ('Merah = program perlu diubah (shift hardcode dan/atau cara baca ZGROUP). '
            'Kuning = data jadwal perlu diisi ulang. Lainnya cukup diuji.')
s['A25'] = 'Format ZGROUP versi Aisyah dan daftar semua program pembaca ZGROUP: sheet Pembaca_ZGROUP'
s['A25'].hyperlink = "#'Pembaca_ZGROUP'!A1"
s['A25'].font = Font(color='0563C1', underline='single', bold=True)

# ---------- Klasifikasi_TCode
k = w['Klasifikasi_TCode']
klas = {
    'ZPP_RE': ('Ya: kode Shift di label + Group dari ZGROUP', 'Ubah ZMMF_SCARP (shift + lookup ZGROUP) + ZSF_SCARP (4 karakter)'),
    'ZTPP_RE': ('Ya: Group dari ZGROUP format Aisyah', LOOKUP),
    'ZPP011': ('Ya', 'Ubah program: shift + lookup ZGROUP'),
    'ZEPP011': ('Ya', 'Ubah program: shift + lookup ZGROUP'),
    'ZTPP011': ('Ya (nilai Shift dan Group di SQL)', 'Ubah program: shift + lookup ZGROUP'),
    'ZPP060 (+36 varian)': ('Ya: Group dari ZGROUP format Aisyah', LOOKUP),
    'ZPP060N1': ('Ya: Group dari ZGROUP format Aisyah', LOOKUP),
    'ZTPP060': ('Ya: Group dari ZGROUP format Aisyah', LOOKUP),
    'ZTPP060_AGS': ('Ya: Group dari ZGROUP format Aisyah', LOOKUP),
    'ZGROUP (program)': ('Ya: jadwal Jan 2027 belum ada', 'Upload jadwal Jan 2027 format Aisyah; program upload tidak diubah'),
}
for r in range(6, 26):
    t = k.cell(r, 1).value
    if t in klas:
        k.cell(r, 6).value, k.cell(r, 7).value = klas[t]

# ---------- sheet per program: titik Group dari ZGROUP
strict_sheets = {'ZPP060', 'ZPP060N1', 'ZTPP060', 'ZTPP060_AGS'}
for name in ['ZPP_RE_Label', 'ZTPP_RE', 'ZPP011', 'ZEPP011', 'ZTPP011', 'ZPP060', 'ZPP060N1', 'ZTPP060', 'ZTPP060_AGS']:
    ws = w[name]
    for r in range(1, ws.max_row + 1):
        d = str(ws.cell(r, 4).value or '')
        if 'Group dari ZGROUP' in d or 'Cari Group di ZGROUP' in d:
            ws.cell(r, 5).value = E_STRICT if name in strict_sheets else E_INCL
            old = str(ws.cell(r, 6).value or '')
            keep = old if name in ('ZPP011', 'ZEPP011', 'ZTPP011') and 'IEDD' in old else ''
            ws.cell(r, 6).value = (keep + '. ' if keep else '') + F_NEW

# ---------- ZGROUP sheet
g = w['ZGROUP']
g['B9'] = ('Siapkan file teks tab-separated: tanggal, jam masuk, jam pulang, Group. '
           'Program membaca 5 karakter pertama jam (HH:MM) lalu menambah detik 00.')
g['E16'] = ('Format Aisyah bisa diupload apa adanya (07:00:00 terbaca 07:00). '
            'Baris yang sudah ada tidak ditimpa, jadi baris lama 31.12.2026 harus diubah lewat SM30.')
g['F16'] = 'Tidak diubah. Isi ZGROUP di PRD sama persis dengan file Aisyah.'
g._images = []
for r in range(18, g.max_row + 120):
    g.row_dimensions[r].height = None
    for c in range(1, 9):
        g.cell(r, c).value = None
        g.cell(r, c).border = Border()
        g.cell(r, c).fill = PatternFill()
g['A18'] = 'Format upload To-Be (dari Aisyah, 16 Des 2026). Isi file = isi ZGROUP di PRD.'
g['A18'].font = Font(bold=True)
hdr(g, 19, ['Tanggal', 'Jam masuk', 'Jam pulang', 'Group', 'Keterangan'])
rows = [
    ('31.12.2026', '15:30:00', '23:00:00', 'C', 'Ubah: baris lama 15:30-23:59 diganti, Shift III terakhir jadwal As-Is berakhir 23:00 (lewat SM30)', YEL),
    ('31.12.2026', '23:00:00', '00:00:00', 'A', 'Tambah: Shift I pertama To-Be, sebelum tengah malam. Group sama dengan 01.01 00:00', YEL),
    ('01.01.2027', '00:00:00', '07:00:00', 'A', 'Shift I hari produksi 01.01, setelah tengah malam', None),
    ('01.01.2027', '07:00:00', '15:00:00', 'B', 'Shift II', None),
    ('01.01.2027', '15:00:00', '23:00:00', 'D', 'Shift III', None),
    ('01.01.2027', '23:00:00', '00:00:00', 'A', 'Shift I hari produksi 02.01, sebelum tengah malam', None),
    ('02.01.2027', '00:00:00', '07:00:00', 'A', 'Shift I hari produksi 02.01, setelah tengah malam', None),
]
for i, (*v, fill) in enumerate(rows):
    row(g, 20 + i, v, fill)
r = 20 + len(rows) + 1
g.cell(r, 1, 'Aturan baca (berlaku mulai 31.12.2026 23:00):').font = Font(bold=True)
notes = [
    'Jam masuk termasuk, jam pulang tidak termasuk. Tepat 07:00:00 masuk baris 07:00-15:00.',
    'Jam pulang 00:00:00 pada baris 23:00 berarti akhir tanggal itu. Tepat 00:00:00 dibaca dari baris tanggal berikutnya.',
    'Simulasi 86.400 detik: setiap detik cocok tepat 1 baris dengan WHERE ' + RULE + '.',
    'Program yang membaca ZGROUP dan perlu diubah: sheet Pembaca_ZGROUP.',
]
for i, n in enumerate(notes, 1):
    g.cell(r + i, 1, f'{i}.')
    g.cell(r + i, 2, n).alignment = Alignment(wrap_text=False)
r += len(notes) + 2


def gallery(ws, start, items):
    r = start
    for cap, png, width in items:
        c = ws.cell(r, 1, cap)
        c.font = Font(italic=True, bold=True)
        im = XLImg(png)
        k = width / im.width
        im.width, im.height = int(im.width * k), int(im.height * k)
        ws.add_image(im, 'A%d' % (r + 1))
        r += 1 + math.ceil(im.height / 20) + 2
    return r


gallery(g, r, [
    ('Contoh file upload dari Aisyah (16 Des 2026). Warna = satu hari produksi.', AIS, 420),
    ('SE16 ZGROUP di SAP QA (hanya tampil), 14-20.11.2026: format As-Is 3 baris per tanggal.',
     QA + '04_zgroup_isi_tabel_qa.png', 760),
])

# ---------- sheet baru Pembaca_ZGROUP
p = w.create_sheet('Pembaca_ZGROUP', w.sheetnames.index('ZGROUP') + 1)
p['A1'] = 'Program pembaca tabel ZGROUP dan dampak format upload Aisyah'
p['A1'].font = Font(bold=True, size=14)
p['A2'] = '<< Kembali ke Ringkasan'
p['A2'].hyperlink = "#'Ringkasan'!A1"
p['A2'].font = Font(color='0563C1', underline='single')
p['A3'] = ('Sumber: where-used D010TAB dan source program di DEV (TRD 130), 16 Des 2026. '
           'Where-used PRD 15 Des 2026: 11 objek, semuanya program di daftar T-code. Program tanpa T-code di bawah hanya ada di DEV.')
hdr(p, 5, ['Cara baca di program', 'Hasil dengan format Aisyah (per hari)', 'Contoh', 'Perlu ubah?'])
row(p, 6, ['Inklusif: ZZJAM_MASUK <= jam AND ZZJAM_KELUAR >= jam',
           '82.799 detik cocok 1 baris, 2 detik cocok 2 baris, 3.599 detik tidak cocok',
           '07:00:00 dan 15:00:00 cocok 2 baris. 23:00:01-23:59:59 Group kosong.', 'Ya'], RED)
row(p, 7, ['Strict: ZZJAM_MASUK < jam AND ZZJAM_KELUAR > jam',
           '82.797 detik cocok 1 baris, 3.603 detik tidak cocok',
           '00:00, 07:00, 15:00, 23:00 tepat dan 23:00:00-23:59:59 tidak dapat Group.', 'Ya'], RED)
row(p, 8, ['Usulan: ' + RULE, '86.400 detik cocok tepat 1 baris', 'Semua jam dapat Group sesuai file Aisyah.', '-'])

hdr(p, 10, ['T-code', 'Program', 'Include : baris (DEV)', 'Cara baca sekarang', 'Dampak format Aisyah',
            'Perlu ubah?', 'Masuk project 47 (ABAP Git)'])
readers = [
    ('ZPP_RE (label)', 'ZMMF_SCARP', 'ZMMF_SCARP: 143-146', 'Inklusif', E_INCL, 'Ya', 'Ya'),
    ('ZTPP_RE', 'ZTPPR_REC_EXEC_REPORT', 'ZTPPR_REC_EXEC_REPORT: 254-257', 'Inklusif', E_INCL, 'Ya', 'Belum'),
    ('ZPP011', 'ZPPR_JR_DAILY_PROCESS_CV_TH_LM', 'ZPPR_JR_DAILY_F01: 232-237', 'Inklusif', E_INCL, 'Ya', 'Ya'),
    ('ZEPP011', 'ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE', 'ZPPR_JR_DAILY_TTE_F01: 209-214', 'Inklusif', E_INCL, 'Ya', 'Ya'),
    ('ZTPP011', 'ZTPPR_JR_DAILY_PROCESS_CV_TH', 'ZTPPR_JR_DAILY_PROCESS_CV_TH: 271-276', 'Inklusif', E_INCL, 'Ya', 'Ya'),
    ('ZPP060 (+36 varian)', 'ZPPI_CHANGE_BOM_PO', 'ZPPI_CHANGE_BOM_PO_F01: 929-931, 1112-1114', 'Strict', E_STRICT, 'Ya', 'Belum'),
    ('ZPP060N1', 'ZPPI_CHANGE_BOM_PO_BC', 'ZPPI_CHANGE_BOM_PO_BC_F01: 894-896, 1077-1079', 'Strict', E_STRICT, 'Ya', 'Belum'),
    ('ZTPP060', 'ZTPPI_CHANGE_BOM_PO', 'ZTPPI_CHANGE_BOM_PO: 856-858, 1017-1019', 'Strict', E_STRICT, 'Ya', 'Belum'),
    ('ZTPP060_AGS', 'ZTPPI_RM_CONS_AGS', 'ZTPPI_RM_CONS_AGS: 327', 'Strict', E_STRICT, 'Ya', 'Belum'),
    ('-', 'ZMMF_LABEL_SHR', 'ZMMF_LABEL_SHR: 152-155', 'Inklusif', 'Tanpa T-code, tidak ada di where-used PRD', 'Tidak', '-'),
    ('-', 'ZPPI_CHANGE_BOM_PO_V2', 'ZPPI_CHANGE_BOM_PO_V2_F01: 920-922, 1096-1098', 'Strict', 'Tanpa T-code, tidak ada di where-used PRD', 'Tidak', '-'),
    ('-', 'ZTEST_CHANGE_BOM_PO', 'ZTEST_CHANGE_BOM_PO: 801-803, 955-957', 'Strict', 'Program test, tidak ada di where-used PRD', 'Tidak', '-'),
]
for i, v in enumerate(readers):
    row(p, 11 + i, v, RED if v[5] == 'Ya' else None)
r = 11 + len(readers) + 1
p.cell(r, 1, 'Catatan').font = Font(bold=True)
for i, n in enumerate([
    'ZPP016N, ZPP016A, ZPP016NN dan ZEPP016N tidak membaca ZGROUP. Perubahannya hanya jam shift hardcode.',
    'Program upload ZGROUP tidak perlu diubah. File Aisyah bisa diupload apa adanya, dan isi ZGROUP di PRD sama dengan file.',
    'Lima program project 47 di sandbox sudah memakai batas inklusif + cek tepat 1 baris. Dengan format Aisyah, jam 07:00:00, 15:00:00 '
    'dan 23:00:01-23:59:59 memberi peringatan Group kosong, jadi lookup-nya juga perlu disesuaikan.',
    'Aturan baru hanya untuk kejadian mulai 31.12.2026 23:00. Data sebelumnya tetap dibaca dengan aturan lama.',
], 1):
    p.cell(r + i, 1, f'{i}.')
    p.cell(r + i, 2, n)
for col, wd in zip('ABCDEFG', [20, 32, 40, 14, 60, 12, 16]):
    p.column_dimensions[col].width = wd
for rr in (6, 7, 8):
    p.row_dimensions[rr].height = 45

# ---------- Pertanyaan no. 9
q = w['Pertanyaan']
for r in range(5, q.max_row + 1):
    if q.cell(r, 1).value == 9:
        q.cell(r, 5).value = ('Format Aisyah: jam pulang = jam masuk shift berikutnya (07:00-15:00, 15:00-23:00), '
                              'baris 23:00-00:00. Dipakai terus ke depan. Isi ZGROUP PRD sama dengan file.')
        q.cell(r, 6).value = 'Terjawab 16 Des 2026. Konsekuensi: lookup ZGROUP di 9 program diubah (sheet Pembaca_ZGROUP).'

w.save(B + 'Dampak_Shift_Produksi_Jan2027_IT_rev2.xlsx')
print('saved', {ws.title: len(ws._images) for ws in w if ws._images})

# ---------- Kode sesudah (To-Be) di kolom Usulan perubahan, per titik baca ZGROUP
import json, re
SNIP = json.load(open(B + 'zgroup_readers_20261216/dev_snippets.json'))
w = openpyxl.load_workbook(B + 'Dampak_Shift_Produksi_Jan2027_IT_rev2.xlsx')
JR_DATE = {'ZPPR_JR_DAILY_F01': '<FS_ITAB>-IEDD',
           'ZPPR_JR_DAILY_TTE_F01': 'LS_CONFIRMATION-IEDD',
           'ZTPPR_JR_DAILY_PROCESS_CV_TH': 'LS_CONFIRMATION-IEDD'}
IN_P47 = {'ZMMF_SCARP', 'ZPPR_JR_DAILY_F01', 'ZPPR_JR_DAILY_TTE_F01', 'ZTPPR_JR_DAILY_PROCESS_CV_TH'}


def after(obj, site):
    txt = ' '.join(l.strip() for l in site['lines'])
    target = re.search(r'INTO\s+(\S+)', txt).group(1)
    date = re.search(r'ZZTANGGAL\s*=\s*(\S+?)\.?(\s|$)', txt).group(1)
    time = re.search(r'ZZJAM_MASUK\s*<=?\s*(\S+)', txt).group(1)
    ind = re.match(r'\s*', site['lines'][0]).group(0)
    new_date = JR_DATE.get(obj, date)
    old = [ind + '  ' + l.strip() if i else ind + '  ' + l.strip() for i, l in enumerate(site['lines'])]
    old = [ind + '  ' + l[len(ind):] if l.startswith(ind) else ind + '  ' + l.strip() for l in site['lines']]
    code = [
        f"{ind}IF {new_date} > '20261231' OR",
        f"{ind}   ( {new_date} = '20261231' AND {time} >= '230000' ).",
        f"{ind}* Shift 2027: jam masuk termasuk, jam pulang tidak termasuk",
        f"{ind}  SELECT SINGLE ZZGROUP INTO {target}",
        f"{ind}    FROM ZGROUP",
        f"{ind}    WHERE ZZTANGGAL = {new_date}",
        f"{ind}    AND   ZZJAM_MASUK <= {time}",
        f"{ind}    AND ( ZZJAM_KELUAR > {time} OR ZZJAM_KELUAR = '000000' ).",
        f"{ind}ELSE.",
        f"{ind}* Sebelum cutover: kode lama tidak berubah",
        *old,
        f"{ind}ENDIF.",
    ]
    base = min(len(re.match(r'\s*', l).group(0)) for l in code if l.strip())
    head = ("Ganti baris %d menjadi:" % site['from'] if site['from'] == site['to']
            else "Ganti baris %d-%d menjadi:" % (site['from'], site['to']))
    notes = []
    if obj in JR_DATE:
        notes.append(f'Tanggal Group = tanggal selesai konfirmasi ({new_date}), bukan Posting Date GR.')
    if obj in IN_P47:
        notes.append('Sandbox project 47 sudah punya blok IF baru; yang diganti hanya WHERE jam (ZZJAM_KELUAR).')
    return '\n'.join([head, *notes, ''] + [l[base:] for l in code]), len(code) + len(notes) + 2


SHEETS = {'ZPP_RE_Label': ['ZMMF_SCARP'], 'ZTPP_RE': ['ZTPPR_REC_EXEC_REPORT'], 'ZPP011': ['ZPPR_JR_DAILY_F01'],
          'ZEPP011': ['ZPPR_JR_DAILY_TTE_F01'], 'ZTPP011': ['ZTPPR_JR_DAILY_PROCESS_CV_TH'],
          'ZPP060': ['ZPPI_CHANGE_BOM_PO_F01'], 'ZPP060N1': ['ZPPI_CHANGE_BOM_PO_BC_F01'],
          'ZTPP060': ['ZTPPI_CHANGE_BOM_PO'], 'ZTPP060_AGS': ['ZTPPI_RM_CONS_AGS']}
done = 0
for sn, objs in SHEETS.items():
    ws = w[sn]
    ws.column_dimensions['F'].width = 62
    for r in range(1, ws.max_row + 1):
        if 'ZGROUP' not in str(ws.cell(r, 4).value or ''):
            continue
        obj = str(ws.cell(r, 1).value)
        a, b = (int(x) for x in re.findall(r'\d+', str(ws.cell(r, 2).value))[:2])
        site = next(s for s in SNIP[obj] if s['from'] <= b and s['to'] >= a)
        text, n = after(obj, site)
        c = ws.cell(r, 6, text)
        c.font = Font(name='Courier New', size=9)
        c.alignment = Alignment(wrap_text=True, vertical='top')
        ws.row_dimensions[r].height = max(ws.row_dimensions[r].height or 15, n * 12 + 10)
        done += 1
    for r in range(1, 30):
        if ws.cell(r, 6).value == 'Usulan perubahan':
            ws.cell(r, 6).value = 'Usulan perubahan (kode To-Be)'
w.save(B + 'Dampak_Shift_Produksi_Jan2027_IT_rev2.xlsx')
print('kode To-Be ditulis di', done, 'titik')
