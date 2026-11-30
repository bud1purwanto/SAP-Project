# Matrix data berubah DO 6270 / 6273 / 6279 untuk cek manual (30 Nov 2026)
import sys
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter as L
OUT = sys.argv[1]
A = 'JR 20 sequence sebelumnya'; B = 'Override ZLOG_COA'; C = 'Hasil inspeksi baru diinput'
# (skenario, do, item, mat, mic, desk, low, up, lama, sekarang, dec, penyebab, sumber[], lot_tampil, lot_cek, penjelasan)
J70 = 'JR 4 AAB 086 022 dari 086 006 (lot 040000020851) + JR 4 AAB 086 003 dari Juli 076 009 (lot 040000020752)'
d70 = [('PAABTH00','Thickness',19.40,20.60,22.40,20.99,2,22.40,19.58),
       ('PAABTSMD','Tensile Strength MD',11,18,14.00,13.46,2,14.00,12.92),
       ('PAABTSTD','Tensile Strength TD',22,35,26.90,27.31,2,26.90,27.71),
       ('PAABELMD','Elongation MD',120,240,180,166,0,180,151),
       ('PAABELTD','Elongation TD',30,90,65,56,0,65,46),
       ('PAABSHMD','Shrinkage MD',3,5,4.65,4.49,2,4.65,4.33),
       ('PAABSHTD','Shrinkage TD',0,3,1.78,1.92,2,1.78,2.05),
       ('PAABHZ00','Haze',1,2,1.00,1.38,2,1.00,1.75),
       ('PAABG400','Gloss 45°',90,100,89,93,0,89,97),
       ('PAABFDNT','COF Untreated Side Dyn',0.3,0.5,0.450,0.358,3,0.450,0.265),
       ('PAABFDTR','COF Treated Side Dyn',0.3,0.6,0.562,0.467,3,0.562,0.371)]
rows = []
for m,ds,lo,up,ol,nw,dc,s1,s2 in d70:
    rows.append(('L-QM11 (join 2 input JR)','0085006270','10','SRAABI',m,ds,lo,up,ol,nw,dc,A,[s1,s2],'040000020867',J70,
      'Lama: JR 086 003 tidak punya hasil, jadi hanya JR 022 yang dihitung. Sekarang JR 086 003 mencari ke sequence sebelumnya lintas bulan, ketemu 4 AAB 076 009 (Juli). Nilai = rata-rata 2 JR (Sumber 1 = JR 022, Sumber 2 = JR 003).'))
rows.append(('ML-QM04 (outsource base film)','0085006279','20','SREC7I','PEC7FDCD','COF Corona Side Dyn',0.3,0.8,0.540,0.470,3,A,[0.540,0.540,0.400,0.400],'040000021127',
  'R EC7 116 001 (lot 040000021125); R EC7 116 002 (dari 001); V EC7 116 001 dan 002 dari Okt V EC7 106 001 (lot 040000021117)',
  'Lama: JR seri V (Nov) tanpa hasil dilewati, hanya 2 JR seri R yang dihitung. Sekarang JR seri V ambil V EC7 106 001 (Okt, COF 0.400). Nilai = rata-rata 4 JR (Sumber 1-2 = R 116 001/002, Sumber 3-4 = V 116 001/002). R EC7 106 001 tetap kosong (September tidak ada roll R EC7 096).'))
for m,ds,lo,up in [('SEC7MVTR','MVTR',0.05,0.15),('SEC7O2TR','O2TR',0.05,0.15)]:
    rows.append(('ML-QM04 (outsource base film)','0085006279','20','SREC7I',m,ds,lo,up,0.00,0.07,2,C,[0.07],'050000014339','Lot 050000014339 (hasil diinput TRST-AISYAH 05.11.2026)',
      'Screenshot lama diambil sebelum hasil barrier diinput. Bukan perubahan program. Baseline 0.07 disepakati user 11 Nov 2026. ZLOG_COA DO 6279 kosong.'))
Z = 'ZLOG_COA: VBELN 0085006273, SEQ 1, USNAM TRST-AISYAH, CPUDT 19.10.2026 16:14:52, KUNNR 1141100181'
d73 = [('10','SREWEI','PCGATSMD','Tensile Strength MD',18,26,27.00,25.50,2,'040000020693'),
       ('30','SRIA5I','PAKSTSMD','Tensile Strength MD',12,18,0.00,13.75,2,'040000020698'),
       ('30','SRIA5I','PAKSTSTD','Tensile Strength TD',25,32,0.00,27.50,2,'040000020698'),
       ('30','SRIA5I','PAKSELMD','Elongation MD',150,220,0,160,0,'040000020698'),
       ('30','SRIA5I','PAKSELTD','Elongation TD',50,80,0,70,0,'040000020698'),
       ('30','SRIA5I','SIA5STTH','Surface Tension Thermal Side',38,44,37,39,0,'050000014325'),
       ('30','SRIA5I','PIA5FDNE','COF Non Thermal Dyn',0.1,0.2,0.227,0.195,3,'040000020768')]
for it,mt,m,ds,lo,up,ol,nw,dc,lot in d73:
    rows.append(('QM19 (tambahan, di luar suite 23 DO)','0085006273',it,mt,m,ds,lo,up,ol,nw,dc,B,[nw],lot,Z+'; nilai asli di lot '+lot,
      'Nilai asli inspeksi tidak berubah (= nilai lama). Value diedit manual di ZQM002 lalu di-Save, tersimpan di ZLOG_COA, sehingga print memakai nilai override (Sumber 1 = VALUE2 ZLOG_COA).'))

CARA = {A:'1) QE03/QA03 lot sumber di kolom "Data yang dicek", catat nilai mean MIC. 2) Isi/cocokkan Sumber 1..4. 3) Kolom "Hitung manual" = rata-rata, harus = "Nilai sekarang". 4) Bandingkan dengan ZQM002 DO terkait.',
        B:'1) SE16N tabel ZLOG_COA, VBELN = 0085006273: cek MIC, VALUE2, USNAM, CPUDT. 2) QE03/QA03 lot asli: nilai harus = "Nilai lama". 3) ZQM002 DO 0085006273: value tercetak = VALUE2.',
        C:'1) QE03/QA03 lot 050000014339: nilai MVTR/O2TR = 0.07. 2) Cek pencatat/tanggal input hasil (TRST-AISYAH, 05.11.2026). 3) ZQM002 DO 0085006279: tercetak 0.07.'}
F = 'Arial'
hf = Font(name=F, bold=True, color='FFFFFF'); bf = Font(name=F, size=10); bb = Font(name=F, size=10, bold=True)
hfill = PatternFill('solid', fgColor='1F4E78'); inp = PatternFill('solid', fgColor='FFFF00')
cat = {A: PatternFill('solid', fgColor='DDEBF7'), B: PatternFill('solid', fgColor='FCE4D6'), C: PatternFill('solid', fgColor='E2EFDA')}
th = Side(style='thin', color='999999'); bd = Border(left=th, right=th, top=th, bottom=th)
wb = Workbook(); ws = wb.active; ws.title = 'Matrix'
ws['A1'] = 'Matrix data berubah ZQM002 (DEV AIX client 130), 30 Nov 2026'; ws['A1'].font = Font(name=F, bold=True, size=13)
ws['A2'] = 'Nilai lama = screenshot/acuan lama. Nilai sekarang = ZQM002 DEV saat ini (harness 30 Nov). Kolom kuning diisi oleh pengecek. Penjelasan kategori dan langkah cek: sheet "Cara Cek".'; ws['A2'].font = Font(name=F, italic=True, size=9)
H = ['No','Skenario','DO','Item','Material','MIC','Deskripsi','Lower','Upper','Nilai lama','Nilai sekarang','Out Limit lama','Out Limit sekarang','Kategori penyebab','Sumber 1','Sumber 2','Sumber 3','Sumber 4','Desimal','Hitung manual','Cek hitung','Lot tampil','Data yang dicek','Penjelasan','Cara cek manual','Hasil cek (OK/NG)','Catatan pengecek']
R0 = 4
for c,h in enumerate(H,1):
    x = ws.cell(R0,c,h); x.font = hf; x.fill = hfill; x.alignment = Alignment(wrap_text=True, vertical='center', horizontal='center'); x.border = bd
for i,r in enumerate(rows):
    sk,do,it,mt,m,ds,lo,up,ol,nw,dc,pc,src,lt,lc,pj = r; n = R0+1+i
    fmt = '0' if dc == 0 else '0.' + '0'*dc
    vals = [i+1,sk,do,it,mt,m,ds,lo,up,ol,nw,
            f'=IF(OR(J{n}<H{n},J{n}>I{n}),"X","")', f'=IF(OR(K{n}<H{n},K{n}>I{n}),"X","")', pc] + \
           (src + [None]*4)[:4] + [dc, f'=ROUND(AVERAGE(O{n}:R{n}),S{n})', f'=IF(T{n}=K{n},"COCOK","CEK")', lt, lc, pj, CARA[pc], None, None]
    for c,v in enumerate(vals,1):
        x = ws.cell(n,c,v); x.font = bf; x.border = bd; x.alignment = Alignment(vertical='top', wrap_text=c in (2,7,14,23,24,25,27))
        if c in (8,9,10,11,15,16,17,18,20): x.number_format = fmt
        if c in (3,22): x.number_format = '@'
        if c == 14: x.fill = cat[pc]
        if c in (26,27): x.fill = inp
    ws.cell(n,11).font = bb
last = R0 + len(rows)
for col,w in zip(range(1,len(H)+1),[5,22,12,6,9,11,22,8,8,9,10,8,9,20,9,9,9,9,7,10,9,14,40,55,55,11,22]):
    ws.column_dimensions[L(col)].width = w
ws.row_dimensions[R0].height = 32; ws.freeze_panes = f'G{R0+1}'; ws.auto_filter.ref = f'A{R0}:{L(len(H))}{last}'
# Ringkasan
s = wb.create_sheet('Ringkasan')
s['A1'] = 'Ringkasan per DO dan kategori'; s['A1'].font = Font(name=F, bold=True, size=13)
hd = ['Skenario','DO','Kategori penyebab','Jumlah MIC berubah','Cek hitung COCOK','Out Limit lama (X)','Out Limit sekarang (X)']
for c,h in enumerate(hd,1):
    x = s.cell(3,c,h); x.font = hf; x.fill = hfill; x.border = bd; x.alignment = Alignment(wrap_text=True, horizontal='center')
grp = []
for r in rows:
    k = (r[0], r[1], r[11])
    if k not in grp: grp.append(k)
M = 'Matrix!'
for i,(sk,do,pc) in enumerate(grp):
    n = 4+i
    vals = [sk,do,pc,
      f'=COUNTIFS({M}$C${R0+1}:$C${last},B{n},{M}$N${R0+1}:$N${last},C{n})',
      f'=COUNTIFS({M}$C${R0+1}:$C${last},B{n},{M}$N${R0+1}:$N${last},C{n},{M}$U${R0+1}:$U${last},"COCOK")',
      f'=COUNTIFS({M}$C${R0+1}:$C${last},B{n},{M}$N${R0+1}:$N${last},C{n},{M}$L${R0+1}:$L${last},"X")',
      f'=COUNTIFS({M}$C${R0+1}:$C${last},B{n},{M}$N${R0+1}:$N${last},C{n},{M}$M${R0+1}:$M${last},"X")']
    for c,v in enumerate(vals,1):
        x = s.cell(n,c,v); x.font = bf; x.border = bd
        if c == 2: x.number_format = '@'
        if c == 3: x.fill = cat[pc]
t = 4 + len(grp)
s.cell(t,1,'Total').font = bb
for c in range(4,8):
    x = s.cell(t,c,f'=SUM({L(c)}4:{L(c)}{t-1})'); x.font = bb; x.border = bd
for c,w in zip(range(1,8),[36,13,28,12,12,12,12]): s.column_dimensions[L(c)].width = w
# Cara cek
k = wb.create_sheet('Cara Cek')
k['A1'] = 'Penjelasan kategori dan cara cek manual'; k['A1'].font = Font(name=F, bold=True, size=13)
info = [
 (A, 'Perubahan program yang disengaja (deploy DEV 26 Nov 2026, FORM GET_JR_PREV_LOT). JR yang tidak punya lot atau lot tanpa hasil mencari 20 sequence sebelumnya: bulan yang sama dulu, lalu 1 bulan sebelumnya mulai sequence terakhir; berhenti di lot pertama yang punya hasil. Nilai COA = rata-rata per JR. Lot yang tampil di print tidak berubah.', CARA[A]+' Dokumen: docs/REGRESI_JR_PREV_SEQ_20261126.md, docs/RANCANGAN_JR_20_SEQ_SEBELUMNYA_20261126.md.'),
 (B, 'Bukan perubahan program. Value diedit manual di ZQM002 lalu di-Save (tersimpan di tabel ZLOG_COA). Print memakai value override; nilai asli inspeksi tetap.', CARA[B]),
 (C, 'Bukan perubahan program. Saat screenshot lama diambil, hasil inspeksi lot belum diinput sehingga tampil 0.00.', CARA[C]),
]
for c,h in enumerate(['Kategori','Penjelasan','Cara cek manual'],1):
    x = k.cell(3,c,h); x.font = hf; x.fill = hfill; x.border = bd
for i,(a,b,c3) in enumerate(info):
    for c,v in enumerate([a,b,c3],1):
        x = k.cell(4+i,c,v); x.font = bf; x.border = bd; x.alignment = Alignment(wrap_text=True, vertical='top')
    k.cell(4+i,1).fill = cat[a]
k['A8'] = 'Legend'; k['A8'].font = bb
k['A9'] = 'Kolom kuning (Hasil cek, Catatan pengecek) diisi oleh pengecek. Contoh: OK / NG.'; k['A9'].fill = inp; k['A9'].font = bf
k['A10'] = 'Sumber 1..4 = nilai per JR / nilai override; Hitung manual = ROUND(AVERAGE(Sumber),Desimal); Cek hitung = COCOK bila sama dengan Nilai sekarang.'; k['A10'].font = bf
k['A11'] = 'Out Limit = X bila nilai < Lower atau > Upper (dihitung dari Lower/Upper di sheet Matrix).'; k['A11'].font = bf
k['A12'] = 'Sistem: Development AIX client 130. Sumber data: harness ZQM002 DEV 30 Nov 2026 + ZLOG_COA (baca saja).'; k['A12'].font = bf
k.column_dimensions['A'].width = 28; k.column_dimensions['B'].width = 70; k.column_dimensions['C'].width = 80
wb.save(OUT)
# markdown
md = ['# Matrix data berubah ZQM002 (DEV AIX client 130), 30 Nov 2026','',
 'Nilai lama = screenshot/acuan lama. Nilai sekarang = ZQM002 DEV saat ini.','',
 '| No | Skenario | DO | Item | Material | MIC | Deskripsi | Limit | Nilai lama | Nilai sekarang | Penyebab | Data yang dicek |',
 '|:-:|:--|:--|:-:|:--|:--|:--|:-:|--:|--:|:--|:--|']
for i,r in enumerate(rows):
    sk,do,it,mt,m,ds,lo,up,ol,nw,dc,pc,src,lt,lc,pj = r
    f = lambda v: f'{v:.{dc}f}'
    md.append(f'| {i+1} | {sk} | `{do}` | {it} | {mt} | {m} | {ds} | {f(lo)} - {f(up)} | {f(ol)} | **{f(nw)}** | {pc} | {lc} |')
md += ['','## Penjelasan dan cara cek','']
for a,b,c3 in info: md += [f'**{a}.** {b}','',f'Cara cek: {c3}','']
open(OUT.replace('.xlsx','.md'),'w').write('\n'.join(md)+'\n')
print(len(rows),'rows')
