import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','SMBLN'];
const m=await rt('MSEG',F,["CHARG = '0034212167' AND BWART = '101'"]);
const a=await rt('AFPO',['AUFNR','MATNR','MILL_OC_AUFNR_U'],[`MILL_OC_AUFNR_U = '${m[0][6]}'`]);
const c=await rt('MSEG',F,[`AUFNR = '${(a[0]||[m[0][6]])[0]}' AND BWART = '261'`]);
const jb=[...new Set(c.map(x=>x[4]).filter(Boolean))];
for (const b of jb.slice(0,2)) { const q=await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR','PLNAL'],[`CHARG = '${b}'`]);
 for (const l of q) { await rt('QAMV',['MERKNR','VERWMERKM','KURZTEXT'],[`PRUEFLOS = '${l[0]}'`]); await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l[0]}'`]); } }
for (const o of ["SRCCCX%9034212167","SRCBZX%9034168318"]) { const i=await rt('INOB',['CUOBJ','OBJEK'],["KLART = '023'","AND OBTAB = 'MCH1'",`AND OBJEK LIKE '${o}'`]); if(i[0]) await rt('AUSP',['ATINN','ATWRT'],[`OBJEK = '${i[0][0]}'`,"AND KLART = '023'"]); }
process.exit(0);
