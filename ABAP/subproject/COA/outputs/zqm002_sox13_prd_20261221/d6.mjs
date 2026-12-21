import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','SMBLN'];
for (const o of ['A19006233211','100007261446']) {
  const a=await rt('AFPO',['AUFNR','MATNR','ABLAD','MILL_OC_AUFNR_U'],[`MILL_OC_AUFNR_U = '${o}'`]);
  for (const x of a) await rt('MSEG',F,[`AUFNR = '${x[0]}' AND BWART = '261'`]);
}
// case B: change grade component SRCBZO 0034204546
await rt('MSEG',F,["CHARG = '0034204546' AND BWART IN ('101','261')"]);
await rt('MCH1',['MATNR','CHARG','LICHA'],["CHARG = '0034204546'"]);
await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR'],["CHARG IN ('0034204546','9034168318')"]);
process.exit(0);
