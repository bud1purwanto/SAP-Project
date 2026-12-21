import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
for (const o of ['A19006233211','100007261446']) {
  await rt('AUFK',['AUFNR','AUART','WERKS','ERDAT'],[`AUFNR = '${o}'`]);
  await rt('AFPO',['AUFNR','MATNR','CHARG','MILL_OC_AUFNR_U'],[`AUFNR = '${o}'`]);
  const g=await rt('MSEG',['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','SMBLN'],[`AUFNR = '${o}'`]);
}
await rt('MCH1',['MATNR','CHARG','LICHA','ZZPRODLINE','ZZNOMORROLL'],["CHARG = '9034168318'"]);
process.exit(0);
