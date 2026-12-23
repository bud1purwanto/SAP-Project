import sys,os,re,collections
a,b=sys.argv[1:3]
def rd(p): return [l.rstrip('\n') for l in open(p,encoding='utf8',errors='replace')]
same=isi=0;cells=0
for f in sorted(os.listdir(a)):
    x,y=rd(f'{a}/{f}'),rd(f'{b}/{f}')
    n=[l for l in x if l.startswith('N|IT_DATA|')]
    rows=int(n[0].split('|')[2]) if n else -1
    if rows>0: isi+=1
    h=[l for l in x if l.startswith('H|')]; cells+=len(h)
    if x==y: same+=1; continue
    hx={tuple(l.split('|')[1:3]):l for l in x if l[:2]=='H|'}; hy={tuple(l.split('|')[1:3]):l for l in y if l[:2]=='H|'}
    print('BEDA',f,[k for k in hx if hx[k]!=hy.get(k)], 'X-line sama:',[l for l in x if l[:2]=='X|']==[l for l in y if l[:2]=='X|'], 'N sama:',[l for l in x if l[:2]=='N|']==[l for l in y if l[:2]=='N|'])
print(a,'vs',b,'| DO',len(os.listdir(a)),'identik',same,'berisi data',isi,'| kolom dicek',cells)
