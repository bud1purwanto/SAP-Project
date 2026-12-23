"""Perbandingan before/after di DEV: data yang sama dengan tiga isi cut off di ZMAP_TYPE (23.12.2026)."""
import build_laporan_dev_pp as B
from build_laporan_dev_pp import *
R = O/'gui_121_dev_cutoff_20261223'; AN = R/'_annot'; AN.mkdir(exist_ok=True)
SET = [('c1231', '31.12.2026 23:00'), ('c1130', '30.11.2026 23:00'), ('c0930', '30.09.2026 23:00')]
W, SP2 = 11, [2, 4, 3, 3, 3, 2]; NN = sum(SP2)
HDC = ['T-code', 'Data yang diuji'] + [f'Cut off {t}' for _, t in SET] + ['Status']
OK = 'Sesuai'
# (T-code, data, hasil per setelan, jadwal per setelan: L=lama B=baru)
K = {
 'ZPP_RE': [('08.10.2026 15:29:18, GR 5000077369', ['II', 'II', 'III'], 'LLB'), ('18.12.2026 13:39:07, GR 5000078000', ['IID']*3, 'LBB'), ('18.12.2026 22:32:11, GR 5000078029', ['-B', 'IIIB', 'IIIB'], 'LBB')],
 'ZPP011': [('12.10.2026 selesai 15:14:06, PO 100000073422', ['Shift 2', 'Shift 2', 'Shift 3'], 'LLB'), ('09.12.2026 selesai 15:00:00, PO 100000073688', ['Shift 2 / C', 'Shift 3 / D', 'Shift 3 / D'], 'LBB'), ('09.12.2026 selesai 15:00:50, PO 100000073688', ['Shift 2 / D', 'Shift 3 / D', 'Shift 3 / D'], 'LBB')],
 'ZEPP011': [('27.11.2026 selesai 15:34:04 dan 15:36:56', ['Shift 3']*3, 'LLB'), ('01.12.2026 selesai 15:03:40, PO 100000073665', ['Shift 2 / B', 'Shift 3 / B', 'Shift 3 / B'], 'LBB')],
 'ZPP016N': [('12.11.2026 jam 23:29:57, material SRAH5I (4 roll)', ['Shift 3', 'Shift 3', 'Shift 1'], 'LLB'), ('23.11.2026 jam 15:24–15:25, material SRAANI (3 roll, 642,750 kg)', ['Shift 2', 'Shift 2', 'Shift 3'], 'LLB')],
 'ZEPP016N': [('16.11.2026 grade 1 lebar 500: 9 roll jam 15:01–15:07', ['Shift 2', 'Shift 2', 'Shift 3'], 'LLB'), ('16.11.2026 grade 1 lebar 500: 3 roll jam 14:58:58', ['Shift 2']*3, 'LLB'), ('07.12.2026 jam 15:07–15:24 (15 roll)', ['Shift 2', 'Shift 3', 'Shift 3'], 'LBB')],
 'ZPP060': [('12.10.2026 line 4, PO 100000073422', ['4 (kode line)']*3, 'LLB'), ('09.12.2026 line 4, PO 100000073688', ['4 (kode line)', 'Group D', 'Group D'], 'LBB')],
 'ZPP060N1': [('09.12.2026, PO 100000073688', ['Tampil normal']*3, 'LBB')],
}
KES = ('Mengubah tanggal cut off di mapping langsung mengubah hasil di layar tanpa mengubah program. Dengan cut off 30 November 2026 pukul 23:00, '
       'data Oktober–November tetap memakai jadwal lama dan data Desember memakai jadwal baru.')
CAT = [
 ['Isi mapping di DEV sekarang', 'Setelah uji ini, cut off DEV diisi 24 Desember 2026 pukul 07:00 untuk simulasi go-live, mengikuti usulan Pak Dhamma (1 Januari 2027 pukul 07:00): 23 Desember dianggap 31 Desember 2026, dan 24 Desember dianggap 1 Januari 2027. ZGROUP tanggal 1–23 Desember juga dikembalikan ke jam lama, jadi Group di tanggal itu bisa berbeda dari screenshot.'],
 ['Cut off PRD belum ditetapkan', 'Usulan Pak Dhamma: 1 Januari 2027 pukul 07:00. Mapping PRD diisi setelah tanggal pastinya dikonfirmasi. Baris mapping ini tidak ikut transport, jadi diisi langsung di QA dan PRD.'],
 ['Group kosong di data Oktober–November', 'Jadwal Group (ZGROUP) DEV untuk bulan itu belum diisi, jadi label hanya menampilkan angka Shift dan ZPP060 menampilkan kode line. Saat uji ini, jadwal Group Desember sudah memakai batas jam baru.'],
 ['ZPP060 dengan cut off 31.12.2026', 'Satu PO memakai satu jam konfirmasi. Untuk PO 100000073688 jamnya tepat 15:00:00. Jadwal lama tidak mengenali jam yang persis di batas, sehingga yang tampil kode line. Jadwal baru sudah mengenalinya.'],
 ['Label recycle "-B"', 'Pada jadwal lama, label setelah pukul 15:30 tercetak "-" diikuti Group. Ini perilaku lama yang sengaja tidak diubah.'],
 ['OLAP dan AGS', 'Pengiriman data ke OLAP dan AGS tidak dijalankan dalam uji ini.'],
]
def warna(ws, r, j):
    for k, x in enumerate(j):
        c0 = 2 + SP2[0] + SP2[1] + k*3
        for c in range(c0, c0+3): ws.cell(r, c).fill = PatternFill('solid', fgColor=C_OLD if x == 'L' else C_NEW)
def tabel(ws, r, names, link=False):
    r0 = r; rows = [(n, *x) for n in names for x in K[n]]
    end = table(ws, r, SP2, HDC, [[n, d, *h, OK] for n, d, h, _ in rows], W, stat=5)
    for i, (n, _, _, j) in enumerate(rows):
        warna(ws, r0+1+i, j)
        if link: c = ws.cell(r0+1+i, 2); c.hyperlink = f"#'{n}'!A1"; c.font = Font(name='Calibri', color='0563C1', underline='single')
    return end
def lebar(ws):
    ws.column_dimensions['A'].width = 2
    for k in range(2, 2+NN): ws.column_dimensions[L(k)].width = W
def taruh(ws, r, im, name, mx=1330):
    if im.width > mx: im = im.resize((mx, im.height*mx//im.width), PI.LANCZOS)
    p = AN/f'{name}.png'; im.save(p); ws.add_image(XI(str(p)), f'B{r}'); return r + im.height//20 + 2
def sheet(wb, n, sub, how, cases):
    ws = wb.create_sheet(n); lebar(ws)
    title(ws, f'{n} | {sub}', 'Data yang sama ditampilkan tiga kali. Yang diubah hanya tanggal cut off di mapping. Oranye = jadwal lama, hijau = jadwal baru.')
    cells(ws, 5, [NN], [how], h=autoh([NN], [how], W)); r = tabel(ws, 7, [n])
    for i, (tt, j, f, side) in enumerate(cases):
        r = sec(ws, r, tt[0], NN)
        if side:
            taruh_y = r
            cells(ws, r, [6, 6, 5], [f'Cut off {t} → {h}' for (_, t), h in zip(SET, tt[1])], bold=True, h=22)
            for c0, m, x in ((2, 6, j[0]), (8, 6, j[1]), (14, 5, j[2])):
                for c in range(c0, c0+m): ws.cell(r, c).fill = PatternFill('solid', fgColor=C_OLD if x == 'L' else C_NEW)
            r += 1; ws.row_dimensions[r].height = 8; r += 1; e = r
            for k, ((d, _), c0) in enumerate(zip(SET, 'BHN')):
                im = f(R/d); p = AN/f'{n}_{i}{k}.png'; im.save(p); ws.add_image(XI(str(p)), f'{c0}{r}'); e = max(e, r + im.height//20 + 2)
            r = e; continue
        for k, ((d, t), h, x) in enumerate(zip(SET, tt[1], j)):
            cells(ws, r, [NN], [f'Cut off {t} → {h}'], bold=True, fill=C_OLD if x == 'L' else C_NEW, h=20); r += 1; ws.row_dimensions[r].height = 6; r += 1
            r = taruh(ws, r, f(R/d), f'{n}_{i}{k}')
    page(ws); return ws
def head_row(ev, n, top, y1, y2, box, w=1000):
    """Kepala kolom + baris yang dituju saja, supaya tiga hasil muat berdekatan"""
    return vs(piece(ev, n, (0, top, w, top+38)), piece(ev, n, (0, y1, w, y2), [box]), gap=0)
def main():
    wb = Workbook(); ws = wb.active; ws.title = 'Ringkasan'; lebar(ws)
    title(ws, 'Perbandingan Before dan After Perubahan Jam Shift di DEV', 'Untuk SAP PP. Diuji 23 Desember 2026 di SAP DEV client 130. Data yang sama diuji dengan tiga tanggal cut off.', back=False)
    cells(ws, 4, [NN], [KES], fill=C_OK, bold=True, h=autoh([NN], [KES], W) + 6)
    r = sec(ws, 6, 'Jam shift', NN); r = table(ws, r, [3, 6, 8], ['Shift', 'Before (sebelum cut off)', 'After (mulai cut off)'], JADWAL, W)
    for k in range(r-4, r-1):
        for c in range(5, 11): ws.cell(k, c).fill = PatternFill('solid', fgColor=C_OLD)
        for c in range(11, 19): ws.cell(k, c).fill = PatternFill('solid', fgColor=C_NEW)
    r = sec(ws, r, 'Hasil di layar untuk data yang sama (oranye = jadwal lama, hijau = jadwal baru)', NN); r = tabel(ws, r, list(K), True)
    r = sec(ws, r, 'Yang perlu diketahui', NN); table(ws, r, [5, 12], ['Hal', 'Penjelasan'], CAT, W); page(ws, one=True)

    ws = wb.create_sheet('Isi Mapping'); lebar(ws); title(ws, 'Isi Mapping | ZMAP_TYPE di DEV', 'TEXT1 = tanggal cut off (tahun, bulan, tanggal). TEXT2 = jam cut off, di ketiga uji 23:00:00.')
    r = table(ws, 5, [3, 14], ['Kolom', 'Isi'], [['PROG', 'ZTMAP_SHIFT'], ['TYPE', 'SHIFT'], ['OPT', 'CUTOFF'], ['VALUE', '1'], ['TEXT1', 'Tanggal cut off, contoh 20261130 (30 November 2026)'], ['TEXT2', 'Jam cut off, contoh 230000 (pukul 23:00:00)']], W)
    for (d, t), x in zip(SET, ('Uji 1', 'Uji 2', 'Uji 3')):
        r = sec(ws, r, f'{x}: cut off {t}', NN); ws.row_dimensions[r].height = 6
        r = taruh(ws, r+1, piece(R/d, 'ZMAP', (0, 150, 1440, 280), [(1266, 240, 1424, 262)]), f'MAP_{d}')
    page(ws)

    c = lambda n, i: (K[n][i][0], K[n][i][1])
    sheet(wb, 'ZPP_RE', 'Label recycle', 'Kode pada label = angka romawi Shift diikuti huruf Group. Label hanya dibuka di pratinjau, tidak dicetak.',
      [(c('ZPP_RE', i), K['ZPP_RE'][i][2], (lambda ev, f=f, g=g: lab(ev, f, g)), True) for i, (f, g) in enumerate((('ZPP_RE_okt_label', 'GR 5000077369 (15:29)'), ('ZPP_RE_des_label1', 'GR 5000078000 (13:39)'), ('ZPP_RE_des_label2', 'GR 5000078029 (22:32)')))])
    sheet(wb, 'ZPP011', 'Laporan jumbo roll harian', 'Shift dan Group mengikuti jam selesai konfirmasi (kolom Finish Time).',
      [(c('ZPP011', 0), 'LLB', lambda ev: head_row(ev, 'ZPP011_okt_shift', 285, 748, 802, (634, 781, 860, 799)), False),
       (('09.12.2026 selesai 15:00:00 dan 15:00:50, PO 100000073688', ['Shift 2 / C dan Shift 2 / D'] + ['keduanya Shift 3 / D']*2), 'LBB', lambda ev: piece(ev, 'ZPP011_des_shift', (0, 285, 1000, 470), [(643, 422, 868, 459)]), False)])
    sheet(wb, 'ZEPP011', 'Laporan jumbo roll harian TTE', 'Shift dan Group mengikuti jam selesai konfirmasi (kolom Finish Time). Jam 15:34 dan 15:36 termasuk Shift 3 di kedua jadwal, jadi hasilnya memang tidak berubah.',
      [(c('ZEPP011', 0), 'LLB', lambda ev: piece(ev, 'ZEPP011_nov_shift', (0, 285, 1000, 450), [(570, 403, 798, 442)]), False),
       (c('ZEPP011', 1), 'LBB', lambda ev: piece(ev, 'ZEPP011_des_shift', (0, 285, 1000, 362), [(570, 334, 798, 352)]), False)])
    v = lambda n, m, rows: (lambda ev: qty(ev, n, m[ev.name], rows))
    sheet(wb, 'ZPP016N', 'Rekap slitting harian', 'Shift mengikuti jam pencatatan roll (Entry Time). Hasil per shift dilihat dari tombol Global by Shift. ZPP016A dan ZPP016NN memakai program yang sama.',
      [(c('ZPP016N', 0), 'LLB', v('ZPP016N_nov12', {'c1231': [(2, 3), (3, 3), (4, 3)], 'c1130': [(2, 3), (3, 3), (4, 3)], 'c0930': [(2, 1), (3, 1), (4, 1)]}, 5), False),
       (c('ZPP016N', 1), 'LLB', v('ZPP016N_nov23', {'c1231': [(1, 2)], 'c1130': [(1, 2)], 'c0930': [(1, 3)]}, 2), False)])
    sheet(wb, 'ZEPP016N', 'Rekap slitting harian TTE', 'Shift mengikuti jam pencatatan roll (Entry Time). Pada data 16.11.2026, 3 roll jam 14:58:58 tetap di Shift 2 dan hanya 9 roll setelah pukul 15:00 yang pindah ke Shift 3.',
      [(('16.11.2026 grade 1 lebar 500 (19 roll)', ['Shift 2: 12 roll, Shift 3: 7 roll']*2 + ['Shift 2: 3 roll, Shift 3: 16 roll']), 'LLB', v('ZEPP016N_nov', {k: [(14, 2), (14, 3)] for k, _ in SET}, 16), False),
       (('07.12.2026 (17 roll, jam 15:07–15:36)', ['Shift 2: 15 roll, Shift 3: 2 roll'] + ['semua di Shift 3']*2), 'LBB', v('ZEPP016N_des', {'c1231': [(i, 3 if i == 9 else 2) for i in range(12)], 'c1130': [(i, 3) for i in range(12)], 'c0930': [(i, 3) for i in range(12)]}, 12), False)])
    sheet(wb, 'ZPP060', 'Perubahan pemakaian bahan baku (GI)', 'Kolom Group mengikuti jam selesai konfirmasi PO. Uji hanya menampilkan data, tanpa Upload, Save, atau GI.',
      [(c('ZPP060', 0), 'LLB', lambda ev: piece(ev, 'ZPP060_okt_list', (0, 215, 760, 330), [(708, 262, 756, 282)]), False),
       (c('ZPP060', 1), 'LBB', lambda ev: piece(ev, 'ZPP060_des_list', (0, 215, 760, 610), [(708, 262, 756, 608)]), False)])
    sheet(wb, 'ZPP060N1', 'Perubahan pemakaian bahan baku (BC)', 'Layar ini tidak menampilkan kolom Group. Yang diperiksa adalah data tetap tampil normal.',
      [(c('ZPP060N1', 0), 'LBB', lambda ev: piece(ev, 'ZPP060N1_des_list', (0, 215, 1130, 420)), False)])
    p = O/'Perbandingan_Before_After_Cut_Off_DEV.xlsx'; wb.save(p); print(p, wb.sheetnames)
main()
