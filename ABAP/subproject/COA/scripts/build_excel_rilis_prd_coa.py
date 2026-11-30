from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.worksheet.datavalidation import DataValidation
from openpyxl.formatting.rule import CellIsRule
OUT='/data/Projects/SAP/ABAP/subproject/COA/outputs/KEBUTUHAN_RILIS_PRD_COA_20261130.xlsx'
F='Arial'; HDR=PatternFill('solid',fgColor='1F4E78'); INP=PatternFill('solid',fgColor='FFF2CC')
thin=Side(style='thin',color='BFBFBF'); B=Border(left=thin,right=thin,top=thin,bottom=thin)
wb=Workbook()
STAT=['Belum','Proses','Selesai','N/A']

def sheet(name,title,headers,rows,widths,fill_cols=(),status_col=None,note=None):
    ws=wb.create_sheet(name)
    ws['A1']=title; ws['A1'].font=Font(name=F,size=13,bold=True,color='1F4E78')
    r0=3
    if note:
        ws['A2']=note; ws['A2'].font=Font(name=F,size=9,italic=True,color='595959')
    for i,h in enumerate(headers,1):
        c=ws.cell(r0,i,h); c.font=Font(name=F,bold=True,color='FFFFFF',size=10); c.fill=HDR
        c.alignment=Alignment(wrap_text=True,vertical='center'); c.border=B
    for ri,row in enumerate(rows,r0+1):
        for ci,v in enumerate(row,1):
            c=ws.cell(ri,ci,v); c.font=Font(name=F,size=10); c.border=B
            c.alignment=Alignment(wrap_text=True,vertical='top')
            if ci in fill_cols: c.fill=INP
    last=r0+len(rows)
    for i,w in enumerate(widths,1): ws.column_dimensions[chr(64+i)].width=w
    ws.freeze_panes=ws.cell(r0+1,1)
    ws.auto_filter.ref=f"A{r0}:{chr(64+len(headers))}{last}"
    if status_col:
        col=chr(64+status_col)
        dv=DataValidation(type='list',formula1='"'+','.join(STAT)+'"',allow_blank=True); ws.add_data_validation(dv)
        dv.add(f"{col}{r0+1}:{col}{last}")
        rng=f"{col}{r0+1}:{col}{last}"
        ws.conditional_formatting.add(rng,CellIsRule(operator='equal',formula=['"Selesai"'],fill=PatternFill('solid',fgColor='C6EFCE')))
        ws.conditional_formatting.add(rng,CellIsRule(operator='equal',formula=['"Proses"'],fill=PatternFill('solid',fgColor='FFEB9C')))
    ws.sheet_view.showGridLines=False
    return ws, r0+1, last

CK=['Status','PIC','Tanggal','Catatan']; CKW=[12,14,12,30]
def ck(rows): return [list(r)+['Belum','','',''] for r in rows]

# Objek
obj=[
('Baru','PROG','ZQMI_COA','Program utama COA (print ZQM002 + ALV ZQM003). Ikut: dynpro 0100, 0200, 1000, 9000, 9001, GUI status PF0100/PF0200, text element, selection text','Ada'),
('Baru','PROG (include)','ZQMI_COA_TOP','Deklarasi, selection screen, screen 9000/9001. Versi 30 Nov: tipe lokal TY_COA_DYN_ROLL/HDR untuk Batch List','Ada'),
('Baru','PROG (include)','ZQMI_COA_F01','Logika utama: genealogi lot JR/SR, alias, TTA, header export INDX, Batch List Excel. Versi 30 Nov: Smart Form hanya dikirim IT_QAMV (data roll tidak dikirim lagi)','Ada'),
('Baru','PROG (include)','ZQMI_COA_F02','Layar 0100/0200, edit value ke ZLOG_COA, BDC QA12','Ada'),
('Baru','PROG (include)','ZQMI_COA_ALV','Report ALV ZQM003','Ada'),
('Baru','PROG','ZMAP_COA','Menu dispatcher ZQM001 (MIC / Batch List)','Ada'),
('Baru','PROG','ZMAP_COA_MIC','Maintain + upload mapping MIC ke tabel ZMAP_COA (dynpro 0100, 1000)','Ada'),
('Baru','PROG','ZMAP_COA_BATCH','Maintain mapping kolom Batch List per group (dynpro 9000)','Ada'),
('Baru','TABL','ZMAP_COA','Mapping MIC per material/customer. Client-independent (tanpa MANDT), delivery class A','Ada'),
('Baru','TABL','ZMAP_COA_GRP_COL','Kolom Batch List per group (client-dependent)','Ada'),
('Baru','TABL','ZMAP_COA_GRP_CST','Customer ke group Batch List (client-dependent)','Ada'),
('Baru','TABL','ZLOG_COA','Log edit value COA. Client-independent','Ada'),
('Baru','SSFO','ZQMF_COA_EXPORT','Form COA export (DO ZELF), 5 baris header dinamis. Versi 30 Nov: interface tanpa GS_DYN_HDR/GT_DYN_ROLL/IT_ROLL','Ada'),
('Baru','TRAN','ZQM001','TCODE baru → ZMAP_COA. Di PRD sudah ada tabel bernama ZQM001 (beda tipe, tidak bentrok)','Ada'),
('Baru','TRAN','ZQM003','TCODE baru → ZQMI_COA (ALV)','Ada'),
('Tertimpa','SSFO + SSST','ZQMF_COA (+ style)','PRD versi 6 Apr 2019 (TRDK912399) → versi DEV. Versi DEV sudah memuat TRDK912399. Versi 30 Nov: interface = PRD (tanpa DYN dan IT_ROLL), jadi tetap bisa dipanggil program lama ZQMI_CERTIFICATE','Ada'),
('Tertimpa','PROG (LIMU REPS/REPT)','ZMAP_GLOBAL','Menu TCODE ZMAP. PRD versi 17 Apr 2025 → versi DEV: tambah opsi COA (SUBMIT ZMAP_COA). Opsi lama (ZMAP_TYPE, ZLABEL_MAP, ZMM_MAP_MENU) tidak berubah','Ada'),
('Tertimpa','TRAN','ZQM002','PRD → ZQMI_CERTIFICATE; sesudah transport → ZQMI_COA. Program lama tetap ada untuk rollback','Ada'),
]
ws,a,b=sheet('Objek Transport','Objek yang wajib naik ke PRD (TRDK924626)',['Kategori','Tipe','Objek','Fungsi / Catatan','Di TR?']+CK,ck(obj),[11,16,22,60,16]+CKW,fill_cols=(6,7,8,9),status_col=6,
  note='Baru = belum ada di QA/PRD. Tertimpa = sudah ada di PRD, diganti versi DEV.')
ws.conditional_formatting.add(f"E{a}:E{b}",CellIsRule(operator='equal',formula=['"Belum masuk TR"'],fill=PatternFill('solid',fgColor='FFC7CE'),font=Font(name=F,color='9C0006',bold=True)))
OBJ=(a,b)

dec=[
('LIMU TABT ZQM_COA_CUST_COL','Tabel tidak dipakai source terbaru. TABL tidak ada di QA/PRD; TABT tanpa TABL bisa gagal import','Sudah dilepas dari task (30 Nov, dicek E071)'),
('ZQMF_COA_BATCH (tidak di TR)','Tidak dipanggil lagi sejak 25 Nov (Batch List lewat Excel)','Tidak perlu ditambahkan'),
('ZQMF_COA_BATCH_POTRAIT / LANDSCAPE','Disebut di dokumen lama, tidak ada di DEV/QA/PRD','Abaikan'),
('PROG ZQMI_PENDING_BARRIER, TRAN ZQM004, VARX ZQMI_PENDING_BARRIER PENDING','Bukan bagian COA, tidak dipanggil ZQMI_COA','Konfirmasi: ikut rilis ini atau dipisah'),
('LIMU REPS/REPT ZMAP_GLOBAL','Program menu TCODE ZMAP (mapping global). Versi DEV menambah radio button RB_COA → SUBMIT ZMAP_COA (menu mapping COA). REPS = source, REPT = text/selection text. PRD/QA versi Apr 2025 tanpa opsi COA','Ikut (bagian COA)'),
('ZQM_COA_DYN_ROLL, ZQM_COA_DYN_HDR (tidak di TR)','Sejak 30 Nov diganti tipe lokal di ZQMI_COA_TOP; interface Smart Form dibersihkan. Tidak dipakai objek lain','Tidak perlu ditransport (berlaku setelah versi sandbox 30 Nov di-deploy ke DEV)'),
('LIMU VARX ZQMI_COAREPORT','Varian REPORT ZQMI_COA. Varian DO TESTING tidak ikut (benar)','Boleh ikut'),
]
ws,a,b=sheet('Keputusan TR','Isi TR yang perlu diputuskan sebelum release',['Objek','Temuan','Usulan','Keputusan']+CK[1:],[list(r)+['','','',''] for r in dec],[38,55,30,22,14,12,30],fill_cols=(4,5,6,7))
DEC=(a,b)

ex=[('FM (FG ZBARRIER)','ZQM_GET_BATCH_JR_BY_SR','Genealogi SR ke JR'),('FM (FG ZBARRIER)','ZQM_GET_BATCH_SR_BY_JR','Genealogi JR ke SR'),
('FM (FG ZTRIAS)','Z_GET_PRODUCTION_DATE','Tanggal produksi batch'),('FM (FG ZABAP)','ZBC_DOWNLOAD_TEMPLATE','Download template upload ZQM001'),
('Struktur','ZQMSAP','Tipe field lebar/panjang di ZQMI_COA_TOP (28 field)'),('Struktur','ZQM_GET_BATCH_SR','Hasil FM (14 field)'),
('Tabel','ZBATCHISTORY','Change grade (batch lama ↔ baru)'),('Tabel','ZPALLETR','Pallet ID'),('Tabel','ZHMS','Lot Gudang Garam'),
('Tabel','ZMAP_TYPE','Item category DO; tanpa entri ZQMI_COA → default ZB (sama seperti DEV)'),('Tabel','ZPROGINFO','Info program (tidak berdampak)'),
('PROG (include)','Z_PROG_INFO','Include info program'),('TRAN','ZQM005','Pembanding nilai saat uji (ZQMI_PROP_SELECT)'),('TRAN','ZEQM015','Traceability TTE'),
('Standar','INDX cluster ZC, lock ESINDX, E_TABLE','Simpan centangan header export, lock edit mapping')]
sheet('Sudah Ada di PRD','Objek pendukung yang sudah ada di PRD (tidak perlu transport)',['Tipe','Objek','Dipakai untuk','DEV = QA = PRD'],[list(r)+['Ya'] for r in ex],[18,36,60,16],
  note='Dicek 30 Nov 2026: hash struktur field (DD03L) dan source FM sama persis di DEV, QA, PRD.')

cfg=[('Karakteristik batch (CABN, class 023)','ZZCODE, ZZALIAS, ZZTYPE, ZZTHICKNESS, ZZGRAMMAGE, ZZCORE, ZZSPLICE-1/2/3, ZZEXPIREDLIVE, ZZNOMORROLL, ZZWIDTH, ZZLENGTH, ZZPRODLINE','Ada','Ada','Ada'),
('Inspection type (TQ30)','Z02, Z03 (JR), Z04 (SR)','Ada','Ada','Ada'),
('Delivery type (TVLK)','ZELF (export → ZQMF_COA_EXPORT), ZDLF (domestik)','Ada','Ada','Ada'),
('Text ID (TTXID)','VBBK / Z101 (teks header DO)','Ada','Ada','Ada'),
('Output device','LOCL (hard-coded)','Ada','-','Ada'),
('Movement type (hanya dibaca)','101/102, 261/262, 901/902, 531, 543, 601','Standar','Standar','Standar'),
('Parameter ID ZCOA_DIR','Folder simpan Excel. Tidak terdaftar di TPARA, di DEV jalan normal → tidak ada aksi','-','-','-'),
('SAP GUI client','SAP GUI Windows + MS Excel untuk tombol Batch List (OLE)','-','-','Wajib di PC user')]
sheet('Konfigurasi','Konfigurasi & master standar prasyarat',['Item','Nilai yang dipakai program','DEV','QA','PRD'],cfg,[34,70,10,10,16])

mp=[('ZMAP_COA','Mapping MIC per material/customer','ZQM001 → pilih MIC','Wajib'),
('ZMAP_COA_GRP_COL','Kolom Batch List per group','ZQM001 → pilih Batch List','Wajib'),
('ZMAP_COA_GRP_CST','Customer ke group Batch List','ZQM001 → pilih Batch List','Wajib'),
('ZLOG_COA','Log edit value','Tidak diisi, terisi sendiri dari ZQM002','Tidak'),
('INDX(ZC)','Centangan header export per customer','Tidak diisi, terisi sendiri saat cetak','Tidak')]
ws,a,b=sheet('Mapping','Mapping / isi tabel di PRD (diisi tim setelah transport)',['Tabel','Isi','TCODE','Perlu diisi?']+CK,[list(r)+['Belum' if r[3]=='Wajib' else 'N/A','','',''] for r in mp],[22,38,38,12]+CKW,fill_cols=(5,6,7,8),status_col=5,
  note='Pengingat: isi sebelum ZQM002 dipakai user · KUNNR pakai nomor PRD (beda dengan DEV/QA) · ZMAP_COA lintas client, cukup diisi sekali.')
MAP=(a,b)

ot=[('Tambah ZQM003 (ALV) ke role yang sudah punya ZQM002','ZTA_QM_COORDINATOR_1, ZTA_QM_DELIVERY_KR_1, ZTS_QM_COORDINATOR_1, ZTS_QM_DELIVERY_KR_1, ZTS_QM_DELIVERY_WR_1, ZTS_QM_REP_COORDINATOR, ZUN_QM_COORDINATOR_1'),
('Tambah ZQM001 (maintain mapping) hanya ke role key user/admin QA','Menulis ke ZMAP_COA yang lintas client'),
('Kontrol akses hanya lewat S_TCODE','Program tidak punya AUTHORITY-CHECK sendiri'),
('Perubahan role lewat PFCG di DEV → transport','Basis / security')]
ws,a,b=sheet('Otorisasi','Otorisasi PRD',['Langkah','Detail']+CK,ck(ot),[50,70]+CKW,fill_cols=(3,4,5,6),status_col=3)
OT=(a,b)

cu=[(1,'UAT/EUT di QA (TRQ 320) lulus dan ada sign-off QA'),
(2,'Deploy ke DEV versi sandbox 30 Nov: ZQMI_COA_TOP, ZQMI_COA_F01, Smart Form ZQMF_COA dan ZQMF_COA_EXPORT (tipe lokal Batch List, interface tanpa DYN dan IT_ROLL)'),
(3,'Putuskan isi TR (sheet Keputusan TR); keluarkan ZQM_COA_CUST_COL'),
(4,'Pastikan versi aktif DEV = versi yang lolos UAT. Ada perbaikan setelah UAT → TR baru, import QA dulu'),
(5,'Tim siapkan isi mapping PRD (sheet Mapping)'),
(6,'Siapkan TR role (sheet Otorisasi)'),
(7,'Download XML ZQMF_COA dari PRD sebagai backup (cadangan; rollback utama cukup lewat TCODE)'),
(8,'Jadwalkan import PRD di luar jam cetak COA; umumkan ke user ZQM002 bahwa layar berganti'),
(9,'Import TRDK924626 (+ TR role) ke TRP. Log RC ≤ 4'),
(10,'Cek PRD: SE38 ZQMI_COA aktif; SE11 4 tabel aktif; SMARTFORMS ZQMF_COA & ZQMF_COA_EXPORT aktif; SE93 ZQM002/ZQM003 → ZQMI_COA, ZQM001 → ZMAP_COA'),
(11,'Tim isi mapping lewat ZQM001 (MIC lalu Batch List)'),
(12,'Smoke test (sheet Smoke Test)')]
ws,a,b=sheet('Cutover','Urutan cutover',['No','Langkah']+CK,ck(cu),[6,90]+CKW,fill_cols=(3,4,5,6),status_col=3)
CU=(a,b)

sm=[('ZQM002 terbuka dengan layar ZQMI_COA (field nomor DO)',),
('1 DO domestik (ZDLF): print preview tidak dump (ST22 bersih)',),
('1 DO export (ZELF): popup header 9000 muncul, print preview tidak dump',),
('Nilai MIC ZQM002 = ZQM005 untuk DO yang sama',),
('ZQM003 jalan untuk DO yang sama, nilai = ZQM002',),
('Tombol Batch List di SAP GUI Windows → Excel terbuka, kolom sesuai group customer',),
('Tidak menyimpan edit value (ZLOG_COA) saat smoke test, kecuali diminta QA',)]
ws,a,b=sheet('Smoke Test','Smoke test PRD (baca saja)',['Uji','DO uji']+CK,[[r[0],'','Belum','','',''] for r in sm],[80,16]+CKW,fill_cols=(2,3,4,5,6),status_col=3)
SM=(a,b)

rb=[('ZQMI_COA bermasalah di PRD','Kembalikan TCODE ZQM002 → ZQMI_CERTIFICATE (SE93 di DEV + TR darurat, atau prosedur Basis). Program lama tidak tersentuh transport ini'),
('Smart Form ZQMF_COA','Interface versi 30 Nov sama persis dengan PRD (dicek FUPARAREF), jadi ZQMI_CERTIFICATE tetap bisa memakai form baru. Isi cetak memakai layout baru; bila perlu layout lama, pakai backup XML PRD (cutover langkah 7)'),
('Mapping salah','Perbaiki lewat ZQM001; tabel Z, tidak menyentuh data standar'),
('Objek baru lain','Dibiarkan (tidak dipakai bila ZQM002 dikembalikan)')]
sheet('Rollback','Rollback',['Masalah','Langkah'],rb,[30,100])

ho=[('ZQMI_PENDING_BARRIER / ZQM004 / ZMAP_GLOBAL ikut rilis COA atau dipisah?',),('Siapa key user yang memegang ZQM001 di PRD?',),('Tanggal go-live PRD (go-live 23 Nov 2026 sudah lewat; perlu rebaseline)',)]
ws,a,b=sheet('Hal Terbuka','Hal terbuka',['Pertanyaan','Jawaban / Keputusan','PIC','Tanggal'],[[r[0],'','',''] for r in ho],[70,45,14,12],fill_cols=(2,3,4))

# Ringkasan
ws=wb['Sheet']; ws.title='Ringkasan'; ws.sheet_view.showGridLines=False
ws['A1']='Kebutuhan Rilis COA Automation ke Production (TRP 999)'; ws['A1'].font=Font(name=F,size=14,bold=True,color='1F4E78')
info=[('Tanggal analisa','30 Nov 2026'),('Request','TRDK924626 / task TRDK924627 (target TRQ, status modifiable)'),
('Jalur','DEV (TRD 130) → QA (TRQ 320, UAT/EUT) → PRD (TRP 999)'),
('Dasar','Source DEV aktif 30 Nov + cek read-only DEV/QA/PRD (TADIR, DDIC, TSTC, STXFADM, CABN, TQ30, TVLK, AGR_1251, E070/E071)'),
('Status QA','Objek COA belum ada di QA (TR belum diimport)'),
('Update 30 Nov','Struktur ZQM_COA_DYN_ROLL/HDR tidak perlu lagi: Batch List pakai tipe lokal di program. Interface Smart Form dibersihkan (DYN + IT_ROLL) sehingga ZQMF_COA = interface PRD. Sudah di sandbox-new (syntax RC 0, regresi 26 DO identik); deploy ke DEV oleh user'),
('⚠ Risiko','Begitu transport masuk PRD, ZQM002 langsung pindah dari ZQMI_CERTIFICATE ke ZQMI_COA untuk semua user. Import hanya setelah sign-off UAT, mapping siap, dan user diberi tahu.')]
for i,(k,v) in enumerate(info,3):
    ws.cell(i,1,k).font=Font(name=F,bold=True,size=10); c=ws.cell(i,2,v); c.font=Font(name=F,size=10,color='C00000' if k.startswith('⚠') else '000000',bold=k.startswith('⚠')); c.alignment=Alignment(wrap_text=True,vertical='top')
r=11
for i,h in enumerate(['Bagian','Jumlah item','Selesai','Progress','Keterangan'],1):
    c=ws.cell(r,i,h); c.font=Font(name=F,bold=True,color='FFFFFF',size=10); c.fill=HDR; c.border=B
def q(s): return "'"+s+"'" if ' ' in s else s
rows=[('Objek Transport',OBJ,'F','Status per objek (baru 15 baris termasuk 2 TCODE, tertimpa 3)'),
('Mapping',MAP,'E','3 tabel wajib diisi lewat ZQM001'),
('Otorisasi',OT,'C','Role PRD'),
('Cutover',CU,'C','Urutan langkah'),
('Smoke Test',SM,'C','Uji baca di PRD')]
for j,(nm,(a,b),col,ket) in enumerate(rows,r+1):
    ws.cell(j,1,nm)
    if nm=='Mapping':
        ws.cell(j,2,f'=COUNTIF({q(nm)}!D{a}:D{b},"Wajib")')
    else:
        ws.cell(j,2,f'=COUNTA({q(nm)}!{col}{a}:{col}{b})')
    ws.cell(j,3,f'=COUNTIF({q(nm)}!{col}{a}:{col}{b},"Selesai")')
    ws.cell(j,4,f'=IF(B{j}=0,0,C{j}/B{j})'); ws.cell(j,4).number_format='0%'
    ws.cell(j,5,ket)
    for c in range(1,6): ws.cell(j,c).font=Font(name=F,size=10); ws.cell(j,c).border=B
j+=1
ws.cell(j,1,'Objek belum masuk TR (harus 0)').font=Font(name=F,size=10,bold=True)
ws.cell(j,2,f"=COUNTIF('Objek Transport'!E{OBJ[0]}:E{OBJ[1]},\"Belum masuk TR\")").font=Font(name=F,size=10,bold=True,color='C00000')
ws.cell(j,5,'Harus ditambahkan ke TRDK924626 sebelum release').font=Font(name=F,size=10)
for c in range(1,6): ws.cell(j,c).border=B
j+=1
ws.cell(j,1,'Keputusan TR terisi').font=Font(name=F,size=10,bold=True)
ws.cell(j,2,f"=COUNTA('Keputusan TR'!D{DEC[0]}:D{DEC[1]})&\" / \"&ROWS('Keputusan TR'!D{DEC[0]}:D{DEC[1]})").font=Font(name=F,size=10)
for c in range(1,6): ws.cell(j,c).border=B
j+=2
ws.cell(j,1,'Cara isi').font=Font(name=F,bold=True,size=10)
lg=ws.cell(j,2,'Sel kuning = diisi tim (Status: Belum / Proses / Selesai / N/A, PIC, Tanggal, Catatan, Keputusan). Kolom lain hasil analisa, jangan diubah. Progress di tabel atas terhitung otomatis dari kolom Status.')
lg.font=Font(name=F,size=10); lg.fill=INP; lg.alignment=Alignment(wrap_text=True)
ws.row_dimensions[j].height=42; ws.row_dimensions[8].height=30; ws.row_dimensions[9].height=42; ws.row_dimensions[6].height=30
ws.column_dimensions['A'].width=24; ws.column_dimensions['B'].width=70
for c in 'CDE': ws.column_dimensions[c].width=14
ws.column_dimensions['E'].width=50
wb.save(OUT); print(OUT)
