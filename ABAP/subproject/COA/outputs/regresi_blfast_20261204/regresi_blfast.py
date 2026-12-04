# Regresi patch Batch List (ZQMI_COA_F01 DOWNLOAD_BATCH_LIST_XLSX), DO skenario.
# Data = baseline DEV (raw/<DO>.json). Emulasi baris per baris loop data lama vs baru:
# hasil sel (Value, NumberFormat, rata H/V, border) dan jumlah perintah OLE / round trip ke GUI.
import json, glob, os, math, sys
B = sys.argv[1]
TXT = {'BATCH_NUMBER','ROLL_NUMBER','DO_NUMBER','PO_NUMBER','HU_NUMBER','NO_PALET','GG_PART_NUMBER'}
def lead0(v): return v != '' and v[0] == '0' and all(c in '0123456789 ' for c in v)
def col_fmt(cfg): return ['@' if c['field'] in TXT else None for c in cfg]   # loop header: Columns(n).NumberFormat
def old(rows, cfg):
    cells, calls, rt = {}, 0, 0
    cf = col_fmt(cfg)
    for r, row in enumerate(rows):
        for c, v in enumerate(row):
            fmt = cf[c]; n = 1                          # Cells
            if cfg[c]['field'] in TXT or lead0(v): fmt = '@'; n += 1
            n += 1 + 2 + 1 + 2                          # Value, H, V, GET Borders, LineStyle, Weight
            cells[(r, c)] = (v, fmt, 'C', 'C', 'thin-all')
            calls += n; rt += n                         # tanpa NO FLUSH: 1 perintah = 1 round trip
    return cells, calls, rt
def new(rows, cfg):
    cells, calls = {}, 0
    cf = col_fmt(cfg); txt = [c['field'] in TXT for c in cfg]
    for r, row in enumerate(rows):
        for c, v in enumerate(row):
            fmt = cf[c]; n = 2                          # Cells + Value (antre)
            if not txt[c] and lead0(v): fmt = '@'; n += 1
            cells[(r, c)] = [v, fmt]
            calls += n
    flush = math.ceil(len(rows) / 200) if rows else 0
    rng = 0
    if rows:                                            # range sekali: C1, C2, Range, H, V, GET Borders, LineStyle, Weight
        rng = 8
        for k in cells: cells[k] = tuple(cells[k]) + ('C', 'C', 'thin-all')
    return cells, calls + rng, flush + rng
lst = {l.split()[0]: l.split()[1] for l in open(os.path.join(B, 'do_list_raw.txt')) if l.strip()}
res = []
for f in sorted(glob.glob(os.path.join(B, 'raw', '*.json'))):
    d = json.load(open(f)); rows, cfg = d['rows'], d['cfg']
    assert all(len(r) == len(cfg) for r in rows), d['do']
    a, ca, ra = old(rows, cfg); b, cb, rb = new(rows, cfg)
    diff = sum(1 for k in a if a[k] != b.get(k)) + len(set(b) - set(a))
    res.append((lst.get(d['do'], ''), d['do'], d['grp'], len(cfg), len(rows), len(rows)*len(cfg), diff, ca, ra, cb, rb, d['t_getdata_us']/1e6, d['t_prepare_us']/1e6))
H = '| Skenario | DO | Group | Kolom | Baris | Sel | Sel beda | OLE lama | Round trip lama | OLE baru | Round trip baru |'
print(H); print('|' + '---|' * 11)
for x in res: print(f'| {x[0]} | {x[1]} | {x[2]} | {x[3]} | {x[4]:,} | {x[5]:,} | {x[6]} | {x[7]:,} | {x[8]:,} | {x[9]:,} | {x[10]:,} |')
print(f'\nTOTAL sel {sum(x[5] for x in res):,}, beda {sum(x[6] for x in res)}, round trip {sum(x[8] for x in res):,} -> {sum(x[10] for x in res):,}')
json.dump(res, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'hasil.json'), 'w'))
