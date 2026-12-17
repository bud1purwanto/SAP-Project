import sys
S='/tmp/claude-1000/-data-Projects-SAP-ABAP/abf85e8c-81cd-4f05-a709-76e6f516abf6/scratchpad'
Z={ # (matnr,kunnr,mic):(lo,hi)  kunnr '' = umum
 ('SREZKI','','SVLCTSMD'):('16','26'),('SREZKI','','SVLCTSTD'):('20','30'),
}
cusmap={('SRAABI','1141000506'),('SRAABI','1141000026')}
for m,lo,hi in [('PAABTSMD','11','18'),('PAABTSTD','22','35'),('PAABELMD','120','240'),('PAABELTD','30','90'),('PAABSHMD','3.0','5.0'),('PAABSHTD','0.0','2.0'),('PAABHZ00','1.5','3.5'),('PAABG400','85','95'),('SAABSTTR','38','42'),('PAABFDNT','0.20','0.35')]:
    Z[('SRAABI','1141000506',m)]=(lo,hi)
def f(v):
    try: return float(v.strip())
    except: return v.strip()
def load(p):
    D={};A={}
    for l in open(p):
        c=[x.strip() for x in l.rstrip('\n').split('|')]
        if c[0]=='D': D[(c[1],c[3])]=(c[4],c[5],c[7] if len(c)>7 else '')
        if c[0]=='A': A.setdefault((c[1],c[2],c[3],c[11]),set()).add((c[4],c[5]))
    return D,A
print('| Sistem | DO | Material | Customer | MIC | Mapping L/U | ZQM003 sebelum | ZQM003 sesudah | ZQM002 | Status |')
print('|---|---|---|---|---|---|---|---|---|---|')
tot=ok=0
for sysn,T,d in [('QA','qa1217lim','0085051593'),('DEV','sbx1217lim','0085006289')]:
    D,O=load(f'{S}/r2/{T}/{d}.orig.txt'); _,N=load(f'{S}/r2/{T}/{d}.new.txt')
    for k in sorted(N):
        vb,mat,mic,kun=k
        if (mat,kun) in cusmap: exp=Z.get((mat,kun,mic))
        else: exp=Z.get((mat,'',mic))
        n=N[k]; o=O.get(k,set()); z=D.get((vb,mic))
        nn=list(n)[0]; oo=sorted(o)[0] if o else ('','')
        if exp:
            tot+=1
            good=len(n)==1 and f(nn[0])==f(exp[0]) and f(nn[1])==f(exp[1])
            ok+=good
            st='OK' if good else 'BEDA'
        else:
            st='tanpa limit mapping, '+('sama ZQM002' if z and f(nn[0])==f(z[0]) and f(nn[1])==f(z[1]) else 'BEDA ZQM002')
        print(f"| {sysn} | {vb[2:]} | {mat} | {kun} | {mic} | {'/'.join(exp) if exp else '-'} | {oo[0]} / {oo[1]} | {nn[0]} / {nn[1]} | {z[0]+' / '+z[1] if z else '-'} | {st} |")
print(f'\nMIC dengan limit mapping: {ok}/{tot} OK')
