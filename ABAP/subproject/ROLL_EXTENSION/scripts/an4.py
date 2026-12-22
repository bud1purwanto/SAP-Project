import json,pickle,collections as C,datetime as D,glob,random
g={}
for k in range(4): g.update(json.load(open(f't/gg{k}.json')))
val=json.load(open('val.json')); ok=[(c in g and j in g[c]) for c,j in val]; print('validasi token',sum(ok),'/',len(val),'tanpa genealogi',sum(c not in g for c,j in val)); print([(c,j,g.get(c)) for (c,j),o in zip(val,ok) if not o][:6])
out,jr=pickle.load(open('an.pkl','rb')); J={}
for k,v in jr.items():
    for d,ch,m in v: J[ch]=(d,k)
dt=lambda s:D.date(int(s[:4]),int(s[4:6]),int(s[6:])).toordinal()
N=json.load(open('n9.json')); ages=[];pf=C.defaultdict(set);jp=C.defaultdict(set);dif=C.Counter()
for m,c,d,r in N:
    if c in g:
        js=[j for j in g[c] if j in J]
        if js:
            j=max(js,key=lambda j:J[j][0]); ages.append(dt(d)-J[j][0]); t=r.split(); pf[' '.join(t[:4])].add(j); jp[j].add(' '.join(t[:4])); dif['multi JR']+=len(js)>1; dif['kode beda']+=t[1]!=J[j][1][1]
print('9xx',len(N),'ketemu JR',len(ages),dif)
print('umur',C.Counter('<0' if a<0 else '0-29' if a<30 else '30-59' if a<60 else '60-89' if a<90 else '90+' for a in ages))
print('prefix 9xx',len(pf),'berisi >1 JR',sum(len(v)>1 for v in pf.values()),sorted(((len(v),k,[' '.join(J[j][1]) for j in v]) for k,v in pf.items()),reverse=True)[:5])
print('JR',len(jp),'dgn >1 prefix 9xx',sum(len(v)>1 for v in jp.values()),[(' '.join(J[j][1]),v) for j,v in jp.items() if len(v)>2][:3])
bad={k for k,v in pf.items() if len(v)>1};print('SR di prefix campur',sum(' '.join(x[3].split()[:4]) in bad for x in N))
pickle.dump((dict(pf),J,g),open('g9.pkl','wb'))
