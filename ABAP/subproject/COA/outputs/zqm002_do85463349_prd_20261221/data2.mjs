// Read-only PRD
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const lk = await rt('LIKP',['KUNNR','WADAT_IST'],["VBELN = '0085463349'"]);
await rt('ZMAP_COA',['KUNNR','MIC','MAPPING','SEQ_NO','DELETION'],["MATNR = 'SRAPHI'"]);
for (const b of ['0034278082','0034278083','0034278084']) {
  await rt('ZBATCHISTORY',['CHARG','NCHARG','BUDAT'],[`NCHARG = '${b}' OR CHARG = '${b}'`]);
  await rt('MCH1',['MATNR','CHARG','LICHA','ERSDA'],[`CHARG = '${b}'`]);
  const m = await rt('MSEG',['MBLNR','BWART','MATNR','CHARG','AUFNR'],[`CHARG = '${b}' AND BWART = '101'`]);
  for (const a of [...new Set(m.map(x=>x[4]).filter(Boolean))]) await rt('MSEG',['BWART','MATNR','CHARG','AUFNR'],[`AUFNR = '${a}' AND BWART = '261'`]);
}
await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','PLNNR'],["MATNR = 'JRAPHI' AND ART = 'Z02'"],3);
await rt('MAPL',['MATNR','WERKS','PLNNR','PLNAL'],["MATNR IN ('SRAPHI','JRAPHI','JRATBI','SRATBI')"]);
process.exit(0);
