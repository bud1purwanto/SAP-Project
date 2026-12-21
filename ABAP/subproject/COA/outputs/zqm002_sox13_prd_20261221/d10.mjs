import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','EBELN','SMBLN'];
await rt('PLMK',['PLNNR','PLNKN','VERWMERKM','KURZTEXT','LOEKZ'],["VERWMERKM LIKE 'PG1S%'"]);
await rt('QPMK',['MKMNR','VERSION','LOEKZ'],["MKMNR LIKE 'PG1S%'"]);
// case A TTA chain SRCCCX 9034212167
await rt('MSEG',F,["AUFNR = '100007268022'"]);
// case B other batches
for (const b of ['9034130884','9034168408','9034168386','9034168339']) { const m=await rt('MSEG',F,[`CHARG = '${b}' AND BWART = '101'`]); if(m[0]) await rt('MSEG',F,[`AUFNR = '${m[0][6]}' AND BWART = '261'`]); }
process.exit(0);
