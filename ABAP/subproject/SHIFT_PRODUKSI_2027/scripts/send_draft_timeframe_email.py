"""Kirim Draft_Balasan_Timeframe_Shift_2027.eml. Default: tes ke Baginda saja. --final: ke penerima di draf."""
import base64, importlib.util, json, sys
from email import policy
from email.parser import BytesParser
from pathlib import Path
P=Path(__file__).resolve().parent.parent
v=BytesParser(policy=policy.default).parsebytes((P/'outputs/email/Draft_Balasan_Timeframe_Shift_2027.eml').read_bytes())
a=next(v.iter_attachments()); d=a.get_payload(decode=True)
assert d==(P/'outputs'/a.get_filename()).read_bytes(), 'Excel berubah, bangun ulang draf'
b=v.get_body(('html',)).get_content(); assert 'Calibri' in b and 'Best Regards,<br>J. Budi' in b
final='--final' in sys.argv
to=', '.join(x.addr_spec for x in v['To'].addresses) if final else 'budi.purwanto@trst.co.id'
sp=importlib.util.spec_from_file_location('et',P.parent.parent/'00_RULES/tools/email_thread.py'); et=importlib.util.module_from_spec(sp); sp.loader.exec_module(et)
r=et.text(et.call('send_email',{'to':to,'subject':('' if final else '[TES] ')+str(v['Subject']),'body':b,'html':b,'mailbox':'personal',
 'inReplyTo':str(v['In-Reply-To']),'references':str(v['References']),
 'attachments':[{'filename':a.get_filename(),'content':base64.b64encode(d).decode(),'encoding':'base64','contentType':a.get_content_type()}]}))
print(json.dumps(r,ensure_ascii=False))
