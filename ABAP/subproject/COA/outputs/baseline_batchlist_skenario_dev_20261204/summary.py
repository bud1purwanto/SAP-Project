# Ringkasan baseline: python3 summary.py -> RINGKASAN_BASELINE_BATCHLIST_DEV_20261204.md + .xlsx
import json, glob, os, collections
D = os.path.dirname(os.path.abspath(__file__))
lst = {}
for l in open(os.path.join(D, 'do_list_raw.txt')):
    p = l.split()
    if p and p[0].isdigit(): lst[p[0].zfill(10)] = p[1:]
recs = [json.load(open(f)) for f in sorted(glob.glob(os.path.join(D, 'raw', '*.json')))]
st = collections.Counter(r['status'] for r in recs)
grp = collections.Counter(r['grp'] for r in recs if r['status'] == 'OK')
ok = [r for r in recs if r['status'] == 'OK']
big = sorted(ok, key=lambda r: -len(r['rows']))[:15]
errs = collections.Counter(r['err'][:90] for r in recs if r['status'] == 'ERROR')
md = ['# Baseline Batch List DEV (4 Des 2026)', '',
 'Development AIX, ZQMI_COA versi DEV saat ini. Per DO: GET_DATA + PREPARE_DYNAMIC_ROLL_COLUMNS (isi tabel Batch List = isi Excel di bawah header). Baca saja, program DEV tidak diubah.',
 'Header COA di atas tabel tidak ikut: nilainya bergantung pada layar ZQM002 (NTGEW/PRODUCT dari EXEC).', '',
 f'Daftar DO: DO DEV yang punya batch dengan material di ZMAP_COA ({len(lst)} DO). Data mentah: `raw/<DO>.json`.', '',
 '| Status | Jumlah DO |', '|---|--:|'] + [f'| {k} | {v} |' for k, v in st.most_common()] + [
 f'| **Total** | **{len(recs)}** |', '',
 f'Total baris (batch) DO OK: **{sum(len(r["rows"]) for r in ok):,}**', '',
 '## Group kolom (DO OK)', '', '| Group | DO |', '|---|--:|'] + [f'| {k} | {v} |' for k, v in grp.most_common()] + [
 '', '## 15 DO dengan batch terbanyak', '', '| DO | Group | Kolom | Baris | GET_DATA (dtk) | Prepare (dtk) |', '|---|---|--:|--:|--:|--:|'] + [
 f'| {r["do"]} | {r["grp"]} | {len(r["hdr"])} | {len(r["rows"])} | {(r["t_getdata_us"] or 0)/1e6:.1f} | {(r["t_prepare_us"] or 0)/1e6:.1f} |' for r in big]
if errs:
    md += ['', '## Pesan error', '', '| Pesan | DO |', '|---|--:|'] + [f'| {k} | {v} |' for k, v in errs.most_common()]
md += ['', '## Cara pakai untuk regresi', '', '1. Setelah patch di DEV, jalankan ulang ke folder baru: salin `snapshot_batchlist.mjs` + `do_list_raw.txt`, lalu `node snapshot_batchlist.mjs 2`.',
 '2. Bandingkan: `python3 compare.py <folder_baseline> <folder_baru>`.']
open(os.path.join(D, 'RINGKASAN_BASELINE_BATCHLIST_DEV_20261204.md'), 'w').write('\n'.join(md) + '\n')
from openpyxl import Workbook
from openpyxl.styles import Font, Border, Side
wb = Workbook(); ws = wb.active; ws.title = 'Ringkasan'
H = ['DO', 'Tgl Buat', 'Customer', 'Tipe DO', 'Status', 'Group', 'Jml Kolom', 'Kolom', 'Jml Baris', 'GET_DATA (dtk)', 'Prepare (dtk)', 'Pesan']
ws.append(H)
for r in recs:
    m = lst.get(r['do'], [])
    ws.append([r['do'], m[0] if len(m) > 0 else '', m[1] if len(m) > 1 else '', m[2] if len(m) > 2 else '', r['status'], r['grp'], len(r['hdr']),
               ', '.join(r['hdr']), len(r['rows']), round((r['t_getdata_us'] or 0)/1e6, 2), round((r['t_prepare_us'] or 0)/1e6, 2), r['err']])
b = Side(style='thin'); 
for c in ws[1]: c.font = Font(bold=True)
for row in ws.iter_rows():
    for c in row: c.border = Border(left=b, right=b, top=b, bottom=b)
for col, w in zip('ABCDEFGHIJKL', [12, 11, 12, 8, 8, 9, 9, 60, 9, 13, 12, 50]): ws.column_dimensions[col].width = w
ws.freeze_panes = 'A2'; ws.auto_filter.ref = ws.dimensions
wb.save(os.path.join(D, 'RINGKASAN_BASELINE_BATCHLIST_DEV_20261204.xlsx'))
print(dict(st), len(recs))
