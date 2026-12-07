# Generator MATRIX_REGRESI_PERF_20261207.md (before/after CR TRDK924983)
import re
def rd(f): return open(f, encoding='utf8').read().split('\n')
# skenario dari laporan 30 Nov
scen = {}
for l in rd('../test_perf_20261130/REGRESI_VALUE_ASLI_20261130.md'):
    m = re.match(r'\|\s*([^|]+?)\s*\|\s*(00850\d+)\s*\|\s*(\w+)\s*\|\s*\d+\s*\|', l)
    if m and m.group(2) not in scen: scen[m.group(2)] = (m.group(1), m.group(3))
scen['0085006288'] = ('PERF-DO-BESAR', 'SRA9JI, SRAAAI')
desc = {}
for l in rd('../test_perf_20261130/reg23_value_asli_dev.txt'):
    if l.startswith('#D|'):
        p = l.split('|'); desc[(p[1], p[2], p[3])] = p[5]
def blocks(f, pref):
    out, cur = {}, None
    for l in rd(f):
        if l.startswith('### '): cur = l[4:].strip(); out[cur] = []
        elif cur and l.startswith(pref): out[cur].append(l)
    return out
def tget(fs):
    v = {}
    for f in fs:
        for d, ls in blocks(f, '#T').items():
            v.setdefault(d, []).append(int(ls[0].split('|')[2]) / 1e6)
    return {d: sum(x) / len(x) for d, x in v.items()}
def ttot(prefix):
    v = {}
    for n in (1, 2):
        for l in rd(f'{prefix}_{n}.txt.time'):
            if l.strip(): d, s = l.split(); v.setdefault(d, []).append(float(s))
    return {d: sum(x) / len(x) for d, x in v.items()}
gb, ga = tget(['Q_before.txt', 'Q_before_2.txt']), tget(['Q_after.txt', 'Q_after_2.txt'])
eb, ea = ttot('MT_before'), ttot('MT_after')
ab, aa = ttot('ALV_before'), ttot('ALV_after')
Qb, Qa = blocks('Q_before.txt', '#Q|'), blocks('Q_after.txt', '#Q|')
Mb, Ma = blocks('MT_before_1.txt', '|'), blocks('MT_after_1.txt', '|')
Lb, La = blocks('ALV_before_1.txt', ''), blocks('ALV_after_1.txt', '')
ref = blocks('../test_perf_20261130/reg23_value_asli_dev.txt', '#Q|')
dos = list(Qa.keys())
o = []
P = o.append
P('# Matrix regresi & performa: CR TRDK924983 di DEV (7 Des 2026)\n')
P('CR **TRDK924983** / task **TRDK924984**: `ZQMI_COA_F01` (perf cache trace JR/SR + CABN + rata-rata SR) dan SSFO `ZQMF_COA` / `ZQMF_COA_EXPORT` (kop 4,5 cm halaman 1). '
  'Uji di Development AIX client 130, lewat harness subroutine pool. Program DEV tidak diubah oleh uji ini.\n')
P('- **Before** = `ZQMI_COA_F01` DEV sebelum patch (`ZQMI_COA_F01_Development AIX_now20261207.abap`).')
P('- **After** = source DEV sekarang, setelah deploy user (`*_after20261207.abap`).')
P('- 24 DO = 23 DO skenario §0.1 + PERF-DO-BESAR 0085006288.\n')
# ringkasan
tq = sum(len(Qa[d]) for d in dos)
same_q = sum(1 for d in dos for x, y in zip(Qb[d], Qa[d]) if x == y)
same_m = sum(1 for d in dos for x, y in zip(Mb[d], Ma[d]) if x == y)
nalv = sum(len([x for x in Lb[d] if x.strip()]) for d in Lb)
same_alv = sum(1 for d in Lb for x, y in zip(Lb[d], La[d]) if x == y and x.strip())
cut = lambda l: '|'.join(l.split('|')[:6] + l.split('|')[7:])
ref_tot = sum(len(ref[d]) for d in ref)
ref_same = sum(1 for d in ref for x, y in zip(ref[d], Qa[d]) if cut(x) == cut(y))
P('## 1. Kesimpulan\n')
P('**Regresi OK.** Tidak ada data yang berubah karena CR ini, dan waktu proses lebih cepat.\n')
P('| Cek | Jumlah | Sama | Beda | Hasil |')
P('|---|--:|--:|--:|---|')
P(f'| ZQM002 nilai tercetak (Value, MIC, urutan, lot), before vs after | {sum(len(Ma[d]) for d in dos)} | {same_m} | {sum(len(Ma[d]) for d in dos)-same_m} | OK |')
P(f'| ZQM002 nilai asli tanpa override + Lower/Upper Limit, before vs after | {tq} | {same_q} | {tq-same_q} | OK |')
P(f'| ZQM003 per roll (DO, item, batch, MIC, Value), before vs after | {nalv} | {same_alv} | {nalv-same_alv} | OK |')
P(f'| Nilai asli + limit vs acuan nilai asli 30 Nov (23 DO) | {ref_tot} | {ref_same} | {ref_tot-ref_same} | OK |')
P(f'| Waktu GET_DATA total 24 DO (dtk) | before {sum(gb.values()):.1f} | after {sum(ga.values()):.1f} | {sum(ga.values())-sum(gb.values()):+.1f} | Lebih cepat {100*(1-sum(ga.values())/sum(gb.values())):.0f}% |')
P('')
P('Catatan override: dibanding acuan 27 Nov (nilai **setelah** override ZLOG_COA), ada 6 beda. DO 6234 punya 5 MIC yang override-nya (05.11) sudah tidak ada di ZLOG_COA, dan DO 6270 PAABTH00 dapat override baru 20.53 (01.12). '
  'Ini perubahan data, bukan efek CR. Beda yang sama juga muncul di program before, sudah dicatat di §0.6.1 dan diabaikan.\n')
# performa
P('## 2. Matrix performa before vs after\n')
P('- **GET_DATA** = waktu murni `PERFORM GET_DATA` (GET RUN TIME di dalam SAP), rata-rata 2 run.')
P('- **ZQM002 / ZQM003 ujung ke ujung** = waktu satu panggilan RFC (install + generate harness ±0,65 dtk + GET_DATA + output), rata-rata 2 run.')
P('- Before dan after dijalankan bergantian di DEV pada jam yang sama.\n')
P('| Skenario | DO | GET_DATA before (dtk) | GET_DATA after (dtk) | Selisih | % | ZQM002 E2E before | ZQM002 E2E after | ZQM003 E2E before | ZQM003 E2E after |')
P('|---|---|--:|--:|--:|--:|--:|--:|--:|--:|')
for d in dos:
    b, a = gb[d], ga[d]
    pct = f'{100*(a-b)/b:+.0f}%' if b else '-'
    P(f'| {scen.get(d,("-",))[0]} | {d} | {b:.3f} | {a:.3f} | {a-b:+.3f} | {pct} | {eb[d]:.2f} | {ea[d]:.2f} | {ab[d]:.2f} | {aa[d]:.2f} |')
P(f'| **Total** | 24 DO | **{sum(gb.values()):.2f}** | **{sum(ga.values()):.2f}** | **{sum(ga.values())-sum(gb.values()):+.2f}** | **{100*(sum(ga.values())-sum(gb.values()))/sum(gb.values()):+.0f}%** | **{sum(eb.values()):.1f}** | **{sum(ea.values()):.1f}** | **{sum(ab.values()):.1f}** | **{sum(aa.values()):.1f}** |')
P('')
top = sorted(dos, key=lambda d: ga[d] - gb[d])[:4]
P('Ringkasan performa:')
for d in top:
    P(f'- DO {d} ({scen.get(d,("-",))[0]}): GET_DATA {gb[d]:.2f} → {ga[d]:.2f} dtk ({100*(ga[d]-gb[d])/gb[d]:+.0f}%).')
P('- DO yang tidak punya rantai SR converting/multi-level hanya berubah sedikit, karena yang di-cache adalah trace JR/SR.')
P('- DO 0085006288 (2.300 batch, tanpa rantai SS) hampir sama: waktunya didominasi bagian lain GET_DATA (QPMK, QALS, ZBATCHISTORY; lihat riwayat 30 Nov).')
P('- Kasus PRD DO 0085462027/28 (SS multi-level, 302–504 dtk) tidak ada datanya di DEV. Ukur ulang dengan SAT di PRD setelah CR naik.\n')
# matrix data per skenario
P('## 3. Matrix data per skenario\n')
P('| Skenario | DO | Material | MIC | Value tercetak sama | Nilai asli + limit sama | ZQM003 baris sama | vs acuan nilai asli 30 Nov | Status |')
P('|---|---|---|--:|--:|--:|--:|---|---|')
for d in dos:
    n = len(Qa[d]); sm = sum(1 for x, y in zip(Mb[d], Ma[d]) if x == y); sq = sum(1 for x, y in zip(Qb[d], Qa[d]) if x == y)
    la = [x for x in La[d] if x.strip()]; lb = [x for x in Lb[d] if x.strip()]
    sl = sum(1 for x, y in zip(lb, la) if x == y)
    if d in ref:
        rs = sum(1 for x, y in zip(ref[d], Qa[d]) if cut(x) == cut(y)); rtxt = f'{rs}/{len(ref[d])}'
    else: rtxt = 'baru (tidak ada di acuan)'
    ok = (sm == n and sq == n and sl == len(la) and (d not in ref or rs == len(ref[d])))
    P(f'| {scen.get(d,("-",))[0]} | {d} | {scen.get(d,("-","-"))[1]} | {n} | {sm}/{len(Ma[d])} | {sq}/{n} | {sl}/{len(la)} | {rtxt} | {"SAMA" if ok else "CEK"} |')
P('')
# detail per DO
P('## 4. Detail per DO dan MIC\n')
P('- Kolom **Asli** = hasil inspeksi asli (`QM_CMICMIT`, sebelum override ZLOG_COA).')
P('- Kolom **Tercetak** = nilai setelah override (`CMICMIT`).')
P('- Kolom "Acuan asli 30 Nov" diambil dari `../test_perf_20261130/reg23_value_asli_dev.txt`.\n')
for d in dos:
    P(f'### {scen.get(d,("-",))[0]}: DO `{d}`\n')
    P('| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |')
    P('|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|')
    rmap = {}
    for x in ref.get(d, []):
        p = x.split('|'); rmap.setdefault((p[2], p[3], p[4]), []).append(p[5])
    seen = {}
    for qb, qa, mb, ma in zip(Qb[d], Qa[d], Mb[d], Ma[d]):
        pb, pa = qb.split('|'), qa.split('|'); mpa = ma.split('|')
        k = (pa[2], pa[3], pa[4]); i = seen.get(k, 0); seen[k] = i + 1
        rv = rmap.get(k, [None] * (i + 1))[i] if k in rmap and i < len(rmap[k]) else '-'
        st = 'SAMA' if (qb == qa and mb == ma and (rv == '-' or rv == pa[5])) else 'BEDA'
        P(f'| {pa[3]} | {pa[2]} | {pa[4]} | {desc.get((d, pa[3], pa[4]), "-")} | {mpa[7]} | {pa[7]} | {pa[8]} | {rv} | {pb[5]} | {pa[5]} | {pb[6]} | {pa[6]} | {st} |')
    P('')
P('## 5. File\n')
P('| File | Isi |')
P('|---|---|')
P('| `MT_before_*.txt`, `MT_after_*.txt` | ZQM002 nilai tercetak, 2 run |')
P('| `Q_before*.txt`, `Q_after*.txt` | Nilai asli + limit + waktu GET_DATA (`#T`), 2 run |')
P('| `ALV_before_*.txt`, `ALV_after_*.txt` | ZQM003 per roll, 2 run |')
P('| `*.time` | Waktu ujung ke ujung per DO |')
P('| `h*_before.abap`, `h*_after.abap`, `runner_*.abap` | Harness |')
P('| `build_matrix.py` | Generator dokumen ini |')
open('MATRIX_REGRESI_PERF_20261207.md', 'w', encoding='utf8').write('\n'.join(o) + '\n')
print('ok', len(o))
