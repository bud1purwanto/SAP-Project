import re
from pathlib import Path
def popup(s):
    res={}
    for part in s.split('P|KEY|')[1:]:
        k,val=part.splitlines()[0].split('|'); ch={}
        for i,j,x in re.findall(r'^R\|LOTP\|(\d+)\|(\d+)\|(.*)\$$',part,re.M): ch.setdefault(int(i),[]).append(x)
        res[k]=(val,[dict(z.split('=',1) for z in ''.join(a).split('~') if '=' in z) for a in ch.values()])
    return res
def allpop():
    r={}
    for d in('out_sbx_live','out_sbx_live2','out_sbx_scan'):
        for p in sorted(Path(d).glob('*.txt')): r.update(popup(p.read_text(errors='replace')))
    return r
