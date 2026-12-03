import sys,collections
P=sys.argv[1]
def parse(f):
    d=collections.OrderedDict();cur=None
    for l in open(f):
        l=l.rstrip()
        if l.startswith('### '): cur=l[4:];d[cur]={'mat':'','in':False,'D':[],'end':False};continue
        if l.startswith('#EXEC'): d[cur]['mat']=l.split()[-1] if len(l.split())>1 else ''
        elif l.startswith('#MASUK0200'): d[cur]['in']=True
        elif l.startswith('#D'): d[cur]['D'].append(l)
        elif l.startswith('#END'): d[cur]['end']=True
    return d
def valid(D):
    rows=[r.split('|') for r in D]
    chk=[r for r in rows if r[2]=='X']
    for r in chk:
        v=r[4].strip()
        if v in ('-','','00000000','0','0.00','0.000'): return 'KOSONG'
    for r in chk:
        if r[3]!='X': continue
        mn,mx=r[5].strip(),r[6].strip()
        if not mn and not mx: continue
        try: v=float(r[4].replace(',','.').replace(' ',''))
        except: continue
        f=lambda s: float(s.replace(',','.')) if s else None
        try:
            a,b=f(mn),f(mx)
        except: continue
        if (a is not None and v<a) or (b is not None and v>b): return 'OUT LIMIT'
    return 'OK'
o=parse(P+'/re_orig.txt');p=parse(P+'/re_patch.txt')
print('| DO | Material | Validasi data (cek screen 2) | As-is masuk 0200 | Patch masuk 0200 | Sesuai |')
print('|---|---|---|---|---|---|')
for do in o:
    a,b=o[do],p[do]
    st=valid(a['D']) if a['in'] else 'tidak masuk (as-is)'
    exp = (st=='OK')
    ok = (b['in']==exp) and a['end'] and b['end']
    if b['in']: ok = ok and a['D']==b['D']
    print(f"| {do} | {a['mat']} | {st} | {'ya' if a['in'] else 'tidak'} | {'ya' if b['in'] else 'tidak'} | {'YA' if ok else 'TIDAK'} |")
