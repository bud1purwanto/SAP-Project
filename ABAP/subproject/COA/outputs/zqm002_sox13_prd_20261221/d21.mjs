import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const atn=(await rt('CABN',['ATINN'],["ATNAM = 'ZZNOMORROLL'"]))[0][0];
for (const pre of ['6 AOC 126 017 %','6 AOC 116 210 %']) {
  const au=await rt('AUSP',['OBJEK','ATWRT'],[`ATINN = '${atn}' AND KLART = '023'`,`AND ATWRT LIKE '${pre}'`]);
  for (const [o,roll] of au) { const m=await rt('MCH1',['MATNR','CHARG'],[`CUOBJ_BM = '${o}'`]);
    for (const [mat,b] of m) { const q=await rt('QALS',['PRUEFLOS','ENSTEHDAT'],[`CHARG = '${b}'`,"AND ART = 'Z04'"]);
      for (const [l,d] of q) { const v=await rt('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${l}'`,"AND VERWMERKM LIKE '%TH00'"]);
        const r=v[0]?await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l}'`,`AND MERKNR = '${v[0][0]}'`]):[];
        console.log('###',roll,mat,b,l,d,v[0]?.[1],r[0]?(+r[0][1]).toFixed(3)+' n'+r[0][2]:'kosong'); } } }
}
process.exit(0);
