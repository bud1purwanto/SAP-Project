import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
await rt('ZMAP_COA',['MATNR','MIC','KUNNR','LOWER_LIMIT','UPPER_LIMIT','SEQ_NO','MAPPING','CPUDT','CPUTM','AEDAT','PSOTM','DELETION'],["MATNR = 'SRAO4I'"]);
await rt('ZMAP_COA',['MATNR','MIC','KUNNR','LOWER_LIMIT','UPPER_LIMIT','DELETION'],["MATNR = 'SRAFDI'"]);
await rt('ZLOG_PRT_COA',['VBELN'],["VBELN = '0085461242'"]).catch(e=>console.log(e.key));
for (const w of ["SAFD%","SAO4%"]) await rt('QPMK',['ZAEHLER','MKMNR','VERSION','TOLERANZUN','TOLERANZOB','STELLEN'],["MKMNR LIKE '"+w+"'"]);
process.exit(0);
