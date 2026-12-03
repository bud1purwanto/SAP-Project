import collections,sys
P=sys.argv[1]
def parse(f):
    d=collections.OrderedDict();cur=None
    for l in open(f):
        l=l.rstrip('\n').rstrip()
        if l.startswith('### '): cur=l[4:];d[cur]={'M':[],'A':[],'X':[]};continue
        if l.startswith('#M'): d[cur]['M'].append(l)
        elif l.startswith('#A'): d[cur]['A'].append(l)
        elif l.strip(): d[cur]['X'].append(l)
    return d
o=parse(P+'/rg_orig.txt');p=parse(P+'/rg_patch.txt')
print('| DO | ZQM002 baris | isi ZQM002 | urutan ZQM002 | ZQM003 baris | ZQM003 |')
print('|---|---|---|---|---|---|')
for do in o:
    a,b=o[do],p[do]
    isi = sorted(a['M'])==sorted(b['M'])
    urut = a['M']==b['M']
    alv = a['A']==b['A']
    alvs = sorted(a['A'])==sorted(b['A'])
    print(f"| {do} | {len(a['M'])}/{len(b['M'])} | {'SAMA' if isi else 'BEDA'} | {'SAMA' if urut else 'BEDA'} | {len(a['A'])}/{len(b['A'])} | {'SAMA' if alv else ('SAMA (urutan beda)' if alvs else 'BEDA')} |")
    if a['X'] or b['X']: print('   lain:',a['X'][:2],b['X'][:2])
