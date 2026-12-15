#!/usr/bin/env python3
"""Susun email reply/forward lengkap dengan riwayat thread, lalu (opsional) kirim.

Kenapa: forward_email/reply_email gateway membuang riwayat (param html) atau
menempel riwayat jadi satu paragraf tanpa baris/font (param body).
Lihat 00_RULES/05_Cara_Menjawab_dan_Gaya.md §6.

Pakai:
  # 1) cari uid email kasus asal (read_email "uid:<n>", cocokkan tanggal/pengirim)
  # 2) tulis pengantar HTML (div Calibri + tabel + "Best Regards,<br>J. Budi")
  python3 email_thread.py --uid 100628 --mode fwd --note pengantar.html --out hasil.html
  python3 email_thread.py --uid 100628 --mode fwd --note pengantar.html --out hasil.html \
      --send --to budi.purwanto@trst.co.id --subject-prefix "[TES] "        # tes dulu
  python3 email_thread.py ... --send --to william.fp@trst.co.id --cc "a@x, b@y"  # final
Kredensial gateway dibaca dari ~/.hermes/config.yaml (MCP Email), tidak dicetak.
"""
import argparse, base64, html, json, re, sys, time, urllib.request, urllib.error
from datetime import datetime, timedelta
import yaml

CFG = yaml.safe_load(open('/home/abap/.hermes/config.yaml'))['mcp_servers']['MCP Email']
HDR = {'Content-Type': 'application/json', 'Accept': 'application/json, text/event-stream', **CFG['headers']}
F = 'font-family: Calibri, sans-serif; font-size: 11pt; color: #000000;'

def _post(method, params, sid=None, i=1):
    h = dict(HDR)
    if sid: h['mcp-session-id'] = sid
    req = urllib.request.Request(CFG['url'], json.dumps({"jsonrpc": "2.0", "id": i, "method": method, "params": params}).encode(), h)
    for _ in range(6):
        try:
            r = urllib.request.urlopen(req, timeout=180)
            return r.headers.get('mcp-session-id'), r.read().decode()
        except urllib.error.HTTPError as e:
            if e.code != 429: raise
            time.sleep(20)
    raise SystemExit('gateway 429 terus')

def call(name, args):
    sid, _ = _post('initialize', {"protocolVersion": "2025-03-26", "capabilities": {}, "clientInfo": {"name": "email_thread", "version": "1"}})
    try: _post('notifications/initialized', {}, sid)
    except Exception: pass
    _, out = _post('tools/call', {"name": name, "arguments": args}, sid, 2)
    return json.loads(out)['result']['content']

def text(content):
    t = content[0]['text']
    try: return json.loads(t)
    except Exception: raise SystemExit(t[:300])

def format_subject(subject, mode, prefix=''):
    if mode == 'fwd':
        subject = re.sub(r'^(?:fwd?\s*:\s*)+', '', subject, flags=re.IGNORECASE)
    elif not subject.upper().startswith('RE:'):
        subject = 'RE: ' + subject
    return prefix + subject

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--uid', required=True); ap.add_argument('--mode', choices=['fwd', 'reply'], required=True)
    ap.add_argument('--note', required=True); ap.add_argument('--out', required=True)
    ap.add_argument('--send', action='store_true'); ap.add_argument('--to'); ap.add_argument('--cc')
    ap.add_argument('--subject-prefix', default=''); ap.add_argument('--no-images', action='store_true')
    a = ap.parse_args()

    j = text(call('read_email', {"messageId": f"uid:{a.uid}"}))
    print('Email asal:', j['date'], '|', j['from'], '|', j['subject'], '|', j['messageId'], file=sys.stderr)
    body = j['body']

    imgs = {}
    if not a.no_images:
        for att in j.get('attachments', []):
            if att.get('isInline') and att.get('contentType', '').startswith('image/'):
                for c in call('get_email_image', {"messageId": f"uid:{a.uid}", "filename": att['filename']}):
                    if c['type'] == 'image': imgs[att['filename']] = (c['mimeType'], c['data'])
                time.sleep(2)

    def img(m):
        fn = m.group(1)
        if fn not in imgs: return ''
        mt, b = imgs[fn]
        return f'<img src="data:{mt};base64,{b}" style="max-width:900px;">'

    out = []
    for i, l in enumerate(body.split('\n')):
        e = html.escape(l)
        e = re.sub(r'\[cid:([^\]@]+)@[^\]]*\]', img, e)
        e = re.sub(r'(https?://[^\s&]+)', r'<a href="\1">\1</a>', e)
        if l.startswith('From: ') and i > 0:
            out.append('<hr style="border:0;border-top:1px solid #E1E1E1;">')
        if re.match(r'^(From|Sent|To|Cc|Subject): ', l):
            k, v = e.split(': ', 1); e = f'<b>{k}:</b> {v}'
        out.append(e + '<br>')

    sent = datetime.strptime(j['date'][:19], '%Y-%m-%dT%H:%M:%S') + timedelta(hours=7)  # WIB
    clean = lambda s: html.escape((s or '').replace('"', ''))
    hdr = ('<hr style="border:0;border-top:1px solid #E1E1E1;">'
           f'<b>From:</b> {clean(j["from"])}<br>'
           f'<b>Sent:</b> {sent.strftime("%A, %d %B %Y %H:%M")}<br>'
           f'<b>To:</b> {clean(j.get("to"))}<br>'
           + (f'<b>Cc:</b> {clean(j.get("cc"))}<br>' if j.get('cc') else '') +
           f'<b>Subject:</b> {clean(j["subject"])}<br><br>')

    note = open(a.note).read().rstrip()
    assert 'font-family: Calibri' in note and 'Best Regards,<br>J. Budi' in note, 'pengantar belum sesuai format 05'
    assert note.endswith('</div>'), 'pengantar harus diakhiri </div> pembungkus Calibri'
    full = note[:-6] + '\n' + hdr + f'<div style="{F}">' + '\n'.join(out) + '</div>\n</div>'
    open(a.out, 'w').write(full)
    print('HTML:', a.out, len(full), 'byte,', len(imgs), 'gambar', file=sys.stderr)

    if a.send:
        if not a.to: raise SystemExit('--to wajib saat --send')
        subj = format_subject(j['subject'], a.mode, a.subject_prefix)
        refs = ' '.join([*(j.get('references') or []), j['messageId']])
        args = {"to": a.to, "subject": subj, "body": full, "html": full, "inReplyTo": j['messageId'], "references": refs}
        if a.cc: args['cc'] = a.cc
        r = text(call('send_email', args))
        print(json.dumps(r, ensure_ascii=False))

if __name__ == '__main__':
    main()
