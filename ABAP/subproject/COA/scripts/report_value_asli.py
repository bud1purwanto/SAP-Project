# Laporan regresi nilai asli (QM_CMICMIT, sebelum override ZLOG_COA) per skenario/DO/MIC.
# usage: python report_value_asli.py <asis.txt> <after.txt> <out_prefix>
import sys
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side

SKEN = [
    ('0085006234', 'L-QM01, L-QM15', 'BF normal, 1 JR sama dalam 1 DO'),
    ('0085006235', 'L-QM02', 'BF normal, beda JR dalam 1 DO'),
    ('0085006240', 'L-QM03', 'Conv normal, 1 JR Conv sama dalam 1 DO'),
    ('0085006241', 'L-QM04', 'Conv normal, beda JR Conv dalam 1 DO'),
    ('0085006242', 'L-QM05, L-QM06', 'SR BF change grade'),
    ('0085006243', 'L-QM07, L-QM08', 'SR Conv change grade'),
    ('0085006244', 'L-QM09', 'SR BF di secondary slitting'),
    ('0085006245', 'L-QM10', 'SR Conv di secondary slitting'),
    ('0085006270', 'L-QM11', 'Join 2 input JR + mapping khusus customer'),
    ('0085006271', 'L-QM12', 'Join 2 JR, inspeksi seq >= 20'),
    ('0085006272', 'L-QM13', '1 DO 3 JR beda line'),
    ('0085006276', 'ML-QM01', 'Alias, 1 DO 1 alias'),
    ('0085006277', 'ML-QM02', '1 DO lebih dari 1 alias'),
    ('0085006278', 'ML-QM03', 'Produksi 4 tahap BF-Coat-Metz-Coat'),
    ('0085006279', 'ML-QM04', 'Outsource base film SR*X'),
    ('0085006280', 'AL-STRUKTUR', 'Alias 2 material, value 0'),
    ('0085006281', 'AL-MIXED', 'Alias + tanpa alias dalam 1 grup'),
    ('0085006282', 'AL-VALUE1', 'Alias 1 material, 3 roll / 3 JR'),
    ('0085006284', 'AL-VALUE2', 'Alias 2 material'),
    ('0085006285', 'TTA-OUTSOURCE', 'Outsource TTA lewat vendor batch'),
    ('0085006286', 'TTA-CONVERTING', 'SR TTA jadi input converting'),
    ('0085003759', 'JR-NOLOT', 'JR tanpa lot, ambil seq sebelumnya'),
    ('0085003757', 'JR-NOLOT-1MIC', 'JR tanpa lot, lot sebelumnya 1 MIC'),
]

def parse(f):
    rows, desc = {}, {}
    for l in open(f, encoding='utf8'):
        p = l.rstrip('\n').split('|')
        if l.startswith('#D|'):
            # #D|VBELN|NUM|MIC|INSLOT|MICDES
            desc[(p[1], p[2], p[3])] = (p[4], '|'.join(p[5:]))
        elif l.startswith('#Q|'):
            # #Q|VBELN|MATNR|NUM|MIC|QM|CMICMIT|MIN|MAX
            do, mat, num, mic, qm, cm, mn, mx = p[1:9]
            rows.setdefault(do, []).append(dict(mat=mat, num=num, mic=mic, qm=qm,
                                                cm=cm, mn=mn, mx=mx))
    for do, rs in rows.items():
        for r in rs:
            r['lot'], r['des'] = desc.get((do, r['num'], r['mic']), ('', ''))
    return rows

asis, after = parse(sys.argv[1]), parse(sys.argv[2])
out = sys.argv[3]

def key(r): return (r['mat'], r['num'], r['mic'])

data = []  # (do, sken, judul, rows)
for do, sk, jd in SKEN:
    a = {key(r): r for r in asis.get(do, [])}
    rows = []
    for r in after.get(do, []):
        o = a.get(key(r))
        rows.append(dict(r, asis=o['qm'] if o else '(tidak ada)'))
    for k, o in a.items():
        if k not in {key(r) for r in after.get(do, [])}:
            rows.append(dict(o, asis=o['qm'], qm='(tidak ada)'))
    data.append((do, sk, jd, rows))

# ---------- Markdown ----------
md = ['# Regresi nilai asli ZQM002 per skenario, DO, MIC (30 Nov 2026)', '',
      'Nilai = **hasil inspeksi asli** (`QM_CMICMIT`, sebelum override `ZLOG_COA`). '
      'As-is = program DEV sebelum patch performa (F01 `dev_30nov_b`); '
      'Setelah = program DEV sekarang (F01 patch performa, deploy 30 Nov). '
      'Dijalankan lewat harness subroutine pool di Development AIX client 130, program DEV tidak diubah.', '']
tot = sum(len(r) for *_, r in data)
beda = sum(1 for *_, rows in data for r in rows if r['asis'] != r['qm'])
ovr = [(do, sk, r) for do, sk, _, rows in data for r in rows if r['cm'] != r['qm']]
md += [f'**Ringkasan:** {len(data)} DO, {tot} MIC dicetak, **{beda} beda** antara as-is dan setelah patch.', '',
       '| Skenario | DO | Material | MIC | Sama | Beda |', '|:--|:--|:--|--:|--:|--:|']
for do, sk, jd, rows in data:
    mats = ', '.join(sorted({r['mat'] for r in rows}))
    b = sum(1 for r in rows if r['asis'] != r['qm'])
    md.append(f'| {sk} | {do} | {mats} | {len(rows)} | {len(rows)-b} | {b} |')
md.append('')
for do, sk, jd, rows in data:
    md += [f'## {sk}: DO `{do}`', '', jd, '',
           '| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |',
           '|--:|:--|:--|:--|--:|--:|--:|--:|:--|']
    for r in rows:
        st = 'SAMA' if r['asis'] == r['qm'] else '**BEDA**'
        md.append(f"| {r['num']} | {r['mat']} | {r['mic']} | {r['des']} | {r['mn']} | {r['mx']} | {r['asis']} | {r['qm']} | {st} |")
    md.append('')
md += ['## Catatan: MIC yang punya override ZLOG_COA (tidak dihitung di regresi)', '',
       'Value tercetak di layar berbeda dengan nilai asli karena user pernah mengubah value lalu Save.', '',
       '| Skenario | DO | MIC | Nilai asli | Tercetak (override) |', '|:--|:--|:--|--:|--:|']
for do, sk, r in ovr:
    md.append(f"| {sk} | {do} | {r['mic']} | {r['qm']} | {r['cm']} |")
open(out + '.md', 'w', encoding='utf8').write('\n'.join(md) + '\n')

# ---------- Excel ----------
F = 'Arial'
hdr = Font(name=F, bold=True, color='FFFFFF'); fill = PatternFill('solid', fgColor='1F3A5F')
nf = Font(name=F); bf = Font(name=F, bold=True)
thin = Side(style='thin', color='C9D3DD'); bd = Border(left=thin, right=thin, top=thin, bottom=thin)
wb = Workbook(); ws = wb.active; ws.title = 'Ringkasan'
ws['A1'] = 'Regresi nilai asli ZQM002 per skenario/DO/MIC (30 Nov 2026)'; ws['A1'].font = Font(name=F, bold=True, size=13)
ws['A2'] = 'Nilai asli = QM_CMICMIT (sebelum override ZLOG_COA). As-is = DEV sebelum patch performa; Setelah = DEV sekarang.'; ws['A2'].font = nf
cols = ['Skenario', 'Judul', 'DO', 'Material', 'Jumlah MIC', 'Sama', 'Beda']
for i, c in enumerate(cols, 1):
    x = ws.cell(4, i, c); x.font = hdr; x.fill = fill; x.border = bd
r0 = 5
for n, (do, sk, jd, rows) in enumerate(data):
    rr = r0 + n; sh = do
    vals = [sk, jd, do, ', '.join(sorted({r['mat'] for r in rows}))]
    for i, v in enumerate(vals, 1):
        c = ws.cell(rr, i, v); c.font = nf; c.border = bd
    last = 5 + len(rows)
    for i, f in zip((5, 6, 7), (f"=COUNTA('{sh}'!C6:C{last})", f"=COUNTIF('{sh}'!I6:I{last},\"SAMA\")", f"=COUNTIF('{sh}'!I6:I{last},\"BEDA\")")):
        c = ws.cell(rr, i, f); c.font = nf; c.border = bd
tr = r0 + len(data)
ws.cell(tr, 4, 'Total').font = bf
for i, L in zip((5, 6, 7), 'EFG'):
    c = ws.cell(tr, i, f'=SUM({L}{r0}:{L}{tr-1})'); c.font = bf
for L, w in zip('ABCDEFG', (18, 42, 13, 18, 11, 8, 8)):
    ws.column_dimensions[L].width = w
ws.freeze_panes = 'A5'
for do, sk, jd, rows in data:
    s = wb.create_sheet(do)
    s['A1'] = f'{sk}: DO {do}'; s['A1'].font = Font(name=F, bold=True, size=12)
    s['A2'] = jd; s['A2'].font = nf
    s['A3'] = 'Nilai asli (sebelum override ZLOG_COA). Status = rumus perbandingan kolom G dan H.'; s['A3'].font = nf
    h = ['No', 'Material', 'MIC', 'Deskripsi', 'Lower', 'Upper', 'As-is', 'Setelah', 'Status', 'Inspection lot']
    for i, c in enumerate(h, 1):
        x = s.cell(5, i, c); x.font = hdr; x.fill = fill; x.border = bd
    for k, r in enumerate(rows):
        rr = 6 + k
        for i, v in enumerate([r['num'], r['mat'], r['mic'], r['des'], r['mn'], r['mx'], r['asis'], r['qm']], 1):
            c = s.cell(rr, i, v); c.font = nf; c.border = bd
        c = s.cell(rr, 9, f'=IF(G{rr}=H{rr},"SAMA","BEDA")'); c.font = nf; c.border = bd
        c = s.cell(rr, 10, r['lot']); c.font = nf; c.border = bd
    for L, w in zip('ABCDEFGHIJ', (6, 11, 12, 38, 10, 10, 11, 11, 9, 15)):
        s.column_dimensions[L].width = w
    s.freeze_panes = 'A6'
o = wb.create_sheet('Override ZLOG')
o['A1'] = 'MIC dengan override ZLOG_COA (catatan, tidak dihitung di regresi)'; o['A1'].font = Font(name=F, bold=True, size=12)
for i, c in enumerate(['Skenario', 'DO', 'MIC', 'Nilai asli', 'Tercetak (override)'], 1):
    x = o.cell(3, i, c); x.font = hdr; x.fill = fill; x.border = bd
for k, (do, sk, r) in enumerate(ovr):
    for i, v in enumerate([sk, do, r['mic'], r['qm'], r['cm']], 1):
        c = o.cell(4 + k, i, v); c.font = nf; c.border = bd
for L, w in zip('ABCDE', (18, 13, 12, 12, 20)):
    o.column_dimensions[L].width = w
wb.save(out + '.xlsx')
print('MIC', tot, 'beda', beda, 'override', len(ovr))
