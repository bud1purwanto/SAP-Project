"""Lanjutan email 22 Des 16:58 ke Functional PP: DEV siap diuji + Excel before/after. Default [TES] ke Baginda; --final ke penerima."""
import base64, json, sys
from pathlib import Path
P=Path(__file__).resolve().parent.parent; sys.path.insert(0,str(P.parent.parent/'00_RULES/tools'))
import email_thread as et
MID='<bebb20d1-3e53-479a-943b-05c1028a6ab5@mcp-email.invalid>'
uid=None
for u in range(101262,101225,-1):
    try: d=json.loads(et.call('read_email',{'messageId':f'uid:{u}'})[0]['text'])
    except ValueError: continue
    if d.get('messageId')==MID: uid=u; break
assert uid,'email asal tidak ketemu'
assert 'Rossa' in d['to'] or 'rossa' in d['to'], d['to']
F='font-family: Calibri, sans-serif; font-size: 11pt;'; B='border: 1px solid #000; padding: 4px; vertical-align: top; '+F
def tab(h,rows): return (f'<table style="border-collapse: collapse; {F}"><tr>'+''.join(f'<th style="{B} background: #D9E1F2; text-align: left;">{x}</th>' for x in h)+'</tr>'+''.join('<tr>'+''.join(f'<td style="{B}">{c}</td>' for c in r)+'</tr>' for r in rows)+'</table>')
note=f'''<div style="{F} color: #000000; line-height: 1.4;">
<p>Dear Aisyah, Rossa, Indah, dan Josua,</p>
<p>Melanjutkan email di bawah, berikut update perubahan jam shift produksi di <b>DEV client 130</b> supaya semua tim PP mendapat informasi yang sama.</p>
<p><b>1. Simulasi cut over di DEV</b></p>
<p>Kami sudah berkoordinasi dengan Aisyah untuk membuat simulasi pergantian jadwal di DEV, supaya testing bisa memakai transaksi baru. Tanggal 23 Desember 2026 dianggap 31 Desember 2026, dan 24 Desember 2026 dianggap 1 Januari 2027. Cut over di DEV berlaku <b>24 Desember 2026 pukul 07:00</b>, mengikuti jam yang diusulkan Pak Dhamma.</p>
<p>Shift dan Group yang diharapkan di DEV:</p>
{tab(('Jam transaksi','23 Desember 2026 (jadwal lama)','24 Desember 2026'),[('00:00–07:00','Shift I, Group D','Shift I, Group D (masih jadwal lama)'),('07:00–15:00','Shift II, Group A','Shift II, Group B (jadwal baru)'),('15:00–15:30','Shift II, Group A','<b>Shift III</b>, Group C (jadwal baru)'),('15:30–23:00','Shift III, Group C','Shift III, Group C (jadwal baru)'),('23:00–24:00','Shift III, Group C','<b>Shift I</b>, Group D (jadwal baru)')])}
<p>Mapping yang dibutuhkan sudah kami bantu maintain, yaitu waktu cut over (ZMAP_TYPE), jadwal Group (ZGROUP), dan jam shift baru (ZTMAP_SHIFT). Mohon ZGROUP di DEV tidak diubah dulu selama simulasi, termasuk batas 31 Desember yang kami minta di email sebelumnya.</p>
<p><b>2. Hasil testing awal dari ABAP</b></p>
<p>Kami sudah testing lewat SAP GUI di DEV memakai data lama. Data yang sama ditampilkan dengan beberapa tanggal cut over, dan hasilnya sesuai:</p>
{tab(('T-Code','Data yang diuji','Jadwal lama','Jadwal baru'),[('ZPP_RE','18.12.2026 jam 22:32, GR 5000078029','Label -B','Label IIIB'),('ZPP011','09.12.2026 jam 15:00:50, PO 100000073688','Shift 2','Shift 3'),('ZEPP011','01.12.2026 jam 15:03, PO 100000073665','Shift 2','Shift 3'),('ZPP016N','12.11.2026 jam 23:29 (4 roll)','Shift 3','Shift 1'),('ZEPP016N','07.12.2026 jam 15:07–15:24 (15 roll)','Shift 2','Shift 3'),('ZPP060','09.12.2026, PO 100000073688','4 (kode line)','Group D'),('ZPP060N1','09.12.2026, PO 100000073688','Tampil normal','Tampil normal')])}
<p>Detail dan screenshot ada di file terlampir. Hasil tersebut diambil sebelum mapping simulasi dipasang, jadi data yang sama bisa tampil berbeda jika dibuka lagi sekarang.</p>
<p><b>3. Testing manual dari Functional</b></p>
<p>Mohon bantuannya untuk testing dengan transaksi baru mulai <b>24 Desember 2026 pukul 07:00</b>, terutama transaksi pukul 15:00–15:30 karena di jam itu perbedaannya paling jelas:</p>
{tab(('Proses','T-Code','Yang dicek'),[('Label recycle','ZPP_RE','Shift dan Group di label'),('Laporan Jumbo Roll','ZPP011, ZEPP011','Shift dan Group per roll'),('Rekap slitting','ZPP016N, ZEPP016N','Qty dan Roll per shift'),('Pemakaian bahan baku (GI)','ZPP060, ZPP060N1','Group di ZPP060, data tampil normal di ZPP060N1'),('Kirim ke OLAP dan AGS','ZTPP_RE, ZTPP011, ZTPP060, ZTPP060_AGS','Shift dan Group yang terkirim. Bagian ini belum kami uji')])}
<p>Catatan untuk ZPP_RE: pada jadwal lama, label setelah pukul 15:30 tercetak "-" diikuti Group, contohnya -C. Ini perilaku program lama dan bukan akibat perubahan shift. Setelah cut over, label tercetak III diikuti Group.</p>
<p>Jika ada hasil yang tidak sesuai, mohon kirimkan T-Code, nomor dokumen, jam transaksi, dan screenshot-nya. Tanggal pasti cut over untuk PRD masih menunggu konfirmasi.</p>
<p>Terima kasih.</p>
<p>Best Regards,<br>J. Budi</p>
</div>'''
n=P/'outputs/email/note_dev_cutoff.html'; out=P/'outputs/email/Email_DEV_Siap_Testing_20261223.html'; n.write_text(note)
x=P/'outputs/Perbandingan_Before_After_Cut_Off_DEV.xlsx'
orig=et.call; ARGV=sys.argv[:]
def call(name,a):
    if name=='send_email' and '--lampiran' in ARGV: a={**a,'attachments':[{'filename':x.name,'content':base64.b64encode(x.read_bytes()).decode(),'encoding':'base64','contentType':'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'}]}
    return orig(name,a)
et.call=call
sys_final='--final' in sys.argv
sys.argv=['x','--uid',str(uid),'--mode','reply','--note',str(n),'--out',str(out),'--no-images','--send']+(
 ['--to','sitiaisyah@trst.co.id, rossa.intan@trst.co.id, indah.r@trst.co.id, josua.jm@trst.co.id','--cc','william.fp@trst.co.id, SAP-ABAP@trst.co.id'] if sys_final else ['--to','budi.purwanto@trst.co.id','--subject-prefix','[TES] '])
et.main()
