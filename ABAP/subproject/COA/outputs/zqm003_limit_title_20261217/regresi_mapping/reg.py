import glob,os,sys
S=sys.argv[1]
def f(v):
    v=v.strip()
    try: return float(v)
    except: return v
def load(p):
    D={};A=[]
    for l in open(p):
        c=[x.strip() for x in l.rstrip('\n').split('|')]
        if c[0]=='D': D[(c[1],c[2],c[3])]=c
        if c[0]=='A': A.append(c)
    return D,A
print('| Sistem | DO | Baris ZQM003 | Limit berubah | Method berubah | Value/New Value berubah | Sesudah ≠ ZQM002 |')
print('|---|---|--:|--:|--:|--:|--:|')
for T,sysn in [('sbx1217lim','DEV'),('qa1217lim','QA')]:
    for p in sorted(glob.glob(f'{S}/r2/{T}/*.new.txt')):
        d=os.path.basename(p)[:10]
        D,N=load(p); _,O=load(p.replace('.new.','.orig.'))
        if not N: continue
        lim=meth=val=neq=0
        for o,n in zip(O,N):
            if (f(o[4]),f(o[5]))!=(f(n[4]),f(n[5])): lim+=1
            if o[6]!=n[6]: meth+=1
            if o[1:4]+o[7:]!=n[1:4]+n[7:]: val+=1
            z=D.get((n[1],n[2],n[3]))
            if z and ((f(z[4]),f(z[5]),z[6])!=(f(n[4]),f(n[5]),n[6])): neq+=1
        print(f'| {sysn} | {d[2:]} | {len(N)} | {lim} | {meth} | {val} | {neq} |')
