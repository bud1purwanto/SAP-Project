import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const bs=(await rt('LIPS',['CHARG','WERKS'],["VBELN = '0085461242'","AND MATNR = 'SRAO4I'","AND CHARG <> ' '"])).map(x=>x[0]);
const mv=[]; for (const b of [...bs,'0034061679','0033679641']) mv.push(...await rt('MSEG',['CHARG','MATNR','WERKS','BWART','AUFNR','UMMAT','UMCHA','MBLNR','SHKZG'],["CHARG = '"+b+"'"]));
for (const b of bs.slice(0,3)) await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','AUFNR','WERK'],["CHARG = '"+b+"'"]);
await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','AUFNR','ENSTEHDAT'],["MATNR IN ('SRAO4I','JRAO4I')","AND ENSTEHDAT >= '20261115'"],60);
const c=await rt('MSEG',['MBLNR','BWART','MATNR','CHARG','UMMAT','UMCHA'],["UMMAT = 'SRAO4I'","AND CHARG IN ('0034416608','0034416587','0034416628')"]);
process.exit(0);
