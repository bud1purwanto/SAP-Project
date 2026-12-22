import json,pickle,collections as C,glob
out,jr=pickle.load(open('an.pkl','rb')); X,seen=pickle.load(open('X.pkl','rb')); pf,J,g=pickle.load(open('g9.pkl','rb')); one=json.load(open('one.json')); N=json.load(open('n9.json'))
lab={}
for f in glob.glob('lb/*.json'):
    for o,v in json.load(open(f)): lab[int(o)]=v
do={};net=C.Counter()
for k in range(4):
    for c,b,v,d,ku in json.load(open(f't/dl{k}.json')):
        net[c]+= 1 if b=='601' else -1
        if b=='601': do[c]=(v,d,ku)
do={c:v for c,v in do.items() if net[c]>0}
xs={r[2]:r for r in X}; ns={r[1]:r for r in N}
print('X terkirim',sum(c in do for c in xs),'DO',len({do[c][0] for c in xs if c in do}),'customer',len({do[c][2] for c in xs if c in do}))
print('9xx terkirim',sum(c in do for c in ns),'DO',len({do[c][0] for c in ns if c in do}))
z=C.defaultdict(lambda:C.defaultdict(list))
for c,j in one.items():
    if c in do: z[do[c][0],' '.join(ns[c][3].split()[:4])][j].append(c)
h=[(k,{' '.join(J[j][1])+' ('+j+')':v for j,v in w.items()}) for k,w in z.items() if len(w)>1]; print('DO+prefix campur JR',len(h))
for x in h[:12]:print(x[0],do[list(x[1].values())[0][0]][1:],{k:(len(v),v[:2]) for k,v in x[1].items()})
# berapa JR berbeda per DO utk X
dj=C.defaultdict(set)
for c in xs:
    if c in do: dj[do[c][0]].add(xs[c][5])
print('DO X dgn >1 JR extend',sum(len(v)>1 for v in dj.values()),len(dj))
# prefix campur daftar
s1=C.defaultdict(lambda:C.defaultdict(list))
for c,j in one.items(): s1[' '.join(ns[c][3].split()[:4])][j].append(c)
for p,v in sorted(s1.items(),key=lambda x:-len(x[1]))[:0]:pass
for p,v in s1.items():
    if len(v)>1: print(p,{' '.join(J[j][1]):(len(c),c[0],ns[c[0]][2]) for j,c in v.items()})
# konsistensi MMY/SEQ: skip; A124
a=[r for r in out if r[3]>='2026' and r[5] and lab.get(r[0])=='A124']
print('A124 JR>=90',len({r[5] for r in a if r[6]>=90}))
# contoh JR terbelah
fam=C.defaultdict(list)
for r in out:
    if r[5]: fam[r[5]].append(r)
c=[(len({r[3][:6] for r in fam[j] if r[6]>=90}),j) for j in {r[5] for r in X}]; c.sort(reverse=True)
print(C.Counter(x[0] for x in c))
for _,j in c[:3]:
    print(' '.join(J[j][1]),j); q=C.Counter((r[3][:6],'90+' if r[6]>=90 else '<90',r[4][1],lab.get(r[0])) for r in fam[j]);print(sorted(q.items()))
