import openpyxl, copy
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.worksheet.hyperlink import Hyperlink
SRC='/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/Dampak_Shift_Produksi_Jan2027.xlsx'
DST='/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/Dampak_Shift_Produksi_Jan2027_IT_v2.xlsx'
w=openpyxl.load_workbook(SRC)
thin=Side(style='thin'); B=Border(left=thin,right=thin,top=thin,bottom=thin)
HF=PatternFill('solid',fgColor='1F3864'); HFont=Font(bold=True,color='FFFFFF')
WR=Alignment(wrap_text=True,vertical='top')
FILL={'User':'E2EFDA','OLAP':'DDEBF7','IT':'EDEDED','Tidak aktif':'FCE4D6'}
import re as _re
def hdr(ws,r,vals):
    for i,v in enumerate(vals,1):
        c=ws.cell(r,i,v); c.fill=HF; c.font=HFont; c.border=B; c.alignment=WR
def row(ws,r,vals,fill=None,boldfirst=True):
    for i,v in enumerate(vals,1):
        c=ws.cell(r,i,v); c.border=B; c.alignment=WR
        if fill: c.fill=PatternFill('solid',fgColor=fill)
        if i==1 and boldfirst: c.font=Font(bold=True)

# --- Ringkasan: catatan sumber + kolom Kebutuhan ---
s=w['Ringkasan']
s['A2']=('Sumber: source program DEV (TRD 130) 14 Des 2026, dicocokkan dengan PRD (PRT 999, hanya baca) 15 Des 2026: '
         'source, T-code, role, job background, isi ZGROUP dan GR recycle. Screenshot dari SAP DEV; contoh Group C di sheet ZPP060 dari sandbox TRS 130.')
need={'ZGROUP':('User','PPIC / admin produksi (tidak ada T-code; pengunggah tidak tercatat di SAP)'),
 'ZPP_RE':('User','Operator recycle WR/KR (role ZTA/ZTS_PP_*_EXECUTION_RECYCLE)'),
 'ZPP_SCRAP':('IT','T-code tidak ada di PRD. Program label ZMMF_SCARP dipanggil dari ZPP_RE dan ZPP_RE > Report > Print'),
 'ZTPP_RE':('OLAP','Otomatis dari ZPP_RE; role ZTS_UX_REPORT (IT)'),
 'ZPPR_REC_EXEC_REPORT':('User','Tanpa T-code; dibuka lewat tombol Report di ZPP_RE untuk cetak ulang label'),
 'ZPP011':('User','PP report, QM lab/coordinator, eksekusi SR (role ZTA/ZTS/ZTE). Juga job background ~5x/hari untuk kirim XZPP011'),
 'ZEPP011':('User','TTE: role ZTE_PP_K_REPORT_*, ZTT_*, ZTE_QM_W_INCOMING'),
 'ZTPP011':('OLAP','Otomatis dari eksekusi JR (SUBMIT di ZPPI_JR_EXEC_*_FTE); role ZTS_UX_REPORT'),
 'ZPP016N':('User','PP report SR, scan label SR, eksekusi SR; ZPP016A (TTA) dan ZPP016NN program sama'),
 'ZEPP016N':('User','TTE: role ZTE_PP_K_REPORT_*, ZTT_PP_K_REPORT_ALL'),
 'ZPP060':('User','Operator feeding per line (role ZTS_PP_*_FEEDING_*, ZTA/ZTE_PP_K_CHANGE_PRO)'),
 'ZPP060N1':('User','Role ZTS_PP_K_FEEDING_BOPP1'),
 'ZTPP060':('OLAP','Otomatis dari eksekusi JR; SQL TMP.RPT_ZPP060; role ZTS_UX_REPORT'),
 'ZTPP060_AGS':('OLAP','Job background harian; SQL DBO.Y_ZRM_CONSUMPTION'),
}
for c,v in ((9,'Kebutuhan'),(10,'Pemakai di PRD (role / job)')):
    x=s.cell(11,c,v); x.fill=HF; x.font=HFont; x.border=B; x.alignment=WR
for r in range(12,26):
    t=s.cell(r,1).value
    if t in need:
        k,p=need[t]
        a=s.cell(r,9,k); a.border=B; a.alignment=WR; a.fill=PatternFill('solid',fgColor=FILL[k]); a.font=Font(bold=True)
        b=s.cell(r,10,p); b.border=B; b.alignment=WR
s.column_dimensions['I'].width=13; s.column_dimensions['J'].width=48
s['A29']=('Daftar sudah dicocokkan dengan PRD 15 Des 2026. T-code tambahan dari PRD (ZEPP_RE, ZPP016, ZPP016A, ZPP016NN, ZPP016CX, ZEPP016CX, '
          'ZTPP016N, ZTPP016CX) ada di sheet Klasifikasi_TCode. Temuan data PRD ada di sheet Temuan_PRD.')
s['A29'].alignment=Alignment(wrap_text=False)

# --- Sheet Klasifikasi_TCode ---
k=w.create_sheet('Klasifikasi_TCode',1)
k['A1']='Klasifikasi T-code dan kebutuhan (cek PRD PRT 999, 15 Des 2026)'; k['A1'].font=Font(bold=True,size=13)
k['A2']='<< Kembali ke Ringkasan'; k['A2'].hyperlink=Hyperlink(ref='A2',location="'Ringkasan'!A1"); k['A2'].font=Font(color='0563C1',underline='single')
k['A3']=('Kebutuhan: User = dibuka user di SAP. OLAP = kirim data ke SQL/OLAP, tidak dibuka user (tidak masuk dokumen user). '
         'IT = objek teknis tanpa T-code. Tidak aktif = ada di PRD tetapi tidak ada role / data pemakaian.')
H=['T-code','Program PRD','Kebutuhan','Pemakai di PRD (role / job)','Logika shift / Group','Terdampak jadwal baru?','Tindakan','Baris PRD','Status di matriks lama']
hdr(k,5,H)
D=[
 ['ZPP_RE','ZPPI_REC_EXEC; label ZMMF_SCARP + ZSF_SCARP; report ZPPR_REC_EXEC_REPORT','User','Role ZTA_PP_K_EXECUTION_RECYCLE, ZTS_PP_K/W_EXECUTION_RECYCLE, *_REPORT_ALL. Cetak ulang label: tombol Report (ZPPR_REC_EXEC_REPORT) > Print','Shift hardcode MKPF-CPUTM di ZMMF_SCARP; Group dari ZGROUP','Ya: kode Shift di label','Ubah ZMMF_SCARP','ZPPI_REC_EXEC_F01 866, 2390; ZMMF_SCARP 127-146; ZPPR_REC_EXEC_REPORT 191','Ada (ZPP_SCRAP dan ZPPR_REC_EXEC_REPORT digabung ke sini: tanpa T-code di PRD)'],
 ['ZEPP_RE','ZPPI_REC_EXEC_TTE','Tidak aktif','Tidak ada role yang memuat T-code ini. GR recycle 1 Nov-15 Des 2026 tidak ada untuk plant TTE','Sama: SUBMIT ZMMF_SCARP dan ZTPPR_REC_EXEC_REPORT','Ya, bila dipakai (ikut ZMMF_SCARP)','Tidak perlu ubah terpisah; ikut ZMMF_SCARP','ZPPI_REC_EXEC_TTE_F01 839, 2325','Baru (dari PRD)'],
 ['ZTPP_RE','ZTPPR_REC_EXEC_REPORT','OLAP','Otomatis dari ZPP_RE/ZEPP_RE; role ZTS_UX_REPORT','Group dari ZGROUP (tanggal + jam GR)','Group ikut ZGROUP','Uji setelah ZGROUP Jan diisi','253-257; SQL TMP.RPT_ZPP_RE_REC 542','Ada'],
 ['ZPP011','ZPPR_JR_DAILY_PROCESS_CV_TH_LM','User + OLAP','Role PP report JR/ALL/AUDIT, QM lab & coordinator, eksekusi SR EXLAM/THERMAL/CONV/LAM. Job ZPP011 & ZPP016 06:00/14:30/22:30/NOW variant OLAPSELECTION (kirim XZPP011)','Shift hardcode AFRU-IEDZ; Group ZGROUP tanggal GR + jam selesai','Ya','Ubah program','ZPPR_JR_DAILY_F01 220-237, SQL 844-851','Ada'],
 ['ZEPP011','ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE','User','Role ZTE_PP_K_REPORT_ALL/AUDIT/JR, ZTT_PP_K_REPORT_ALL, ZTT_QM_REPORT, ZTE_QM_W_INCOMING','Sama dengan ZPP011','Ya','Ubah program','ZPPR_JR_DAILY_TTE_F01 197-214','Ada'],
 ['ZTPP011','ZTPPR_JR_DAILY_PROCESS_CV_TH','OLAP','Otomatis dari eksekusi JR (ZPPI_JR_EXEC_*_FTE SUBMIT); role ZTS_UX_REPORT','Sama dengan ZPP011','Ya (nilai Shift di SQL)','Ubah program','259-276; SQL TMP.RPT_ZPP011 594','Ada'],
 ['ZPP016N','ZPPR_SLITTING_REKAP_PC_V2','User','Role PP report SR/ALL/AUDIT, scan label SR, eksekusi SR CONV/LAM/EXLAM/THERMAL, SR input. Job 30 step 1-15 Des','Qty/Roll Shift 1/2/3 hardcode MKPF-CPUTM (tombol Global by Shift)','Ya','Ubah program','ZPPR_SLITTING_REKAP_PC_V2_F01 1086-1100 (DEV 1151-1166)','Ada'],
 ['ZPP016A','ZPPR_SLITTING_REKAP_PC_V2','User','Role ZTA_PP_K_REPORT_ALL/SR (TTA)','Sama dengan ZPP016N','Ya','Ikut ZPP016N','sama','Disebut di program ZPP016N'],
 ['ZPP016NN','ZPPR_SLITTING_REKAP_PC_V2','Tidak aktif','Tidak ada role','Sama dengan ZPP016N','Ya, bila dipakai','Ikut ZPP016N','sama','Disebut di program ZPP016N'],
 ['ZEPP016N','ZPPR_SLITTING_REKAP_PC_TTE_V2','User','Role ZTE_PP_K_REPORT_ALL/AUDIT/SR, ZTT_PP_K_REPORT_ALL','Sama dengan ZPP016N','Ya','Ubah program','ZPPR_SLITTING_REKAP_PC_TTE_F01 1278-1292 (DEV 1296-1311)','Ada'],
 ['ZPP016','ZPPR_SLITTING_REKAP_DAILY','OLAP','Tidak ada role yang memuat ZPP016 (AGR_TCODES). Hanya jalan di job ZPP011 & ZPP016 06:00/14:30/22:30/NOW dan REKAP_SLITTING_HARIAN 00:00, variant OLAPSELECTION, kirim SQL XZPP016','Tidak ada shift. PRODDATE = posting date GR','Tidak (kode). Hanya tanggal produksi Shift I 23:00-24:00','Tidak ubah; ikut keputusan tanggal produksi','ZPPR_SLITTING_REKAP_DAILY_F01 1171-1181','Baru (dari PRD)'],
 ['ZPP016CX','ZPPR_SLITTING_REKAP_PC_CX','User','Role PP report SR/ALL, scan label SR. Job 15 step','Tidak ada shift (tombol SHIFT dinonaktifkan); tampil Entry Time','Tidak','Tidak ubah','F01 687 (WHEN SHIFT di-comment)','Baru (dari PRD)'],
 ['ZEPP016CX','ZPPR_SLITTING_REKAP_PC_CX_TTE','User','Role ZTE_PP_K_REPORT_ALL/SR, ZTT_PP_K_REPORT_ALL','Tidak ada shift','Tidak','Tidak ubah','-','Baru (dari PRD)'],
 ['ZTPP016N','ZTPPR_SLITTING_REKAP_PC_V2','OLAP','Role ZTS_UX_REPORT; job 15 step','Tidak ada shift; kirim jam mentah ke TMP.RPT_ZPP016N','Tidak di SAP. Perhitungan shift di sisi SQL/OLAP perlu dicek tim SQL','Cek query OLAP','SQL 589','Baru (dari PRD)'],
 ['ZTPP016CX','ZTPPR_SLITTING_REKAP_PC_CX','OLAP','Role ZTS_UX_REPORT; job 15 step','Tidak ada shift; kirim ke TMP.RPT_ZPP016CX','Sama dengan ZTPP016N','Cek query OLAP','SQL 526','Baru (dari PRD)'],
 ['ZPP060 (+36 varian)','ZPPI_CHANGE_BOM_PO','User','Operator feeding per line (role ZTS_PP_*_FEEDING_*, ZTA/ZTE_PP_K_CHANGE_PRO, ZTS_PP_W_EXECUTION_JR_LAM)','Group dari ZGROUP tanggal + jam selesai konfirmasi, batas < dan >','Group ikut ZGROUP','Uji setelah ZGROUP Jan diisi','ZPPI_CHANGE_BOM_PO_F01 929-931, 1112-1114','Ada'],
 ['ZPP060N1','ZPPI_CHANGE_BOM_PO_BC','User','Role ZTS_PP_K_FEEDING_BOPP1','Sama dengan ZPP060','Group ikut ZGROUP','Uji','ZPPI_CHANGE_BOM_PO_BC_F01 894-896, 1077-1079','Ada'],
 ['ZTPP060','ZTPPI_CHANGE_BOM_PO','OLAP','Otomatis dari eksekusi JR; role ZTS_UX_REPORT','Sama dengan ZPP060','Group ikut ZGROUP','Uji','856-858, 1017-1019; SQL TMP.RPT_ZPP060 1324','Ada'],
 ['ZTPP060_AGS','ZTPPI_RM_CONS_AGS','OLAP','Job 15 step 1-15 Des; SQL DBO.Y_ZRM_CONSUMPTION','Sama dengan ZPP060','Group ikut ZGROUP','Uji','327; SQL 880','Ada'],
 ['ZGROUP (program)','ZGROUP','User','Tanpa T-code; SE38/SA38 atau SM30. Pengunggah tidak tercatat (tabel tanpa user/tanggal)','Sumber Group semua program','Ya: jadwal Jan 2027 belum ada','Upload jadwal Jan 2027 jam baru','ZGROUP 55-71','Ada'],
]
for i,d in enumerate(D):
    r=6+i; key=d[2].split(' ')[0]
    row(k,r,d)
    k.cell(r,3).fill=PatternFill('solid',fgColor=FILL.get(key,'E2EFDA')); k.cell(r,3).font=Font(bold=True)
for col,wd in zip('ABCDEFGHI',(18,30,12,46,40,30,28,34,22)): k.column_dimensions[col].width=wd
k.freeze_panes='A6'
r=6+len(D)+1
k.cell(r,1,'Dicek tetapi tidak memakai jam shift (tidak terdampak): ZPP001/ZPP001N/ZPP001L/ZEPP001/ZAPP001 (slitting), ZPP041 + ZPP026* (eksekusi JR), ZLABELJR, ZLABEL, ZTYB03A/ZTTYB03A, ZTTYB041, ZPP009A/ZEPP009A, ZPP022, ZPP023, ZPP019, ZPP_RC/ZEPP_RC, ZPP_RS/ZEPP_RS, ZPP_TB, ZQM015T, ZHU024, ZPP016H.')
k.cell(r+1,1,'Where-used tabel ZGROUP di PRD (D010TAB): 11 program, semua sudah ada di daftar ini.')

# --- Sheet Temuan_PRD ---
t=w.create_sheet('Temuan_PRD',2)
t['A1']='Temuan dari PRD (PRT 999), dibaca 15 Des 2026, hanya baca'; t['A1'].font=Font(bold=True,size=13)
t['A2']='<< Kembali ke Ringkasan'; t['A2'].hyperlink=Hyperlink(ref='A2',location="'Ringkasan'!A1"); t['A2'].font=Font(color='0563C1',underline='single')
hdr(t,4,['No','Temuan','Bukti PRD','Dampak'])
T=[
 [1,'Label recycle shift sore tercetak "-" di PRD','GR recycle 101 (SRP/SRZ/RPP/RPT/SCR) dicatat 1 Nov-15 Des 2026: 2.335 dokumen. 763 dokumen (33%) dicatat setelah 15:30 sehingga shift "-". Penyebab: ZMMF_SCARP 136 BETWEEN 153001 AND 140000','Menjawab pertanyaan no. 3'],
 [2,'Simulasi data yang sama dengan jadwal baru','"-" menjadi III: 698 dokumen; "-" menjadi I (23:00-24:00): 65; II menjadi III (15:00-15:30): 13; I tetap: 460; II tetap: 1.099','Setelah perbaikan, label sore terisi III'],
 [3,'ZGROUP PRD belum berisi Januari 2027','Baris terakhir 31.12.2026. Pola 3 baris/hari: 00:00-07:00, 07:00-15:30, 15:30-23:59 (jam keluar 23:59:00)','Jadwal Jan 2027 wajib diupload sebelum 31 Des 23:00'],
 [4,'Celah jam di ZGROUP PRD','Jam keluar 23:59:00 sehingga GR 23:59:01-23:59:59 tanpa Group. 01.12.2026 memakai 07:01 dan 15:31 sehingga 07:00:01-07:00:59 dan 15:30:01-15:30:59 tanpa Group','Format upload Jan 2027 perlu kontinu (mis. 23:00-23:59:59 dan 00:00-07:00)'],
 [5,'T-code ZPP_SCRAP tidak ada di PRD','TSTC PRD tidak memuat ZPP_SCRAP. Cetak ulang label lewat ZPP_RE > tombol Report (ZPPR_REC_EXEC_REPORT) > Print','Dokumen user menyebut ZPP_RE, bukan ZPP_SCRAP'],
 [6,'ZEPP_RE (Recycle TTE) ikut memanggil ZMMF_SCARP','ZPPI_REC_EXEC_TTE_F01 839. Tidak ada role yang memuat ZEPP_RE; tidak ada GR recycle plant TTE pada periode cek','Ikut perbaikan ZMMF_SCARP; tidak perlu dibahas ke user'],
 [7,'Plant pemakai recycle','Plant 2000: 2.279 baris, plant 1000: 55, TTA2: 3 (1 Nov-15 Des 2026)','User utama recycle Krian'],
 [8,'Logika PRD sama dengan DEV','ZMMF_SCARP, ZPPR_JR_DAILY*_F01, ZTPPR_JR_DAILY, ZTPPR_REC_EXEC_REPORT, ZPP060 family: baris sama. Slitting V2/TTE: logika sama, nomor baris PRD lebih kecil (1086 vs 1151; 1278 vs 1296)','Patch dari DEV aman secara logika; cek ulang versi sebelum transport'],
 [9,'Job background yang membawa data shift/Group','1-15 Des: ZPPR_JR_DAILY_PROCESS_CV_TH_LM 75 step, ZPPR_SLITTING_REKAP_DAILY 73, ZPPR_SLITTING_REKAP_PC_V2 30, ZTPPR_SLITTING_REKAP_PC_V2 15, ZTPPR_SLITTING_REKAP_PC_CX 15, ZTPPI_RM_CONS_AGS 15','Setelah go-live, data SQL hasil job ikut logika baru; histori sesuai keputusan no. 6'],
 [10,'Program lain tidak memakai jam shift','Scan 60+ program PRD (slitting, eksekusi JR, label, timbang scrap, closing recycle, download JR) tanpa logika jam shift atau ZGROUP','Daftar terdampak tetap terbatas pada sheet Klasifikasi_TCode'],
 [11,'Jadwal job OLAP mengikuti jam shift lama','Job "ZPP011 & ZPP016" jalan 06:00, 14:30, 22:30 (+ NOW 09:10) dan REKAP_SLITTING_HARIAN 00:00, variant OLAPSELECTION. 06:00/14:30/22:30 = 1 jam sebelum akhir shift lama (07:00/15:30/23:59)','Perlu keputusan IT/OLAP: geser ke 06:00/14:00/22:00 atau tetap'],
]
for i,d in enumerate(T): row(t,5+i,d)
for col,wd in zip('ABCD',(5,42,80,46)): t.column_dimensions[col].width=wd

# --- Pertanyaan: isi jawaban yang terkonfirmasi ---
p=w['Pertanyaan']
p.cell(4,6,'Status (cek PRD 15 Des)').fill=HF; p.cell(4,6).font=HFont; p.cell(4,6).border=B
st={5:'Terbuka',6:'Terbuka',7:'Terkonfirmasi dari data PRD: ya. 763 dari 2.335 GR recycle 1 Nov-15 Des 2026 tercetak "-"',
    8:'Terbuka',9:'Sebagian: Jan 2027 belum diupload (data terakhir 31.12.2026). Pengunggah tidak tercatat di SAP',10:'Terbuka'}
for r,v in st.items():
    c=p.cell(r,6,v); c.border=B; c.alignment=WR
p.cell(7,3,'ZPP_RE (label via ZMMF_SCARP)')
p.cell(6,3,'ZPP_RE (label via ZMMF_SCARP)')
extra=[(7,'Mulai jam berapa jadwal baru berlaku: 31 Des 2026 23:00 (Shift I pertama) atau 1 Jan 2027 07:00?','ZGROUP, semua laporan shift','PPIC / Produksi'),
       (8,'Rekap per tanggal (ZPP016, ZPP016CX, ZPP011) memakai tanggal posting. Roll Shift I yang di-GR 23:00-24:00 masuk tanggal kalender. Apakah perlu "tanggal produksi" terpisah?','ZPP011, ZPP016N, ZPP016CX','Produksi / PPIC'),
       (9,'Format upload ZGROUP Jan 2027 disepakati kontinu tanpa celah (23:00-23:59:59 dan 00:00-07:00)?','ZGROUP','PPIC / IT')]
for i,(n,q,tc,who) in enumerate(extra):
    r=11+i
    row(p,r,[n,q,tc,who,None,'Terbuka'],boldfirst=False)
    p.cell(r,5).fill=PatternFill('solid',fgColor='FFF2CC')
p.cell(14,1,'Kolom kuning = diisi setelah konfirmasi user.')
p['A11'].value  # keep
p.column_dimensions['F'].width=48
# move old footnote row 11 if it was the note

# --- hapus baris tanpa T-code di Ringkasan, ganti nama sheet, pulihkan link ---
s=w['Ringkasan']
for r in range(25,11,-1):
    if s.cell(r,1).value in ('ZPP_SCRAP','ZPPR_REC_EXEC_REPORT'): s.delete_rows(r)
for r in range(12,30):
    if s.cell(r,1).value=='ZPP_RE':
        s.cell(r,2).value='ZPPI_REC_EXEC; label ZMMF_SCARP + form ZSF_SCARP; cetak ulang lewat tombol Report (ZPPR_REC_EXEC_REPORT)'
        s.cell(r,3).value='Create order + Execution recycle (GR 101, GI 261), cetak label otomatis; cetak ulang via Report > Print'
        s.cell(r,4).value='Jam GR dicatat (MKPF-CPUTM) di ZMMF_SCARP'; s.cell(r,5).value='ZGROUP: tanggal + jam GR dicatat'
        s.cell(r,6).value='Hardcode'; s.cell(r,7).value='Ubah ZMMF_SCARP: perlu dimapping ke ZGROUP'
        for c in range(1,9): s.cell(r,c).fill=PatternFill('solid',fgColor='F8CBAD')
w['ZPP_SCRAP'].title='ZPP_RE_Label'
w['ZPPR_REC_EXEC_REPORT'].title='ZPP_RE_Report'
w['ZPP_RE_Label']['A1']='Label recycle (bagian dari ZPP_RE) - program ZMMF_SCARP, form ZSF_SCARP. Tidak ada T-code ZPP_SCRAP di PRD'
w['ZPP_RE_Label']['B5']='ZPP_RE (otomatis setelah Execution) dan tombol Report di ZPP_RE > Print untuk cetak ulang'
w['ZPP_RE_Label']['A96']='Layar cetak ulang di DEV (T-code ZPP_SCRAP hanya ada di DEV; di PRD cetak ulang lewat ZPP_RE > Report > Print).'
w['ZPP_RE_Report']['A1']='Report recycle + cetak ulang label (tombol Report di ZPP_RE) - program ZPPR_REC_EXEC_REPORT, tanpa T-code'
for ws in w:
    for row in ws.iter_rows():
        for c in row:
            if isinstance(c.value,str) and 'ZPP_SCRAP' in c.value and ws.title not in ('ZPP_RE_Label','Temuan_PRD'):
                c.value=c.value.replace('ZPP_SCRAP','ZMMF_SCARP (label ZPP_RE)')
def link(c,sheet):
    c.hyperlink=Hyperlink(ref=c.coordinate,location="'%s'!A1"%sheet); c.font=Font(bold=True,color='0563C1',underline='single')
for r in range(12,30):
    v=s.cell(r,1).value
    if v in w.sheetnames: link(s.cell(r,1),v)
for ws in w:
    if ws['A2'].value and str(ws['A2'].value).startswith('<<'):
        ws['A2'].hyperlink=Hyperlink(ref='A2',location="'Ringkasan'!A1"); ws['A2'].font=Font(color='0563C1',underline='single')
zr=[r for r in range(12,30) if s.cell(r,1).value=='ZPP_RE'][0]
s.cell(zr,10).value=(s.cell(zr,10).value or '')+'. Detail kode label: sheet ZPP_RE_Label; cetak ulang: sheet ZPP_RE_Report'
k=w['Klasifikasi_TCode']
for row in k.iter_rows(min_row=6):
    v=row[0].value
    if v in w.sheetnames: link(row[0],v)
APPLY_REVISI=False  # rancangan docs/RANCANGAN_REVISI_ASIS_TOBE.md belum disetujui
if APPLY_REVISI:
    # --- Rancangan revisi: contoh ZGROUP dari Baginda (15 Des 2026) + contoh setelah jadwal baru ---
    ZG=[('01.01.2027','23:00:00','23:59:00','A','Hari produksi 02.01 - Shift I (bagian sebelum tengah malam)','FFFF00'),
     ('02.01.2027','00:00:00','07:00:00','A','Hari produksi 02.01 - Shift I (bagian setelah tengah malam)','FFFF00'),
     ('02.01.2027','07:00:00','15:00:00','B','Hari produksi 02.01 - Shift II','FFFF00'),
     ('02.01.2027','15:00:00','23:00:00','D','Hari produksi 02.01 - Shift III','FFFF00'),
     ('02.01.2027','23:00:00','23:59:00','A','Hari produksi 03.01 - Shift I (bagian sebelum tengah malam)','DDEBF7'),
     ('03.01.2027','00:00:00','07:00:00','A','Hari produksi 03.01 - Shift I (bagian setelah tengah malam)','DDEBF7'),
     ('03.01.2027','07:00:00','15:00:00','C','Hari produksi 03.01 - Shift II','DDEBF7'),
     ('03.01.2027','15:00:00','23:00:00','D','Hari produksi 03.01 - Shift III','DDEBF7'),
     ('03.01.2027','23:00:00','23:59:00','A','Hari produksi 04.01 - Shift I (bagian sebelum tengah malam)','FFFF00'),
     ('04.01.2027','00:00:00','07:00:00','A','Hari produksi 04.01 - Shift I (bagian setelah tengah malam)','FFFF00'),
     ('04.01.2027','07:00:00','15:00:00','C','Hari produksi 04.01 - Shift II','FFFF00'),
     ('04.01.2027','15:00:00','23:00:00','D','Hari produksi 04.01 - Shift III','FFFF00')]
    z=w['ZGROUP']
    for r in range(18,40):
        for c in range(1,7):
            z.cell(r,c).value=None; z.cell(r,c).fill=PatternFill(); z.cell(r,c).border=Border()
        z.row_dimensions[r].height=None
    z.cell(18,1,'Rancangan revisi: contoh isi file ZGROUP setelah jadwal baru (contoh dari user 15 Des 2026). Shift I = 2 baris dengan Group sama: tanggal D 23:00-23:59 dan tanggal D+1 00:00-07:00').font=Font(bold=True)
    hdr(z,19,['Tanggal','Jam Masuk','Jam Pulang','Group','Keterangan'])
    for i,(a,b,c_,g,k,f) in enumerate(ZG):
        for cc,x in enumerate([a,b,c_,g,k],1):
            ce=z.cell(20+i,cc,x); ce.border=B; ce.alignment=WR; ce.fill=PatternFill('solid',fgColor=f)
    NB=['Catatan batas jam (dicek dari source PRD):',
     '1. Jam Pulang 23:59:00: transaksi 23:59:01-23:59:59 tidak dapat Group di semua program. Usul isi 23:59:59.',
     '2. 07:00:00, 15:00:00, 23:00:00 ada di dua baris. Label ZPP_RE, ZPP011 family, ZTPP_RE (<= dan >=) ambil salah satu baris (SELECT SINGLE). ZPP060 family (< dan >) tidak dapat Group pada detik itu, kolom Group berisi kode line. Terjadi hanya tepat di detik batas.',
     '3. Cari Group memakai tanggal kalender + jam, jadi format ini cocok: jam 23:30 tgl 02.01 dapat baris 02.01 23:00-23:59 = Group A (Shift I hari produksi 03.01).']
    for i,t in enumerate(NB):
        c=z.cell(33+i,1,t); c.alignment=Alignment(wrap_text=False)
        if i==0: c.font=Font(bold=True)
    z.cell(38,1,'Isi ZGROUP di DEV (SE16, hanya tampil): 3 baris per tanggal dengan jam lama.')
    z._images[0].anchor._from.row=38
    z.column_dimensions['E'].width=max(z.column_dimensions['E'].width or 0,58)

    def put(ws,r0,rows):
        for i,v in enumerate(rows):
            for c,x in enumerate(v,1): ws.cell(r0+i,c).value=x
    put(w['ZPP_RE_Label'],38,[
     ['Execute 02.01.2027 06:58','IA','IA'],
     ['Roll selesai 02.01.2027 06:55, Execute 07:05','IIB','Pilihan A: IIB (jam Execute). Pilihan B: IA (operator isi shift selesai)'],
     ['Execute 02.01.2027 15:10','IID','IIID'],
     ['Execute 02.01.2027 15:45 (sama seperti DEV GR 5000076967 jam 15:59)','-D','IIID'],
     ['Execute 02.01.2027 23:30','-A (baris 02.01 23:00-23:59)','IA (Shift I hari produksi 03.01)']])
    w['ZPP_RE_Label']['A36']='Titik perubahan bagi user (contoh ZGROUP rancangan revisi, lihat sheet ZGROUP)'
    for n in ('ZPP011','ZEPP011','ZTPP011'):
        ws=w[n]; r0=22 if n!='ZEPP011' else 21
        put(ws,r0,[
         ['Roll selesai 02.01.2027 06:55, GR 02.01 07:05','Shift1 + A','Shift1 + A (sudah benar)'],
         ['Roll selesai 02.01.2027 15:10, GR 02.01 15:20','Shift2 + D','Shift3 + D'],
         ['Roll selesai 02.01.2027 23:30, GR 03.01 00:10','Shift3 + A dari baris 03.01 23:00-23:59 (milik hari produksi 04.01; Group sama hanya kebetulan)','Shift1 + A dari baris 02.01 23:00-23:59 (hari produksi 03.01)'],
         ['Roll selesai 02.01.2027 23:30, GR 02.01 23:45','Shift3 + A, masuk laporan 02.01','Shift1 + A; masuk laporan 02.01 atau 03.01 sesuai keputusan']])
        ws.cell(r0-2,1).value='Titik perubahan bagi user (contoh ZGROUP rancangan revisi, lihat sheet ZGROUP)'
    for n in ('ZPP016N','ZEPP016N'):
        put(w[n],15,[['02.01.2027 06:55','Shift 1','Shift 1'],['02.01.2027 07:05','Shift 2','Shift 2'],['02.01.2027 15:10','Shift 2','Shift 3'],
                     ['02.01.2027 23:15','Shift 3','Shift 1 (hari produksi 03.01 bila keputusan = hari berikutnya)']])
    q=w['Pertanyaan']
    q['E13']='Contoh format dari user 15 Des 2026: Shift I = 2 baris (D 23:00-23:59:00 dan D+1 00:00-07:00), Group sama. Lihat sheet ZGROUP.'
    q['F13']='Sebagian: format diterima. Sisa: jam pulang 23:59:00 -> usul 23:59:59.'
# --- ZPP060: contoh Group berisi huruf (sandbox-new) + contoh QA ---
from openpyxl.drawing.image import Image as XLImg
z=w['ZPP060']; im0=z._images[0]
r0=im0.anchor._from.row+1+int(im0.height/20)+2
z.cell(r0,1,'Contoh jadwal cocok (SAP sandbox TRS 130, hanya tampil 15 Des 2026): GR Date 02.03.2020, No PO 100000060235-100000060240, line W dan Z. '
 'Jumbo roll selesai 10:09-11:02, masuk ZGROUP 02.03.2020 07:01-15:30 Group C, sehingga kolom Group = "C".').font=Font(bold=True)
z.cell(r0+1,1,'Contoh di QA (TRQ 320, telusur data + source): order 100000777155, JR 4 ANE 095 001, line 4, konfirmasi 01.09.2025 10:13:05 '
 '-> ZGROUP 07:01-15:30 Group A, kolom Group = "A".')
im=XLImg('/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/screenshot_dev_20261214/07b_zpp060_group_letter.png')
sc=im0.width/im.width if im0.width else 0.6
im.width=int(im.width*sc); im.height=int(im.height*sc)
z.add_image(im,'A%d'%(r0+2))
w.save(DST); print('saved',DST)
