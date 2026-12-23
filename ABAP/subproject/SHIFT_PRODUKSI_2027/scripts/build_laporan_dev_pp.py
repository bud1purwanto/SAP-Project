"""Laporan uji Shift Produksi Jan 2027 untuk SAP PP (23.12.2026): satu file, sheet Ringkasan di awal lalu detail per T-code.
DEV = jadwal lama (data asli DEV), Sandbox = jadwal baru (data 2027-2029). Program kedua sistem sama."""
import json
from pathlib import Path
from openpyxl import Workbook
from openpyxl.drawing.image import Image as XI
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter as L
from PIL import Image as PI, ImageDraw, ImageFont
O = Path(__file__).resolve().parents[1] / 'outputs'
DEV, SBX, OLD = O/'gui_121_dev_20261223', O/'gui_121_jambulat_20261223', O/'gui_121_final_20261216'
AN = DEV/'_annot'; AN.mkdir(exist_ok=True)
NAVY = '1F3864'; C_OLD, C_NEW, C_OK, C_NOTE, C_SEC = 'FCE4D6', 'E2EFDA', 'C6EFCE', 'FFF2CC', 'D9E1F2'
t = Side(style='thin', color='808080'); BOX = Border(left=t, right=t, top=t, bottom=t)
FB = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15); RED = (220, 0, 0)

# ---------- hasil uji logika
sl = json.loads((O/'dev_reg_slitting_20261223.json').read_text()); lb = json.loads((O/'dev_reg_label_20261223.json').read_text())
jr = json.loads((O/'dev_reg_jr_20261223.json').read_text()); jrs = json.loads((O/'jambulat_reg_jr_20261223.json').read_text())
assert all(x['status'] == 'PASS' for x in sl + jr + jrs) and not any(x['fail'] for x in lb)
NJR = sum(x['jadwal'] == 'baru' for x in jrs) // 3

# ---------- gambar
def piece(ev, name, crop, boxes=(), cap=None):
    im = PI.open(ev/f'{name}.png').convert('RGB'); d = ImageDraw.Draw(im)
    for b in boxes: d.rectangle(b, outline=RED, width=3)
    im = im.crop(crop)
    if cap:
        o = PI.new('RGB', (im.width, im.height + 26), 'white'); ImageDraw.Draw(o).text((4, 4), cap, font=FB, fill=(31, 56, 100)); o.paste(im, (0, 26)); im = o
    return im
def hs(*a, gap=6):
    o = PI.new('RGB', (sum(i.width for i in a) + gap*(len(a)-1), max(i.height for i in a)), 'white'); x = 0
    for i in a: o.paste(i, (x, 0)); x += i.width + gap
    return o
def vs(*a, gap=10):
    o = PI.new('RGB', (max(i.width for i in a), sum(i.height for i in a) + gap*(len(a)-1)), 'white'); y = 0
    for i in a: o.paste(i, (0, y)); y += i.height + gap
    return o
sel = lambda ev, n, h=280: piece(ev, n, (0, 150, 700, 150+h), cap='Layar seleksi')
X = {1: (16, 283), 2: (282, 551), 3: (550, 721)}
def qty(ev, base, marks, rows):
    """marks = [(baris, shift)] yang dikotak; rekap Global by Shift: identitas baris + Qty/Roll Shift 1-3"""
    y2 = 57 + 28*rows
    g = piece(ev, base+'_global', (8, 27, 620, y2), cap='Tombol Global by Shift')
    q = piece(ev, base+'_qty1', (15, 27, 722, y2), [(X[s][0], 55+28*r, X[s][1], 55+28*(r+1)) for r, s in marks], cap='Qty dan Roll per Shift')
    return hs(g, q)
lab = lambda ev, n, cap: piece(ev, n, (596, 210, 986, 500), [(850, 356, 982, 498)], cap)

# ---------- lembar kerja
thin = Alignment(wrap_text=True, vertical='top'); mid = Alignment(wrap_text=True, vertical='center')
def cells(ws, r, spans, vals, c0=2, fill=None, bold=False, color='000000', h=None, al=mid):
    c = c0
    for sp, v in zip(spans, vals):
        x = ws.cell(r, c, v); x.alignment = al; x.font = Font(name='Calibri', size=11, bold=bold, color=color)
        f = fill(v) if callable(fill) else fill
        for k in range(c, c+sp):
            ws.cell(r, k).border = BOX
            if f: ws.cell(r, k).fill = PatternFill('solid', fgColor=f)
        if sp > 1: ws.merge_cells(start_row=r, start_column=c, end_row=r, end_column=c+sp-1)
        c += sp
    if h: ws.row_dimensions[r].height = h
def autoh(spans, vals, w):
    n = 1
    for sp, v in zip(spans, vals):
        n = max(n, sum(-(-len(p)*1.12 // (sp*w - 1)) or 1 for p in str(v).split('\n')))
    return 15.5*n + 6
def table(ws, r, spans, head, rows, w, stat=None):
    cells(ws, r, spans, head, fill=NAVY, bold=True, color='FFFFFF', h=22)
    for row in rows:
        r += 1; cells(ws, r, spans, row, h=autoh(spans, row, w))
        if stat is not None:
            c = ws.cell(r, 2 + sum(spans[:stat])); f = {'Sesuai': C_OK, 'Catatan': C_NOTE, 'Belum diuji': C_NOTE}.get(row[stat])
            if f: c.fill = PatternFill('solid', fgColor=f); c.font = Font(name='Calibri', size=11, bold=True)
    return r + 2
def title(ws, a, b, back=True):
    ws.sheet_view.showGridLines = False
    ws['B1'] = a; ws['B1'].font = Font(name='Calibri', size=16, bold=True, color=NAVY)
    ws['B2'] = b; ws['B2'].font = Font(name='Calibri', size=11, italic=True, color='595959')
    if back: ws['B3'] = '‹ Kembali ke Ringkasan'; ws['B3'].hyperlink = "#'Ringkasan'!A1"; ws['B3'].font = Font(name='Calibri', color='0563C1', underline='single')
def sec(ws, r, txt, n): cells(ws, r, [n], [txt], fill=C_SEC, bold=True, color=NAVY, h=22); return r + 1
def page(ws, land=True, one=False):
    ws.page_setup.orientation = 'landscape' if land else 'portrait'; ws.page_setup.paperSize = 9; ws.page_setup.fitToWidth = 1
    ws.page_setup.fitToHeight = 1 if one else 0; ws.sheet_properties.pageSetUpPr.fitToPage = True
    ws.page_margins.left = ws.page_margins.right = .4; ws.page_margins.top = ws.page_margins.bottom = .4

JADWAL = [['Shift I', '00:00–07:00', '23:00–07:00 (mulai malam sebelumnya)'], ['Shift II', '07:00–15:30', '07:00–15:00'], ['Shift III', '15:30–24:00', '15:00–23:00']]
HASIL = [
 ['ZPP_RE', 'Kode Shift + Group di label recycle', '13:39 → IID\n22:32 → -B', '22:59 → IIIA\n23:00 → IC', 'Sesuai'],
 ['ZPP011', 'Shift dan Group jumbo roll', '15:00 → Shift 2\n16:06 → Shift 3', '07:00 → Shift 2\n15:00 → Shift 3\n23:14 → Shift 1', 'Sesuai'],
 ['ZEPP011', 'Shift dan Group jumbo roll TTE', '05:49 → Shift 1\n15:03 → Shift 2\n16:36 → Shift 3', '15:15 → Shift 3', 'Sesuai'],
 ['ZPP016N\nZPP016A\nZPP016NN', 'Qty dan Roll per Shift di rekap slitting', '02:20 → Shift 1\n15:25 → Shift 2\n15:35 → Shift 3', '15:26 → Shift 3\n23:20 → Shift 1', 'Sesuai'],
 ['ZEPP016N', 'Qty dan Roll per Shift di rekap slitting TTE', '05:25 → Shift 1\n15:24 → Shift 2\n15:35 → Shift 3', '15:15 → Shift 3\n23:52 → Shift 1', 'Sesuai'],
 ['ZPP060\n(+ varian line)', 'Kolom Group', '10:00 → Group C', '23:14 → Group A', 'Sesuai'],
 ['ZPP060N1', 'Data tampil normal (layar ini tidak punya kolom Group)', 'Tampil normal', 'Tampil normal', 'Sesuai'],
 ['ZTPP_RE\nZTPP011\nZTPP060\nZTPP060_AGS', 'Shift/Group yang dikirim ke OLAP dan AGS', 'Layar terbuka, perhitungan sesuai', 'Perhitungan sesuai', 'Belum diuji'],
]
CATAT = [
 ['Jadwal baru belum bisa dilihat di layar DEV', 'DEV belum punya transaksi setelah 31 Desember 2026 pukul 23:00. Layar jadwal baru memakai data Sandbox, yang tanggal sistemnya sudah 2029. Program di DEV dan Sandbox sama persis.'],
 ['Pengiriman ke OLAP dan AGS belum dijalankan', 'Yang sudah diperiksa hanya perhitungan Shift dan Group-nya. Pengiriman datanya perlu diuji tersendiri.'],
 ['Waktu cut off belum final', 'Program sementara memakai 31 Desember 2026 pukul 23:00. Kalau waktunya berubah, program disesuaikan dan bagian pergantian jadwal diuji ulang.'],
 ['Group malam pergantian tahun di DEV', 'Tanggal 31 Desember pukul 23:00–24:00 berisi Group B, sedangkan 1 Januari pukul 00:00–07:00 berisi Group A, padahal satu shift. Perlu disamakan setelah cut off final.'],
 ['ZPP060: satu PO hanya menampilkan satu Group', 'Group diambil dari satu konfirmasi PO, bukan per jumbo roll. PO yang berjalan melewati pergantian shift tetap menampilkan satu Group. Ini cara kerja program sejak sebelum perubahan shift dan tidak diubah.'],
 ['Label recycle sore dengan jadwal lama', 'Setelah pukul 15:30 label tetap tercetak "-" diikuti Group (contoh: -B). Ini perilaku lama yang sengaja tidak diubah. Mulai jadwal baru, label sore tercetak III.'],
]
KES = ('Perubahan jam shift sudah terpasang di DEV dan hasilnya sesuai di semua T-code yang diuji lewat layar. Data dengan jadwal lama tidak berubah, '
       'dan data mulai 31 Desember 2026 pukul 23:00 mengikuti jadwal baru. Yang belum diuji adalah pengiriman data ke OLAP dan AGS.')

def ringkasan(ws, links=None):
    W = 11; N = 12
    ws.column_dimensions['A'].width = 2
    for k in range(2, 2+N): ws.column_dimensions[L(k)].width = W
    title(ws, 'Hasil Uji Perubahan Jam Shift Produksi Januari 2027', 'Untuk SAP PP. Diuji 23 Desember 2026 di SAP DEV client 130 dan SAP Sandbox.', back=False)
    r = 4; cells(ws, r, [N], [KES], fill=C_OK, bold=True, h=autoh([N], [KES], W) + 6); r += 2
    r = sec(ws, r, 'Jam shift', N); r = table(ws, r, [2, 4, 6], ['Shift', 'Jadwal lama', 'Jadwal baru'], JADWAL, W)
    r = sec(ws, r, 'Hasil per T-code', N)
    s = [2, 3, 2, 3, 2]; r0 = r + 1
    r = table(ws, r, s, ['T-code', 'Yang diperiksa', 'Jadwal lama (DEV)', 'Jadwal baru (Sandbox)', 'Status'], HASIL, W, stat=4)
    if links:
        for i, x in enumerate(links):
            c = ws.cell(r0+i, 2); c.hyperlink = f"#'{x}'!A1"; c.font = Font(name='Calibri', color='0563C1', underline='single'); c.alignment = mid
    r = sec(ws, r, 'Yang perlu diketahui', N)
    r = table(ws, r, [4, 8], ['Hal', 'Penjelasan'], CATAT, W)
    return r

# ---------- detail
SP = [1, 2, 6, 4, 4, 4]; HD = ['No', 'Sistem', 'Data yang diuji', 'Seharusnya', 'Hasil di layar', 'Status']; NC = sum(SP); CW = 10.3
def tsheet(wb, name, sub, how, cases, pairs, note=None, sub2='DEV = jadwal lama dengan data asli DEV. Sandbox = jadwal baru dengan data tahun 2027 ke atas.', hd=HD, nil=('DEV: tidak ada contoh', 'Sandbox: tidak ada contoh')):
    ws = wb.create_sheet(name); ws.column_dimensions['A'].width = 2
    for k in range(2, 2+NC): ws.column_dimensions[L(k)].width = CW
    title(ws, f'{name} | {sub}', sub2)
    cells(ws, 5, [NC], [how], h=autoh([NC], [how], CW)); r = 6
    if note: cells(ws, r, [NC], [note], fill=C_NOTE, h=autoh([NC], [note], CW)); r += 1
    r = table(ws, r+1, SP, hd, [[i]+c for i, c in enumerate(cases, 1)], CW, stat=5)
    for i, (tt, a, b) in enumerate(pairs, 1):
        r = sec(ws, r, tt, NC); h = 0
        half = [NC//2, NC - NC//2]
        cells(ws, r, half, [a[0] if a else nil[0], b[0] if b else nil[1]], bold=True, h=34)
        for c0, n, f in ((2, half[0], C_OLD), (2+half[0], half[1], C_NEW)):
            for k in range(c0, c0+n): ws.cell(r, k).fill = PatternFill('solid', fgColor=f)
        r += 1; ws.row_dimensions[r].height = 8; r += 1
        for c0, z, s in ((2, a, 'a'), (2+half[0], b, 'b')):
            if not z: continue
            im = z[1]
            if im.width > 770: im = im.resize((770, im.height*770//im.width), PI.LANCZOS)
            p = AN/f'{name}_{i}{s}.png'; im.save(p); ws.add_image(XI(str(p)), f'{L(c0)}{r}'); h = max(h, im.height)
        r += h//20 + 2
    page(ws); return ws

JH = 'Finish Time, Group, dan Shift'
def jrs2(ev, n, crop, box): return vs(sel(ev, n+'_sel'), piece(ev, n+'_shift', crop, [box], JH))
def detail():
    wb = Workbook(); ws = wb.active; ws.title = 'Ringkasan'
    ringkasan(ws, ['ZPP_RE', 'ZPP011', 'ZEPP011', 'ZPP016N', 'ZEPP016N', 'ZPP060', 'ZPP060N1', 'Kirim ke OLAP dan AGS']); page(ws, land=False, one=True)
    D, S = 'DEV', 'Sandbox'
    tsheet(wb, 'ZPP_RE', 'Label recycle', 'Kode pada label = angka romawi Shift diikuti huruf Group. Keduanya mengikuti jam pencatatan penerimaan barang (GR).',
     [[D, '18.12.2026 13:39:07, GR 5000078000', 'IID (Shift II, Group D)', 'IID', 'Sesuai'],
      [D, '18.12.2026 22:32:11, GR 5000078029', '-B (perilaku jadwal lama)', '-B', 'Sesuai'],
      [S, '29.04.2027 22:59:26, GR 5000070048', 'IIIA (Shift III, Group A)', 'IIIA', 'Sesuai'],
      [S, '29.04.2027 23:00:14, GR 5000070049', 'IC (Shift I, Group C)', 'IC', 'Sesuai']],
     [('Daftar penerimaan recycle (Report Table Log)',
       ('DEV 18.12.2026: jam 13:39:07 dan 22:32:11', vs(sel(DEV, 'ZPP_RE_sel', 300), piece(DEV, 'ZPP_RE_list', (0, 155, 940, 258), [(352, 177, 420, 197), (352, 217, 420, 237)], 'Jam penerimaan'))),
       ('Sandbox 29.04.2027: jam 22:59:26 dan 23:00:14', vs(sel(SBX, 'ZPP_RE_after_sel', 300), piece(SBX, 'ZPP_RE_after_list', (0, 155, 940, 218), [(352, 178, 420, 217)], 'Jam penerimaan')))),
      ('Label di layar pratinjau (tidak dicetak)',
       ('DEV: 13:39 → IID, 22:32 → -B', hs(lab(DEV, 'ZPP_RE_label_1339', 'GR 5000078000 (13:39)'), lab(DEV, 'ZPP_RE_label_2232', 'GR 5000078029 (22:32)'))),
       ('Sandbox: 22:59 → IIIA, 23:00 → IC', hs(lab(SBX, 'ZPP_RE_after_label_2259', 'GR 5000070048 (22:59)'), lab(SBX, 'ZPP_RE_after_label2', 'GR 5000070049 (23:00)'))))],
     'Jadwal lama: setelah pukul 15:30 nomor shift tercetak "-". Ini perilaku lama yang sengaja tidak diubah.')
    tsheet(wb, 'ZPP011', 'Laporan jumbo roll harian', 'Shift dan Group mengikuti jam selesai konfirmasi (kolom Finish Time).',
     [[D, '09.12.2026 selesai 10:00:00 (PO 100000073686)', 'Shift 2 / C', 'Shift 2 / C', 'Sesuai'],
      [D, '09.12.2026 selesai 15:00:50 (PO 100000073688)', 'Shift 2 / D', 'Shift 2 / D', 'Sesuai'],
      [D, '30.10.2026 selesai 16:06:28 (PO 100000073490)', 'Shift 3, Group kosong', 'Shift 3, Group kosong', 'Sesuai'],
      [S, '24.07.2029 selesai 07:00:00 (PO 100000069412)', 'Shift 2 / A', 'Shift 2 / A', 'Sesuai'],
      [S, '04.03.2028 selesai 15:00:00 (PO 100000067155)', 'Shift 3 / C', 'Shift 3 / C', 'Sesuai'],
      [S, '21.02.2027 selesai 23:14:58–23:48:48 (PO 100000067392)', 'Shift 1 / A', 'Shift 1 / A', 'Sesuai']],
     [('Pergantian Shift II ke Shift III', ('DEV 09.12.2026: 15:00:50 masih Shift 2', jrs2(DEV, 'ZPP011_siang', (0, 285, 1000, 470), (643, 334, 868, 460))),
       ('Sandbox 04.03.2028: 15:00:00 sudah Shift 3', jrs2(SBX, 'ZPP011_batas15', (0, 285, 1000, 500), (634, 441, 868, 460)))),
      ('Sore dan malam', ('DEV 30.10.2026: 16:06:28 → Shift 3', jrs2(DEV, 'ZPP011_sore', (0, 285, 1000, 372), (643, 334, 868, 370))),
       ('Sandbox 21.02.2027: 23:14–23:48 → Shift 1', jrs2(SBX, 'ZPP011_after', (0, 285, 1000, 442), (643, 332, 868, 440)))),
      ('Pergantian Shift I ke Shift II', None, ('Sandbox 24.07.2029: 07:00:00 sudah Shift 2', jrs2(SBX, 'ZPP011_batas07', (0, 285, 1000, 385), (634, 351, 868, 370))))],
     'Group 30.10.2026 kosong karena jadwal Group (ZGROUP) DEV untuk tanggal itu belum diisi. Jadwal Group Desember di DEV sudah memakai batas 15:00, jadi pukul 15:00:50 tampil Shift 2 dengan Group D.')
    tsheet(wb, 'ZEPP011', 'Laporan jumbo roll harian TTE', 'Shift dan Group mengikuti jam selesai konfirmasi (kolom Finish Time).',
     [[D, '25.09.2026 selesai 05:49:04 (PO 100000072685)', 'Shift 1, Group kosong', 'Shift 1, Group kosong', 'Sesuai'],
      [D, '01.12.2026 selesai 15:03:40 (PO 100000073665)', 'Shift 2 / B', 'Shift 2 / B', 'Sesuai'],
      [D, '03.12.2026 selesai 16:36:49 (PO 100000073713)', 'Shift 3 / C', 'Shift 3 / C', 'Sesuai'],
      [S, '05.01.2028 selesai 15:15:13 (PO 100000068392)', 'Shift 3 / C', 'Shift 3 / C', 'Sesuai']],
     [('Pergantian Shift II ke Shift III', ('DEV 01.12.2026: 15:03:40 masih Shift 2', jrs2(DEV, 'ZEPP011_siang', (0, 285, 1000, 362), (570, 334, 798, 352))),
       ('Sandbox 05.01.2028: 15:15:13 sudah Shift 3', jrs2(SBX, 'ZEPP011_after', (0, 285, 1000, 362), (570, 325, 798, 360)))),
      ('Pagi', ('DEV 25.09.2026: 05:49 dan 06:07 → Shift 1', jrs2(DEV, 'ZEPP011_pagi', (0, 285, 1000, 430), (570, 334, 798, 424))), None),
      ('Sore', ('DEV 03.12.2026: 16:36:49 → Shift 3', jrs2(DEV, 'ZEPP011_sore', (0, 285, 1000, 362), (570, 334, 798, 352))), None)],
     'Group 25.09.2026 kosong karena jadwal Group (ZGROUP) DEV untuk tanggal itu belum diisi.')
    def slit(ev, n, dcrop, dbox, marks, rows, sh=220): return vs(sel(ev, n+'_sel', sh), piece(ev, n+'_detail', dcrop, dbox, 'Kolom Entry Time'), qty(ev, n, marks, rows))
    tsheet(wb, 'ZPP016N', 'Rekap slitting harian (juga ZPP016A dan ZPP016NN)', 'Shift mengikuti jam pencatatan roll (Entry Time). Hasil per shift dilihat dari tombol Global by Shift.',
     [[D, 'ZPP016N 12.11.2026 jam 02:20 dan 03:50, material SREAII', 'Shift 1: 904,160 kg / 4 roll', 'Shift 1: 904,160 kg / 4 roll', 'Sesuai'],
      [D, 'ZPP016N 12.11.2026 jam 12:12 dan 13:31, material SRE1AI 8M lebar 1150', 'Shift 2: 452,080 kg / 2 roll', 'Shift 2: 452,080 kg / 2 roll', 'Sesuai'],
      [D, 'ZPP016N 12.11.2026 jam 17:50–22:54, material SRE1AI 8M lebar 1060', 'Shift 3: 833,400 kg / 12 roll', 'Shift 3: 833,400 kg / 12 roll', 'Sesuai'],
      [D, 'ZPP016A 08.04.2026 jam 15:25–15:27', 'Shift 2: 42.840 kg / 12 roll', 'Shift 2: 42.840 kg / 12 roll', 'Sesuai'],
      [D, 'ZPP016A 08.04.2026 jam 15:35', 'Shift 3: 10.710 kg / 3 roll', 'Shift 3: 10.710 kg / 3 roll', 'Sesuai'],
      [D, 'ZPP016NN 12.11.2026', 'Data sama dengan ZPP016N', 'Data tampil sama', 'Sesuai'],
      [S, 'ZPP016N 12.10.2027 jam 15:26:15', 'Shift 3: 72,800 kg / 1 roll', 'Shift 3: 72,800 kg / 1 roll', 'Sesuai'],
      [S, 'ZPP016N, ZPP016A, ZPP016NN 05.02.2027 jam 23:20:06', 'Shift 1: 1.478,400 kg / 1 roll', 'Shift 1: 1.478,400 kg / 1 roll', 'Sesuai']],
     [('Pergantian Shift II ke Shift III', ('DEV ZPP016A 08.04.2026: 15:25–15:27 → Shift 2, 15:35 → Shift 3', slit(DEV, 'ZPP016A_siang', (0, 155, 900, 480), [(712, 177, 772, 477)], [(0, 3), (1, 2)], 2)),
       ('Sandbox ZPP016N 12.10.2027: 15:26 → Shift 3', slit(SBX, 'ZPP016N_after2', (0, 155, 620, 198), [(31, 177, 97, 197)], [(0, 3)], 1))),
      ('Pagi, siang, sore, dan malam', ('DEV ZPP016N 12.11.2026: ketiga shift terisi', slit(DEV, 'ZPP016N_semua', (0, 155, 1000, 600), [(724, 177, 796, 598)], [(18, 1), (16, 2), (17, 3)], 19)),
       ('Sandbox ZPP016N 05.02.2027: 23:20 → Shift 1', slit(SBX, 'ZPP016N_after', (0, 155, 620, 198), [(31, 177, 97, 197)], [(0, 1)], 1))),
      ('ZPP016NN', ('DEV ZPP016NN 12.11.2026', vs(sel(DEV, 'ZPP016NN_semua_sel', 150), piece(DEV, 'ZPP016NN_semua_detail', (0, 155, 1000, 460), [(724, 177, 796, 458)], 'Kolom Entry Time'))),
       ('Sandbox ZPP016NN 05.02.2027', qty(SBX, 'ZPP016NN_after', [(0, 1)], 1)))])
    tsheet(wb, 'ZEPP016N', 'Rekap slitting harian TTE', 'Shift mengikuti jam pencatatan roll (Entry Time). Hasil per shift dilihat dari tombol Global by Shift.',
     [[D, '08.10.2026 jam 05:25:39', 'Shift 1: 30,240 kg / 1 roll', 'Shift 1: 30,240 kg / 1 roll', 'Sesuai'],
      [D, '07.12.2026 jam 15:07–15:24 (15 roll)', 'Shift 2', 'Shift 2', 'Sesuai'],
      [D, '07.12.2026 jam 15:35 dan 15:36', 'Shift 3: 154,920 kg / 2 roll', 'Shift 3: 154,920 kg / 2 roll', 'Sesuai'],
      [S, '04.10.2027 jam 15:15:15 (3 roll)', 'Shift 3', 'Shift 3: 59,140 + 61,820 + 40,320 kg', 'Sesuai'],
      [S, '05.07.2027 jam 23:52:27 (2 roll)', 'Shift 1', 'Shift 1: 8,850 kg / 1 roll per baris', 'Sesuai']],
     [('Pergantian Shift II ke Shift III', ('DEV 07.12.2026: 15:07–15:24 → Shift 2, 15:35 → Shift 3', slit(DEV, 'ZEPP016N_siang', (0, 155, 900, 520), [(31, 177, 101, 517)], [(i, 3 if i == 9 else 2) for i in range(12)], 12)),
       ('Sandbox 04.10.2027: 15:15 → Shift 3', slit(SBX, 'ZEPP016N_after3', (0, 155, 605, 238), [(31, 177, 101, 237)], [(0, 3), (1, 3), (2, 3)], 3))),
      ('Pagi dan malam', ('DEV 08.10.2026: 05:25 → Shift 1', slit(DEV, 'ZEPP016N_pagi', (0, 155, 900, 198), [(31, 177, 101, 197)], [(0, 1)], 1)),
       ('Sandbox 05.07.2027: 23:52 → Shift 1', slit(SBX, 'ZEPP016N_after', (0, 155, 605, 218), [(31, 177, 101, 217)], [(0, 1), (1, 1)], 2)))])
    G = 'GR Time dan Group'
    tsheet(wb, 'ZPP060', 'Perubahan pemakaian bahan baku (GI)', 'Kolom Group mengikuti jam selesai konfirmasi PO, bukan GR Time yang tampil di layar. Uji hanya menampilkan data, tanpa Upload, Save, atau GI. Varian per line memakai program yang sama, jadi diuji lewat ZPP060.',
     [[D, '09.12.2026 line 4, PO 100000073686, konfirmasi 10:00', 'C', 'C', 'Sesuai'],
      [D, '09.12.2026 line 4, PO 100000073688, konfirmasi 10:05, 15:00:00, dan 15:00:50', 'C dan D, sesuai jam tiap jumbo roll', '4 (kode line) di ketiga baris', 'Catatan'],
      [S, '21.02.2027 line E, PO 100000067392, konfirmasi 23:14–23:48', 'A', 'A (6 baris)', 'Sesuai'],
      [S, '29.10.2028 line P', 'C', 'C', 'Sesuai']],
     [('Kolom Group', ('DEV 09.12.2026, PO 100000073686 → C', vs(sel(DEV, 'ZPP060_c_sel', 200), piece(DEV, 'ZPP060_c_list', (0, 215, 760, 470), [(708, 262, 756, 445)], G))),
       ('Sandbox 21.02.2027, PO 100000067392 → A', vs(sel(OLD, 'ZPP060_after_sel', 200), piece(OLD, 'ZPP060_after_list', (0, 215, 760, 700), [(708, 262, 756, 700)], G)))),
      ('PO yang melewati pergantian shift', ('DEV 09.12.2026, PO 100000073688 → tampil kode line 4', vs(sel(DEV, 'ZPP060_siang_sel', 200), piece(DEV, 'ZPP060_siang_list', (0, 215, 760, 610), [(708, 262, 756, 608)], G))),
       ('Sandbox 29.10.2028 line P → C', vs(sel(OLD, 'ZPP060_lineP_after_sel', 200), piece(OLD, 'ZPP060_lineP_after_list', (0, 215, 760, 330), [(708, 262, 756, 282)], G))))],
     'Kasus no. 2: program mengambil satu konfirmasi untuk seluruh PO. Yang terpilih tepat pukul 15:00:00, dan jadwal lama tidak mengenali jam yang persis di batas, sehingga kolom berisi kode line. '
     'Ini cara kerja sejak sebelum perubahan shift. Dengan jadwal baru, jam tepat di batas sudah dikenali, tetapi satu PO tetap hanya menampilkan satu Group. Screenshot Sandbox diambil 16 Desember dan programnya tidak berubah sejak itu.')
    tsheet(wb, 'ZPP060N1', 'Perubahan pemakaian bahan baku (BC)', 'Layar ini tidak menampilkan kolom Group. Yang diperiksa adalah data tetap tampil normal.',
     [[D, '09.12.2026, PO 100000073688', 'Tampil normal', 'Tampil normal, 3 jumbo roll', 'Sesuai'], [S, '21.02.2027, PO 100000067392', 'Tampil normal', 'Tampil normal, 6 jumbo roll', 'Sesuai']],
     [('Layar hasil', ('DEV 09.12.2026', vs(sel(DEV, 'ZPP060N1_siang_sel', 150), piece(DEV, 'ZPP060N1_siang_list', (0, 215, 1130, 750), (), 'Data tampil'))),
       ('Sandbox 21.02.2027', vs(sel(OLD, 'ZPP060N1_after_sel', 150), piece(OLD, 'ZPP060N1_after_list', (0, 215, 1130, 750), (), 'Data tampil'))))])
    # OLAP
    ws = wb.create_sheet('Kirim ke OLAP dan AGS'); ws.column_dimensions['A'].width = 2
    for k in range(2, 2+NC): ws.column_dimensions[L(k)].width = CW
    title(ws, 'Kirim ke OLAP dan AGS', 'T-code ini mengirim data ke sistem lain, jadi di DEV hanya dibuka sampai layar seleksi dan tidak dijalankan.')
    r = table(ws, 5, [3, 7, 4, 4, 3], ['T-code', 'Kegunaan', 'Layar DEV', 'Perhitungan Shift/Group', 'Pengiriman'],
      [['ZTPP_RE', 'Data recycle ke OLAP', 'Terbuka normal', 'Sesuai', 'Belum diuji'], ['ZTPP011', 'Laporan jumbo roll ke OLAP', 'Terbuka normal', 'Sesuai', 'Belum diuji'],
       ['ZTPP060', 'Pemakaian bahan baku ke OLAP', 'Terbuka normal', 'Sesuai', 'Belum diuji'], ['ZTPP060_AGS', 'Pemakaian bahan baku ke AGS', 'Terbuka normal', 'Sesuai', 'Belum diuji']], CW, stat=4)
    for i, n in enumerate(('ZTPP_RE', 'ZTPP011', 'ZTPP060', 'ZTPP060_AGS')):
        im = piece(DEV, n+'_open', (0, 85, 1000, 330), (), n); im = im.resize((740, im.height*740//1000), PI.LANCZOS); p = AN/f'{n}.png'; im.save(p); ws.add_image(XI(str(p)), f'{"BL"[i%2]}{r + i//2*12}')
    page(ws)
    # jam batas
    ws = wb.create_sheet('Jam Batas di DEV'); ws.column_dimensions['A'].width = 2
    for k in range(2, 14): ws.column_dimensions[L(k)].width = 11
    title(ws, 'Jam batas jadwal baru di DEV', 'Program di DEV dijalankan langsung dengan tanggal 2027, tanpa membuat transaksi.')
    ROM = {'I': 'Shift I', 'II': 'Shift II', 'III': 'Shift III', '-': '- (jadwal lama)'}; rows = []
    ZG = {}
    for d, a, b, g in json.loads((O/'zgroup_2027_dari_aisyah_20261223.json').read_text()): ZG.setdefault(d, []).append((a, b, g))
    for ln in (O/'dev_jam_batas_20261223.txt').read_text().splitlines():
        k, s, g, g2 = [x.strip() for x in ln.split('|')]; d, h = k.split(); y = d[4:]+d[2:4]+d[:2]; assert g == g2
        ex = '- (jadwal lama)' if (y, h) == ('20261231', '225959') else 'Shift I' if h < '070000' or h >= '230000' else 'Shift II' if h < '150000' else 'Shift III'
        assert ROM[s] == ex
        if y in ZG: assert g == next(z[2] for z in ZG[y] if z[0] <= h and (h < z[1] or z[1] == '000000'))
        rows.append([f'{d[:2]}.{d[2:4]}.{d[4:]}', f'{h[:2]}:{h[2:4]}:{h[4:]}', ex, ROM[s], g, 'Catatan' if y == '20261231' and h >= '230000' else 'Sesuai'])
    r = table(ws, 5, [2, 2, 2, 2, 2, 2], ['Tanggal', 'Jam', 'Shift seharusnya', 'Shift di DEV', 'Group di DEV', 'Status'], rows, 11, stat=5)
    cells(ws, r-1, [12], ['31.12.2026 pukul 23:00–24:00: Shift sudah benar. Group masih B, sedangkan sesudah tengah malam A. Perlu disamakan setelah cut off final.'], fill=C_NOTE, h=36); r += 1
    r = sec(ws, r, 'Cakupan pemeriksaan otomatis', 12)
    table(ws, r, [5, 5, 2], ['Bagian', 'Cakupan', 'Status'], [
      ['Label dan Group (6 program) di DEV', f'{len(lb)*1452:,} titik waktu pada 6 tanggal'.replace(',', '.'), 'Sesuai'],
      ['Rekap slitting (2 program) di DEV', f'{len(sl)} skenario, termasuk setiap detik dalam satu hari', 'Sesuai'],
      ['Laporan jumbo roll (3 program) di DEV, jadwal lama', f'{len(jr)} pemeriksaan data konfirmasi asli', 'Sesuai'],
      ['Laporan jumbo roll (3 program) di Sandbox, jadwal baru', f'{NJR*3} pemeriksaan data konfirmasi', 'Sesuai']], 11, stat=2)
    page(ws)
    ws = wb.create_sheet('Tabel Jadwal di DEV'); ws.column_dimensions['A'].width = 2
    for k in range(2, 23): ws.column_dimensions[L(k)].width = CW
    title(ws, 'Tabel jadwal di DEV', 'Dibaca 23 Desember 2026.')
    ws['B5'] = 'Jam shift (ZTMAP_SHIFT)'; ws['K5'] = 'Jadwal Group (ZGROUP) 31.12.2026–03.01.2027'
    for c in ('B5', 'K5'): ws[c].font = Font(name='Calibri', bold=True, color=NAVY)
    for n, a, crop in (('DATA_ZTMAP_SHIFT', 'B7', (0, 150, 720, 320)), ('DATA_ZGROUP_2027', 'K7', (0, 150, 760, 560))):
        im = piece(DEV, n, crop); p = AN/f'{n}.png'; im.save(p); ws.add_image(XI(str(p)), a)
    cells(ws, 30, [21], ['Jadwal Group 2027 di DEV sudah lengkap: 365 hari, 1.460 baris, sama dengan file Kalender Shift 2027 revisi.'], h=22); page(ws)
    p = O/'Hasil_Uji_Shift_Produksi_Jan2027_DEV.xlsx'; wb.save(p); print(p, wb.sheetnames)
if __name__ == '__main__': detail()
