# Regresi Batch List: python3 compare.py <folder_baseline> <folder_baru>  (masing-masing berisi raw/*.json)
import json, glob, os, sys
A, B = sys.argv[1], sys.argv[2]
def load(d): return {os.path.basename(f)[:-5]: json.load(open(f)) for f in glob.glob(os.path.join(d, 'raw', '*.json'))}
a, b = load(A), load(B)
same = diff = 0; out = []
for do in sorted(set(a) | set(b)):
    x, y = a.get(do), b.get(do)
    if not x or not y: out.append(f'| {do} | {"tidak ada di baseline" if not x else "tidak ada di hasil baru"} |'); diff += 1; continue
    msg = []
    for k in ('status', 'grp', 'hdr'):
        if x[k] != y[k]: msg.append(f'{k}: {x[k]} -> {y[k]}')
    if [c['field'] + c['size'] for c in x['cfg']] != [c['field'] + c['size'] for c in y['cfg']]: msg.append('cfg kolom beda')
    if x['rows'] != y['rows']:
        if len(x['rows']) != len(y['rows']): msg.append(f'baris {len(x["rows"])} -> {len(y["rows"])}')
        for i, (r1, r2) in enumerate(zip(x['rows'], y['rows'])):
            if r1 != r2: msg.append(f'baris {i+1}: {r1} -> {r2}'); break
    if msg: diff += 1; out.append(f'| {do} | {"; ".join(msg)} |')
    else: same += 1
print(f'Identik: {same}, Beda: {diff}')
if out: print('| DO | Beda |\n|---|---|\n' + '\n'.join(out))
