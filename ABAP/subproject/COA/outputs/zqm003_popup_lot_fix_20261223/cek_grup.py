import re
import sys
from collections import Counter
c=Counter()
P=lambda t: t if t.startswith('out') else f'out_{t}_patch'
for t in (sys.argv[1:] or ['dev','sbx']):
  import os
  for f in sorted(os.listdir(f'{P(t)}')):
    part={};key=None;keys=[]
    for l in open(f'{P(t)}/{f}',errors='replace'):
      l=l.rstrip('\n')
      if l.startswith('P|KEY|'): part={}; key=l; keys.append((key,part))
      elif key and l.startswith('R|LOTP|'): p=l.split('|',4); part[p[2]]=part.get(p[2],'')+p[4][:-1]
    for k,pt in keys:
      rows=[dict(z.split('=',1) for z in s.split('~') if '=' in z) for s in pt.values()]
      for r in rows:
        if r['USED']!='Ya' or 'cycle' in r.get('REMARK','') or 'sebelumnya' in r.get('REMARK',''): continue
        n=r['INSLOT'].lstrip('0'); g=[r]+[q for q in rows if q is not r and re.search('lot '+n+r'\b',q.get('REMARK',''))]
        try: v=[float(q['OWNVAL'].replace(',','')) for q in g if q.get('OWNVAL','').strip()]; V=float(r['CMICMIT'].replace(',',''))
        except ValueError: c['kode']+=1; continue
        if not v: c['kosong']+=1; print('KOSONG',f,k,r); continue
        d=len(r['CMICMIT'].strip().split('.')[1]) if '.' in r['CMICMIT'] else 0
        ok=abs(sum(v)/len(v)-V)<=0.5*10**-d+0.0006; c['grup cocok' if ok else 'grup BEDA']+=1; c['multi-lot']+=len(v)>1
        if not ok: print('BEDA',f,k,V,v,[q['INSLOT'] for q in g])
print(c)
