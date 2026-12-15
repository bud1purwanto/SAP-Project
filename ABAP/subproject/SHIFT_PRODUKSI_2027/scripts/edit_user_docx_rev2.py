"""Revisi rev2 Word user (15 Des 2026): langkah cetak ulang label + screenshot QA, pertanyaan keputusan baru.
Usage: python3 edit_user_docx_rev2.py <unpacked_dir_of_rev1>"""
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

# 1. Langkah cetak ulang label + screenshot
STEP=P('1. Pilih Create Order'); CAP=P('Layar ZPP_RE (Recycle Execution)'); IMG=CAP.getprevious()
intro=P('Cetak ulang label: di menu awal ZPP_RE')
set_text(intro,'Cetak ulang label lewat ZPP_RE (contoh SAP QA, Posting Date 16.11.2026, plant 2000):')
rep_img=intro.getnext(); rep_cap=rep_img.getnext()
seq=[clone_text(STEP,'1. Di menu awal ZPP_RE klik Report Table Log.'),
     new_img_para(IMG,'14a_zpp_re_report_table_log_qa.png',14),
     caption(CAP,'Menu awal ZPP_RE di SAP QA. Tombol Report Table Log ada di kiri atas.'),
     clone_text(STEP,'2. Isi Order Number atau Posting Date, dan Plant, lalu tekan F8.'),
     new_img_para(IMG,'14b_zpp_re_report_pilihan_qa.png',13),
     caption(CAP,'Layar pilihan Report Recycle Execution di SAP QA.'),
     clone_text(STEP,'3. Klik baris GR (MvT 101) yang labelnya ingin dicetak, lalu klik Print Label.')]
anchor=intro
for e in seq: anchor.addnext(e); anchor=e
# gambar report yang sudah ada (13) jadi gambar langkah 3, caption tetap
step4=[clone_text(STEP,'4. Pilih printer, lalu klik Print. Hasil cetak ulang memakai aturan Shift dan Group yang sama dengan label asli, yaitu dari Entry Time.'),
       new_img_para(IMG,'14d_zpp_re_print_dialog_qa.png',11),
       caption(CAP,'Dialog cetak label di SAP QA. Print preview menampilkan label tanpa mencetak.')]
anchor=rep_cap
for e in step4: anchor.addnext(e); anchor=e

# 2. Konsistensi nama tombol
p=P('ZPP_RE (cetak ulang: ZPP_RE > Report > Print)',True); set_text(p,'ZPP_RE (cetak ulang: ZPP_RE > Report Table Log > Print Label)')
p=P('Cetak ulang label recycle: lewat ZPP_RE'); set_text(p,'Cetak ulang label recycle: lewat ZPP_RE, tombol Report Table Log, lalu Print Label.')

# 3. Pertanyaan keputusan: no.1 tetap, no.2 dst diganti
Q=[('2','Jadwal Group di SAP hanya satu untuk semua plant (tidak dipisah per plant). Apakah Waru, Krian, TTA dan TTE pindah ke jam baru pada tanggal yang sama dan memakai Group yang sama?',
    ['A. Ya, serentak dan Group sama','B. Tidak, ada plant yang berbeda (sebutkan)'],'Produksi'),
   ('3','Label recycle dari GR sebelum jadwal baru yang dicetak ulang setelah jadwal baru berlaku: kode Shift ikut jam lama (sama dengan label asli) atau jam baru? SAP menghitung ulang Shift dari Entry Time setiap kali cetak ulang.',
    ['A. Jam lama, sesuai tanggal GR','B. Jam baru'],'Recycle'),
   ('4','Label recycle yang sudah tercetak "-" (Shift III tidak muncul) perlu dicetak ulang setelah perbaikan, atau perbaikan cukup untuk label baru?',
    ['A. Cukup untuk label baru','B. Cetak ulang periode tertentu (sebutkan)'],'Recycle / QC'),
   ('5','Jika jadwal Group untuk suatu tanggal atau jam belum ada di SAP, apa yang harus terjadi saat transaksi?',
    ['A. Tetap jalan, Group kosong (seperti sekarang)','B. Tetap jalan dengan peringatan','C. Ditolak sampai jadwal diisi'],'Produksi'),
   ('6','Laporan di luar SAP yang membagi shift sendiri (mis. UXTOOL Report Jumbo Roll Harian, rekap Excel per Group): laporan apa saja yang masih memakai jam 15:30, dan siapa PIC-nya?',
    ['Daftar laporan dan PIC'],'Produksi'),
   ('7','Siapa key user yang menguji di SAP QA sebelum jadwal baru berlaku, dan kapan?',
    ['Nama dan tanggal uji'],'Produksi / Recycle')]
row1=P('Jadwal baru mulai 31 Des 2026 pukul 23:00').getparent().getparent()
tbl=row1.getparent(); tmpl=copy.deepcopy(row1.getnext())
for r in [x for x in tbl.findall(W+'tr')][2:]: drop(r)
for no,q,opt,ku in Q:
    r=copy.deepcopy(tmpl); cs=r.findall(W+'tc')
    set_cell(cs[0],[no]); set_cell(cs[1],[q]); set_cell(cs[2],opt); set_cell(cs[3],[ku]); tbl.append(r)

t.write(docf,xml_declaration=True,encoding='UTF-8',standalone=True); rels.write(relf,xml_declaration=True,encoding='UTF-8',standalone=True)
print('ok')
