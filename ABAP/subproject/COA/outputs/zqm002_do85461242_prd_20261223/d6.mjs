import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const L=(await rt('LIPS',['MATNR','CHARG'],["VBELN = '0085461242'","AND MATNR IN ('SRAO4I','SRAFDI')","AND CHARG <> ' '"]));
const out=[];
const cab=await rt('CABN',['ATINN','ATNAM'],["ATNAM LIKE 'ZZ%ROLL%' OR ATNAM LIKE 'ZZNO%'"]);
for (const [m,b] of L){ const i=await rt('INOB',['CUOBJ'],["KLART = '023'","AND OBTAB = 'MCH1'",`AND OBJEK LIKE '${m}%${b}'`]);
 const a=i[0]?await rt('AUSP',['ATINN','ATWRT'],[`OBJEK = '${i[0][0]}'`,"AND KLART = '023'"]):[];
 out.push([m,b,a.filter(x=>x[1]).map(x=>x[0].slice(-4)+'='+x[1]).join(' ; ')]); }
console.log('###'); out.forEach(x=>console.log(x.join(' ')));
process.exit(0);
