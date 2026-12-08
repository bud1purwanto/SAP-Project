"""(rev 8 Des: 3 kolom label | : | nilai, baris lanjutan rata nilai)
Ganti header template ZQMF_COA / ZQMF_COA_EXPORT dengan TABLE (baris tumbuh).
Usage: python3 build_sf_hdr_table.py <in.xml> <out.xml> dom|exp
- Parameter baru opsional HDR_TEXT (STRING): baris "label TAB nilai" dipisah NEWLINE.
- HDR_TEXT kosong -> header dibentuk dari parameter lama (hasil sama dengan template lama).
"""
import sys, copy, re
import xml.etree.ElementTree as ET
SFNS='urn:sap-com:SmartForms:2000:internal-structure'; DNS='urn:sap-com:sdixml-ifr:2000'
SF='{%s}'%SFNS; D='{%s}'%DNS
ET.register_namespace('sf',SFNS); ET.register_namespace('',DNS)
src, dst, kind = sys.argv[1:4]
raw = open(src,encoding='utf-8').read()
tree = ET.ElementTree(ET.fromstring(raw)); root = tree.getroot()
FORM = root.findtext(D+'HEADER/'+D+'FORMNAME')

def obj(n):
    o=n.find(SF+'OBJ'); return o[0] if o is not None and len(o) else None
def iname(n):
    e=obj(n); return None if e is None else e.findtext(D+'NAME/'+D+'INAME')
def all_nodes(n):
    yield n
    e=obj(n)
    if e is not None:
        for pc in e.findall(SF+'PROC_CTRL/'+SF+'NODE'): yield from all_nodes(pc)
    s=n.find(SF+'SUCC')
    if s is not None:
        for it in s.findall(SF+'item'):
            c=it.find(SF+'NODE')
            if c is not None: yield from all_nodes(c)
pt = root.find('.//'+SF+'PAGETREE/'+SF+'NODE')
nodes = {iname(n): n for n in all_nodes(pt) if iname(n)}
used = set(e.text for e in root.iter(D+'INAME') if e.text)
def el(tag, text=None, ns=D):
    x=ET.Element(ns+tag)
    if text is not None: x.text=text
    return x
def rename_all(node, mapping):
    for e in node.iter(D+'INAME'):
        if e.text in mapping: e.text = mapping[e.text]
def set_caption(sec, cap):
    c=sec.find(D+'CAPTION')
    if c is not None: c.text=cap
    for c in sec.iter(D+'CAPTION'): c.text=cap

# ---- 1) interface + global data
intf = root.find(D+'INTERFACE')
items = list(intf)
pos = next(i for i,x in enumerate(items) if x.findtext(D+'IOTYPE')=='X')
it = el('item'); 
for t,v in [('IOTYPE','I'),('NAME','HDR_TEXT'),('TYPING','TYPE'),('TYPENAME','STRING'),('OPTIONAL','X')]:
    it.append(el(t,v))
intf.insert(pos, it)
gd = root.find(D+'GDATA')
for nm,tp in [('GT_HDR','TIHTTPNVP'),('GS_HDR','IHTTPNVP')]:
    it=el('item')
    for t,v in [('NAME',nm),('TYPING','TYPE'),('TYPENAME',tp)]: it.append(el(t,v))
    gd.append(it)

# ---- 2) cari node header lama di MAIN
rc = None
for n in all_nodes(pt):
    if iname(n)=='MAIN':
        rc = obj(n).find(SF+'PROC_CTRL/'+SF+'NODE')
succ = rc.find(SF+'SUCC')
if kind=='dom':
    old = ['%TEMPLATE1']
else:
    old = ['%%TEMPLATE_MAIN_%02d'%i for i in range(1,6)]+['%%TEMPLATE_EXTRA_%02d'%i for i in range(1,12)]
sitems = succ.findall(SF+'item')
idx = [i for i,x in enumerate(sitems) if iname(x.find(SF+'NODE')) in old]
assert len(idx)==len(old) and idx==list(range(idx[0],idx[0]+len(idx))), (idx, old)
first = idx[0]
for i in idx: succ.remove(sitems[i])

# ---- 3) node CODE pengisi GT_HDR (klon %CODE1)
code_node = copy.deepcopy(nodes['%CODE1'])
ce = obj(code_node)
rename_all(code_node, {'%CODE1':'%CODE_HDR'})
set_caption(ce, 'Header rows (Width panjang tidak terpotong)')
pl = ce.find(D+'PLIST'); [pl.remove(x) for x in list(pl)]
if kind=='dom':
    ins = ['HDR_TEXT','CUSTOMER','DELIVERY','PRODUCT','QUANTITY','WIDTH']
else:
    ins = ['HDR_TEXT','CUSTOMER','DELIVERY','PRODUCT','QUANTITY','WIDTH'] + \
          ['H_LABEL%d'%i for i in range(1,6)] + \
          ['EXTRA_LABEL%d'%i for i in range(1,12)] + ['EXTRA_VALUE%d'%i for i in range(1,12)]
for o in ins:
    x=el('item'); x.append(el('OPD',o)); x.append(el('OUTIN','I')); pl.append(x)
x=el('item'); x.append(el('OPD','GT_HDR')); x.append(el('OUTIN','O')); pl.append(x)
L = ["* 08/12/2026: header sebagai tabel agar nilai panjang (Width)",
     "* turun baris tanpa menumpuk. HDR_TEXT = label TAB nilai per baris.",
     "DATA: LT_HDRL TYPE STANDARD TABLE OF STRING,",
     "      LV_HDRL TYPE STRING,",
     "      LV_C40 TYPE CHAR40,",
     "      LS_HROW TYPE IHTTPNVP.",
     "REFRESH GT_HDR.",
     "IF HDR_TEXT IS NOT INITIAL.",
     "  SPLIT HDR_TEXT AT CL_ABAP_CHAR_UTILITIES=>NEWLINE",
     "    INTO TABLE LT_HDRL.",
     "  LOOP AT LT_HDRL INTO LV_HDRL.",
     "    CHECK LV_HDRL IS NOT INITIAL.",
     "    CLEAR LS_HROW.",
     "    SPLIT LV_HDRL AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB",
     "      INTO LS_HROW-NAME LS_HROW-VALUE.",
     "    CONDENSE: LS_HROW-NAME, LS_HROW-VALUE.",
     "    APPEND LS_HROW TO GT_HDR.",
     "  ENDLOOP.",
     "ELSE."]
def add(lbl_expr, val_expr, cond=None, ind='  '):
    out=[]
    if cond: out.append(ind+'IF %s IS NOT INITIAL.'%cond); ind2=ind+'  '
    else: ind2=ind
    out += [ind2+'CLEAR LS_HROW.', ind2+'LS_HROW-NAME = %s.'%lbl_expr, ind2+'LS_HROW-VALUE = %s.'%val_expr,
            ind2+'CONDENSE LS_HROW-VALUE.', ind2+'APPEND LS_HROW TO GT_HDR.']
    if cond: out.append(ind+'ENDIF.')
    return out
if kind=='dom':
    L += add("'Customer'","CUSTOMER")
    L += ["  WRITE DELIVERY TO LV_C40."]
    L += add("'Delivery Number'","LV_C40")
    L += add("'Product'","PRODUCT")
    L += ["  CLEAR LS_HROW.", "  LS_HROW-NAME = 'Quantity'.", "  LV_C40 = QUANTITY.", "  CONDENSE LV_C40.",
          "  CONCATENATE LV_C40 'kg' INTO LS_HROW-VALUE SEPARATED BY SPACE.", "  APPEND LS_HROW TO GT_HDR."]
    L += ["  CLEAR LS_HROW.", "  LS_HROW-NAME = 'Width'.", "  LS_HROW-VALUE = WIDTH.", "  CONDENSE LS_HROW-VALUE.",
          "  CONCATENATE LS_HROW-VALUE 'mm' INTO LS_HROW-VALUE", "    SEPARATED BY SPACE.", "  APPEND LS_HROW TO GT_HDR."]
else:
    for i,v in enumerate(['CUSTOMER','DELIVERY','PRODUCT','QUANTITY','WIDTH'],1):
        L += add('H_LABEL%d'%i, v, cond='H_LABEL%d'%i)
    for i in range(1,12):
        L += add('EXTRA_LABEL%d'%i, 'EXTRA_VALUE%d'%i, cond='EXTRA_LABEL%d'%i)
L += ["ENDIF."]
cd = ce.find(D+'CODE'); [cd.remove(x) for x in list(cd)]
for l in L: cd.append(el('item', l))

# ---- 4) node TABLE (klon %TABLE1)
tnode = copy.deepcopy(nodes['%TABLE1'])
mapping={}
cnt=[0]
def newname(base):
    cnt[0]+=1
    n='%%%s_%02d'%(base,cnt[0])
    while n in used: cnt[0]+=1; n='%%%s_%02d'%(base,cnt[0])
    used.add(n); return n
sec = obj(tnode)
sec.find(D+'NAME/'+D+'INAME').text='%TBL_HDR'
set_caption(sec,'Header COA (baris tumbuh)')
for t in sec.iter(D+'INAME'):
    if t.text=='%TABLE1': t.text='%TBL_HDR'
sec.find(D+'TABNAME').text='GT_HDR'
sec.find(D+'TABHEADER').text='GS_HDR'
pat=sec.find(D+'PATTERN'); pat.find(D+'FRAME').text='0.00'; pat.find(D+'U_FRAME').text='PT'
sec.find(D+'WIDTH').text='15.00'
dl=sec.find(D+'DYNLINES'); [dl.remove(x) for x in list(dl)]
x=el('item'); [x.append(el(a,b)) for a,b in [('NAME','%LHDR'),('DEFAULTVAL','X'),('SHADING','000')]]; dl.append(x)
cells=sec.find(D+'CELLS'); tmpl=[c for c in cells if c.findtext(D+'NAME')=='%LTYPE2'][0]
[cells.remove(c) for c in list(cells)]
for nr,w in [('001','5.00'),('002','0.25'),('003','9.75')]:
    c=copy.deepcopy(tmpl); c.find(D+'NAME').text='%LHDR'; c.find(D+'COLUMNNR').text=nr; c.find(D+'CWIDTH').text=w
    cells.append(c)
# hapus border semua sisi pada OUTATTR tabel (frame 0)
tsucc=tnode.find(SF+'SUCC')
evs=tsucc.findall(SF+'item')
for e in evs:
    en=e.find(SF+'NODE')
    if obj(en).findtext(D+'EVTYPE')!='B': tsucc.remove(e)
ev=[e.find(SF+'NODE') for e in tsucc.findall(SF+'item')][0]
row=[i.find(SF+'NODE') for i in ev.find(SF+'SUCC').findall(SF+'item')]
assert len(row)==1; row=row[0]
row.find(SF+'OUTATTR/'+SF+'OUTATTR/'+D+'T_LINETYPE').text='%LHDR'
rsucc=row.find(SF+'SUCC'); citems=rsucc.findall(SF+'item')
for c in citems[3:]: rsucc.remove(c)
for k,(c,txt) in enumerate(zip(citems[:3],['<H1>&GS_HDR-NAME&</>','<H1>:</>','<H1>&GS_HDR-VALUE&</>'])):
    cn=c.find(SF+'NODE'); cs=cn.find(SF+'SUCC')
    kids=cs.findall(SF+'item')
    # sisakan 1 node teks
    textkids=[i for i in kids if i.find(SF+'NODE').findtext(D+'NODETYPE')=='TI']
    for i in kids:
        if i is not textkids[0]: cs.remove(i)
    tn=textkids[0].find(SF+'NODE'); te=obj(tn)
    if te.find(D+'NOLANGUAGE') is None:
        te.insert(list(te).index(te.find(D+'CAPTION'))+1, el('NOLANGUAGE','X'))
    tt=te.find(D+'T_TEXT')
    if tt is not None: te.remove(tt)
    tx=te.find(D+'TEXT'); [tx.remove(i) for i in list(tx)]
    i=el('item'); i.append(el('TDFORMAT','D2')); i.append(el('TDLINE',txt)); tx.append(i)
    set_caption(te, ['Label header','Titik dua','Nilai header'][k])
# nama unik untuk semua INAME di subtree tabel (kecuali %TBL_HDR)
for e in tnode.iter(D+'INAME'):
    if e.text and e.text!='%TBL_HDR':
        if e.text not in mapping:
            base = re.sub(r'[^A-Z]','',e.text.upper())[:8] or 'N'
            mapping[e.text]=newname('H'+base)
        e.text=mapping[e.text]
# ---- 5) sisipkan
for k,n in enumerate([code_node,tnode]):
    it=ET.Element(SF+'item'); it.append(n); succ.insert(first+k,it)

xml = ET.tostring(root, encoding='unicode')
# pertahankan deklarasi XML asli
decl = raw[:raw.index('?>')+2] if raw.startswith('<?xml') else '<?xml version="1.0" encoding="utf-8"?>'
open(dst,'w',encoding='utf-8').write(decl+xml)
print(FORM,'OK first',first,'removed',len(old),'map',len(mapping))
