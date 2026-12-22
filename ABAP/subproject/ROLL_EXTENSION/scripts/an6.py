import json,pickle,collections as C,glob,os,re
out,jr=pickle.load(open('an.pkl','rb'))
lab={}
for f in glob.glob('lb/*.json'):
    for o,v in json.load(open(f)): lab[int(o)]=v
z=json.load(open('t/zlc.json')); ok={r['LABEL_CODE'] for r in z if r['IS_EXTEND']=='X'}
def md(r):
    t=r[4][2]
    try: mm=int(t[:2]);y=2020+int(t[2])
    except: return 0
    if y>2027:y-=10
    return (int(r[3][:4])*12+int(r[3][4:6]))-(y*12+mm)
A=[r for r in out if r[3]>='2026' and r[5] and lab.get(r[0]) in ok]
print('SR scope extend',len(A))
for nm,fn in (('>=90',lambda r:r[6]>=90),('>=60',lambda r:r[6]>=60),('>=30',lambda r:r[6]>=30),('bulan>=1',lambda r:md(r)>=1),('bulan>=2',lambda r:md(r)>=2),('bulan>=3',lambda r:md(r)>=3),('bulan>=2 &<90',lambda r:md(r)>=2 and r[6]<90)):
    x=[r for r in A if fn(r)]; nd=C.defaultdict(set)
    for r in x: nd[r[4][0],r[4][1],r[3][4:6]].add(r[5])
    print(nm,len(x),round(100*len(x)/len(A),2),'JR',len({r[5] for r in x}),'max/bulan',max(map(len,nd.values())),'>99:',sum(len(v)>99 for v in nd.values()))
# manual 9xx per line+code+bulan
q=C.defaultdict(set)
for r in out:
    if r[4][3]>='900': q[r[4][0],r[4][1],r[4][2]].add(r[4][3])
print('manual max',sorted(((len(v),k) for k,v in q.items()),reverse=True)[:4])
# konsistensi komponen
D=lambda f:json.load(open(f))
s9={}
for r in D('seq900.json'): s9[int(r['OBJEK'])]=r['ATWRT']
a=[r for r in out if r[3]>='2026']
print('ZZSEQ>=900 tapi roll<900',sum(r[0] in s9 and r[4][3]<'900' for r in a),'roll 9xx tapi ZZSEQ bukan',sum(r[4][3]>='900' and r[0] not in s9 for r in a),'beda angka',sum(r[4][3]>='900' and r[0] in s9 and s9[r[0]]!=r[4][3] for r in a),'total9',sum(r[4][3]>='900' for r in a))
e=[r for r in a if r[4][3]>='900' and s9.get(r[0])!=r[4][3]][:4];print([(r[2],r[3],' '.join(r[4]),s9.get(r[0])) for r in e])
# program
P={}
for f in glob.glob('scan/*'):
    b=os.path.basename(f)[:-5]
    s='\n'.join(l for l in open(f,errors='ignore').read().upper().split('\n') if not l.startswith('*'))
    if re.search('ZZNOMORROLL|ZZSEQUENCENBR|ZZMONTHYEAR',s): P[b]=1
obs={'ZQMI_MAPJRTOSR_INSPLOT','ZQMI_COPY_INS_RES_SLIT_F01'}
G=C.defaultdict(set)
for b in P:
    if b in obs: continue
    n=re.sub(r'(_F\d\d(_2)?|_TOP|F\d\d|TOP)$','',b)
    k='Label roll/pallet/HU' if re.search('LABEL',n) else 'Barrier' if 'BARRIER' in n else 'FM/enhancement' if n[0]=='L' or '===' in n else 'QM/COA/trace' if n[:3]=='ZQM' else 'PP' if n.startswith('ZPP') or n.startswith('ZTPP') else 'Stok/HU/kirim/gudang'
    G[k].add(n)
for k,v in G.items(): print(k,len(v),sorted(v))
print(sum(map(len,G.values())))
