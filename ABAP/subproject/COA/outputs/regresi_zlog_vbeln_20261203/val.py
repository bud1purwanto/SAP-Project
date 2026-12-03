import json,sys,collections
S=sys.argv[1]
def load(f):
    D=[];A=[]
    for l in open(f):
        p=[x.strip() for x in l.rstrip('\n').split('|')]
        if p[0]=='#D': D.append(p)
        elif p[0]=='#A': A.append(p)
    return D,A
res=[]
for sysn,fn,suf in [('DEV','zlog_dev.json','{d}_db.out'),('QA','zlog_qa.json','QA_{d}_patch.out')]:
    Z=[z for z in json.load(open(f'{S}/{fn}')) if z[5]!='X']
    byDO=collections.defaultdict(list)
    for z in Z: byDO[z[0]].append(z)
    for d,zs in byDO.items():
        D,A=load(f'{S}/out/'+suf.format(d=d))
        mics={z[2] for z in zs}
        for z in zs:
            v=z[7]
            d2=[x for x in D if x[2]==z[2] and x[3]==z[1]]
            a=[x for x in A if x[4]==z[2]]
            nv=collections.Counter(x[10] for x in a)
            ok2=all(x[5]==v for x in d2) and d2
            ok3=a and set(nv)=={v}
            res.append([sysn,d,z[1],z[2],v,len(d2),','.join(sorted({x[5] for x in d2})),len(a),dict(nv),'OK' if ok2 and ok3 else 'CEK'])
        bad=[x for x in A if x[10] and x[4] not in mics]
        res.append([sysn,d,'-','NV tanpa ZLOG',len(bad),'','','','','OK' if not bad else 'CEK'])
for r in res: print(*r,sep=' | ')
json.dump(res,open(f'{S}/val.json','w'))
