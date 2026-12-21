import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','EBELN','LIFNR','SMBLN'];
const q=await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR','PLNAL','ENSTEHDAT'],["CHARG IN ('0034268962','0034168318')"]);
for (const l of q) { await rt('QAMV',['MERKNR','VERWMERKM','KURZTEXT'],[`PRUEFLOS = '${l[0]}'`]); await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l[0]}'`]); }
await rt('MSEG',F,["CHARG = '0034268962' AND BWART IN ('101','261')"]);
await rt('MSEG',F,["MBLNR = '5006900136'"]);
await rt('MSEG',F,["CHARG = '0034168318'"]);
await rt('MCH1',['MATNR','CHARG','LICHA'],["CHARG IN ('0034168318','0034268962')"]);
process.exit(0);
