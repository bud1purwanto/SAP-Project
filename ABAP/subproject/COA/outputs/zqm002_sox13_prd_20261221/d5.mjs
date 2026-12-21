import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
import { writeFileSync } from 'node:fs';
for (const fm of ['ZQM_GET_BATCH_JR_BY_SR']) { const r=await call_function({function_name:'RPY_FUNCTIONMODULE_READ_NEW',parameters:{FUNCTIONNAME:fm}});
 const s=(r.result?.NEW_SOURCE||r.result?.SOURCE||[]).map(x=>typeof x==='string'?x:(x.LINE??Object.values(x)[0])); writeFileSync(fm+'.abap',s.join('\n')); console.log(fm,s.length, r.error?JSON.stringify(r.error).slice(0,200):''); }
process.exit(0);
