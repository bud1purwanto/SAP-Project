import json,glob,pickle,datetime as D,collections as C,gc
gc.disable()
_c={}
def dt(s):
    if s not in _c:_c[s]=D.date(int(s[:4]),int(s[4:6]),int(s[6:])).toordinal()
    return _c[s]
g={};net=C.Counter()
for f in glob.glob('gr/*.json'):
    for ch,b,bw,mat in json.load(open(f)):
        if bw=='101':
            net[ch]+=1
            if b>g.get(ch,''): g[ch]=b
        else: net[ch]-=1
g={k:v for k,v in g.items() if net[k]>0}
print('batch GR101 bersih',len(g))
m={}
for f in glob.glob('mch/*.json'):
    for mat,ch,d,o in json.load(open(f)):
        if o.strip('0'): m[int(o)]=(mat,ch)
R=[];nogr=0;seen=set()
for f in glob.glob('au/z*.json'):
    for o,r in json.load(open(f)):
        x=m.get(int(o))
        if x and r and x[1] not in seen:
            seen.add(x[1])
            if x[1] in g: R.append((int(o),x[0],x[1],g[x[1]],r.split()))
            else: nogr+=1
print('roll+GR',len(R),'roll tanpa GR101',nogr)
jr=C.defaultdict(list); jr3=C.defaultdict(list)
for o,mat,ch,d,t in R:
    if mat[:2]=='JR' and len(t)>=4:
        jr[tuple(t[:4])].append((dt(d),ch,mat)); jr3[(t[0],t[2],t[3])].append((dt(d),ch,mat,t[1]))
print('JR',sum(map(len,jr.values())),'kunci',len(jr))
out=[];st=C.Counter()
for o,mat,ch,d,t in R:
    if mat[:2]!='SR' or d<'2025': continue
    if len(t)<6: st[d[:4],'format lain']+=1; continue
    x=dt(d)
    c=[j for j in jr.get(tuple(t[:4]),[]) if -2<=x-j[0]<900]; how='4'
    if not c:
        c=[j for j in jr3.get((t[0],t[2],t[3]),[]) if -2<=x-j[0]<900]; how='3'
        if len(set(j[1] for j in c))>1: c=[];how='ambigu'
    if not c:
        k='9xx' if t[3]>='900' else how if how=='ambigu' else 'tak ketemu'
        st[d[:4],k]+=1; out.append((o,mat,ch,d,t,None,None,k)); continue
    j=max(c); st[d[:4],'cocok'+how]+=1
    out.append((o,mat,ch,d,t,j[1],x-j[0],how))
for k in sorted(st): print(k,st[k])
pickle.dump((out,dict(jr)),open('an.pkl','wb'))
