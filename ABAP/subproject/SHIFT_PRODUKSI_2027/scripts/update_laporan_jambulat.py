"""Perbarui 2 laporan uji 16 Des dengan uji ulang 23 Des (ZTMAP_SHIFT jam bulat 07-15, 15-23, 23-07).
Sumber = *_versi_20261216.xlsx (arsip versi 16 Des), hasil menimpa nama aslinya."""
import copy, json, shutil
from pathlib import Path
import openpyxl
from openpyxl.drawing.image import Image as XI
from PIL import Image, ImageDraw, ImageFont
O = Path(__file__).resolve().parents[1] / 'outputs'
EV = O / 'gui_121_jambulat_20261223'; AN = EV / '_annot'; AN.mkdir(exist_ok=True)
FB = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)
jr = json.loads((O / 'jambulat_reg_jr_20261223.json').read_text())
sl = {x['id']: x for x in json.loads((O / 'jambulat_reg_slitting_20261223.json').read_text())}
lg = json.loads((O / 'jambulat_reg_label_20261223.json').read_text())
assert all(x['status'] == 'PASS' for x in jr) and all(x['status'] == 'PASS' for x in sl.values()) and not any(x['fail'] for x in lg)
NEW = sum(x['jadwal'] == 'baru' for x in jr) // 3; OLD = sum(x['jadwal'] == 'lama' for x in jr) // 3
TC = {'ZPPR_JR_DAILY_PROCESS_CV_TH_LM': 'ZPP011', 'ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE': 'ZEPP011', 'ZTPPR_JR_DAILY_PROCESS_CV_TH': 'ZTPP011'}
dmy = lambda d: f'{d[6:]}.{d[4:6]}.{d[:4]}'
hms = lambda t: f'{t[:2]}:{t[2:4]}:{t[4:]}'

def piece(n, crop, box=None, cap=''):
    im = Image.open(EV / f'{n}.png').convert('RGB')
    if box: ImageDraw.Draw(im).rectangle(box, outline=(220, 0, 0), width=3)
    im = im.crop(crop); out = Image.new('RGB', (im.width, im.height + 26), 'white')
    ImageDraw.Draw(out).text((4, 4), cap, font=FB, fill=(31, 56, 100)); out.paste(im, (0, 26)); return out

def pic(n, bottom, box, key):
    a = piece(n + '_sel', (0, 150, 700, 430), None, 'Layar seleksi')
    b = piece(n + '_shift', (0, 285, 1000, bottom), box, 'Kolom Finish Time / Group / Shift')
    im = Image.new('RGB', (1000, a.height + b.height + 10), 'white'); im.paste(a, (0, 0)); im.paste(b, (0, a.height + 10))
    im = im.resize((740, im.height * 740 // 1000), Image.LANCZOS); im.save(AN / f'{key}.png'); return AN / f'{key}.png'

def style(s, d):
    d._style = copy.copy(s._style)

def copyrow(ws, r0, r1, c1=22):
    for c in range(1, c1 + 1): style(ws.cell(r0, c), ws.cell(r1, c))
    ws.row_dimensions[r1].height = ws.row_dimensions[r0].height
    for m in [m for m in ws.merged_cells.ranges if m.min_row == m.max_row == r0]:
        ws.merge_cells(start_row=r1, end_row=r1, start_column=m.min_col, end_column=m.max_col)

def build(name, pp):
    src = O / f'{name}_versi_20261216.xlsx'
    if not src.exists(): shutil.copy2(O / f'{name}.xlsx', src)
    wb = openpyxl.load_workbook(src)
    ok = 'Sesuai' if pp else 'PASS'
    # --- Ringkasan
    ws = wb['Ringkasan']
    ws['B4'] = ('16 Desember 2026, diuji ulang 23 Desember 2026 setelah jadwal shift di SAP memakai batas jam final. Hasil contoh transaksi lama tidak berubah.'
                if pp else '16.12.2026, diuji ulang 23.12.2026 dengan ZTMAP_SHIFT jam bulat (07:00-15:00, 15:00-23:00, 23:00-07:00). Screenshot kasus lama identik.')
    ws['B6'] = ('Shift I 23.00–07.00 (melewati tengah malam), Shift II 07.00–15.00, Shift III 15.00–23.00.' if pp
                else 'Shift I 23:00-07:00 (lewat tengah malam), Shift II 07:00-15:00, Shift III 15:00-23:00')
    ws['E14'] = (ws['E14'].value + ('; tepat 15.00.00 → Shift III / Group C; tepat 07.00.00 → Shift II / Group A' if pp
                 else '; 15:00:00 -> Shift3/C; 07:00:00 -> Shift2/A'))
    ws.row_dimensions[14].height = 62
    if pp: ws['E21'] = f'{NEW} sampel sesuai jadwal baru'
    copyrow(ws, 36, 37, 7); ws.row_dimensions[37].height = 30
    ws['A37'] = ('Batas jam: transaksi tepat pukul 07.00.00, 15.00.00, dan 23.00.00 masuk ke shift yang baru mulai. Shift dan Group berganti pada detik yang sama.' if pp
                 else '- Batas jam: START_TIME <= t < END_TIME. Tepat 07:00:00 = Shift 2, 15:00:00 = Shift 3, 23:00:00 = Shift 1. Group dari ZGROUP berganti pada detik yang sama.')
    # --- tanggal uji di sheet yang diuji ulang di layar
    for t in ('ZPP_RE', 'ZPP011', 'ZEPP011', 'ZPP016N', 'ZEPP016N'):
        c = wb[t]['A2']; c.value = c.value.rstrip('.') + (', diuji ulang 23 Desember 2026: hasil sama' if pp else '; uji ulang 23.12.2026 (ZTMAP_SHIFT jam bulat): hasil sama.')
    # --- ZPP011: tepat jam batas
    ws = wb['ZPP011']; r = 60
    copyrow(ws, 16, r); ws.cell(r, 2, 'Uji tambahan 23 Desember 2026: selesai tepat pada jam batas')
    copyrow(ws, 8, r + 1)
    for c in range(2, 23):
        if ws.cell(8, c).value: ws.cell(r + 1, c, ws.cell(8, c).value)
    S = 'Shift ' if pp else 'Shift'; fin = 'selesai' if pp else 'finish'
    for i, (n, d, old, new) in enumerate([(5, f'04.03.2028 {fin} 15:00:00 (PO 100000067155)', f'{S}2', f'{S}3 / C'),
                                          (6, f'24.07.2029 {fin} 07:00:00 (PO 100000069412)', f'{S}1', f'{S}2 / A')]):
        q = r + 2 + i; copyrow(ws, 10, q)
        for c, v in zip((2, 3, 7, 11, 15, 19), (n, d, old, new, new, ok)): ws.cell(q, c, v)
    q = r + 5; copyrow(ws, 17, q)
    for c in range(2, 12): style(ws.cell(17, 12), ws.cell(q, c))
    ar = '→' if pp else '->'
    ws.cell(q, 2, f'04.03.2028 {fin} 15:00:00 {ar} {S}3 / C'); ws.cell(q, 12, f'24.07.2029 {fin} 07:00:00 {ar} {S}2 / A')
    ws.add_image(XI(str(pic('ZPP011_batas15', 500, (634, 441, 868, 460), 'ZPP011_batas15'))), f'B{q + 1}')
    ws.add_image(XI(str(pic('ZPP011_batas07', 385, (634, 351, 868, 370), 'ZPP011_batas07'))), f'L{q + 1}')
    # --- jadwal shift
    ws = wb['Jadwal Shift' if pp else 'Data_ZTMAP_SHIFT']
    if not pp: ws['A2'] = 'Dibaca 23.12.2026. Tabel tanpa MANDT. Dipakai untuk data >= 31.12.2026 23:00:00. End Time = awal shift berikutnya.'
    for i, (a, b, c, d) in enumerate([('07:00:00', '15:00:00', 2, 'Shift II'), ('15:00:00', '23:00:00', 3, 'Shift III'),
            ('23:00:00', '07:00:00', 1, 'Shift I, melewati tengah malam. Untuk slitting, jam 23:00:00-23:59:59 masuk tanggal produksi berikutnya.')], 6):
        for k, v in enumerate((a, b, c, d), 1): ws.cell(i, k, v)
    ws.row_dimensions[8].height = 47
    for k in range(1, 5): ws.cell(9, k).value = None; style(ws.cell(10, k), ws.cell(9, k))
    p = AN / 'DATA_ZTMAP_SHIFT.png'
    Image.open(EV / 'DATA_ZTMAP_SHIFT.png').crop((0, 0, 720, 400)).resize((432, 240), Image.LANCZOS).save(p)
    ws._images = []; ws.add_image(XI(str(p)), 'A15')
    # --- ZTPP011 jumlah sampel
    for row in wb['ZTPP011'].iter_rows():
        for c in row:
            if isinstance(c.value, str) and '60 ' in c.value: print('  ZTPP011', c.coordinate, c.value); c.value = c.value.replace('60 ', f'{NEW} ').replace('90 konf', f'{NEW + OLD} konf')
    # --- rincian
    ws = wb['Rincian Pemeriksaan' if pp else 'RFC_Regresi']
    if pp: ws['A2'] = ws['A2'].value.rstrip() + ' Diulang 23 Desember 2026 dengan batas jam final.'
    else: ws['A1'] = ws['A1'].value.replace('dijalankan ulang 16.12.2026', 'dijalankan ulang 23.12.2026, ZTMAP_SHIFT jam bulat')
    for r in (12, 14, 16): ws.cell(r, 3, NEW)
    for r in (13, 15, 17): ws.cell(r, 3, OLD)
    for r in range(23, 53):
        x = sl[ws.cell(r, 1).value]
        for c, v in ((4, x['exp']), (5, x['act'])):
            if pp and '/' in v: a, b = v.split('/'); v = f'Shift {a} / {dmy(b)}'
            old = ws.cell(r, c).value
            if str(old) != v: print('  ', x['id'], old, '->', v); ws.cell(r, c, v)
    for i, x in enumerate(jr):
        r = 57 + i; f = (lambda s: s.replace('Shift', 'Shift ')) if pp else str
        if r > 326:
            for c in range(1, 10): style(ws.cell(326, c), ws.cell(r, c))
            ws.row_dimensions[r].height = ws.row_dimensions[326].height
        for c, v in enumerate((TC[x['prog']] if pp else x['prog'], x['aufnr'], x['mblnr'], dmy(x['iedd']), hms(x['iedz']), x['jadwal'], f(x['exp']), f(x['act']), ok), 1): ws.cell(r, c, v)
    wb.save(O / f'{name}.xlsx'); print(name, 'ok', NEW, OLD)

build('Laporan_Uji_Shift_Produksi_Jan2027_Functional_PP', True)
build('Laporan_GUI_121_Before_After_Cutover_Shift_2027', False)
