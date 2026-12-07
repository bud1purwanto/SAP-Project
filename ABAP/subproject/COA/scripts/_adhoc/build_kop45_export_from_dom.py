# Spacer %KOP45 untuk ZQMF_COA_EXPORT disalin dari kandidat domestik (tanpa node kondisi)
import re
d = open('ZQMF_COA_kop45p1_candidate.xml', encoding='utf8').read()
s = d.find('<INAME>%KOP45</INAME>'); a = d.rfind('<sf:item>', 0, s)
e = d.find('<sf:SUCC/></sf:NODE></sf:item>', s) + len('<sf:SUCC/></sf:NODE></sf:item>')
tpl = d[a:e].replace('<FORMNAME>ZQMF_COA</FORMNAME>', '<FORMNAME>ZQMF_COA_EXPORT</FORMNAME>')
assert '%COND' not in tpl and tpl.count('<sf:item>') == 1
x = open('ZQMF_COA_EXPORT_sandbox-new_before_kop45_20261207.xml', encoding='utf8').read()
w = x.find('<NODETYPE>WI</NODETYPE>'); k = '<NODETYPE>RC</NODETYPE><sf:SUCC>'
ins = x.find(k, w) + len(k)
open('ZQMF_COA_EXPORT_kop45p1_candidate.xml', 'w', encoding='utf8').write(x[:ins] + tpl + x[ins:])
print('ok', len(tpl))
