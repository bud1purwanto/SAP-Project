from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
IMG='/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/screenshot_dev_20261214/'
OUT='/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/Ringkasan_Dampak_Shift_Jan2027_untuk_User.docx'
d=Document()
sec=d.sections[0]; sec.left_margin=sec.right_margin=Cm(2); sec.top_margin=sec.bottom_margin=Cm(1.8)
st=d.styles['Normal']; st.font.name='Calibri'; st.font.size=Pt(11)
st.element.rPr.rFonts.set(qn('w:eastAsia'),'Calibri')
for n,sz in (('Heading 1',14),('Heading 2',12)):
    h=d.styles[n]; h.font.name='Calibri'; h.font.size=Pt(sz); h.font.color.rgb=RGBColor(0x1F,0x38,0x64)
    h.element.rPr.rFonts.set(qn('w:eastAsia'),'Calibri')
def shade(cell,hexc):
    tcPr=cell._tc.get_or_add_tcPr(); s=OxmlElement('w:shd'); s.set(qn('w:val'),'clear'); s.set(qn('w:color'),'auto'); s.set(qn('w:fill'),hexc); tcPr.append(s)
def table(head,rows,widths=None,fills=None):
    t=d.add_table(rows=1,cols=len(head)); t.style='Table Grid'; t.alignment=WD_TABLE_ALIGNMENT.CENTER
    for i,h in enumerate(head):
        c=t.rows[0].cells[i]; c.text=''; r=c.paragraphs[0].add_run(h); r.bold=True; r.font.color.rgb=RGBColor(255,255,255); shade(c,'1F3864')
    for ri,row in enumerate(rows):
        cells=t.add_row().cells
        for i,v in enumerate(row):
            cells[i].text=''
            p=cells[i].paragraphs[0]
            if isinstance(v,tuple): r=p.add_run(v[0]); r.bold=True
            else: p.add_run(str(v))
            if fills and fills[ri] and i==fills[ri][0]: shade(cells[i],fills[ri][1])
    if widths:
        t.autofit=False
        grid=t._tbl.tblGrid
        for i,gc in enumerate(grid.findall(qn('w:gridCol'))): gc.set(qn('w:w'),str(int(widths[i]*567)))
        for i,col in enumerate(t.columns): col.width=Cm(widths[i])
        for row in t.rows:
            for i,wd in enumerate(widths): row.cells[i].width=Cm(wd)
    for row in t.rows:
        for c in row.cells:
            for p in c.paragraphs:
                p.paragraph_format.space_after=Pt(0)
                for r in p.runs: r.font.size=Pt(10)
    d.add_paragraph()
    return t
def para(text,bold_prefix=None):
    p=d.add_paragraph()
    if bold_prefix: p.add_run(bold_prefix).bold=True
    p.add_run(text); return p
def bullet(text,bold=None):
    p=d.add_paragraph(style='List Bullet')
    if bold: p.add_run(bold).bold=True
    p.add_run(text); return p
def img(name,width,caption):
    d.add_picture(IMG+name,width=Cm(width)); d.paragraphs[-1].alignment=WD_ALIGN_PARAGRAPH.CENTER
    c=d.add_paragraph(caption); c.alignment=WD_ALIGN_PARAGRAPH.CENTER
    for r in c.runs: r.italic=True; r.font.size=Pt(9)

t=d.add_paragraph(); r=t.add_run('Perubahan Jam Shift Produksi Januari 2027'); r.bold=True; r.font.size=Pt(18); r.font.color.rgb=RGBColor(0x1F,0x38,0x64)
t=d.add_paragraph(); r=t.add_run('Ringkasan dampak di SAP untuk User Produksi, PPIC, Recycle dan QC'); r.font.size=Pt(12)
para('Dicek di SAP Production pada 15 Desember 2026. Contoh layar diambil dari SAP DEV dan sandbox.').runs[0].italic=True

d.add_heading('1. Jadwal shift',level=1)
table(['Shift','Jam sekarang','Jam baru (mulai Januari 2027)'],[
 [('Shift I'),'00:00 - 07:00','23:00 - 07:00 (mulai malam sebelumnya)'],
 [('Shift II'),'07:00 - 15:30','07:00 - 15:00'],
 [('Shift III'),'15:30 - 24:00','15:00 - 23:00']],widths=[3,5,8])

d.add_heading('2. Ringkasan: apa yang berubah bagi user',level=1)
G='E2EFDA'; Y='FFF2CC'; R='FCE4D6'
table(['Proses','T-code yang dibuka user','Yang terlihat berubah','Perlu perubahan program?'],[
 [('Label recycle'),'ZPP_RE (cetak ulang: ZPP_RE > Report > Print)','Kode Shift dan Group di label','Ya'],
 [('Laporan jumbo roll harian'),'ZPP011, ZEPP011 (TTE)','Kolom Shift dan Group per roll','Ya'],
 [('Rekap slitting per shift'),'ZPP016N, ZPP016A (TTA), ZEPP016N (TTE)','Qty dan Roll di kolom Shift 1/2/3 (tombol Global by Shift)','Ya'],
 [('Feeding / ubah GI bahan baku JR'),'ZPP060 dan variannya per line, ZPP060N1','Kolom Group per jumbo roll','Tidak. Cukup jadwal Group Januari diupload'],
 [('Jadwal Group A/B/C/D'),'Upload ZGROUP (PPIC / admin)','Jadwal Januari harus memakai jam baru','Tidak. Perlu upload data'],
 [('Rekap slitting scrap'),'ZPP016CX, ZEPP016CX','Tidak ada kolom shift','Tidak'],
],widths=[3.8,4.6,5,3.6],fills=[(3,R),(3,R),(3,R),(3,G),(3,Y),(3,G)])
para('Data yang dikirim ke laporan OLAP/dashboard ikut berubah setelah program diperbaiki. Bagian ini ditangani tim IT.')

d.add_heading('3. Label recycle (ZPP_RE)',level=1)
para('Label tercetak otomatis setelah operator menekan Execution di ZPP_RE. Kotak kanan bawah label berisi kode Shift (I/II/III) lalu huruf Group (A/B/C/D), contohnya ',)
d.paragraphs[-1].add_run('IIC').bold=True
d.paragraphs[-1].add_run('. Shift dan Group diambil dari jam saat Execution, bukan jam roll selesai.')
d.add_heading('Langkah di ZPP_RE',level=2)
for b,tx in [('1. ','Pilih Create Order & Execution, klik GO.'),
             ('2. ','Isi Plant, Resource (mesin recycle), Material, Quantity Order, NIK. Posting Date otomatis hari ini dan tidak bisa diubah.'),
             ('3. ','Klik Preparation, pilih bahan baku recycle, lalu klik Execution. SAP memposting GR dan label langsung tercetak. Jam Execution inilah yang menentukan Shift dan Group di label.')]:
    para(tx,b)
img('03_zpp_re_recycle_execution.png',16,'Layar ZPP_RE (Recycle Execution) di SAP DEV. Tombol Execution memposting GR lalu mencetak label.')
para('Cetak ulang label: di menu awal ZPP_RE klik tombol Report, isi nomor order, pilih baris GR lalu klik Print Label. Hasil cetak ulang memakai aturan Shift dan Group yang sama dengan label asli.')
img('13b_zpp_re_report_print_user.png',16,'Report Recycle Execution di SAP DEV. Entry Time 09:15:21 menghasilkan label "K 5 II".')
img('01_label_recycle_dev.png',9.5,'Contoh label dari SAP DEV. Kotak merah = Shift + Group, kotak biru = tanggal posting. Label kanan dicatat 15:59 dan tercetak "-".')
d.add_heading('Kondisi saat ini di Production',level=2)
para('Label yang di-Execute setelah pukul 15:30 tercetak "-" pada posisi Shift (hanya huruf Group yang muncul). Dari 2.335 GR recycle tanggal 1 November sampai 15 Desember 2026, 763 label (33%) tercetak tanpa Shift. Perbaikan program untuk jadwal baru sekaligus menutup masalah ini.')
d.add_heading('Contoh setelah jadwal baru',level=2)
table(['Jam Execute di ZPP_RE','Tercetak sekarang','Tercetak dengan jadwal baru'],[
 ['06:58','I + Group Shift I','I + Group Shift I (tetap)'],
 ['09:15','II + Group Shift II','II + Group Shift II (tetap)'],
 ['15:10','II + Group Shift II','III + Group Shift III'],
 ['15:45','"-" + Group','III + Group Shift III'],
 ['23:30 tanggal 31 Des','"-" + Group','I + Group Shift I tanggal 1 Jan'],
],widths=[4.5,5,7])
para('Jika jadwal baru berlaku pada data November–Desember, 698 label sore berubah dari "-" menjadi III, 65 label pukul 23:00–24:00 menjadi I, dan 13 label pukul 15:00–15:30 berpindah dari II ke III.')

d.add_heading('4. Laporan jumbo roll harian (ZPP011, ZEPP011)',level=1)
para('Shift diambil dari jam selesai roll (konfirmasi produksi). Group diambil dari jadwal Group berdasarkan tanggal GR dan jam selesai roll. Laporan ini juga dikirim otomatis ke OLAP beberapa kali sehari.')
table(['Kejadian','Tampil sekarang','Seharusnya (jadwal baru)'],[
 ['Roll selesai 06:55, GR 07:05','Shift1 + Group Shift I','Sama, tidak berubah'],
 ['Roll selesai 15:10','Shift2','Shift3'],
 ['Roll selesai 23:30 tgl 31 Des, GR 00:10 tgl 1 Jan','Shift3, Group diambil dari tanggal 1 Jan','Shift1, Group Shift I yang mulai 31 Des 23:00'],
],widths=[6,4.5,6])
img('06_zpp011_hasil_shift_group.png',16,'ZPP011 di SAP DEV: kolom Group dan Shift per roll.')

d.add_heading('5. Rekap slitting per shift (ZPP016N, ZPP016A, ZEPP016N)',level=1)
para('Tombol Global by Shift membagi Qty dan jumlah Roll ke kolom Shift 1/2/3 berdasarkan jam GR slitting dicatat.')
table(['Jam GR slitting','Masuk kolom sekarang','Seharusnya (jadwal baru)'],[
 ['06:55','Shift 1','Shift 1'],['07:05','Shift 2','Shift 2'],['15:10','Shift 2','Shift 3'],
 ['23:15','Shift 3 tanggal yang sama','Shift 1 (tanggal ikut keputusan no. 2 di bagian 8)']],widths=[4,5,7.5])
img('10_zpp016n_per_shift.png',12,'ZPP016N di SAP DEV: kolom Qty/Roll Shift 1 dan Shift 2.')

d.add_heading('6. Feeding / ubah GI bahan baku (ZPP060 dan variannya)',level=1)
para('ZPP060 mencocokkan tanggal dan jam selesai konfirmasi jumbo roll dengan jadwal Group. Jika ada jadwal yang cocok, kolom Group menampilkan huruf A, B, C, atau D. Jika tidak ada jadwal yang cocok, kolom Group menampilkan kode line.')
para('Contoh dari data SAP QA. Jumbo roll 4 ANE 095 001 (order 100000777155) dari line 4 selesai dikonfirmasi pada 1 September 2025 pukul 10:13:05. Jam itu masuk jadwal Group A (07:01–15:30), sehingga hasil pencocokan untuk kolom Group adalah A.')
img('07b_zpp060_group_letter.png',16,'Contoh jadwal cocok (SAP sandbox, GR 2 Maret 2020, line W dan Z). Jumbo roll selesai pukul 10:09–11:02, masuk jadwal Group C (07:01–15:30), sehingga kolom Group menampilkan C.')
para('Pembanding: jika jadwal Group untuk jam tersebut belum diupload, kolom Group berisi kode line, seperti contoh di bawah (L2).')
img('07_zpp060_group.png',16,'Contoh jadwal tidak cocok (SAP DEV). Kolom Group menampilkan kode line L2, bukan huruf Group.')

d.add_heading('7. Jadwal Group (ZGROUP)',level=1)
para('Jadwal Group di Production sudah terisi sampai 31 Desember 2026 dengan jam lama. Jadwal Januari 2027 belum diupload. Jadwal ini dipakai label recycle, laporan jumbo roll, dan feeding ZPP060. Usulan isi file untuk pergantian tahun (huruf Group hanya contoh):')
table(['Tanggal','Jam masuk','Jam keluar','Group','Keterangan'],[
 ['31.12.2026','23:00','23:59:59','A','Shift I baru, bagian sebelum tengah malam'],
 ['01.01.2027','00:00','07:00','A','Shift I, bagian setelah tengah malam'],
 ['01.01.2027','07:00','15:00','B','Shift II'],
 ['01.01.2027','15:00','23:00','C','Shift III'],
 ['01.01.2027','23:00','23:59:59','D','Shift I untuk 2 Januari'],
],widths=[2.6,2.3,2.3,1.6,7.7])
para('Di data sekarang, jam keluar 23:59 membuat transaksi pukul 23:59:01–23:59:59 tidak mendapat Group. Pada 1 Desember 2026 jam masuk 07:01 dan 15:31 juga meninggalkan celah satu menit. Jadwal Januari sebaiknya disusun tanpa celah jam.')

d.add_heading('8. Keputusan yang dibutuhkan dari user',level=1)
table(['No','Pertanyaan','Pilihan','Untuk'],[
 ['1','Jadwal baru mulai 31 Des 2026 pukul 23:00 (Shift I pertama) atau 1 Jan 2027 pukul 07:00?','A. 31 Des 23:00\nB. 1 Jan 07:00','PPIC / Produksi'],
 ['2','Roll Shift I yang selesai atau di-GR pukul 23:00–24:00 dihitung ke hari produksi mana?','A. Tanggal kalender (hari itu)\nB. Hari berikutnya','Produksi / PPIC'],
 ['3','Shift dan Group di label recycle mengikuti apa?','A. Jam Execute di ZPP_RE (seperti sekarang)\nB. Operator mengisi shift saat roll selesai','Recycle'],
 ['4','Group di laporan jumbo roll mengikuti tanggal dan jam selesai roll, bukan tanggal GR?','Ya / Tidak','Produksi / PPIC'],
 ['5','Siapa yang mengupload jadwal Group Januari 2027, dan kapan?','Nama PIC dan tanggal','PPIC'],
 ['6','Laporan OLAP periode sebelum Januari perlu dihitung ulang dengan aturan baru?','Ya / Tidak','Produksi'],
],widths=[1,8,4.6,3])

d.add_heading('9. Yang sudah dikonfirmasi dari SAP Production',level=1)
for b,tx in [
 ('Label sore tercetak "-": ','benar. 763 dari 2.335 label recycle (1 Nov–15 Des 2026).'),
 ('Jadwal Group Januari 2027: ','belum diupload. Data terakhir 31 Desember 2026.'),
 ('Cetak ulang label recycle: ','lewat ZPP_RE, tombol Report, lalu Print.'),
 ('Rekap slitting scrap (ZPP016CX, ZEPP016CX): ','tidak menghitung shift, jadi tidak berubah.'),
 ('Program lain: ','eksekusi jumbo roll, slitting, cetak label roll, timbang scrap, dan closing recycle tidak memakai jam shift.'),
]: bullet(tx,b)
d.save(OUT); print(OUT)
