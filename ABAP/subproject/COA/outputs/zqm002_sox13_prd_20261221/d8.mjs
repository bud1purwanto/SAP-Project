import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','SMBLN'];
await rt('AFPO',['AUFNR','MATNR','ABLAD','MILL_OC_AUFNR_U'],["AUFNR = '100007254874'"]);
const c=await rt('MSEG',F,["AUFNR = '100007254874' AND BWART = '261'"]);
const bs=[...new Set(c.map(x=>x[4]))];
for (const b of bs.slice(0,4)) { await rt('MCH1',['MATNR','CHARG','LICHA'],[`CHARG = '${b}'`]); await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR'],[`CHARG = '${b}'`]); await rt('MSEG',F,[`CHARG = '${b}' AND BWART = '101'`]); }
// Case B: SRSEKI TTA order
await rt('MSEG',F,["AUFNR = 'E26001404019'"]);
await rt('AFPO',['AUFNR','MATNR','MILL_OC_AUFNR_U'],["MILL_OC_AUFNR_U = 'E26001404019'"]);
process.exit(0);
