import sys
exp={tuple(l.split()[:2]):l.split()[2] for l in open('prd_expected.txt') if l.strip()}
got={}
for l in open(sys.argv[1]):
    p=l.strip().split('|')
    if len(p)>11: got[(p[2],p[5])]=(p[10],p[11])
same=0
for k,v in exp.items():
    g=got.get(k,('-','-'))
    ok=g[0]==v
    same+=ok
    if not ok: print('BEDA',k,'PRD',v,'target',g)
print(f'{same}/{len(exp)} sama; MIC target {len(got)}')
