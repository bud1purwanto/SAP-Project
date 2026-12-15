"""Excel IT rev1: istilah As-Is/To-Be, screenshot QA (pengganti DEV/sandbox), ZPP016N/ZEPP016N bertahap,
ZPP060 'cukup update jadwal ZGROUP'. Input IT_v2 -> output IT_rev1."""
import openpyxl, math
from openpyxl.drawing.image import Image as XLImg
from openpyxl.styles import Font, Alignment
B='/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/'
QA=B+'screenshot_qa_20261215/'
w=openpyxl.load_workbook(B+'Dampak_Shift_Produksi_Jan2027_IT_v2.xlsx')
s=w['Ringkasan']
s['A2']=('Sumber: source program DEV (TRD 130) 14 Des 2026, dicocokkan dengan PRD (PRT 999, hanya baca) 15 Des 2026: '
         'source, T-code, role, job background, isi ZGROUP dan GR recycle. Screenshot dan contoh data dari SAP QA (TRQ 320) 15 Des 2026.')
s['B5']='As-Is (program + ZGROUP)'; s['C5']='To-Be (mulai 1 Jan 2027)'
s['G12']='Isi ulang jadwal Jan 2027 dengan jam To-Be'
for r in range(12,24):
    if s.cell(r,1).value in ('ZPP060','ZPP060N1','ZTPP060','ZTPP060_AGS'): s.cell(r,7).value='Cukup update jadwal di tabel ZGROUP'
w['Klasifikasi_TCode']['F5']='Terdampak To-Be?'
g=w['Klasifikasi_TCode']['G25']
if g.value and 'jam baru' in str(g.value): g.value=str(g.value).replace('jam baru','jam To-Be')
w['ZPP_RE_Report']['B4']='ZPPR_REC_EXEC_REPORT (tanpa T-code; dibuka lewat tombol Report Table Log di menu awal ZPP_RE, terlihat di QA)'
w['Temuan_PRD']['B6']='Simulasi data yang sama dengan aturan To-Be'
REP={'Dampak jadwal baru':'Dampak To-Be','Tercetak jika program tidak diubah':'As-Is (program belum diubah)',
     'Tampil jika program tidak diubah':'As-Is (program belum diubah)','Masuk kolom sekarang':'As-Is (program belum diubah)',
     'Seharusnya (jadwal baru)':'To-Be','"-" (sudah terjadi sekarang)':'"-" (sudah terjadi di As-Is)'}
for ws in w:
    for row in ws.iter_rows():
        for c in row:
            if isinstance(c.value,str) and c.value in REP: c.value=REP[c.value]
def gallery(name,start,items):
    ws=w[name]; ws._images=[]
    for r in range(start,ws.max_row+120):
        ws.row_dimensions[r].height=None
        for c in range(1,9): ws.cell(r,c).value=None
    r=start
    for cap,png,width in items:
        c=ws.cell(r,1,cap); c.font=Font(italic=True,bold=True); c.alignment=Alignment(wrap_text=False)
        im=XLImg(QA+png); k=width/im.width; im.width=int(im.width*k); im.height=int(im.height*k)
        ws.add_image(im,'A%d'%(r+1)); r+=1+math.ceil(im.height/20)+2
gallery('ZGROUP',25,[('SE16 ZGROUP di SAP QA (hanya tampil), 14-20.11.2026: 3 baris per tanggal dengan jam As-Is. 16.11.2026: 00:00-07:00 D, 07:00-15:30 A, 15:30-23:59 B.','04_zgroup_isi_tabel_qa.png',760)])
gallery('ZPP_RE',22,[('Menu ZPP_RE di SAP QA: Create Order & Execution; tombol Report Table Log = report + cetak ulang label.','02_zpp_re_menu_qa.png',1000),
  ('Recycle Execution di SAP QA: Posting Date terkunci; tombol Execution memposting GR lalu mencetak label (tidak dijalankan).','03_zpp_re_recycle_execution_qa.png',1100)])
gallery('ZPP_RE_Label',44,[('Label dari SAP QA (print preview, tidak dicetak). GR 5000770686 Entry 16.11.2026 09:20:54 = IIA; GR 5000770688 Entry 16:02:36 = -B (Shift III tidak tercetak).','01_label_recycle_qa.png',520),
  ('Cetak ulang di QA/PRD lewat ZPP_RE > Report Table Log > Print Label (T-code ZPP_SCRAP hanya ada di DEV). Report QA 16.11.2026 plant 2000.','13_zpp_re_report_qa.png',1100)])
gallery('ZTPP_RE',18,[('Layar ZTPP_RE di SAP QA (tidak dijalankan, karena setiap eksekusi menulis ke SQL).','08_ztpp_re_layar_qa.png',960)])
gallery('ZPP_RE_Report',12,[('Report Recycle Execution di SAP QA, Posting Date 16.11.2026 plant 2000 (mode Screen). Entry Time 09:20:54 -> label IIA, 16:02:36 -> label -B.','13_zpp_re_report_qa.png',1200)])
gallery('ZPP011',27,[('Layar ZPP011 di SAP QA: plant 1000, Posting Date 16.04.2025, Display to screen.','05_zpp011_layar_pilihan_qa.png',1000),
  ('Hasil ZPP011 di SAP QA: 13 JR, Shift1/2/3 + Group D/A/C terisi (ZGROUP QA 16.04.2025: 00:00-07:00 D, 07:00-15:30 A, 15:30-23:59 C).','06_zpp011_hasil_shift_group_qa.png',1200)])
gallery('ZPP016N',20,[('Langkah 1: layar pilihan ZPP016N di SAP QA, plant 2000, Production Date 12.05.2026, Display to screen.','09a_zpp016n_layar_pilihan_qa.png',1000),
  ('Langkah 2-3: rekap per roll; Entry Time = jam GR slitting dicatat. Klik tombol Global by Shift.','09b_zpp016n_rekap_qa.png',1200),
  ('Langkah 4: popup Global Report By Shift. KR CONVERTING: GR 15:28 = Shift 2 (1 roll), GR 15:30:27-15:37:59 = Shift 3 (5 roll). To-Be: keenam roll Shift 3.','10_zpp016n_global_by_shift_qa.png',740)])
gallery('ZEPP016N',20,[('Langkah 1: ZEPP016N di SAP QA, plant TTE, Production Date 23.04.2026.','11a_zepp016n_layar_pilihan_qa.png',1000),
  ('Langkah 2-3: rekap per roll; GR 15:01-15:05 = As-Is Shift 2, To-Be Shift 3. Klik Global by Shift.','11b_zepp016n_rekap_qa.png',1200),
  ('Langkah 4: popup Global Report By Shift TTE (tiga potongan, digeser kiri ke kanan).','12_zepp016n_global_by_shift_qa.png',1400)])
gallery('ZPP060',13,[('ZPP060 di SAP QA: GR Date 01.09.2025, line 4. JR 4 ANE 095 001 masuk ZGROUP 07:01-15:30 = Group A.','07_zpp060_group_qa.png',1200),
  ('Pembanding di SAP QA: GR Date 12.01.2024, line 4. Jadwal Group 2024 kosong, kolom Group berisi kode line "4".','07b_zpp060_line_qa.png',1200)])
w.save(B+'Dampak_Shift_Produksi_Jan2027_IT_rev1.xlsx'); print('saved')
