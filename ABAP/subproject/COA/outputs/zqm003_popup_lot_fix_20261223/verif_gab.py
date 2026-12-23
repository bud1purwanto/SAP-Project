"""Cek independen tiap baris popup terhadap QALS/QAMV/QAMR/QASE mentah."""
import json,sys
from decimal import Decimal as D, ROUND_HALF_UP
from collections import Counter,defaultdict
from lib_popup import *
d=json.load(open('sumber_gab.json')); c=Counter(); bad=defaultdict(list)
qals={x[0]:x for x in d['QALS']}
mv=defaultdict(dict); [mv[p].setdefault(v,mk) for p,_,mk,v in d['QAMV'] if v]
mr={(p,mk):(m,int(a or 0),co) for p,_,mk,m,a,co in d['QAMR']}
qa=defaultdict(list); [qa[p,mk].append((dt,a,w)) for p,mk,dt,a,w in d['QASE']]
num=lambda s:D(s.strip().replace(',','')) if s.strip() else None
def err(t,k,*x): c['SALAH '+t]+=1; bad[t].append((k,)+x)
def raw(lot,mics):
    for m in mics:
        if m in mv[lot]:
            v=mr.get((lot,mv[lot][m]))
            if not v: return None
            if v[2]: return v[2]
            return D(v[0]) if v[1]>0 else None
    return 'NOMIC'
import sys
dirs=sys.argv[1:]; A={}; BM=defaultdict(set)
for dd in dirs:
    for p in sorted(Path(dd).glob('*.txt')):
        s=p.read_text(errors='replace'); A.update(popup(s)); ch={}
        for i,j,y in re.findall(r'^R\|GT_AVGLOT\|(\d+)\|(\d+)\|(.*)\$$',s,re.M): ch.setdefault(i,[]).append(y)
        for a in ch.values():
            r=dict(z.split('=',1) for z in ''.join(a).split('~') if '=' in z); BM[r['VBELN'],r.get('COA_MAT'),r['MIC']].add(r.get('BATCH_MIC',r['MIC']))
for k,(val,rs) in A.items():
    mic=k.split('/')[2]; ms=sorted(BM[tuple(k.split('/'))]) or [mic]; c['popup']+=1
    for r in rs:
        c['baris']+=1; lot=r['INSLOT']; rem=r.get('REMARK',''); own=r.get('OWNVAL','').strip()
        if lot=='0'*12:
            if own or r['USED']!='Tidak' or not rem or r.get('CMICMIT','').strip(): err('lot kosong',k,r)
            m=re.search(r'tidak ada di lot (\d+)',rem)
            if m:
                l=m[1].zfill(12); c['lot disebut, MIC tidak ada']+=1
                if l in mv and any(x in mv[l] for x in ms): err('MIC ternyata ada di lot',k,r)
            elif 'tidak ditemukan' in rem: c['lot tahap tidak ditemukan']+=1
            continue
        q=qals[lot]
        if (r.get('ART'),r.get('LMATNR'),r.get('LCHARG'))!=(q[1],q[2],q[3]): err('identitas lot',k,r)
        if 'barrier' in rem or 'cycle' in rem:
            cyc=[x for m,mk in mv[lot].items() if m in ms for x in qa[lot,mk] if not x[1]]
            e=D(max(cyc,key=lambda x:x[0])[2]).quantize(D('.001'),ROUND_HALF_UP) if cyc else None
            if num(own)!=e or (r['USED']=='Ya')!=(e is not None): err('barrier',k,r,e)
            else: c['barrier cocok']+=1
            continue
        e=raw(lot,ms); 
        if e=='NOMIC': c['MIC lot beda nama (alias/lintas material)']+=1; continue
        if e is None:
            if r['USED']!='Ya' and r.get('CMICMIT','').strip() and not rem.startswith('Satu grup'): err('Value terisi tanpa hasil',k,r)
            if own: err('hasil lot terisi padahal kosong',k,r)
            else: c['hasil kosong benar']+=1
        elif isinstance(e,str):
            if own!=e: err('kode',k,r,e)
            else: c['kode cocok']+=1
        elif not own or abs(num(own)-e)>D('.00051'): err('hasil lot',k,r,e)
        else: c['hasil lot cocok']+=1
        if rem=='Belum ada hasil' and e is not None: err('Belum ada hasil',k,r,e)
        m=re.search(r'sebelumnya (\d+)',rem)
        if m:
            f=raw(m[1].zfill(12),ms); V=num(r['CMICMIT'])
            if f in(None,'NOMIC') or abs(f-V)>D('.5')*D(10)**V.as_tuple().exponent+D('.0001'): err('sumber JR',k,r,f)
            else: c['sumber JR cocok']+=1
        if r['USED']=='Ya' and not r.get('CMICMIT','').strip(): err('Ya tanpa value',k,r)
        if r['USED'] in('Ya',) and own and not rem and not isinstance(e,str):
            V=num(r['CMICMIT'])
            if abs(e-V)>D('.5')*D(10)**V.as_tuple().exponent+D('.0001'): err('Value beda dari hasil lot tanpa keterangan',k,r,e)
    if any(not r.get('MAPPING') for r in rs if not r.get('REMARK','').startswith('Hasil cycle terakhir, roll')): err('mapping kosong',k,rs[0]); print('MAPKOSONG',k,[(r.get('INSLOT'),r.get('MATNR'),r.get('BATCH_MIC'),r.get('LMATNR'),r.get('MAPPING'),r.get('MAPSRC'),r.get('REMARK')) for r in rs])
    ls=[r['INSLOT'] for r in rs]
    if len(ls)!=len(set(ls)): err('lot dobel',k,Counter(ls).most_common(1))
for x in c.most_common(): print(x)
for t,l in bad.items(): print('\n==',t,len(l)); [print(*z) for z in l[:5]]
