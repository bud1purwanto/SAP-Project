"""Run from evidence directory, Python 3 without -O."""
import json, re
from pathlib import Path
from decimal import Decimal as D, ROUND_HALF_UP
assert __debug__
def popup(s):
    result={}
    for part in s.split('P|KEY|')[1:]:
        k,val=part.splitlines()[0].split('|')
        assert k not in result
        chunks={}
        for i,j,x in re.findall(r'^R\|LOTP\|(\d+)\|(\d+)\|(.*)\$$',part,re.M):
            a=chunks.setdefault(int(i),[])
            assert len(a)+1==int(j)
            a.append(x)
        assert len(chunks)==int(part.splitlines()[1].split('|')[2])
        rows=[dict(z.split('=',1) for z in ''.join(a).split('~') if '=' in z) for a in chunks.values()]
        result[k]=(val,rows)
    return result
for env in ['dev','sbx']:
    a,b=[Path('out_'+env+'_'+v) for v in ('orig','patch')]
    assert sorted(p.name for p in a.glob('*.txt'))==sorted(p.name for p in b.glob('*.txt'))
    for p in a.glob('*.txt'):
        s=(b/p.name).read_text()
        assert s.rstrip().endswith('END|') and p.read_text().rstrip()==(s.split('P|KEY|')[0]+'END|' if 'P|KEY|' in s else s.rstrip()),p
for p in Path('out_sbx_live').glob('*.txt'):
    def normalize(s):
        return re.sub(r'^H\|LOTP\|REMARK\|.*\n','',s,flags=re.M).replace(' ; juga grup lot',', juga grup lot')
    a,b=[x.read_text() for x in (p,Path('out_sbx_patch')/p.name)]
    assert a.split('P|KEY|')[0]==b.split('P|KEY|')[0]
    assert normalize(str(popup(a)))==normalize(str(popup(b))),p
print('Baseline and live OK')
for case in json.loads(Path('review_dev.json').read_text()):
    do=case['doid']
    for k,(val,rows) in popup(Path('out_dev_patch',do+'.txt').read_text()).items():
        mic=k.split('/')[-1]
        if mic[:4] not in {'SEWE','SEC7','SEAI'} or not mic.endswith(('MVTR','O2TR')): continue
        lots={v['PRUEFLOS']:v['MERKNR'] for v in case['QAMV'] if v['VERWMERKM']==(mic.replace('SEAI','SE1A') if v['PRUEFLOS'] in ('050001568975','050001568976') else mic)}
        assert len(lots)==len(rows)==len(set(r['INSLOT'] for r in rows))
        source=[]
        for r in rows:
            lot=r['INSLOT']
            def matches(x): return x['PRUEFLOS']==lot and x['MERKNR']==lots[lot]
            cycles=[x for x in case['QASE'] if matches(x) and not x['ATTRIBUT']]
            own=r.get('OWNVAL','').strip()
            if do=='0085461246':
                if lot=='050001577600':
                    x,=[x for x in case['QAMR'] if matches(x)]
                    n=D(x['MITTELWERT'])
                    assert r['USED']=='Sibling' and D(own)==n.quantize(D('.001'),ROUND_HALF_UP)
                    source.append(n)
                else:
                    assert not cycles and not own and not any(matches(x) and int(x['ANZWERTG']) for x in case['QAMR'])
                    assert r['USED']==('Ya' if lot=='050001568885' else 'Tidak')
                continue
            if not cycles:
                assert r['USED']=='Tidak' and not own and not r.get('CMICMIT','').strip() and r['REMARK']=='Belum ada hasil barrier'
                continue
            n=D(max(cycles,key=lambda x:x['DETAILERG'])['MESSWERT'])
            assert r['USED']=='Ya' and own==r['CMICMIT'].strip()==format(n,'.3f') and r['REMARK']=='Hasil cycle terakhir'
            source.append(n)
        assert (sum(source)/len(source)).quantize(D('.01'),ROUND_HALF_UP)==D(val)
        print(k,len(rows),len(source),val)
# Independent reference only. No patched PRD execution.
raw=Path('../cek_popup_ewb_prd_20261223/data_prd.txt').read_text().splitlines()
for mk,expected in [('0080',['0.242','0.201']),('0090',['0.171','0.258'])]:
    values={}
    for suffix in ('685','686','689','691','730','731','769','770'):
        lot='050001581'+suffix
        line,=[x for x in raw if x.startswith(lot+'|') and ' | QASE ' in x]
        cycles=[(int(d),D(v)) for m,p,d,a,v in (s.split('/') for s in line.split(' | QASE ')[1].split()) if m==mk and not a]
        if cycles: values[lot]=max(cycles)[1]
    assert values==dict(zip(['050001581730','050001581769'],map(D,expected)))
    print('PRD reference',mk,sum(values.values())/2)
