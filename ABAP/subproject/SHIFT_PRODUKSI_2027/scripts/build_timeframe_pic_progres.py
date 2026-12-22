"""Timeframe, PIC, dan progres Shift 2027 per T-code terdampak (permintaan Alfa 22 Des 2026)."""
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
OUT='/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/Timeframe_PIC_Progres_Shift_Produksi_Jan2027.xlsx'
S,B,T='Selesai','Belum','Sebagian'
P='Budi'; TP='Tim PP (Aisyah, Rossa, Josua, Indah)'
D,Q,G='22–23 Des','28–29 Des','30 Des'
U='Aturan dicek lewat RFC; kirim data ke OLAP diuji di QA'
R=[ # proses, tcode, program, penyesuaian, sandbox, uji, catatan uji
('Label recycle','ZPP_RE','ZMMF_SCARP, ZSF_SCARP','Kode Shift dan Group di label',S,S,'Sampai pratinjau label'),
('Laporan jumbo roll harian','ZPP011','ZPPR_JR_DAILY_PROCESS_CV_TH_LM','Kolom Shift dan Group per roll',S,S,''),
('Laporan jumbo roll harian','ZEPP011 (TTE)','ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE','Kolom Shift dan Group per roll',S,S,''),
('Rekap slitting per shift','ZPP016N, ZPP016A (TTA), ZPP016NN','ZPPR_SLITTING_REKAP_PC_V2','Qty dan Roll per Shift 1/2/3',S,S,'Unduhan file belum diuji'),
('Rekap slitting per shift','ZEPP016N (TTE)','ZPPR_SLITTING_REKAP_PC_TTE_V2','Qty dan Roll per Shift 1/2/3',S,S,'Unduhan file belum diuji'),
('Feeding / GI RM','ZPP060 dan variannya per line','ZPPI_CHANGE_BOM_PO','Kolom Group per jumbo roll',S,S,''),
('Feeding / GI RM','ZPP060N1','ZPPI_CHANGE_BOM_PO_BC','Group per jumbo roll',S,S,'Group dicek lewat RFC; kolomnya tidak tampil di layar'),
('Feeding / GI RM','ZTPP060_AGS (TTE AGS)','ZTPPI_RM_CONS_AGS','Group per jumbo roll',S,S,'Group dicek lewat RFC; kirim data diuji di QA'),
('Kirim data SAP ke OLAP','ZTPP_RE (recycle)','ZTPPR_REC_EXEC_REPORT','Data Group',S,S,U),
('Kirim data SAP ke OLAP','ZTPP011 (laporan JR)','ZTPPR_JR_DAILY_PROCESS_CV_TH','Data Shift dan Group',S,S,U),
('Kirim data SAP ke OLAP','ZTPP060 (GI RM)','ZTPPI_CHANGE_BOM_PO','Data Group',S,S,U),
]
wb=Workbook(); s=wb.active; s.title='Detail per Program'
th=Side(style='thin',color='A6A6A6'); bd=Border(th,th,th,th)
C={S:('E2F0D9','375623'),B:('F2F2F2','595959'),T:('FFF2CC','7F6000')}
W=[5,24,27,37,31,12,12,11,11,11,21,24,12,13,18]; n=len(W)
for i,w in enumerate(W): s.column_dimensions[chr(65+i)].width=w
def put(r,c,v,bold=False,fill=None,color='000000',center=False):
    x=s.cell(r,c,v); x.font=Font(name='Calibri',size=11,bold=bold,color=color); x.border=bd
    x.alignment=Alignment(wrap_text=True,vertical='center',horizontal='center' if center else 'left')
    if fill: x.fill=PatternFill('solid',fgColor=fill)
def title(r,t,size=12):
    s.cell(r,1,t).font=Font(name='Calibri',size=size,bold=True)
def head(r,H):
    for i,h in enumerate(H,1): put(r,i,h,True,'1F3864','FFFFFF',True)
    s.row_dimensions[r].height=34
def st(r,c,v):
    f,k=C.get(v,(None,'000000')); put(r,c,v,v in C,f,k,True)
title(1,'Perubahan Shift Produksi Jan 2027: Detail per Program',14)
s['A2']='Status per 22 Desember 2026. Tanggal target dan PIC adalah usulan, menunggu persetujuan tim.'
s['A3']='Cut off belum final. Usulan dari Pak Dhamma (18 Des): 1 Januari 2027 pukul 07:00.'
for a in('A2','A3'): s[a].font=Font(name='Calibri',size=11,bold=a=='A3',color='C00000' if a=='A3' else '000000')
title(5,'A. Program dan tabel SAP')
head(6,['No','Proses','T-code','Program','Yang disesuaikan','Program di sandbox','Uji di sandbox','DEV','QA','PRD','PIC program','PIC uji QA','Target DEV','Target uji QA','Target PRD'])
r=7
for i,(a,b,c,d,e,f,g) in enumerate(R,1):
    for k,v in enumerate([i,a,b,c,d],1): put(r,k,v,center=k==1)
    st(r,6,e); st(r,7,f)
    for k in(8,9,10): st(r,k,B)
    for k,v in zip(range(11,16),[P,TP,D,Q,G]): put(r,k,v,center=True)
    s.row_dimensions[r].height=48; r+=1
# objek baru, dipisah dari program lama yang disesuaikan
for c in range(1,16): put(r,c,None,fill='DDEBF7')
put(r,1,'OBJEK BARU (sebelumnya belum ada, dibuat khusus untuk perubahan shift ini)',True,'DDEBF7','1F4E78')
s.merge_cells(start_row=r,end_row=r,start_column=1,end_column=15); s.row_dimensions[r].height=24; r+=1
for k,v in enumerate([len(R)+1,'Jadwal jam Shift','- (tabel, tanpa T-code)','ZTMAP_SHIFT  [BARU]','Jam mulai dan selesai tiap Shift, dibaca oleh program label, laporan JR, dan rekap slitting'],1):
    put(r,k,v,k==4,'DDEBF7','1F4E78' if k==4 else '000000',k==1)
st(r,6,S); st(r,7,S); st(r,8,T); st(r,9,B); st(r,10,B)
for k,v in zip(range(11,16),[P,TP,D,Q,G]): put(r,k,v,center=True)
s.row_dimensions[r].height=62; r+=1
def block(r,t,H,rows,spans,h=48):
    title(r,t); r+=1
    def row(r,vals,hd=False):
        for (a,b),v in zip(spans,vals):
            for c in range(a,b+1): put(r,c,None,fill='1F3864' if hd else None)
            put(r,a,v,hd,'1F3864' if hd else None,'FFFFFF' if hd else '000000',hd or a==1)
            if b>a: s.merge_cells(start_row=r,end_row=r,start_column=a,end_column=b)
            if not hd and v in C: st(r,a,v)
        s.row_dimensions[r].height=24 if hd else h
    row(r,H,True)
    for x in rows: r+=1; row(r,x)
    return r+2
r=block(r+1,'B. Data jadwal Group di SAP',['No','Data','Isi','Progres','PIC','Target'],[
 [1,'Jadwal Group (ZGROUP)','Group A/B/C/D per tanggal dengan jam baru','Sandbox terisi data uji. Data 2027 resmi menunggu Kalender Shift 2027 revisi jam baru dari HRD.','Kalender: HRD. Pengisian: Aisyah','Sebelum cut off']],
 [(1,1),(2,2),(3,4),(5,10),(11,12),(13,15)])
r=block(r,'C. Aplikasi Non-SAP (asesmen Rasyid, 18 Des)',['No','Aplikasi','Yang disesuaikan','Progres','PIC','Target'],[
 [1,'OEE','3 objek dengan jam shift lama','Asesmen selesai. Progres perbaikan dan pengujian menunggu info.','Rasyid','Menunggu info Rasyid'],
 [2,'OLAP','36 objek dengan jam shift lama, 10 prioritas','Asesmen selesai. Progres perbaikan dan pengujian menunggu info.','Rasyid','Menunggu info Rasyid']],
 [(1,1),(2,2),(3,4),(5,10),(11,12),(13,15)],32)
r=block(r,'D. Timeframe',['No','Target','Kegiatan','PIC'],[
 [1,'Secepatnya','Kepastian tanggal dan jam cut off, serta Kalender Shift 2027 dengan jam baru','Alfa dengan Pak Dhamma dan HRD'],
 [2,'22–24 Des','Pindahkan program ke DEV, buat Change Request, dan uji di DEV. Batas cut off diubah hanya jika keputusan final bukan 31 Des 23:00.','Budi. Change Request: William'],
 [3,'28–29 Des','Pindahkan ke QA lalu uji, termasuk Shift I yang melewati tengah malam dan pengiriman data ke OLAP','Tim PP, ABAP, Rasyid'],
 [4,'30 Des','Persetujuan hasil uji, hold transaksi sekitar 30 menit, lalu naik ke PRD','Persetujuan: Alfa. Transport: Basis, Budi'],
 [5,'30–31 Des','Uji di PRD, isi jadwal Group 2027, dan siap untuk cut off','Basis, Budi, Tim PP']],
 [(1,1),(2,2),(3,10),(11,15)],24)
s.freeze_panes='D7'; s.sheet_view.showGridLines=False; s.sheet_view.zoomScale=85
s.page_setup.orientation='landscape'; s.page_setup.paperSize=8; s.page_setup.fitToWidth=1; s.page_setup.fitToHeight=1; s.sheet_properties.pageSetUpPr.fitToPage=True

# ---- Sheet 2: timeframe per tanggal, meniru format Timeframe Extend Date & No. Roll ----
from datetime import date,timedelta
g=wb.create_sheet('Timeframe'); D0=date(2026,12,14); ND=21; L=4+ND
NAVY,BLUE,LIGHT,ORG,GRY,OFF,NOW='1F4E78','2E75B6','D9E1F2','70AD47','D0CECE','FBE5E5','FFFF00'
fl=lambda c:PatternFill('solid',fgColor=c)
ln=Side(style='thin',color='BFBFBF'); gb=Border(ln,ln,ln,ln)
def cell(r,c,v=None,f=None,b=False,col='262626',sz=11,ctr=False,i=False,brd=True):
    x=g.cell(r,c,v); x.font=Font(name='Calibri',size=sz,bold=b,italic=i,color=col)
    x.alignment=Alignment(horizontal='center' if ctr else 'left',vertical='center',wrap_text=brd,indent=0 if ctr else 1)
    if f: x.fill=fl(f)
    if brd: x.border=gb
    return x
from openpyxl.utils import get_column_letter as cl
g.column_dimensions['A'].width=2; g.column_dimensions['B'].width=66; g.column_dimensions['C'].width=36
g.column_dimensions['D'].width=21
for c in range(5,L+1): g.column_dimensions[cl(c)].width=5
for r,h in((1,8),(2,30),(3,22),(4,8),(5,24),(6,18),(7,18)): g.row_dimensions[r].height=h
for r in(2,3):
    for c in range(2,L+1): g.cell(r,c).fill=fl(NAVY)
cell(2,2,'Timeframe Perubahan Shift Produksi Jan 2027 (14 Desember 2026 – 3 Januari 2027)',NAVY,True,'FFFFFF',14,brd=False)
cell(3,2,'Rencana naik ke PRD 30 Desember 2026, sebelum tahun baru. Cut off jadwal baru menunggu keputusan final.',NAVY,False,'D9E1F2',11,i=True,brd=False)
for c,v in((2,'ACTIVITY'),(3,'PIC'),(4,'PROGRES')):
    for r in(5,6,7): cell(r,c,None,NAVY)
    cell(5,c,v,NAVY,True,'FFFFFF',ctr=True); g.merge_cells(start_row=5,end_row=7,start_column=c,end_column=c)
for w,v in enumerate(('DES 26 (14–20)','DES 26 (21–27)','DES 26 – JAN 27 (28–3)')):
    a=5+7*w
    for c in range(a,a+7): cell(5,c,None,(BLUE,NAVY,BLUE)[w])
    cell(5,a,v,(BLUE,NAVY,BLUE)[w],True,'FFFFFF',ctr=True); g.merge_cells(start_row=5,end_row=5,start_column=a,end_column=a+6)
days=[D0+timedelta(i) for i in range(ND)]
off=[d.weekday()>=5 or d in(date(2026,12,25),date(2027,1,1)) for d in days]
for i,d in enumerate(days):
    k='C00000' if off[i] else NAVY
    cell(6,5+i,('Sn','Sl','Rb','Km','Jm','Sb','Mg')[d.weekday()],LIGHT,False,k,9,True)
    cell(7,5+i,d.day,NOW if d==date(2026,12,22) else LIGHT,True,k,9,True)
PP='Aisyah, Rossa, Josua, Indah'
NM={'IT ABAP':'Budi','IT Non-SAP':'Rasyid','IT, GS, Produksi':'Alfa, Pak Dhamma','IT ABAP, Func PP':'Budi, '+PP,
'GS, Produksi, IT':'Pak Dhamma, Alfa','HRD, GS':'HRD, Pak Dhamma','Basis, IT ABAP':'Basis, Budi','Func PP, IT ABAP':PP+', Budi',
'IT ABAP, IT Non-SAP':'Budi, Rasyid','Func PP, Produksi, IT':'Alfa','IT ABAP, Func PP, Produksi':'Budi, '+PP}
d=lambda x:date(2027 if x<10 else 2026,1 if x<10 else 12,x)
X=[('PREPARE & EXPLORE (ANALISA)',),
('Analisa Dampak Program SAP (11 T-code Utama beserta Variannya)','IT ABAP',14,15,1),
('Asesmen Aplikasi Non-SAP (21 Aplikasi, Terdampak OEE & OLAP)','IT Non-SAP',18,18,1),
('Konfirmasi Perubahan Jam Shift Pasti Dijalankan','IT, GS, Produksi',17,18,1),
('REALIZE - SANDBOX',),
('Development 11 Program & 1 Form Label (Label Recycle, Laporan JR, Rekap Slitting, GI RM, Kirim Data ke OLAP)','IT ABAP',15,16,1),
('Pemasangan Batas Cut Off 31 Des 2026 23:00 di 11 Program','IT ABAP',16,16,1),
('Pengisian Jadwal Shift (ZTMAP_SHIFT) & Jadwal Group (ZGROUP) untuk Uji','IT ABAP',16,16,1),
('Testing Sandbox: Sebelum & Sesudah Pergantian Jadwal','IT ABAP',15,16,1),
('Laporan Hasil Uji Sandbox ke Functional PP','IT ABAP, Func PP',16,16,1),
('Info ke Tim: Testing Sandbox Sudah OK','Budi',22,22,1),
('REALIZE - DEV',),
('Keputusan Final Tanggal & Jam Cut Off','GS, Produksi, IT',22,23,0),
('Ubah Batas Cut Off & Uji Ulang, Hanya Jika Keputusan Final Bukan 31 Des 23:00','IT ABAP',22,23,0),
('Pembuatan Change Request','William',22,23,0),
('Pemindahan Program, Form Label & ZTMAP_SHIFT ke DEV','Budi',22,23,0),
('Testing DEV: Label, Laporan JR, Rekap Slitting, GI RM','IT ABAP, Func PP',23,24,0),
('Penyesuaian OEE (3 Objek) & OLAP (10 Objek Prioritas dari 36)','IT Non-SAP',22,29,0),
('Kalender Shift 2027 Revisi dengan Jam Baru','HRD, GS',22,28,0),
('QA (TRANSPORT & TESTING)',),
('Transport ke QA & Pengisian Jadwal Shift dan Group di QA','Basis, IT ABAP',28,28,0),
('Testing QA per T-code, termasuk Shift I yang Melewati Tengah Malam','Func PP, IT ABAP',28,29,0),
('Testing Pengiriman Data SAP ke OLAP (ZTPP_RE, ZTPP011, ZTPP060, ZTPP060_AGS)','IT ABAP, IT Non-SAP',28,29,0),
('Perbaikan Temuan & Uji Ulang','IT ABAP, Func PP',29,30,0),
('Persetujuan Hasil Uji QA & Keputusan Go Live','Func PP, Produksi, IT',30,30,0),
('PRD (GO LIVE & TESTING)',),
('Hold Transaksi ±30 Menit & Transport ke PRD','Basis, IT ABAP',30,30,0),
('Pengisian Jadwal Shift & Jadwal Group 2027 di PRD','Aisyah, Budi',30,31,0),
('Testing PRD: Laporan dengan Jadwal Lama Tetap Sama, Label & Laporan Terbuka Normal','Func PP, IT ABAP',30,31,0),
('Pendampingan Saat Cut Off: Cek Label & Laporan Shift Pertama Jadwal Baru','IT ABAP, Func PP, Produksi',31,1,0),
('Monitoring Setelah Go Live','IT ABAP, IT Non-SAP',1,3,0)]
ST={'Ubah Batas Cut Off & Uji Ulang, Hanya Jika Keputusan Final Bukan 31 Des 23:00':'Jika diperlukan','Keputusan Final Tanggal & Jam Cut Off':'Menunggu keputusan','Kalender Shift 2027 Revisi dengan Jam Baru':'Menunggu HRD',
'Penyesuaian OEE (3 Objek) & OLAP (10 Objek Prioritas dari 36)':'Menunggu info Rasyid'}
r=8
for x in X:
    if len(x)==1:
        for c in range(2,L+1): cell(r,c,x[0] if c==2 else None,LIGHT,True,NAVY)
        g.row_dimensions[r].height=24
    else:
        cell(r,2,x[0]); cell(r,3,NM.get(x[1],x[1]),b=True,col=NAVY,sz=10,ctr=True); a,z=d(x[2]),d(x[3])
        v=S if x[4] else ST.get(x[0],B); f,k=C.get(v,C[T]); cell(r,4,v,f,True,k,10,True); post=x[2]in(31,1)
        for i,q in enumerate(days):
            on=a<=q<=z and (post or not off[i])
            cell(r,5+i,None,(ORG if x[4] else GRY) if on else OFF if off[i] else None)
        g.row_dimensions[r].height=34
    r+=1
r+=1
for c,v in((2,'RINGKASAN PROGRES PER 22 DESEMBER 2026'),(3,'PIC'),(4,'PROGRES')): cell(r,c,v,NAVY,True,'FFFFFF',ctr=c>2)
nt=len(R); ok=sum(x[5]==S for x in R)
for a,b,v,k in((f'Program SAP di sandbox','Budi',f'{nt} dari {nt} selesai',S),('Testing sandbox','Budi',f'{ok} dari {nt} selesai',S),
 ('DEV, QA, dan PRD','Budi, Basis',f'0 dari {nt}, mulai 22 Des',B),('Aplikasi Non-SAP (OEE & OLAP): asesmen selesai','Rasyid','Menunggu info Rasyid',T),
 ('Tanggal dan jam cut off','Pak Dhamma, Alfa','Menunggu keputusan',T)):
    r+=1; f,kc=C[k]; cell(r,2,a); cell(r,3,b,b=True,col=NAVY,sz=10,ctr=True); cell(r,4,v,f,True,kc,10,True); g.row_dimensions[r].height=30
r+=2
for c,(f,v) in zip((2,),((None,'Keterangan'),)): cell(r,c,v,b=True,brd=False)
for f,v in((ORG,'Selesai'),(GRY,'Rencana'),(OFF,'Sabtu, Minggu, atau libur nasional'),(NOW,'Posisi hari ini, 22 Desember')):
    r+=1; cell(r,3,None,f); cell(r,2,v,brd=False).alignment=Alignment(horizontal='right',vertical='center')
g.freeze_panes='E8'; g.sheet_view.showGridLines=False; g.sheet_view.zoomScale=85
g.page_setup.orientation='landscape'; g.page_setup.paperSize=8; g.page_setup.fitToWidth=1; g.page_setup.fitToHeight=1; g.sheet_properties.pageSetUpPr.fitToPage=True

# ---- Sheet 3: penjelasan cut off + koding (kode diambil dari src = sandbox) ----
import re
from pathlib import Path
SRC=Path(__file__).resolve().parent.parent/'src'
h=wb.create_sheet('Penjelasan Cut Off')
for c,w in zip('ABCDE',(5,38,52,46,46)): h.column_dimensions[c].width=w
def hc(r,c,v,f=None,b=False,col='262626',font='Calibri',sz=11,wrap=True,ctr=False):
    x=h.cell(r,c,v); x.font=Font(name=font,size=sz,bold=b,color=col); x.border=gb
    x.alignment=Alignment(wrap_text=wrap,vertical='center',horizontal='center' if ctr else 'left')
    if f: x.fill=fl(f)
def hrow(r,vals,hd=False,ht=32,fills=None):
    for c,v in enumerate(vals,1): hc(r,c,v,NAVY if hd else (fills or {}).get(c),hd,'FFFFFF' if hd else '262626',ctr=hd or c==1)
    h.row_dimensions[r].height=ht
def sec(r,v): h.cell(r,1,v).font=Font(name='Calibri',size=12,bold=True,color=NAVY)
def wide(r,v,ht,f=None,b=False):
    for c in range(1,6): hc(r,c,v if c==1 else None,f,b)
    h.merge_cells(start_row=r,end_row=r,start_column=1,end_column=5); h.row_dimensions[r].height=ht
h['A1']='Program Bisa Naik ke PRD Sebelum Cut Off'; h['A1'].font=Font(name='Calibri',size=14,bold=True,color=NAVY)
wide(2,'Program mengecek tanggal dan jam setiap transaksi. Transaksi sebelum cut off dihitung dengan jadwal lama, transaksi mulai cut off dihitung dengan jadwal baru. Jadi setelah program naik, hitungan Shift dan Group tetap seperti sekarang sampai cut off tiba.',38,'E2F0D9',True)
wide(3,'Cut off yang terpasang di program: 31 Desember 2026 pukul 23:00. Tanggal finalnya masih menunggu keputusan.',22,'FFF2CC')
r=5; sec(r,'1. Contoh hasil (program sudah di PRD, cut off 31 Des 2026 23:00)'); r+=1
hrow(r,['No','Waktu transaksi','Dibanding cut off','Jadwal yang dipakai','Hasil Shift'],True,22)
for x in ([1,'30 Des 2026 15:10','Sebelum','Lama (Shift II 07:00-15:30)','Shift II'],[2,'31 Des 2026 22:59','Sebelum','Lama (Shift III 15:30-24:00)','Shift III'],
 [3,'31 Des 2026 23:10','Sesudah','Baru (Shift I 23:00-07:00)','Shift I'],[4,'1 Jan 2027 15:10','Sesudah','Baru (Shift III 15:00-23:00)','Shift III']):
    r+=1; k='E2F0D9' if x[2]=='Sesudah' else 'F2F2F2'; hrow(r,x,ht=20,fills={3:k,4:k,5:k})
r+=2; sec(r,'2. Koding di program (contoh: rekap slitting ZPP016N, FORM F_SHIFT_PRODUKSI_2027)'); r+=1
for a,b,v in((1,3,'Koding ABAP'),(4,5,'Penjelasan')):
    for c in range(a,b+1): hc(r,c,v if c==a else None,NAVY,True,'FFFFFF',ctr=True)
    h.merge_cells(start_row=r,end_row=r,start_column=a,end_column=b)
code=(SRC/'ZPPR_SLITTING_REKAP_PC_V2_F01.abap').read_text().split('\n')
i0=next(i for i,l in enumerate(code) if l.startswith('FORM F_SHIFT_PRODUKSI_2027')); i1=next(i for i in range(i0,len(code)) if code[i].startswith('ENDFORM'))
body=code[i0:i1+1]
ix=lambda k,s=0: next(i for i in range(s,len(body)) if k in body[i])
c1=ix('CONSTANTS'); c2=ix('DATA:'); c3=ix('IF PS_MSEG-CPUDT > LC'); c4=ix('A. JADWAL BARU'); c5=ix('ELSE.'); c6=ix('B. JADWAL LAMA')
parts=[(c1,c2,'FFF2CC','CUT OFF. Tanggal dan jam cut off ditulis di sini. Jika keputusan final berbeda, hanya dua nilai ini yang diganti di tiap program.'),
 (c3,c4,'DDEBF7','PENGECEKAN. Tanggal dan jam transaksi dibandingkan dengan cut off.'),
 (c4,c5,'E2F0D9','JADWAL BARU. Dipakai mulai cut off. Jam shift dibaca dari tabel ZTMAP_SHIFT, tidak ditulis di program. Transaksi mulai pukul 23:00 masuk tanggal produksi besok.'),
 (c5,len(body)-1,'F2F2F2','JADWAL LAMA. Dipakai untuk semua transaksi sebelum cut off. Aturannya sama dengan program sekarang, jadi laporan lama tidak berubah.')]
for a,b,f,note in parts:
    st0=r+1
    for l in body[a:b]:
        r+=1
        for c in range(1,6): hc(r,c,l if c==1 else None,f,font='Consolas' if c<4 else 'Calibri',sz=10 if c<4 else 11,wrap=c>3)
        h.merge_cells(start_row=r,end_row=r,start_column=1,end_column=3); h.row_dimensions[r].height=16
    if r-st0<3:
        for k in range(st0,r+1): h.row_dimensions[k].height=24
    h.cell(st0,4,note).alignment=Alignment(wrap_text=True,vertical='center'); h.merge_cells(start_row=st0,end_row=r,start_column=4,end_column=5)
r+=2; sec(r,'3. Lokasi koding di tiap program (semua memakai FORM F_SHIFT_PRODUKSI_2027)'); r+=1
hrow(r,['No','T-code','Program / include','Waktu transaksi yang dicek','Yang ditentukan'],True,22)
GR='Tanggal dan jam GR dicatat'; KF='Tanggal dan jam selesai konfirmasi produksi'
for i,(tc,inc,wk,hs) in enumerate((('ZPP_RE','ZMMF_SCARP',GR,'Shift dan Group'),('ZPP011','ZPPR_JR_DAILY_F01',KF,'Shift dan Group'),('ZEPP011','ZPPR_JR_DAILY_TTE_F01',KF,'Shift dan Group'),
 ('ZPP016N, ZPP016A, ZPP016NN','ZPPR_SLITTING_REKAP_PC_V2_F01',GR,'Shift dan tanggal produksi'),('ZEPP016N','ZPPR_SLITTING_REKAP_PC_TTE_F01',GR,'Shift dan tanggal produksi'),
 ('ZPP060 dan varian','ZPPI_CHANGE_BOM_PO_F01',KF,'Group'),('ZPP060N1','ZPPI_CHANGE_BOM_PO_BC_F01',KF,'Group'),('ZTPP060_AGS','ZTPPI_RM_CONS_AGS',KF,'Group'),
 ('ZTPP_RE','ZTPPR_REC_EXEC_REPORT',GR,'Group'),('ZTPP011','ZTPPR_JR_DAILY_PROCESS_CV_TH',KF,'Shift dan Group'),('ZTPP060','ZTPPI_CHANGE_BOM_PO',KF,'Group')),1):
    z=(SRC/(inc+'.abap')).read_text(); assert "'20261231'" in z and "'230000'" in z
    ln_=next(k for k,l in enumerate(z.split('\n'),1) if l.startswith('FORM F_SHIFT_PRODUKSI_2027'))
    r+=1; hrow(r,[i,tc,f'{inc} (baris {ln_})',wk,hs],ht=20)
r+=2; sec(r,'4. Syarat sebelum naik ke PRD'); r+=1
def srow(r,v,hd=False,ht=36):
    hrow(r,[v[0],v[1],v[2],None,v[3]],hd,ht); h.merge_cells(start_row=r,end_row=r,start_column=3,end_column=4)
srow(r,['No','Syarat','Alasan','PIC'],True,22)
for x in ([1,'Cut off sudah final','Jika berubah setelah program naik, 11 program perlu transport lagi sebelum 31 Des 23:00.','Pak Dhamma, Alfa'],
 [2,'ZTMAP_SHIFT naik lebih dulu atau bersamaan','Tanpa tabel ini, program label, laporan JR, dan rekap slitting error. Isi 4 baris jadwal harus ada sebelum cut off.','Budi, Basis'],
 [3,'ZMMF_SCARP dan ZSF_SCARP naik bersamaan','Kode Shift dan Group di label menjadi 4 karakter, jadi program dan form label harus sepasang.','Budi, Basis'],
 [4,'Jadwal Group (ZGROUP) sudah terisi','Tanpa jadwal ini, Group kosong atau tidak sesuai setelah cut off. Termasuk baris 31 Des 23:00-00:00.','Aisyah, Budi'],
 [5,'Uji QA selesai','Memastikan hasil jadwal lama tidak berubah dan hasil jadwal baru sesuai.',PP+', Budi'],
 [6,'Bandingkan program DEV dengan PRD','Perubahan lain di DEV yang belum pernah naik bisa ikut terbawa dan langsung berlaku, tidak menunggu cut off.','Budi']):
    r+=1; srow(r,x)
h.sheet_view.showGridLines=False; h.sheet_view.zoomScale=85
h.page_setup.orientation='portrait'; h.page_setup.paperSize=8; h.page_setup.fitToWidth=1; h.page_setup.fitToHeight=1; h.sheet_properties.pageSetUpPr.fitToPage=True
wb.move_sheet(g,-1); wb.active=0; g.sheet_view.tabSelected=True; s.sheet_view.tabSelected=False
wb.save(OUT)
