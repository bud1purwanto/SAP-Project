"""Laporan uji Shift Produksi Jan 2027 di Sandbox (23.12.2026), susunan sama dengan versi DEV.
Program sudah membaca cut off dari ZMAP_TYPE. Semua layar dari gui_121_cutoffmap_20261223."""
import json
import build_laporan_dev_pp as B
from build_laporan_dev_pp import *
S = O/'gui_121_cutoffmap_20261223'; M = S/'maju'
B.AN = AN = S/'_annot'; AN.mkdir(exist_ok=True)
J = lambda n: json.loads((O/n).read_text())
sl, lb, jr, sk = J('cutoffmap_slitting_20261223.json'), J('cutoffmap_label_20261223.json'), J('cutoffmap_jr_20261223.json'), J('cutoffmap_skenario_20261223.json')
lain = [('20270101_070000', '1 Januari 2027 pukul 07:00'), ('20260615_130000', '15 Juni 2026 pukul 13:00'), ('20270715_230000', '15 Juli 2027 pukul 23:00')]
assert all(x['status'] == 'PASS' for x in sl + jr + sk) and not any(x['fail'] for x in lb)
for k, _ in lain: assert all(x['status'] == 'PASS' for x in J(f'cutoffmap_jr_{k}.json')) and not any(x['fail'] for x in J(f'cutoffmap_label_{k}.json'))

HASIL = [
 ['ZPP_RE', 'Kode Shift + Group di label recycle', '22:34 → -A', '22:59 → IIIA\n23:00 → IC', 'Sesuai'],
 ['ZPP011', 'Shift dan Group jumbo roll', '15:18 → Shift 2', '07:00 → Shift 2\n15:00 → Shift 3\n23:14 → Shift 1', 'Sesuai'],
 ['ZEPP011', 'Shift dan Group jumbo roll TTE', '03:03 → Shift 1', '15:15 → Shift 3', 'Sesuai'],
 ['ZPP016N\nZPP016A\nZPP016NN', 'Qty dan Roll per Shift di rekap slitting', '15:10 → Shift 2\n23:59 → Shift 3', '15:26 → Shift 3\n23:20 → Shift 1', 'Sesuai'],
 ['ZEPP016N', 'Qty dan Roll per Shift di rekap slitting TTE', '00:16 → Shift 1\n15:18 → Shift 2', '15:15 → Shift 3\n23:52 → Shift 1', 'Sesuai'],
 ['ZPP060\n(+ varian line)', 'Kolom Group', '15:19 → Group A', '23:15 → Group A', 'Sesuai'],
 ['ZPP060N1', 'Data tampil normal (layar ini tidak punya kolom Group)', 'Tampil normal', 'Tampil normal', 'Sesuai'],
 ['ZTPP_RE\nZTPP011\nZTPP060\nZTPP060_AGS', 'Shift/Group yang dikirim ke OLAP dan AGS', 'Perhitungan sesuai', 'Perhitungan sesuai', 'Belum diuji'],
]
CUT = [['Tempat mengatur', 'ZMAP_TYPE, satu baris untuk semua program shift: Program ZTMAP_SHIFT, Type SHIFT, Option CUTOFF, Value 1.'],
 ['Isi', 'Text 1 = tanggal (YYYYMMDD), Text 2 = jam (HHMMSS). Contoh: 20261231 dan 230000.'],
 ['Kalau lupa diisi atau salah format', 'Program memakai 31 Desember 2026 pukul 23:00, tanpa pesan peringatan.'],
 ['Hasil uji', 'Tanggal diubah ke 1 Januari 2025, lalu data yang sama langsung mengikuti jadwal baru. Setelah dikembalikan, hasilnya kembali seperti semula.']]
CATAT = [
 ['Mapping harus diisi di setiap sistem', 'Isi cut off (ZMAP_TYPE), jam shift (ZTMAP_SHIFT), dan jadwal Group (ZGROUP) tidak ikut transport. Ketiganya harus diisi langsung di QA dan PRD sebelum go-live.'],
 ['Waktu cut off belum final', 'Sementara 31 Desember 2026 pukul 23:00. Kalau berubah, cukup ubah baris mapping. Program tidak perlu diubah.'],
 ['Pengiriman ke OLAP dan AGS belum dijalankan', 'Yang sudah diperiksa hanya perhitungan Shift dan Group-nya. Pengiriman datanya perlu diuji tersendiri.'],
 ['Huruf Group di Sandbox', 'Jadwal Group di Sandbox adalah data uji dan sebagian berbeda dari Kalender Shift 2027 revisi. Untuk huruf Group yang sebenarnya, pakai jadwal di DEV.'],
 ['ZPP060: satu PO hanya menampilkan satu Group', 'Group diambil dari satu konfirmasi PO, bukan per jumbo roll. Ini cara kerja program sejak sebelum perubahan shift dan tidak diubah.'],
 ['Label recycle sore dengan jadwal lama', 'Setelah pukul 15:30 label tetap tercetak "-" diikuti Group (contoh: -A). Ini perilaku lama yang sengaja tidak diubah. Mulai jadwal baru, label sore tercetak III.'],
]
KES = ('Program sekarang membaca waktu cut off dari mapping, dan hasil di Sandbox sesuai di semua T-code yang diuji lewat layar. '
       'Transaksi sebelum cut off tetap memakai jadwal lama, dan transaksi mulai cut off memakai jadwal baru. '
       'Yang belum diuji adalah pengiriman data ke OLAP dan AGS.')

def ringkasan(ws, links):
    W = 11; N = 12; ws.column_dimensions['A'].width = 2
    for k in range(2, 2+N): ws.column_dimensions[L(k)].width = W
    title(ws, 'Hasil Uji Perubahan Jam Shift Produksi Januari 2027', 'Untuk SAP PP. Diuji 23 Desember 2026 di SAP Sandbox client 130.', back=False)
    r = 4; cells(ws, r, [N], [KES], fill=C_OK, bold=True, h=autoh([N], [KES], W) + 6); r += 2
    r = sec(ws, r, 'Jam shift', N); r = table(ws, r, [2, 4, 6], ['Shift', 'Jadwal lama', 'Jadwal baru'], JADWAL, W)
    r = sec(ws, r, 'Waktu cut off sekarang diatur lewat mapping', N); r = table(ws, r, [4, 8], ['Hal', 'Penjelasan'], CUT, W)
    c = ws.cell(r-2, 2); c.hyperlink = "#'Cut Off dari Mapping'!A1"; c.font = Font(name='Calibri', color='0563C1', underline='single'); c.alignment = mid
    r = sec(ws, r, 'Hasil per T-code', N); s = [2, 3, 2, 3, 2]; r0 = r + 1
    r = table(ws, r, s, ['T-code', 'Yang diperiksa', 'Jadwal lama', 'Jadwal baru', 'Status'], HASIL, W, stat=4)
    for i, x in enumerate(links):
        c = ws.cell(r0+i, 2); c.hyperlink = f"#'{x}'!A1"; c.font = Font(name='Calibri', color='0563C1', underline='single'); c.alignment = mid
    r = sec(ws, r, 'Yang perlu diketahui', N); table(ws, r, [4, 8], ['Hal', 'Penjelasan'], CATAT, W)

HD2 = ['No', 'Jadwal', 'Data yang diuji', 'Seharusnya', 'Hasil di layar', 'Status']
def ts(wb, name, sub, how, cases, pairs, note=None, **k):
    k.setdefault('sub2', 'Cut off di mapping: 31 Desember 2026 pukul 23:00. Kiri = data sebelum cut off, kanan = data sesudah cut off.')
    return tsheet(wb, name, sub, how, cases, pairs, note, hd=k.pop('hd', HD2), nil=('Jadwal lama: tidak ada contoh', 'Jadwal baru: tidak ada contoh'), **k)
def slit(ev, n, dcrop, dbox, marks, rows, sh=220): return vs(sel(ev, n+'_sel', sh), piece(ev, n+'_detail', dcrop, dbox, 'Kolom Entry Time'), qty(ev, n, marks, rows))
G = 'GR Time dan Group'
def main():
    wb = Workbook(); ws = wb.active; ws.title = 'Ringkasan'
    ringkasan(ws, ['ZPP_RE', 'ZPP011', 'ZEPP011', 'ZPP016N', 'ZEPP016N', 'ZPP060', 'ZPP060N1', 'Kirim ke OLAP dan AGS']); page(ws, land=False, one=True)
    A, N = 'Lama', 'Baru'; T1, T2 = 'Cut off 31.12.2026 23:00', 'Cut off 01.01.2025 23:00'
    # cut off dari mapping
    zm = lambda n: piece(S, n, (490, 430, 1440, 530), [(701, 506, 942, 528)], 'ZMAP_TYPE: Text 1 = tanggal, Text 2 = jam')
    rj = lambda ev: piece(ev, 'ZPP011_before_shift', (0, 285, 1000, 372), [(643, 334, 868, 354)], JH)
    q = lambda ev, n, m, r: qty(ev, n, m, r)
    ts(wb, 'Cut Off dari Mapping', 'Data yang sama, cut off berbeda', 'Data yang sama dijalankan dua kali. Yang diubah hanya tanggal di mapping ZMAP_TYPE, sedangkan program tidak diubah. Setelah uji, mapping dikembalikan ke 31 Desember 2026 pukul 23:00.',
     [['ZPP_RE', '25.09.2026 22:34:46, GR 5000068727', '-A', 'IIIA', 'Sesuai'],
      ['ZPP011', '13.07.2025 selesai 15:18:55 (PO 100000066495)', 'Shift 2 / A', 'Shift 3 / A', 'Sesuai'],
      ['ZEPP011', '01.11.2025 selesai 03:03:05 dan 02:52:49', 'Shift 1 / A', 'Shift 1 / A (jam ini sama di kedua jadwal)', 'Sesuai'],
      ['ZPP016N', '26.03.2025 jam 15:10:30 (2 roll)', 'Shift 2: 0,720 kg', 'Shift 3: 0,720 kg', 'Sesuai'],
      ['ZPP016N', '07.04.2025 jam 23:59:50 (2 roll)', 'Shift 3: 72,800 kg', 'Shift 1: 72,800 kg', 'Sesuai'],
      ['ZEPP016N', '04.11.2025 jam 15:18–15:20 (40 roll)', 'Shift 2: 12.768,000 kg', 'Shift 3: 12.768,000 kg', 'Sesuai'],
      ['ZEPP016N', '04.11.2025 jam 00:16:21 (12 roll)', 'Shift 1: 1.077,720 kg', 'Shift 1: 1.077,720 kg (jam ini sama di kedua jadwal)', 'Sesuai'],
      ['ZPP060', '13.07.2025 line 5, PO 100000066495', 'A', 'A (Group di jam ini sama)', 'Sesuai']],
     [('Isi mapping', (T1, zm('ZMAP_awal')), (T2, zm('ZMAP_maju'))),
      ('ZPP_RE, 25.09.2026 pukul 22:34:46', ('Label tercetak -A', lab(S, 'ZPP_RE_before_label', 'GR 5000068727 (22:34)')), ('Label tercetak IIIA', lab(M, 'ZPP_RE_before_label', 'GR 5000068727 (22:34)'))),
      ('ZPP011, 13.07.2025 selesai 15:18:55', ('Shift 2', rj(S)), ('Shift 3', rj(M))),
      ('ZPP016N, 26.03.2025 pukul 15:10:30', ('Shift 2', q(S, 'ZPP016N_before2', [(0, 2)], 1)), ('Shift 3', q(M, 'ZPP016N_before2', [(0, 3)], 1))),
      ('ZPP016N, 07.04.2025 pukul 23:59:50', ('Shift 3', q(S, 'ZPP016N_before', [(0, 3)], 1)), ('Shift 1', q(M, 'ZPP016N_before', [(0, 1)], 1))),
      ('ZEPP016N, 04.11.2025 pukul 15:18 (baris 1) dan 00:16 (baris 2)', ('Baris 1 di Shift 2', q(S, 'ZEPP016N_before', [(0, 2), (1, 1)], 2)), ('Baris 1 di Shift 3', q(M, 'ZEPP016N_before', [(0, 3), (1, 1)], 2)))],
     sub2='Kiri = cut off 31 Desember 2026 pukul 23:00. Kanan = cut off dimajukan ke 1 Januari 2025 pukul 23:00.', hd=['No', 'T-code', 'Data yang diuji', T1, T2, 'Status'])
    ts(wb, 'ZPP_RE', 'Label recycle', 'Kode pada label = angka romawi Shift diikuti huruf Group. Keduanya mengikuti jam pencatatan penerimaan barang (GR).',
     [[A, '25.09.2026 22:34:46, GR 5000068727', '-A (perilaku jadwal lama)', '-A', 'Sesuai'],
      [N, '29.04.2027 22:59:26, GR 5000070048', 'IIIA (Shift III, Group A)', 'IIIA', 'Sesuai'],
      [N, '29.04.2027 23:00:14, GR 5000070049', 'IC (Shift I, Group C)', 'IC', 'Sesuai']],
     [('Daftar penerimaan recycle (Report Table Log)',
       ('25.09.2026: jam 22:34:46', vs(sel(S, 'ZPP_RE_before_sel', 300), piece(S, 'ZPP_RE_before_list', (0, 155, 940, 218), [(352, 177, 420, 197)], 'Jam penerimaan'))),
       ('29.04.2027: jam 22:59:26 dan 23:00:14', vs(sel(S, 'ZPP_RE_after_sel', 300), piece(S, 'ZPP_RE_after_list', (0, 155, 940, 218), [(352, 178, 420, 217)], 'Jam penerimaan')))),
      ('Label di layar pratinjau (tidak dicetak)', ('22:34 → -A', lab(S, 'ZPP_RE_before_label', 'GR 5000068727 (22:34)')),
       ('22:59 → IIIA, 23:00 → IC', hs(lab(S, 'ZPP_RE_after_label_2259', 'GR 5000070048 (22:59)'), lab(S, 'ZPP_RE_after_label2', 'GR 5000070049 (23:00)'))))],
     'Jadwal lama: setelah pukul 15:30 nomor shift tercetak "-". Ini perilaku lama yang sengaja tidak diubah.')
    ts(wb, 'ZPP011', 'Laporan jumbo roll harian', 'Shift dan Group mengikuti jam selesai konfirmasi (kolom Finish Time).',
     [[A, '13.07.2025 selesai 15:18:55 (PO 100000066495)', 'Shift 2 / A', 'Shift 2 / A', 'Sesuai'],
      [N, '24.07.2029 selesai 07:00:00 (PO 100000069412)', 'Shift 2 / A', 'Shift 2 / A', 'Sesuai'],
      [N, '04.03.2028 selesai 15:00:00 (PO 100000067155)', 'Shift 3 / C', 'Shift 3 / C', 'Sesuai'],
      [N, '21.02.2027 selesai 23:14:58–23:48:48 (PO 100000067392)', 'Shift 1 / A', 'Shift 1 / A', 'Sesuai']],
     [('Pergantian Shift II ke Shift III', ('13.07.2025: 15:18:55 masih Shift 2', jrs2(S, 'ZPP011_before', (0, 285, 1000, 372), (643, 334, 868, 354))),
       ('04.03.2028: 15:00:00 sudah Shift 3', jrs2(S, 'ZPP011_batas15', (0, 285, 1000, 500), (634, 441, 868, 460)))),
      ('Pergantian Shift I ke Shift II', None, ('24.07.2029: 07:00:00 sudah Shift 2', jrs2(S, 'ZPP011_batas07', (0, 285, 1000, 385), (634, 351, 868, 370)))),
      ('Malam', None, ('21.02.2027: 23:14–23:48 → Shift 1', jrs2(S, 'ZPP011_after', (0, 285, 1000, 442), (643, 332, 868, 440))))])
    ts(wb, 'ZEPP011', 'Laporan jumbo roll harian TTE', 'Shift dan Group mengikuti jam selesai konfirmasi (kolom Finish Time).',
     [[A, '01.11.2025 selesai 03:03:05 dan 02:52:49', 'Shift 1 / A', 'Shift 1 / A', 'Sesuai'], [N, '05.01.2028 selesai 15:15:13 (PO 100000068392)', 'Shift 3 / C', 'Shift 3 / C', 'Sesuai']],
     [('Finish Time, Group, dan Shift', ('01.11.2025: 03:03 dan 02:52 → Shift 1', jrs2(S, 'ZEPP011_before', (0, 285, 1000, 430), (570, 334, 798, 424))),
       ('05.01.2028: 15:15:13 → Shift 3', jrs2(S, 'ZEPP011_after', (0, 285, 1000, 362), (570, 325, 798, 360))))])
    c1 = (0, 155, 620, 198); b1 = [(31, 177, 97, 197)]; c2 = (0, 155, 620, 218); b2 = [(31, 177, 97, 217)]
    ts(wb, 'ZPP016N', 'Rekap slitting harian (juga ZPP016A dan ZPP016NN)', 'Shift mengikuti jam pencatatan roll (Entry Time). Hasil per shift dilihat dari tombol Global by Shift.',
     [[A, 'ZPP016N 26.03.2025 jam 15:10:30', 'Shift 2: 0,720 kg / 2 roll', 'Shift 2: 0,720 kg / 2 roll', 'Sesuai'],
      [A, 'ZPP016N 07.04.2025 jam 23:59:50', 'Shift 3: 72,800 kg / 2 roll', 'Shift 3: 72,800 kg / 2 roll', 'Sesuai'],
      [N, 'ZPP016N 12.10.2027 jam 15:26:15', 'Shift 3: 72,800 kg / 1 roll', 'Shift 3: 72,800 kg / 1 roll', 'Sesuai'],
      [N, 'ZPP016N, ZPP016A, ZPP016NN 05.02.2027 jam 23:20:06', 'Shift 1: 1.478,400 kg / 1 roll', 'Shift 1: 1.478,400 kg / 1 roll', 'Sesuai']],
     [('Pergantian Shift II ke Shift III', ('26.03.2025: 15:10 → Shift 2', slit(S, 'ZPP016N_before2', c2, b2, [(0, 2)], 1)), ('12.10.2027: 15:26 → Shift 3', slit(S, 'ZPP016N_after2', c1, b1, [(0, 3)], 1))),
      ('Malam', ('07.04.2025: 23:59 → Shift 3', slit(S, 'ZPP016N_before', c2, b2, [(0, 3)], 1)), ('05.02.2027: 23:20 → Shift 1', slit(S, 'ZPP016N_after', c1, b1, [(0, 1)], 1))),
      ('ZPP016A dan ZPP016NN (program sama)', None, ('05.02.2027: 23:20 → Shift 1 (atas ZPP016A, bawah ZPP016NN)', vs(qty(S, 'ZPP016A_after', [(0, 1)], 1), qty(S, 'ZPP016NN_after', [(0, 1)], 1))))])
    ts(wb, 'ZEPP016N', 'Rekap slitting harian TTE', 'Shift mengikuti jam pencatatan roll (Entry Time). Hasil per shift dilihat dari tombol Global by Shift.',
     [[A, '04.11.2025 jam 15:18–15:20 (40 roll)', 'Shift 2: 12.768,000 kg / 40 roll', 'Shift 2: 12.768,000 kg / 40 roll', 'Sesuai'],
      [A, '04.11.2025 jam 00:16:21 (12 roll)', 'Shift 1: 1.077,720 kg / 12 roll', 'Shift 1: 1.077,720 kg / 12 roll', 'Sesuai'],
      [N, '04.10.2027 jam 15:15:15 (3 roll)', 'Shift 3', 'Shift 3: 59,140 + 61,820 + 40,320 kg', 'Sesuai'],
      [N, '05.07.2027 jam 23:52:27 (2 roll)', 'Shift 1', 'Shift 1: 8,850 kg / 1 roll per baris', 'Sesuai']],
     [('Pergantian Shift II ke Shift III', ('04.11.2025: 15:18 → Shift 2, 00:16 → Shift 1', slit(S, 'ZEPP016N_before', (0, 155, 900, 480), [(31, 177, 101, 477)], [(0, 2), (1, 1)], 2)),
       ('04.10.2027: 15:15 → Shift 3', slit(S, 'ZEPP016N_after3', (0, 155, 605, 238), [(31, 177, 101, 237)], [(0, 3), (1, 3), (2, 3)], 3))),
      ('Malam', None, ('05.07.2027: 23:52 → Shift 1', slit(S, 'ZEPP016N_after', (0, 155, 605, 218), [(31, 177, 101, 217)], [(0, 1), (1, 1)], 2)))])
    g = lambda n, y, y2: vs(sel(S, n+'_sel', 200), piece(S, n+'_list', (0, 215, 760, y), [(532, 262, 620, y2), (708, 262, 756, y2)], G))
    ts(wb, 'ZPP060', 'Perubahan pemakaian bahan baku (GI)', 'Kolom Group mengikuti jam selesai konfirmasi PO. Uji hanya menampilkan data, tanpa Upload, Save, atau GI. Varian per line memakai program yang sama, jadi diuji lewat ZPP060.',
     [[A, '13.07.2025 line 5, PO 100000066495', 'A', 'A', 'Sesuai'], [N, '21.02.2027 line E, PO 100000067392', 'A', 'A (6 baris)', 'Sesuai'], [N, '29.10.2028 line P', 'C', 'C', 'Sesuai']],
     [('Kolom Group', ('13.07.2025, PO 100000066495 → A', g('ZPP060_before', 345, 282)), ('21.02.2027, PO 100000067392 → A', g('ZPP060_after', 700, 700))),
      ('Line P', None, ('29.10.2028 line P → C', g('ZPP060_lineP_after', 330, 282)))])
    ts(wb, 'ZPP060N1', 'Perubahan pemakaian bahan baku (BC)', 'Layar ini tidak menampilkan kolom Group. Yang diperiksa adalah data tetap tampil normal.',
     [[A, '13.07.2025, PO 100000066495', 'Tampil normal', 'Tampil normal, 1 jumbo roll', 'Sesuai'], [N, '21.02.2027, PO 100000067392', 'Tampil normal', 'Tampil normal, 6 jumbo roll', 'Sesuai']],
     [('Layar hasil', ('13.07.2025', vs(sel(S, 'ZPP060N1_before_sel', 150), piece(S, 'ZPP060N1_before_list', (0, 215, 1130, 350), (), 'Data tampil'))),
       ('21.02.2027', vs(sel(S, 'ZPP060N1_after_sel', 150), piece(S, 'ZPP060N1_after_list', (0, 215, 1130, 700), (), 'Data tampil'))))])
    ws = wb.create_sheet('Kirim ke OLAP dan AGS'); ws.column_dimensions['A'].width = 2
    for k in range(2, 2+NC): ws.column_dimensions[L(k)].width = CW
    title(ws, 'Kirim ke OLAP dan AGS', 'T-code ini mengirim data ke sistem lain, jadi hanya dibuka sampai layar seleksi dan tidak dijalankan.')
    r = table(ws, 5, [3, 7, 4, 4, 3], ['T-code', 'Kegunaan', 'Layar Sandbox', 'Perhitungan Shift/Group', 'Pengiriman'],
      [[a, b, 'Terbuka normal', 'Sesuai', 'Belum diuji'] for a, b in (('ZTPP_RE', 'Data recycle ke OLAP'), ('ZTPP011', 'Laporan jumbo roll ke OLAP'), ('ZTPP060', 'Pemakaian bahan baku ke OLAP'), ('ZTPP060_AGS', 'Pemakaian bahan baku ke AGS'))], CW, stat=4)
    for i, n in enumerate(('ZTPP_RE', 'ZTPP011', 'ZTPP060', 'ZTPP060_AGS')):
        im = piece(S, n+'_open', (0, 85, 1000, 330), (), n); im = im.resize((740, im.height*740//1000), PI.LANCZOS); p = AN/f'{n}.png'; im.save(p); ws.add_image(XI(str(p)), f'{"BL"[i%2]}{r + i//2*12}')
    page(ws)
    # jam batas
    ws = wb.create_sheet('Jam Batas di Sandbox'); ws.column_dimensions['A'].width = 2
    for k in range(2, 14): ws.column_dimensions[L(k)].width = 11
    title(ws, 'Jam batas jadwal baru di Sandbox', 'Program dijalankan langsung dengan tanggal dan jam tertentu, tanpa membuat transaksi.')
    ROM = {'I': 'Shift I', 'II': 'Shift II', 'III': 'Shift III', '-': '- (jadwal lama)'}; rows = []; ZG = {}
    for d, a, b, x in J('sbx_zgroup_batas_20261223.json'): ZG.setdefault(d, []).append((a, b, x))
    for ln in (O/'sbx_jam_batas_20261223.txt').read_text().splitlines():
        k, s, x, x2 = [z.strip() for z in ln.split('|')]; d, h = k.split(); y = d[4:]+d[2:4]+d[:2]; assert x == x2
        ex = '- (jadwal lama)' if (y, h) == ('20261231', '225959') else 'Shift I' if h < '070000' or h >= '230000' else 'Shift II' if h < '150000' else 'Shift III'
        assert ROM[s] == ex and x == next(z[2] for z in ZG[y] if z[0] <= h and (h < z[1] or z[1] == '000000'))
        rows.append([f'{d[:2]}.{d[2:4]}.{d[4:]}', f'{h[:2]}:{h[2:4]}:{h[4:]}', ex, ROM[s], x, 'Sesuai'])
    r = table(ws, 5, [2]*6, ['Tanggal', 'Jam', 'Shift seharusnya', 'Shift di Sandbox', 'Group di Sandbox', 'Status'], rows, 11, stat=5)
    r = sec(ws, r, 'Cakupan pemeriksaan otomatis', 12); tt = f'{len(lb)*1452:,}'.replace(',', '.')
    table(ws, r, [5, 5, 2], ['Bagian', 'Cakupan', 'Status'], [
      ['Label dan Group (6 program)', f'{tt} titik waktu pada 6 tanggal', 'Sesuai'], ['Rekap slitting (2 program)', f'{len(sl)} skenario, termasuk setiap detik dalam satu hari', 'Sesuai'],
      ['Laporan jumbo roll (3 program)', f'{len(jr)} pemeriksaan data konfirmasi', 'Sesuai'],
      ['Isi mapping cut off (11 program)', f'{len(set(x["skenario"] for x in sk))} variasi: tanggal maju dan mundur, baris tidak ada, ditandai hapus, atau salah format ({len(sk)} pemeriksaan)', 'Sesuai'],
      *[[f'Cut off {t}', f'Label dan Group {tt} titik waktu, jumbo roll {len(jr)} pemeriksaan', 'Sesuai'] for _, t in lain]], 11, stat=2)
    page(ws)
    ws = wb.create_sheet('Tabel Jadwal di Sandbox'); ws.column_dimensions['A'].width = 2
    for k in range(2, 23): ws.column_dimensions[L(k)].width = CW
    title(ws, 'Tabel jadwal di Sandbox', 'Dibaca 23 Desember 2026.')
    for a, x in (('B5', 'Jam shift (ZTMAP_SHIFT)'), ('K5', 'Jadwal Group (ZGROUP) 31.12.2026–03.01.2027'), ('B18', 'Waktu cut off (ZMAP_TYPE)')): ws[a] = x; ws[a].font = Font(name='Calibri', bold=True, color=NAVY)
    for n, a, crop in (('DATA_ZTMAP_SHIFT', 'B7', (0, 150, 640, 320)), ('DATA_ZGROUP_2027', 'K7', (0, 150, 760, 560)), ('ZMAP_kembali', 'B20', (490, 430, 1130, 530))):
        im = piece(S, n, crop); p = AN/f'{n}.png'; im.save(p); ws.add_image(XI(str(p)), a)
    page(ws)
    p = O/'Hasil_Uji_Shift_Produksi_Jan2027_Sandbox.xlsx'; wb.save(p); print(p, wb.sheetnames)
main()
