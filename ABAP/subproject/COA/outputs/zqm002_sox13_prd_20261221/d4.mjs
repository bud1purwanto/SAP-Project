import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
await rt('TFDIR',['FUNCNAME','FMODE'],["FUNCNAME IN ('ZQM_GET_BATCH_JR_BY_SR','ZQM_GET_BATCH_SR_BY_JR')"]);
for (const b of ['0034248787','0033615104','9034168318','9034130884']) { const r=await call_function({function_name:'ZQM_GET_BATCH_JR_BY_SR',parameters:{CHARG_S:b}}); console.log('JRbySR',b,JSON.stringify(r.result||r.error).slice(0,300)); }
await rt('AUSP',['OBJEK','ATINN','ATWRT'],["OBJEK = 'x'"],1);
process.exit(0);
