"""Permintaan 2 CR ke William (balas thread Alfa 18 Des, uid 101083). Default: susun + kirim [TES] ke Baginda. --final: ke penerima."""
import subprocess, sys
from pathlib import Path
P=Path(__file__).resolve().parent.parent
F='font-family: Calibri, sans-serif; font-size: 11pt;'; B='border: 1px solid #000; padding: 4px; vertical-align: top; '+F
def tab(head,rows):
    return (f'<table style="border-collapse: collapse; {F}"><tr>'+''.join(f'<th style="{B} background: #D9E1F2; text-align: left;">{h}</th>' for h in head)+'</tr>'
        +''.join('<tr>'+''.join(f'<td style="{B}">{c}</td>' for c in r)+'</tr>' for r in rows)+'</table>')
S='Penentuan Shift dan Group jadwal baru'; G='Penentuan Group jadwal baru'
cr2=[('ZPP_RE','ZMMF_SCARP','PROG',S),('ZPP_RE','ZSF_SCARP','SSFO','Label menerima hasil Shift dan Group dari ZMMF_SCARP'),
('ZPP011','ZPPR_JR_DAILY_F01','PROG',S),('ZEPP011','ZPPR_JR_DAILY_TTE_F01','PROG',S),('ZTPP011','ZTPPR_JR_DAILY_PROCESS_CV_TH','PROG',S),
('ZPP016N','ZPPR_SLITTING_REKAP_PC_V2_TOP<br>ZPPR_SLITTING_REKAP_PC_V2_F01','PROG','Penentuan Shift jadwal baru dan rekap per shift'),
('ZEPP016N','ZPPR_SLITTING_REKAP_PC_TTE_TOP<br>ZPPR_SLITTING_REKAP_PC_TTE_F01','PROG','Penentuan Shift jadwal baru dan rekap per shift'),
('ZPP060','ZPPI_CHANGE_BOM_PO_F01','PROG',G),('ZPP060N1','ZPPI_CHANGE_BOM_PO_BC_F01','PROG',G),
('ZTPP060','ZTPPI_CHANGE_BOM_PO','PROG',G),('ZTPP060_AGS','ZTPPI_RM_CONS_AGS','PROG',G),('ZTPP_RE','ZTPPR_REC_EXEC_REPORT','PROG',G)]
note=f'''<div style="{F} color: #000000; line-height: 1.4;">
<p>Dear Pak William,</p>
<p>Sehubungan dengan perubahan jam shift produksi Januari 2027, mohon dibuatkan <b>2 CR ABAP baru</b>. ZTMAP_SHIFT dipisah karena juga dipakai di project SBU Recovery (ZMMF_LABEL_SHR), sehingga bisa naik ke PRD lebih dulu tanpa menunggu program shift.</p>
<p><b>CR 1: tabel mapping shift</b></p>
{tab(('Item','Isi'),[('Judul CR (usulan)','AB - New Table ZTMAP_SHIFT Mapping Shift Produksi'),('Objek','R3TR TABL ZTMAP_SHIFT'),
('Package','ZTRD (saat ini di DEV masih $TMP)'),('Dipakai oleh','SBU Recovery dan Shift Produksi 2027'),('Urutan import','Pertama, sebelum CR 2 dan CR program label SBU Recovery')])}
<p><b>CR 2: program shift produksi 2027</b></p>
{tab(('Item','Isi'),[('Judul CR (usulan)','AB - Penyesuaian Shift Produksi Januari 2027'),('Objek','14 objek: 13 R3TR PROG dan 1 R3TR SSFO, daftar di bawah'),
('Package','ZTRD'),('Urutan import','Setelah CR 1. ZMMF_SCARP dan ZSF_SCARP harus dalam satu transport'),
('Status','Shift dan Group sudah diuji di sandbox. Pengiriman data ke OLAP belum diuji, direncanakan di QA'),
('Catatan','CR 2 di-release setelah waktu cut off final, karena tanggal dan jam cut off ada di dalam program')])}
<p>Daftar objek CR 2:</p>
{tab(('No','T-Code','Objek','Tipe','Perubahan'),[(i,*r) for i,r in enumerate(cr2,1)])}
<p>Mohon share nomor CR dan task keduanya agar objek dapat diikat di DEV. Terima kasih.</p>
<p>Best Regards,<br>J. Budi</p>
</div>'''
assert sum(r[1].count('<br>')+1 for r in cr2)==14
n=P/'outputs/email/note_permintaan_cr.html'; n.write_text(note)
out=P/'outputs/GLPI_PERMINTAAN_CR_SHIFT_PRODUKSI_2027_20261222.html'
W="import sys,re;sys.path.insert(0,sys.argv.pop(1));import email_thread as e;o=e.format_subject;e.format_subject=lambda s,m,p='':o(re.sub(r'^FW:\\s*','',s),m,p);e.main()"
a=['python3','-c',W,str(P.parent.parent/'00_RULES/tools'),'--uid','101083','--mode','reply','--note',str(n),'--out',str(out),'--no-images','--send']
a+=['--to','william.fp@trst.co.id','--cc','SAP-ABAP@trst.co.id, sitiaisyah@trst.co.id, rossa.intan@trst.co.id, indah.r@trst.co.id, josua.jm@trst.co.id'] if '--final' in sys.argv else ['--to','budi.purwanto@trst.co.id','--subject-prefix','[TES] ']
r=subprocess.run(a,text=True,capture_output=True); n.unlink(); print(r.stderr,r.stdout); sys.exit(r.returncode)
