"""Info ke Functional PP: program shift sudah di DEV + maintain ZGROUP. Balas email William 22 Des 16:12 (GLPI 20705). Default [TES] ke Baginda; --final ke penerima."""
import json, re, subprocess, sys
from pathlib import Path
P=Path(__file__).resolve().parent.parent; T=P.parent.parent/'00_RULES/tools'; sys.path.insert(0,str(T))
import email_thread as et
MID='<7FB5AF35FDB04A4CA5736C714A2E5843153D7A66FE@mail.triasmail.co.id>'
uid=None
for u in range(101239,101219,-1):
    try: d=json.loads(et.call('read_email',{'messageId':f'uid:{u}'})[0]['text'])
    except ValueError: continue
    if d.get('messageId')==MID: uid=u; break
assert uid,'email William tidak ketemu'
F='font-family: Calibri, sans-serif; font-size: 11pt;'; B='border: 1px solid #000; padding: 4px; vertical-align: top; '+F
def tab(h,rows): return (f'<table style="border-collapse: collapse; {F}"><tr>'+''.join(f'<th style="{B} background: #D9E1F2; text-align: left;">{x}</th>' for x in h)+'</tr>'+''.join('<tr>'+''.join(f'<td style="{B}">{c}</td>' for c in r)+'</tr>' for r in rows)+'</table>')
note=f'''<div style="{F} color: #000000; line-height: 1.4;">
<p>Dear Aisyah, Rossa, Indah, dan Josua,</p>
<p>Program shift produksi Januari 2027 sudah terpasang di <b>DEV client 130</b>. Sebelum mulai testing, mohon bantuannya untuk maintain tabel <b>ZGROUP</b> di DEV, karena jadwal Group tahun 2027 belum ada.</p>
<p>Mulai 1 Januari 2027, setiap tanggal diisi 4 baris, minimal untuk tanggal yang akan diuji:</p>
{tab(('Jam Masuk','Jam Keluar','Shift','Group'),[('00:00:00','07:00:00','I','Sesuai jadwal'),('07:00:00','15:00:00','II','Sesuai jadwal'),('15:00:00','23:00:00','III','Sesuai jadwal'),('23:00:00','00:00:00','I (berlanjut ke hari berikutnya)','Sesuai jadwal')])}
<p>Untuk tanggal 31 Desember 2026, mohon batas Shift II dan III di ZGROUP diubah dari 15:00 menjadi <b>15:30</b>, karena siang itu masih memakai jadwal lama.</p>
<p>Shift I dibagi menjadi dua baris karena melewati tengah malam. Tabel mapping jam shift (<b>ZTMAP_SHIFT</b>) akan kami isi dari sisi ABAP.</p>
<p>T-Code yang berubah:</p>
{tab(('T-Code','Yang dicek'),[('ZPP_RE','Shift dan Group di label'),('ZPP011, ZEPP011, ZTPP011','Shift dan Group di laporan Jumbo Roll'),('ZPP016N, ZEPP016N','Qty dan Roll per shift di rekap slitting'),('ZPP060, ZPP060N1, ZTPP060, ZTPP060_AGS, ZTPP_RE','Group')])}
<p>Waktu cut off masih menunggu konfirmasi. Untuk sementara program memakai 31 Desember 2026 pukul 23:00, dan data sebelum waktu itu tetap mengikuti jadwal lama.</p>
<p>Mohon kabari jika ZGROUP sudah diisi. Terima kasih.</p>
<p>Best Regards,<br>J. Budi</p>
</div>'''
n=P/'outputs/email/note_dev_maintain.html'; n.write_text(note); out=P/'outputs/email/Email_DEV_Maintain_ZGROUP_20261222.html'
a=['python3',str(T/'email_thread.py'),'--uid',str(uid),'--mode','reply','--note',str(n),'--out',str(out),'--no-images','--send']
a+=['--to','sitiaisyah@trst.co.id, rossa.intan@trst.co.id, indah.r@trst.co.id, josua.jm@trst.co.id','--cc','william.fp@trst.co.id, SAP-ABAP@trst.co.id'] if '--final' in sys.argv else ['--to','budi.purwanto@trst.co.id','--subject-prefix','[TES] ']
r=subprocess.run(a,text=True,capture_output=True); n.unlink(); print(r.stderr,r.stdout); sys.exit(r.returncode)
