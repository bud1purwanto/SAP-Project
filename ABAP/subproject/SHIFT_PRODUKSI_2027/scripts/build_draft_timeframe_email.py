"""Draf balasan email Alfa 18 Des (timeframe, PIC, progres) + Excel. Tidak mengirim email."""
import importlib.util, json, sys
from email.message import EmailMessage
from email import policy
from email.parser import BytesParser
from pathlib import Path
ARGV=sys.argv[:]
P=Path(__file__).resolve().parent.parent; O=P/'outputs/email'
F='font-family: Calibri, sans-serif; font-size: 11pt;'
td=lambda v,h=False:f'<{"th" if h else "td"} style="border: 1px solid #000; padding: 4px; {F}{" background-color: #D9E1F2; text-align: left;" if h else ""}">{v}</{"th" if h else "td"}>'
rows=[('Analisa dampak SAP dan Non-SAP','14–18 Des','Budi (SAP), Rasyid (Non-SAP)','Selesai'),
('Development dan testing di sandbox','15–16 Des','Budi','Selesai, 11 program'),
('Pembuatan Change Request','22–23 Des','William','Belum'),
('Pemindahan program ke DEV','22–23 Des','Budi','Belum'),
('Testing DEV','23–24 Des','Budi, Aisyah, Rossa, Josua, Indah','Belum'),
('Penyesuaian OEE dan OLAP','22–29 Des','Rasyid','Menunggu info'),
('Transport dan testing QA, termasuk pengiriman data SAP ke OLAP','28–29 Des','Basis, Budi, Aisyah, Rossa, Josua, Indah, Rasyid','Belum'),
('Persetujuan go live','30 Des','Alfa','Belum'),
('Transport ke PRD','30 Des','Basis, Budi','Belum'),
('Testing PRD dan pengisian jadwal Group 2027','30–31 Des','Aisyah, Rossa, Josua, Indah, Budi','Belum')]
tab='<table style="border-collapse: collapse; '+F+'"><tr>'+''.join(td(x,1) for x in('Kegiatan','Target','PIC','Progres'))+'</tr>'+''.join('<tr>'+''.join(td(c) for c in r)+'</tr>' for r in rows)+'</table>'
note=f'''<div style="font-family: Calibri, sans-serif; font-size: 11pt; color: #000000; line-height: 1.4;">
<p>Dear Mbak Alfa dan Tim,</p>
<p>Berikut timeframe, PIC, dan progres perubahan shift produksi per 22 Desember 2026. Tanggal target dan PIC masih usulan, jadi mohon dikoreksi jika ada yang tidak sesuai.</p>
{tab}
<p>Di sisi SAP, 11 program sudah selesai disesuaikan dan perhitungan Shift dan Group sudah diuji di sandbox. Pengiriman data dari SAP ke OLAP belum diuji dan direncanakan di QA tanggal 28–29 Desember.</p>
<p>Detail per T-code ada di file terlampir.</p>
<p>Best Regards,<br>J. Budi</p>
</div>'''
nf=O/'draft_timeframe_note.html'; nf.write_text(note)
sp=importlib.util.spec_from_file_location('et',P.parent.parent/'00_RULES/tools/email_thread.py'); et=importlib.util.module_from_spec(sp); sp.loader.exec_module(et)
MID='<PSAPR04MB4342358E3FB41F122AF3250ED15C2@PSAPR04MB4342.apcprd04.prod.outlook.com>'
orig=et.call; got={}
def call(n,a):
    if str(a.get('messageId','')).startswith('uid:'): a={**a,'messageId':'uid:101083'}
    r=orig(n,a)
    if n=='read_email': got.update(json.loads(r[0]['text']))
    return r
et.call=call
html_=O/'Draft_Balasan_Timeframe_Shift_2027.html'
sys.argv=['x','--uid','0','--mode','reply','--note',str(nf),'--out',str(html_),'--no-images']; et.main(); nf.unlink()
assert got['messageId']==MID and got['date'].startswith('2026-12-18T07:06') and 'Alfa' in got['from'],got['date']
subj='RE: Konfirmasi Perubahan Jam Shift Produksi dan Waktu Cut Off'
TO='alfa.nfi@trias-sentosa.com, SAP-PP@trst.co.id, SAP-ABAP@trst.co.id, rasyid.febriansah@trst.co.id, taufiq.hidayatullah@trias-sentosa.com'
m=EmailMessage(policy=policy.SMTP); m['From']='budi.purwanto@trst.co.id'; m['To']=TO; m['Subject']=subj; m['X-Unsent']='1'
m['In-Reply-To']=MID; m['References']=' '.join([*got['references'],MID])
m.set_content('Lihat versi HTML.'); m.add_alternative(html_.read_text(),subtype='html')
x=P/'outputs/Timeframe_PIC_Progres_Shift_Produksi_Jan2027.xlsx'
m.add_attachment(x.read_bytes(),maintype='application',subtype='vnd.openxmlformats-officedocument.spreadsheetml.sheet',filename=x.name)
e=O/'Draft_Balasan_Timeframe_Shift_2027.eml'; e.write_bytes(m.as_bytes())
v=BytesParser(policy=policy.default).parsebytes(e.read_bytes()); at=list(v.iter_attachments())
assert at[0].get_payload(decode=True)==x.read_bytes() and len(v['To'].addresses)==5
b=v.get_body(('html',)).get_content(); print('riwayat Dhamma:', 'prefer ke 1 Januari 2027' in b,'| lampiran',at[0].get_filename(),len(x.read_bytes()))
if '--draft' in ARGV:
    print(json.dumps(et.text(orig('create_draft_email',{'to':TO,'subject':subj,'body':b,'mailbox':'personal'})),ensure_ascii=False)[:400])
