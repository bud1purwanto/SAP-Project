import json,glob,pickle,collections as C,gc,datetime as D
gc.disable()
out,jr=pickle.load(open('an.pkl','rb'))
lab={}
for f in glob.glob('lb/*.json'):
    for o,v in json.load(open(f)): lab[int(o)]=v
ex={r['LABEL_CODE'] for r in json.load(open('t/zlc.json')) if r['IS_EXTEND']!='X'}
allc={r['LABEL_CODE'] for r in json.load(open('t/zlc.json'))}
A=[r for r in out if r[3]>='2026']
M=[r for r in A if r[5]]
print('SR 2026',len(A),'cocok',len(M))
tot=C.Counter(r[3][4:6] for r in M)
E=[r for r in M if r[6]>=90]
print('>=90',len(E),len(E)/len(M),'JR',len({r[5] for r in E}),'JR total dipotong',len({r[5] for r in M}))
for q in (60,90,120,180,365): print(q,sum(r[6]>=q for r in M))
L=C.Counter()
for r in E:
    l=lab.get(r[0]); L['tanpa label' if not l else 'exclude' if l in ex else 'extend' if l in allc else 'tak terdaftar']+=1
print('scope',L)
La=C.Counter()
for r in M:
    l=lab.get(r[0]); La['tanpa label' if not l else 'exclude' if l in ex else 'extend' if l in allc else 'tak terdaftar']+=1
print('scope semua',La)
print('label tak terdaftar',C.Counter(lab[r[0]] for r in M if lab.get(r[0]) and lab[r[0]] not in allc).most_common(15))
X=[r for r in E if lab.get(r[0]) in allc and lab.get(r[0]) not in ex]
print('EXTEND SR',len(X),'JR',len({r[5] for r in X}))
em=C.Counter(r[3][4:6] for r in X); jm=C.defaultdict(set)
for r in X: jm[r[3][4:6]].add(r[5])
for k in sorted(tot): print(k,tot[k],em[k],round(em[k]/tot[k]*100,2),len(jm[k]))
print('line',C.Counter(r[4][0] for r in X).most_common()); print('tahap',C.Counter(len(r[4]) for r in X))
print('label',C.Counter(lab[r[0]] for r in X).most_common(15))
# kebutuhan nomor per line+code+bulan
nd=C.defaultdict(set)
for r in X: nd[r[4][0],r[4][1],r[3][4:6]].add(r[5])
print('max JR per line+code+bulan',sorted(((len(v),k) for k,v in nd.items()),reverse=True)[:8])
# sim Fiqih
seen={};al=0;n=C.Counter();ks=C.defaultdict(set);spm=C.defaultdict(set)
for r in sorted(X,key=lambda r:(r[3],r[2])):
    spm[r[5]].add(r[3][:6])
    if r[5] not in seen:
        al+=1; seq=901+(al-1)%99; k=(r[4][0],r[4][1],r[3][4:6],seq); seen[r[5]]=(k,r[3]); ks[k].add(r[5])
print('alokasi',al,'putaran',al/99,'kunci kembar',sum(len(v)>1 for v in ks.values()))
print('JR dgn SR extend >1 bulan',sum(len(v)>1 for v in spm.values()),'SR bulan nomor != bulan GR',sum(seen[r[5]][0][2]!=r[3][4:6] for r in X))
# hari ke berapa counter habis
d99=sorted(v[1] for v in seen.values()); print('nomor ke-99 habis',d99[98] if len(d99)>98 else None)
# keluarga
fam=C.defaultdict(lambda:[0,0])
for r in out:
    if r[5]: fam[r[5]][r[6]>=90]+=1
j90={r[5] for r in X}
sp=[j for j in j90 if fam[j][0]>0]; print('JR terbelah',len(sp),'dari',len(j90),'SR lama',sum(fam[j][0] for j in sp))
print('beda code SR/JR',sum(r[7]=='3' for r in X))
seqs=sorted((int(k[3]) for k in jr if k[3].isdigit()),reverse=True);print('seq JR max',seqs[:15],'JR>=900',sum(s>=900 for s in seqs), 'JR>=500',sum(s>=500 for s in seqs))
u=C.Counter()
for r in E: u[min(r[6]//30*30,360)]+=1
print('umur',sorted(u.items()))
pickle.dump((X,{k:v for k,v in seen.items()}),open('X.pkl','wb'))
# 9xx
N=[r for r in A if r[4][3]>='900']
print('9xx 2026',len(N),C.Counter(r[3][4:6] for r in N)); 
full=C.Counter(' '.join(r[4]) for r in A); nine=C.Counter(' '.join(r[4]) for r in N)
print('roll kembar 2026 semua',sum(v>1 for v in full.values()),'9xx kembar',sum(v>1 for v in nine.values()),[k for k,v in nine.items() if v>1][:6])
print('seq9',C.Counter(r[4][3] for r in N).most_common(12)); print(C.Counter(' '.join(r[4][:4]) for r in N).most_common(5), len({tuple(r[4][:4]) for r in N}))
