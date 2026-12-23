import os,re,sys,collections
tot=collections.Counter(); ex=collections.defaultdict(list)
def num(x):
    x=x.strip()
    try: return float(x.replace(',',''))
    except: return None
for t in (sys.argv[2:] or ['dev','sbx']):
    a,b=(t,t) if t.startswith('out') else (f'out_{t}_orig',f'out_{t}_patch'); same=0; isi=0; H=0
    for f in sorted(os.listdir(a)):
        x=open(f'{a}/{f}',errors='replace').read().split('\n'); y=open(f'{b}/{f}',errors='replace').read().split('\n')
        i=next((k for k,l in enumerate(y) if l.startswith('P|KEY|')),None)
        base=y if i is None else y[:i]+['END|','']
        if x==base: same+=1
        else: print('BEDA',t,f,[l for l in x if l not in base][:3],[l for l in base if l not in x][:3])
        isi+=any(re.match(r'N\|IT_DATA\|[1-9]',l) for l in x); H+=sum(l.startswith('H|') for l in x)
        do=f[:-4]
        if not any(do in l for l in x if l.startswith('R|IT_DATA')) and any(re.match(r'N\|IT_DATA\|[1-9]\d?\d?$',l) for l in x): print('TERTUKAR?',t,f)
        if i is None: continue
        key=None; rows=[]; 
        def done():
            if not key: return
            k,v=key; tot['mic']+=1
            ya=[r for r in rows if r.get('USED')=='Ya']; vals=[num(r.get('CMICMIT','')) for r in ya]
            kind='B' if any('cycle' in r.get('REMARK','') for r in rows) else 'S/J'
            tot['kind '+kind]+=1
            for r in rows:
                tot[re.sub(r'\d{6,}','#',r.get('REMARK','-'))]+=1
                if 'sebelumnya' in r.get('REMARK',''): ex['JR'].append((t,k,v,r))
                if r.get('USED')=='Sibling': ex['SIB'].append((t,k,v,r))
                if kind=='B': ex['BAR'].append((t,k,v,r))
            V=num(v)
            if vals and None not in vals and V is not None:
                m=sum(vals)/len(vals); d=len(v.split('.')[1]) if '.' in v else 0
                tol=0.5*10**-d + (0.5*10**-d if kind!='B' else 0.0005)+1e-9
                tot['avg cocok' if abs(m-V)<=tol else 'avg BEDA']+=1
                if abs(m-V)>tol: ex['BEDA'].append((t,k,v,m,[(r.get('INSLOT'),r.get('CMICMIT')) for r in ya]))
            elif not ya: tot['tanpa Ya (Value 0)' if V==0 else 'tanpa Ya tapi Value ada']+=1; (V==0) or ex['NOYA'].append((t,k,v,rows))
        part={}
        def flush():
            for n in sorted(part): 
                s=''.join(part[n]); rows.append(dict(z.split('=',1) for z in s.split('~') if '=' in z))
        for l in y[i:]:
            if l.startswith('P|KEY|') or l=='END|':
                flush(); done(); part={}; rows=[]
                key=None if l=='END|' else (l.split('|')[2],l.split('|')[3])
            elif l.startswith('R|LOTP|'):
                p=l.split('|',4); part.setdefault(int(p[2]),[]).append(p[4][:-1])
    print(t,'DO',len(os.listdir(a)),'berisi',isi,'identik',same,'kolom',H)
for k,v in tot.most_common(): print(v,k)
for k in ex: print('\n==',k,len(ex[k])); [print(z) for z in ex[k][:int(sys.argv[1]) if len(sys.argv)>1 else 8]]
