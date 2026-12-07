# Kandidat: MAIN kembali 1,5/25,5 cm + template kosong %KOP45 (1 baris 4,5 cm) di awal MAIN
import re, sys
F = sys.argv[1]
base = f'{F}_sandbox-new_before_kop45_20261207.xml'
x = open(base, encoding='utf8').read()
assert x.count('<WTOP>1.50</WTOP>') == 1 and x.count('<WHEIGHT>25.50</WHEIGHT>') == 1

def node_span(s, start):
    """start = index of '<sf:item>' wrapping the node; return end index after matching '</sf:item>'"""
    depth = 0; i = start
    for m in re.finditer(r'<sf:item>|</sf:item>|<sf:item/>', s[start:]):
        t = m.group(0)
        if t == '<sf:item>': depth += 1
        elif t == '</sf:item>': depth -= 1
        if depth == 0: return start + m.end()
    raise Exception('unbalanced')

w = x.find('<NODETYPE>WI</NODETYPE>')
se = x.find('<NODETYPE>SE</NODETYPE>', w)
item_start = x.rfind('<sf:item>', 0, se)
item_end = node_span(x, item_start)
tpl = x[item_start:item_end]
oldname = re.search(r'<sf:SECTION><NAME><INAME>([^<]+)</INAME>', tpl).group(1)
# potong SUCC (isi template) jadi kosong
succ = tpl.find('<sf:SUCC>')
if succ >= 0:
    # SUCC milik node SE ini = yang terakhir sebelum penutup </sf:NODE></sf:item>
    succ = tpl.rfind('<sf:SUCC>')
    # cari SUCC level node: setelah OBJ/OUTATTR; gunakan SUCC pertama sesudah </sf:OBJ>
    succ = tpl.find('<sf:SUCC>', tpl.find('</sf:OBJ>'))
    tail = tpl.rfind('</sf:NODE>')
    tpl = tpl[:succ] + '<sf:SUCC/>' + tpl[tail:]
# STATLINES: 1 baris 4,5 cm
sl = re.search(r'<STATLINES>.*?</STATLINES>', tpl, re.S).group(0)
first = re.search(r'<item>.*?</item>', sl[len('<STATLINES>'):], re.S).group(0)
line_name = re.search(r'<NAME>([^<]+)</NAME>', first).group(1)
first = re.sub(r'<LINETO>\d+</LINETO>', '<LINETO>001</LINETO>', first)
first = re.sub(r'<LHEIGHT>[^<]*</LHEIGHT>', '<LHEIGHT>4.50</LHEIGHT>', first)
first = re.sub(r'<U_LHEIGHT>[^<]*</U_LHEIGHT>', '<U_LHEIGHT>CM</U_LHEIGHT>', first)
tpl = tpl.replace(sl, '<STATLINES>' + first + '</STATLINES>')
# CELLS: 1 sel selebar template, tanpa garis
cells = re.search(r'<CELLS>.*?</BORDERS></item></CELLS>', tpl, re.S).group(0)
c1 = re.match(r'<CELLS>(<item>.*?</BORDERS></item>)', cells, re.S).group(1)
width = re.search(r'<WIDTH>([^<]+)</WIDTH>', tpl).group(1)
c1 = re.sub(r'<CWIDTH>[^<]*</CWIDTH>', f'<CWIDTH>{width}</CWIDTH>', c1, count=1)
c1 = re.sub(r'<U_CWIDTH>[^<]*</U_CWIDTH>', '<U_CWIDTH>CM</U_CWIDTH>', c1, count=1)
c1 = re.sub(r'<INTENSITY>\d+</INTENSITY>', '<INTENSITY>000</INTENSITY>', c1)
for t in ['LLEFT', 'LTOP', 'LRIGHT', 'LBOTTOM']:
    c1 = re.sub(rf'<{t}>[^<]*</{t}>', f'<{t}>0.00</{t}>', c1)
tpl = tpl.replace(cells, '<CELLS>' + c1 + '</CELLS>')
# nama & caption baru, hapus ID node
tpl = tpl.replace(f'<INAME>{oldname}</INAME>', '<INAME>%KOP45</INAME>')
tpl = re.sub(r'<CAPTION>[^<]*</CAPTION>', '<CAPTION>Spasi kop surat 4,5 cm (hal. 1)</CAPTION>', tpl)
tpl = re.sub(r' ID="[^"]*"', '', tpl)
# nama OUTATTR template juga harus unik
for oa in set(re.findall(r'<sf:OUTATTR><NAME><INAME>([^<]+)</INAME>', tpl)):
    tpl = tpl.replace(f'<INAME>{oa}</INAME>', '<INAME>%OUTATTR_KOP45</INAME>')
assert '%KOP45' not in x
# sisipkan sebagai anak pertama MAIN (sebelum %TEXTH)
rc = x.find('<NODETYPE>RC</NODETYPE><sf:SUCC>', w)
ins = rc + len('<NODETYPE>RC</NODETYPE><sf:SUCC>')
y = x[:ins] + tpl + x[ins:]
open(f'{F}_kop45p1_candidate.xml', 'w', encoding='utf8').write(y)
print(F, 'base template', oldname, 'line', line_name, 'width', width, 'len', len(tpl))
