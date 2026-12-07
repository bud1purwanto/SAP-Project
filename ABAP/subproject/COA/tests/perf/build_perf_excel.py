# Susun Excel + markdown data tuning performa ZQM002 (before/after) per sistem.
# usage: python build_perf_excel.py <csv before> [csv after] <out.xlsx> <out.md>
import csv, sys, statistics as st
from collections import defaultdict
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

args = sys.argv[1:]
csv_before, out_xlsx, out_md = args[0], args[-2], args[-1]
csv_after = args[1] if len(args) == 4 else None

DEV_SCN = [
    ('L-QM01 / L-QM15', '0085006234', 'SRCADI', 'BF normal, 1 JR sama'),
    ('L-QM02', '0085006235', 'SRAABI', 'BF normal, beda JR'),
    ('L-QM03', '0085006240', 'SRGIDI', 'Conv normal, 1 JR Conv'),
    ('L-QM04', '0085006241', 'SREWEI', 'Conv normal, beda JR Conv'),
    ('L-QM05 / L-QM06', '0085006242', 'SRVC2I', 'SR BF change grade'),
    ('L-QM07 / L-QM08', '0085006243', 'SREASI', 'SR Conv change grade'),
    ('L-QM09', '0085006244', 'SRAABI', 'SR BF secondary slitting'),
    ('L-QM10', '0085006245', 'SRGJBI', 'SR Conv secondary slitting'),
    ('L-QM11', '0085006270', 'SRAABI', 'Join 2 input JR'),
    ('L-QM12', '0085006271', 'SRAABI', 'Join 2 JR, seq >= 20'),
    ('L-QM13', '0085006272', 'SREASI', '1 DO 3 JR beda line'),
    ('ML-QM01', '0085006276', 'SRACBI', 'Alias 1 DO 1 alias'),
    ('ML-QM02', '0085006277', 'SRACBI', '1 DO > 1 alias'),
    ('ML-QM03', '0085006278', 'SRGLBI', 'Produksi 4 tahap'),
    ('ML-QM04', '0085006279', 'SREC7I', 'Outsource base film'),
    ('AL-STRUKTUR', '0085006280', 'SRAABI, SRABDI', 'Alias 2 material'),
    ('AL-MIXED', '0085006281', 'SRAABI', 'Alias + tanpa alias'),
    ('AL-VALUE1', '0085006282', 'SRAABI', 'Alias 1 material, 3 JR'),
    ('AL-VALUE2', '0085006284', 'SRAABI, SRAAAI', 'Alias 2 material'),
    ('TTA-OUTSOURCE', '0085006285', 'SRCBUX', 'Outsource TTA'),
    ('TTA-CONVERTING', '0085006286', 'SREYAI', 'TTA jadi input converting'),
    ('JR-NOLOT-1MIC', '0085003757', 'SRAAAI', 'JR tanpa lot, 1 MIC'),
    ('JR-NOLOT', '0085003759', 'SRAAAI', 'JR tanpa lot'),
    ('PERF-DO-BESAR', '0085006288', 'SRA9JI, SRAAAI', 'DO besar 2.300 batch'),
]
QA_SCN = [
    ('L-QM01', '0085051555', 'SRCADI', 'Single-level BOPP'),
    ('L-QM02', '0085051551', 'SRAABI', 'Export ZEOR'),
    ('L-QM03', '0085051556', 'SRGIDI', 'Conv JRGIDI'),
    ('L-QM04', '0085051557', 'SREWEI', 'Conv JREWEI'),
    ('L-QM05/06', '0085051562', 'SRVC2I', 'Change grade 309'),
    ('L-QM07/08', '0085051563', 'SREASI', 'Change grade 309'),
    ('L-QM09', '0085051549', 'SRAABI', 'Domestik ZDOR'),
    ('L-QM10', '0085051570', 'SRGJBI', 'Stok QA lama'),
    ('ML-QM01', '0085051564', 'SRIA5I', '4 tahap'),
    ('ML-QM02', '0085051565', 'SRACBI', 'Alias HSB'),
    ('ML-QM03', '0085051571', 'SRGLAI', '6 tahap'),
    ('ML-QM04', '0085051572', 'SRVLCX', 'Stok SRVLCX'),
    ('AL-STRUKTUR', '0085051573', 'SRAABI', '2 batch alias sama'),
    ('AL-MIXED', '0085051577', 'SRAABI', 'Alias + tanpa alias'),
    ('AL-VALUE2', '0085051582', 'SRAABI + SRAAAI', '2 material alias'),
    ('TTA-Z3', '0085051583', 'SRCBUX', 'Outsource TTA2'),
    ('TTA-CONV', '0085051578', 'SREYAI', 'Converting Z04'),
    ('SRWCNI', '0085051579', 'SRWCNI', 'Plant 1000'),
]
PRD_SCN = [
    ('PRD-SS-514', '0085462027', 'SRAC2I', 'SS multi-level (JR → MS → SS), 514 batch, 5 lot Z04'),
    ('PRD-SS-240', '0085462028', 'SRAC2I', 'SS multi-level, 240 batch, 2 lot Z04'),
]
SYS = {'Development AIX': ('DEV', DEV_SCN), 'QA': ('QA', QA_SCN)}

def load(f):
    d = defaultdict(list)
    if not f: return d
    for r in csv.DictReader(open(f), delimiter=';'):
        d[(r['system'], r['do'])].append(r)
    return d
B, A = load(csv_before), load(csv_after)

def secs(rows):
    return [int(r['getdata_us']) / 1e6 for r in rows if r['getdata_us'].isdigit()]

thin = Side(style='thin', color='000000')
BRD = Border(left=thin, right=thin, top=thin, bottom=thin)
HFILL = PatternFill('solid', fgColor='1F4E78'); HFONT = Font(bold=True, color='FFFFFF')
NOTEF = PatternFill('solid', fgColor='FFF2CC')

wb = Workbook(); wb.remove(wb.active)
HDR = ['Skenario', 'DO', 'Material', 'Keterangan', 'Roll (batch)', 'Baris MIC',
       'Before run 1 (dtk)', 'Before run 2 (dtk)', 'Before run 3 (dtk)', 'Before median (dtk)',
       'After run 1 (dtk)', 'After run 2 (dtk)', 'After run 3 (dtk)', 'After median (dtk)',
       'Selisih (dtk)', 'Lebih cepat (%)', 'Catatan']
md = ['# Data Tuning Performa ZQM002 (GET_DATA) — Before / After', '',
      'Patch: cache `ZQM_GET_BATCH_JR_BY_SR` / `ZQM_GET_BATCH_SR_BY_JR` per batch, `T_CABN` dari INITIALIZATION, blok rata-rata SR sibling GET_MIC sekali per pasangan lot (`src/perf_srjr_sbx/ZQMI_COA_F01.abap`).', '',
      'Cara ukur DEV/QA: harness subroutine pool read-only (program di sistem tidak diubah), `GET RUN TIME` tepat di sekitar `PERFORM GET_DATA`, 3 run per DO, satu sesi RFC baru per run. Angka = detik di server SAP (tanpa overhead RFC/GUI). Median dipakai sebagai nilai acuan; run 1 bisa lebih lambat karena buffer DB masih dingin.', '']

def sheet(name, scn, sysname):
    ws = wb.create_sheet(name)
    ws.append(HDR)
    for i, (sc, do, mat, ket) in enumerate(scn, start=2):
        b = B.get((sysname, do), []); a = A.get((sysname, do), [])
        bs, as_ = secs(b), secs(a)
        note = ''
        if b and not bs: note = 'Program STOP (material belum ada di mapping ZQM001A di sistem ini)'
        elif b and b[0]['roll_rows'] == '0': note = 'DO tanpa item/batch di sistem ini (LIPS kosong)'
        row = [sc, do, mat, ket,
               int(b[0]['roll_rows']) if bs else None, int(b[0]['mic_rows']) if bs else None]
        row += [round(x, 3) if x is not None else None for x in (bs + [None] * 3)[:3]]
        row += [f'=IF(COUNT(G{i}:I{i})=0,"",MEDIAN(G{i}:I{i}))']
        row += [round(x, 3) if x is not None else None for x in (as_ + [None] * 3)[:3]]
        row += [f'=IF(COUNT(K{i}:M{i})=0,"",MEDIAN(K{i}:M{i}))',
                f'=IF(OR(J{i}="",N{i}=""),"",J{i}-N{i})',
                f'=IF(OR(J{i}="",N{i}="",J{i}=0),"",(J{i}-N{i})/J{i})', note]
        ws.append(row)
        if note: ws.cell(i, 17).fill = NOTEF
    n = len(scn) + 1
    ws.append(['TOTAL', '', '', '', f'=SUM(E2:E{n})', f'=SUM(F2:F{n})', '', '', '',
               f'=SUM(J2:J{n})', '', '', '', f'=IF(COUNT(N2:N{n})=0,"",SUM(N2:N{n}))',
               f'=IF(N{n+1}="","",J{n+1}-N{n+1})', f'=IF(N{n+1}="","",(J{n+1}-N{n+1})/J{n+1})', ''])
    for c in ws[n + 1]: c.font = Font(bold=True)
    style(ws)
    for r in range(2, n + 2):
        for c in range(7, 16): ws.cell(r, c).number_format = '0.000'
        ws.cell(r, 16).number_format = '0.0%'
    # markdown
    md.append(f'## {name}'); md.append('')
    md.append('| Skenario | DO | Material | Roll | Baris MIC | Before run 1–3 (dtk) | Before median (dtk) | After median (dtk) | Lebih cepat | Catatan |')
    md.append('|---|---|---|--:|--:|---|--:|--:|--:|---|')
    tot_b = 0
    for sc, do, mat, ket in scn:
        b = B.get((sysname, do), []); bs = secs(b); a = A.get((sysname, do), []); as_ = secs(a)
        mb = st.median(bs) if bs else None; ma = st.median(as_) if as_ else None
        tot_b += mb or 0
        note = ''
        if b and not bs: note = 'STOP: material belum di mapping'
        elif b and b[0]['roll_rows'] == '0': note = 'DO kosong di sistem ini'
        pct = f'{(mb-ma)/mb:.0%}' if mb and ma else ''
        md.append(f"| {sc} | `{do}` | {mat} | {b[0]['roll_rows'] if bs else ''} | {b[0]['mic_rows'] if bs else ''} | "
                  f"{' / '.join(f'{x:.3f}' for x in bs)} | {f'{mb:.3f}' if mb is not None else ''} | {f'{ma:.3f}' if ma is not None else ''} | {pct} | {note} |")
    md.append(f'| **Total** | | | | | | **{tot_b:.3f}** | | | |'); md.append('')

def style(ws):
    for c in ws[1]:
        c.fill = HFILL; c.font = HFONT; c.alignment = Alignment(wrap_text=True, vertical='center', horizontal='center')
    for row in ws.iter_rows():
        for c in row: c.border = BRD
    widths = [16, 12, 16, 30, 10, 9, 10, 10, 10, 11, 10, 10, 10, 11, 10, 10, 48]
    for i, w in enumerate(widths, 1): ws.column_dimensions[get_column_letter(i)].width = w
    ws.row_dimensions[1].height = 32; ws.freeze_panes = 'C2'

for sysname, (name, scn) in SYS.items(): sheet(name, scn, sysname)

# PRD: before dari export SAT user (outputs/perf_tuning_zqm002/sat/SAT*.tsv)
import os
SATDIR = os.path.join(os.path.dirname(out_xlsx), 'sat')
def sat_load(f):
    R = []
    for l in open(f):
        p = l.rstrip('\n').split('\t')
        if len(p) >= 9 and p[1].strip().replace(',', '').isdigit():
            n = lambda x: float(x.strip().replace(',', ''))
            R.append(dict(hits=int(n(p[1])), gross=n(p[2]), net=n(p[3]), stmt=p[6].strip(), called=p[7].strip(), caller=p[8].strip()))
    return R
PRD_SAT = {'0085462027': ('SAT1.tsv', 'SAT1 07.12.2026'), '0085462028': ('SAT2.tsv', 'SAT2 07.12.2026')}
ws = wb.create_sheet('PRD')
ws.append(['Skenario', 'DO', 'Material', 'Keterangan', 'Roll (batch)', 'Lot SR Z04', 'Mother roll',
           'Before (dtk)', 'Sumber before', 'After (dtk)', 'Sumber after', 'Selisih (dtk)', 'Lebih cepat (%)', 'Catatan'])
info = {'0085462027': (514, 5, 6), '0085462028': (240, 2, 4)}
sat_tot = {}
for k, (sc, do, mat, ket) in enumerate(PRD_SCN, start=2):
    f, lbl = PRD_SAT[do]
    R = sat_load(os.path.join(SATDIR, f)); tot = max(r['gross'] for r in R); sat_tot[do] = (R, tot, lbl)
    nmic = sum(r['hits'] for r in R if r['stmt'] == 'Perform GET_MIC')
    ws.append([sc, do, mat, ket, *info[do], round(tot / 1e6, 3),
               f'{lbl}, TCODE ZQM002, total {tot:,.0f} µs (GET_MIC dipanggil {nmic}× = jumlah roll)', None, '',
               f'=IF(J{k}="","",H{k}-J{k})', f'=IF(J{k}="","",(H{k}-J{k})/H{k})', ''])
style(ws)
for r in (2, 3):
    for c in ws[r]: c.alignment = Alignment(wrap_text=True, vertical='top')
    ws.cell(r, 13).number_format = '0.0%'
ws.column_dimensions['I'].width = 44; ws.column_dimensions['N'].width = 30
for do, (R, tot, lbl) in sat_tot.items():
    ws.append([]); ws.append([f'Rincian {lbl} — DO {do} (top statement menurut Net, + panggilan utama menurut Gross)'])
    ws.cell(ws.max_row, 1).font = Font(bold=True)
    h = ws.max_row + 1
    ws.append(['Statement', 'Program', 'Dipanggil dari', 'Hits', 'Gross (µs)', 'Gross %', 'Net (µs)', 'Net %'])
    agg = {}
    for r in R:
        key = (r['stmt'], r['called'], r['caller'])
        a = agg.setdefault(key, [0, 0.0, 0.0]); a[0] += r['hits']; a[1] = max(a[1], r['gross']); a[2] += r['net']
    calls = [k for k in agg if k[0].startswith(('Call Function', 'Perform GET_MIC', 'Perform GET_DATA', 'Perform GET_TRACED', 'Perform GET_NEWEST', 'Perform GET_MT'))]
    calls = sorted(calls, key=lambda k: -agg[k][1])[:8]
    nets = sorted([k for k in agg if k not in calls], key=lambda k: -agg[k][2])[:12]
    for k in calls + nets:
        hts, g, nt = agg[k]
        ws.append([k[0], k[1], k[2], hts, g, g / tot, nt, nt / tot])
    for r in range(h, ws.max_row + 1):
        for c in range(1, 9):
            ws.cell(r, c).border = BRD
            if r == h: ws.cell(r, c).fill = HFILL; ws.cell(r, c).font = HFONT
        for c in (4, 5, 7): ws.cell(r, c).number_format = '#,##0'
        for c in (6, 8): ws.cell(r, c).number_format = '0.0%'
    cab = sum(r['net'] for r in R if 'CABN' in r['stmt'])
    ws.append([f'CABN total (6 SELECT SINGLE per panggilan FM): {cab/1e6:,.1f} dtk = {cab/tot:.1%} dari total'])

md.append('## PRD'); md.append('')
md.append('| Skenario | DO | Material | Roll | Lot SR Z04 | Before (dtk) | Sumber | After (dtk) |')
md.append('|---|---|---|--:|--:|--:|---|--:|')
for sc, do, mat, ket in PRD_SCN:
    R, tot, lbl = sat_tot[do]
    md.append(f'| {sc} | `{do}` | {mat} | {info[do][0]} | {info[do][1]} | **{tot/1e6:,.1f}** | {lbl} (ZQM002) | |')
md.append('')
wb.save(out_xlsx); open(out_md, 'w').write('\n'.join(md) + '\n')
print('ok', out_xlsx, out_md)
