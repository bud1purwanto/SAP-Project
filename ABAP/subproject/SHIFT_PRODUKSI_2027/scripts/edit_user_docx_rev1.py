"""Revisi Word user dari file Baginda 15 Des 2026: hapus highlight merah, update highlight kuning,
ganti screenshot DEV/sandbox dengan QA, ZPP016N bertahap sampai Global by Shift.
Usage: python3 edit_user_docx_rev1.py <unpacked_dir>"""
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

STEP=P('1. Pilih Create Order'); CAP=P('Layar ZPP_RE (Recycle Execution)'); HEAD2=P('Langkah di ZPP_RE',True)

# 0. catatan sumber
set_text(P('Dicek di SAP Production pada 15 Desember 2026'),'Dicek di SAP Production pada 15 Desember 2026. Contoh layar dan data diambil dari SAP QA.')
# 1. tabel ringkasan
p=P('ZPP060 dan variannya per line'); [drop(r) for r in p.findall(W+'r') if txt(r)=='ZPP060N1']; set_text(p,'ZPP060 dan variannya per line')
p=P('Tidak. Cukup jadwal Group Januari diupload',True); set_text(p,'Tidak. Cukup update jadwal di tabel ZGROUP')
cell=p.getparent(); drop(P('Rev: Cukup update jadwal di tabel ZGROUP'))
for q in cell.findall(W+'p'):
    if q is not p and not txt(q).strip(): drop(q)
for key in ('Jadwal Group A/B/C/D','Rekap slitting scrap'):
    tr=P(key,True)
    while tr.tag!=W+'tr': tr=tr.getparent()
    drop(tr)
drop(P('Data yang dikirim ke laporan OLAP/dashboard'))
# 2. label recycle
p=P('Label tercetak otomatis setelah operator'); [drop(r) for r in p.findall(W+'r') if r.find('.//'+W+'highlight') is not None]
replace_img([q for q in t.iter(W+'p') if img_para(q)][0],'03_zpp_re_recycle_execution_qa.png','03_zpp_re_recycle_execution_qa.png')
set_text(CAP,'Layar ZPP_RE (Recycle Execution) di SAP QA. Tombol Execution memposting GR lalu mencetak label.')
p=P('Cetak ulang label: di menu awal ZPP_RE')
set_text(p,'Cetak ulang label: di menu awal ZPP_RE klik Report Table Log, isi Order Number atau Posting Date dan Plant, lalu tekan F8. '
 'Klik baris GR (MvT 101) yang labelnya ingin dicetak, lalu klik Print Label dan pilih printer. Hasil cetak ulang memakai aturan Shift dan Group yang sama dengan label asli, yaitu dari Entry Time.')
im=p.getnext(); assert img_para(im); replace_img(im,'13_zpp_re_report_qa.png','13_zpp_re_report_qa.png')
set_text(P('Report Recycle Execution di SAP DEV'),'Report Recycle Execution di SAP QA (Posting Date 16.11.2026, plant 2000). Entry Time 09:20:54 menghasilkan label IIA, Entry Time 16:02:36 menghasilkan -B.')
cap=P('Contoh label dari SAP DEV'); im=cap.getprevious(); assert img_para(im); replace_img(im,'01_label_recycle_qa.png','01_label_recycle_qa.png')
set_text(cap,'Contoh label dari SAP QA (print preview). Kotak merah = Shift + Group. GR 5000770686 dicatat 16.11.2026 09:20:54 tercetak IIA. '
 'GR 5000770688 dicatat 16:02:36 tercetak -B: Shift III tidak tercetak, hanya Group B.')
drop(P('Rev.: Ganti contoh gambarnya'))
drop(P('Jika jadwal baru berlaku pada data November'))
# 3. ZPP011
cap=P('ZPP011 di SAP DEV'); replace_img(cap.getprevious(),'06_zpp011_hasil_shift_group_qa.png','06_zpp011_hasil_shift_group_qa.png')
set_text(cap,'ZPP011 di SAP QA (plant 1000, Posting Date 16.04.2025). Finish Time 03:07–04:54 = Shift1 Group D, 08:52 = Shift2 Group A, 19:23–21:32 = Shift3 Group C.')
# 4. ZPP016N bertahap
cap=P('ZPP016N di SAP DEV'); oldimg=cap.getprevious(); assert img_para(oldimg)
seq=[clone_text(HEAD2,'Langkah di ZPP016N (contoh SAP QA, plant 2000, Production Date 12.05.2026)'),
 clone_text(STEP,'Isi Plant dan Production Date, lalu tekan F8.','1. '),
 new_img_para(oldimg,'09a_zpp016n_layar_pilihan_qa.png'),
 caption(CAP,'ZPP016N di SAP QA: layar pilihan.'),
 clone_text(STEP,'SAP menampilkan rekap per roll. Kolom Entry Time adalah jam GR slitting dicatat; jam inilah yang menentukan kolom Shift.','2. '),
 new_img_para(oldimg,'09b_zpp016n_rekap_qa.png'),
 caption(CAP,'Rekap per roll di SAP QA. Kotak merah = Entry Time, kotak biru = tombol Global by Shift.'),
 clone_text(STEP,'Klik tombol Global by Shift di toolbar.','3. '),
 clone_text(STEP,'Muncul popup Global Report By Shift: satu baris per line produksi dan material, dengan kolom Qty/Roll Shift 1, Shift 2, Shift 3 dan Total. Geser ke kanan untuk melihat kolom shift.','4. '),
 new_img_para(oldimg,'10_zpp016n_global_by_shift_qa.png',13),
 caption(CAP,'Global Report By Shift di SAP QA. Line KR CONVERTING: GR 15:28 masuk Shift 2 (1 roll), GR 15:30:27–15:37:59 masuk Shift 3 (5 roll). Dengan jadwal TO-BE keenam roll masuk Shift 3.')]
anchor=cap
for e in seq: anchor.addnext(e); anchor=e
drop(oldimg); drop(cap)
# 5. ZPP060
p=P('6. Feeding / ubah GI bahan'); [drop(r) for r in p.findall(W+'r') if r.find('.//'+W+'highlight') is not None]; set_text(p,'6. Feeding / ubah GI bahan baku (ZPP060)')
p=P('ZPP060 mencocokkan tanggal'); [drop(r) for r in p.findall(W+'r') if r.find('.//'+W+'highlight') is not None]
set_text(p,txt(p).rstrip())
cap=P('Contoh jadwal cocok (SAP sandbox'); replace_img(cap.getprevious(),'07_zpp060_group_qa.png','07_zpp060_group_qa.png')
set_text(cap,'ZPP060 di SAP QA (GR Date 01.09.2025, line 4). Jumbo roll 4 ANE 095 001 masuk jadwal Group A (07:01–15:30), sehingga kolom Group menampilkan A.')
p=P('Pembanding: jika jadwal Group'); im=p.getnext(); c2=im.getnext(); drop(p); drop(im); drop(c2)
# 6. hapus judul 7, nomor ulang
drop(P('7. Jadwal Group (ZGROUP)',True))
set_text(P('8. Keputusan yang dibutuhkan'),'7. Keputusan yang dibutuhkan dari user')
set_text(P('9. Yang sudah dikonfirmasi'),'8. Yang sudah dikonfirmasi dari SAP Production')
p=P('PPIC / Produksi',True); [drop(r) for r in p.findall(W+'r') if r.find('.//'+W+'highlight') is not None]; set_text(p,'Produksi')
unhl(t.getroot())  # tanda review Baginda sudah ditangani semua
left=[txt(h.getparent().getparent()) for h in t.iter(W+'highlight')]
print('sisa highlight:',left)
t.write(docf,xml_declaration=True,encoding='UTF-8',standalone=True); rels.write(relf,xml_declaration=True,encoding='UTF-8',standalone=True)
print('ok')
