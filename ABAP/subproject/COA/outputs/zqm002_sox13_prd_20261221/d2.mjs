import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const dd=await rt('DD03L',['FIELDNAME','POSITION','LENG'],["TABNAME = 'ZMAP_COA' AND AS4LOCAL = 'A'"]);
const f=dd.map(x=>x[0]).filter(x=>x!=='MANDT'&&!x.startsWith('.'));
await rt('ZMAP_COA',f.slice(0,12),["MATNR IN ('SRG1SI','SRCBZX')"]);
await rt('T001W',['WERKS','NAME1'],["WERKS IN ('1000','2000')"]);
await rt('MSEG',['MBLNR','ZEILE','BWART','MATNR','AUFNR','WERKS','CHARG','EBELN','LIFNR','SMBLN'],["CHARG = '0034248787'"]);
await rt('MSEG',['MBLNR','ZEILE','BWART','MATNR','AUFNR','WERKS','CHARG','SMBLN'],["CHARG = '9034168318'"]);
await rt('MCH1',['MATNR','CHARG','LICHA'],["CHARG = '0033615104'"]);
process.exit(0);
