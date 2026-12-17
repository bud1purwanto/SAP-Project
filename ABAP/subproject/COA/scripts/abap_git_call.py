# Panggil MCP ABAP-Git (git.abap.web.id) via HTTP JSON-RPC dari Linux.
# Token dibaca dari ~/.claude.json (mcpServers.abap-git.headers), tidak dicetak.
# usage: python3 scripts/abap_git_call.py LIST | SCHEMA {"n":[tool]} | <tool> <json args>
import json,sys,urllib.request
d=json.load(open('/home/abap/.claude.json'))['mcpServers']['abap-git']
H={**d['headers'],'Content-Type':'application/json','Accept':'application/json, text/event-stream','User-Agent':'mcp-client/1.0'}
sid=None
def rpc(method,params=None,id=1):
    global sid
    h=dict(H)
    if sid: h['Mcp-Session-Id']=sid
    body={'jsonrpc':'2.0','method':method,'params':params or {}}
    if id is not None: body['id']=id
    r=urllib.request.urlopen(urllib.request.Request(d['url'],json.dumps(body).encode(),h),timeout=120)
    sid=r.headers.get('Mcp-Session-Id') or sid
    t=r.read().decode()
    if not t.strip(): return None
    if t.lstrip().startswith('data:') or 'event:' in t[:20]:
        t=[l[5:] for l in t.splitlines() if l.startswith('data:')][-1]
    return json.loads(t)
rpc('initialize',{'protocolVersion':'2025-03-26','capabilities':{},'clientInfo':{'name':'cli','version':'1'}})
rpc('notifications/initialized',id=None)
tool=sys.argv[1]; a2=sys.argv[2] if len(sys.argv)>2 else '{}'; args=json.load(open(a2[1:])) if a2.startswith('@') else json.loads(a2)
if tool=='LIST':
    print([t['name'] for t in rpc('tools/list')['result']['tools']])
elif tool=='SCHEMA':
    for t in rpc('tools/list')['result']['tools']:
        if t['name'] in args.get('n',[]): print(t['name'], json.dumps(t['inputSchema'])[:600])
else:
    r=rpc('tools/call',{'name':tool,'arguments':args})
    res=r.get('result',r)
    for c in res.get('content',[]) if isinstance(res,dict) else []:
        print(c.get('text',''))
    if 'error' in r: print(r['error'])
