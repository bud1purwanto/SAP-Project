import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','SMBLN'];
const c=await rt('MSEG',F,["AUFNR = '100007256724' AND BWART = '261'"]);
const bs=[...new Set(c.map(x=>x[4]).filter(Boolean))];
for (const b of bs.slice(0,3)) { const q=await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR','PLNAL','ENSTEHDAT'],[`CHARG = '${b}'`]);
  for (const l of q) { await rt('QAMV',['MERKNR','VERWMERKM','KURZTEXT'],[`PRUEFLOS = '${l[0]}'`]); await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l[0]}'`]); } }
await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR'],["CHARG = '0034168318'"]);
await rt('AUSP',['OBJEK','ATINN','ATWRT'],["OBJEK = 'x'"],1);
process.exit(0);
