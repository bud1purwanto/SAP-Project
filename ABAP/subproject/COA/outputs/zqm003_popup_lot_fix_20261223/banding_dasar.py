import sys
from pathlib import Path
a=sys.argv[1].split(','); b=sys.argv[2]; n=isi=0
for p in sorted(Path(b).glob('*.txt')):
    q=next((Path(d)/p.name for d in a if (Path(d)/p.name).exists()),None)
    if not q: print('tanpa pembanding',p.name); continue
    f=lambda x: x.read_text(errors='replace').split('P|KEY|')[0].replace('END|','').rstrip()
    x,y=f(q),f(p); n+=1; isi+='N|IT_DATA|0' not in x
    if x!=y: X,Y=x.split('\n'),y.split('\n'); print('BEDA',p.name,[l for l in X if l not in Y][:2],[l for l in Y if l not in X][:2])
print('DO dibanding',n,'berisi',isi)
