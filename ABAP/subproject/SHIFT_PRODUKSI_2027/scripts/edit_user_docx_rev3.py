"""Revisi rev3 Word user (15 Des 2026): tabel perbandingan 5 kolom (jadwal jam As-Is/To-Be) + tabel ZGROUP As-Is.
Usage: python3 edit_user_docx_rev3.py <unpacked_dir_of_rev2>"""
import sys, copy, os
from lxml import etree
from PIL import Image
D=sys.argv[1]
QA='/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/screenshot_qa_20261215/'
NS={'w':'http://schemas.openxmlformats.org/wordprocessingml/2006/main','wp':'http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing',
    'a':'http://schemas.openxmlformats.org/drawingml/2006/main','pic':'http://schemas.openxmlformats.org/drawingml/2006/picture',
    'r':'http://schemas.openxmlformats.org/officeDocument/2006/relationships'}
W='{%s}'%NS['w']; R='{%s}'%NS['r']
docf=D+'/word/document.xml'; relf=D+'/word/_rels/document.xml.rels'
t=etree.parse(docf); rels=etree.parse(relf)
def txt(e): return ''.join(x.text or '' for x in e.iter(W+'t'))
def P(start,exact=False):
    c=[p for p in t.iter(W+'p') if (txt(p)==start if exact else txt(p).startswith(start))]
    assert len(c)==1,(start,len(c)); return c[0]
def drop(e): e.getparent().remove(e)
def unhl(e):
    for h in list(e.iter(W+'highlight')): drop(h)
def set_text(p,text):
    runs=p.findall(W+'r'); base=copy.deepcopy(runs[0])
    for r in runs: drop(r)
    for x in list(base): 
        if x.tag!=W+'rPr': drop(x)
    tt=etree.SubElement(base,W+'t'); tt.text=text; tt.set('{http://www.w3.org/XML/1998/namespace}space','preserve')
    p.append(base); unhl(p); return p
def rid_target(rid):
    for r in rels.getroot():
        if r.get('Id')==rid: return r.get('Target')
def img_para(p): return p.find('.//a:blip',NS) is not None
def replace_img(p,png,name):
    blip=p.find('.//a:blip',NS); rid=blip.get(R+'embed'); tgt=rid_target(rid)
    Image.open(QA+png).convert('RGB').save(D+'/word/'+tgt,'PNG')
    fit(p,QA+png,name)
def fit(p,path,name):
    w,h=Image.open(path).size
    ext=p.find('.//wp:extent',NS); cx=int(ext.get('cx')); cy=int(cx*h/w)
    ext.set('cy',str(cy)); a=p.find('.//a:xfrm/a:ext',NS); a.set('cx',str(cx)); a.set('cy',str(cy))
    p.find('.//pic:cNvPr',NS).set('name',name)
nid=[100]
def new_img_para(template,png,cx_cm=16):
    p=copy.deepcopy(template); n=len(os.listdir(D+'/word/media'))+1
    tgt='media/image%d.png'%(n+20); Image.open(QA+png).convert('RGB').save(D+'/word/'+tgt,'PNG')
    rid='rIdQA%d'%n; etree.SubElement(rels.getroot(),'{http://schemas.openxmlformats.org/package/2006/relationships}Relationship',
        Id=rid,Type='http://schemas.openxmlformats.org/officeDocument/2006/relationships/image',Target=tgt)
    p.find('.//a:blip',NS).set(R+'embed',rid)
    nid[0]+=1; p.find('.//wp:docPr',NS).set('id',str(nid[0])); p.find('.//wp:docPr',NS).set('name','Picture %d'%nid[0])
    for b in p.iter(W+'lastRenderedPageBreak'): drop(b)
    ext=p.find('.//wp:extent',NS); ext.set('cx',str(int(cx_cm*360000))); fit(p,QA+png,png); return p
def clone_text(template,text,bold_prefix=None):
    p=copy.deepcopy(template)
    for r in p.findall(W+'r'): drop(r)
    if bold_prefix:
        r=etree.SubElement(p,W+'r'); rp=etree.SubElement(r,W+'rPr'); etree.SubElement(rp,W+'b')
        x=etree.SubElement(r,W+'t'); x.text=bold_prefix; x.set('{http://www.w3.org/XML/1998/namespace}space','preserve')
    r=etree.SubElement(p,W+'r'); x=etree.SubElement(r,W+'t'); x.text=text; x.set('{http://www.w3.org/XML/1998/namespace}space','preserve')
    return p
def caption(template,text): return set_text(copy.deepcopy(template),text)

def set_cell(tc,lines):
    ps=tc.findall(W+'p'); p=ps[0]
    for q in ps[1:]: drop(q)
    runs=p.findall(W+'r'); base=copy.deepcopy(runs[0])
    for r in runs: drop(r)
    for x in list(base):
        if x.tag!=W+'rPr': drop(x)
    for i,l in enumerate(lines):
        if i: etree.SubElement(base,W+'br')
        x=etree.SubElement(base,W+'t'); x.text=l; x.set('{http://www.w3.org/XML/1998/namespace}space','preserve')
    p.append(base)

def tbl_of(text):
    for tb in t.iter(W+'tbl'):
        if txt(tb.find(W+'tr')).startswith(text): return tb
    raise Exception(text)
def rebuild(tb,header,rows,ratios):
    grid=tb.find(W+'tblGrid'); total=sum(int(g.get(W+'w')) for g in grid)
    ws=[int(total*r/sum(ratios)) for r in ratios]
    for g in list(grid): drop(g)
    for w in ws: etree.SubElement(grid,W+'gridCol').set(W+'w',str(w))
    trs=tb.findall(W+'tr'); htmpl,btmpl=trs[0],trs[1]
    for r in trs: drop(r)
    def mk(tmpl,vals):
        r=copy.deepcopy(tmpl); cs=r.findall(W+'tc'); c0=copy.deepcopy(cs[0])
        for c in cs: drop(c)
        for w,v in zip(ws,vals):
            c=copy.deepcopy(c0); c.find(W+'tcPr/'+W+'tcW').set(W+'w',str(w))
            set_cell(c,v if isinstance(v,list) else [v]); r.append(c)
        return r
    tb.append(mk(htmpl,header))
    for v in rows: tb.append(mk(btmpl,v))
R5=[3,2.2,3,2.2,3.3]
# label
rebuild(tbl_of('Jam Execute di ZPP_RE'),['Jam Execute di ZPP_RE','Jadwal As-Is','Tercetak As-Is','Jadwal To-Be','Tercetak To-Be'],[
 ['06:58','00:00–07:00','I + Group Shift I','23:00–07:00','I + Group Shift I (tetap)'],
 ['09:15','07:00–15:30','II + Group Shift II','07:00–15:00','II + Group Shift II (tetap)'],
 ['15:10','07:00–15:30','II + Group Shift II','15:00–23:00','III + Group Shift III'],
 ['15:45','15:30–24:00','"-" + Group (Shift III tidak tercetak)','15:00–23:00','III + Group Shift III'],
 ['23:30 tanggal 31 Des','15:30–24:00','"-" + Group','23:00–07:00','I + Group Shift I tanggal 1 Jan']],R5)
# ZPP011
rebuild(tbl_of('Kejadian'),['Kejadian','Jadwal As-Is','Tampil As-Is','Jadwal To-Be','Tampil To-Be'],[
 ['Roll selesai 06:55, GR 07:05','00:00–07:00','Shift1 + Group Shift I','23:00–07:00','Shift1 + Group Shift I (tetap)'],
 ['Roll selesai 15:10','07:00–15:30','Shift2 + Group Shift II','15:00–23:00','Shift3 + Group Shift III'],
 ['Roll selesai 23:30 tgl 31 Des, GR 00:10 tgl 1 Jan','15:30–24:00','Shift3, Group diambil dari tanggal 1 Jan','23:00–07:00','Shift1 + Group Shift I yang mulai 31 Des 23:00']],R5)
# ZPP016N
rebuild(tbl_of('Jam GR slitting'),['Jam GR slitting','Jadwal As-Is','Tampil As-Is','Jadwal To-Be','Tampil To-Be'],[
 ['06:55','00:00–07:00','Shift 1','23:00–07:00','Shift 1'],
 ['07:05','07:00–15:30','Shift 2','07:00–15:00','Shift 2'],
 ['15:10','07:00–15:30','Shift 2','15:00–23:00','Shift 3'],
 ['23:15','15:30–24:00','Shift 3 tanggal yang sama','23:00–07:00','Shift 1 (mengikuti tanggal shift berikutnya)']],R5)
# ZGROUP: tabel As-Is sebelum To-Be
tobe=tbl_of('Tanggal'); intro=tobe.getprevious()
while intro.tag!=W+'p': intro=intro.getprevious()
s=txt(intro); assert 'Usulan isi file' in s, s
set_text(intro,s[:s.index('Usulan isi file')].rstrip()+' Perbandingan isi jadwal untuk pergantian tahun:')
asis=copy.deepcopy(tobe)
trs=asis.findall(W+'tr')
for r in trs[4:]: drop(r)
vals=[['31.12.2026','00:00','07:00','A','Shift I'],['31.12.2026','07:00','15:30','B','Shift II'],['31.12.2026','15:30','23:59','C','Shift III']]
for r,v in zip(trs[1:4],vals):
    for c,x in zip(r.findall(W+'tc'),v): set_cell(c,[x])
lab1=clone_text(intro,'',bold_prefix='Jadwal As-Is (isi SAP Production sekarang):')
lab2=clone_text(intro,'',bold_prefix='Jadwal To-Be (usulan, huruf Group hanya contoh):')
intro.addnext(lab1); lab1.addnext(asis); sp=clone_text(intro,''); asis.addnext(sp); sp.addnext(lab2)
t.write(docf,xml_declaration=True,encoding='UTF-8',standalone=True); rels.write(relf,xml_declaration=True,encoding='UTF-8',standalone=True)
print('ok')
