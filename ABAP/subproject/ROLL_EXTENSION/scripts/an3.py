import json,glob,pickle,collections as C,gc
gc.disable()
out,jr=pickle.load(open('an.pkl','rb')); X,seen=pickle.load(open('X.pkl','rb'))
lab={}
for f in glob.glob('lb/*.json'):
    for o,v in json.load(open(f)): lab[int(o)]=v
A=[r for r in out if r[3]>='2026']
def md(r):
    t=r[4][2]
    try: mm=int(t[:2]);y=2020+int(t[2])
    except: return None
    if y>2027:y-=10
    return (int(r[3][:4])*12+int(r[3][4:6]))-(y*12+mm)
c=C.Counter(md(r) for r in A if r[4][3]<'900'); n=sum(c.values());print('selisih bulan GR SR - MMY, non9xx',[(k,v,round(v/n*100,2)) for k,v in sorted(c.items(),key=lambda x:(x[0] is None,x[0]))][:22])
N=[r for r in A if r[4][3]>='900'];print('9xx selisih',C.Counter(md(r) for r in N).most_common(14)); print('9xx tahap',C.Counter(len(r[4]) for r in N))
for L in('A124',):
    a=[r for r in A if lab.get(r[0])==L];b=[r for r in a if r[5]]
    print(L,len(a),'>=90',sum(r[6]>=90 for r in b),'30-89',sum(30<=r[6]<90 for r in b),'beda bulan',sum((md(r) or 0)>0 for r in b),'9xx',sum(r[4][3]>='900' for r in a),C.Counter(r[1] for r in a).most_common(5))
z=[r for r in A if r[5]]; print('beda bulan & <90',sum((md(r) or 0)>=1 and r[6]<90 for r in z),'selisih>=2 & <90',sum((md(r) or 0)>=2 and r[6]<90 for r in z))
print('9xx label',C.Counter(lab.get(r[0]) for r in N).most_common(12))
# kode ganda per JR
cd=C.defaultdict(set)
for r in X: cd[r[5]].add(r[4][1])
mult=[j for j,v in cd.items() if len(v)>1]; print('JR extend dgn >1 kode',len(mult)); 
fc={}; bad=0
for r in sorted(X,key=lambda r:(r[3],r[2])):
    fc.setdefault(r[5],r[4][1]); bad+= fc[r[5]]!=r[4][1]
print('SR dapat kode salah',bad,[ (j,cd[j]) for j in mult[:4]])
man={tuple(r[4][:4]) for r in out if r[4][3]>='900'}
sq=set((k[0],k[1],k[2]+'6',str(k[3])) for k,_ in seen.values()); print('nomor otomatis bentrok manual',len(sq&man),'dari',len(sq))
full=C.defaultdict(list)
for r in A: full[' '.join(r[4])].append(r)
d=[v for v in full.values() if len(v)>1]; print('kembar',len(d),sum(map(len,d)),'9xx',sum(v[0][4][3]>='900' for v in d),'beda material',sum(len({r[1] for r in v})>1 for v in d))
for v in d[:4]: print([(r[1],r[2],r[3],' '.join(r[4])) for r in v])
json.dump([(r[1],r[2],r[3],' '.join(r[4])) for r in N],open('n9.json','w'))
