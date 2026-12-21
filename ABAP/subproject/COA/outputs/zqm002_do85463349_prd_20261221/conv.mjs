// Read-only PRD: pola MIC vs material per mapping
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'ZMAP_COA',DELIMITER:'|',FIELDS:['MATNR','MIC','MAPPING','DELETION'].map(x=>({FIELDNAME:x})),OPTIONS:[]}});
const rows=(r.result?.DATA||[]).map(x=>x.WA.split('|').map(s=>s.trim())).filter(x=>!x[3]);
const st={};
for (const [m,mic,map] of rows){ const k=map||'(kosong)'; st[k]??={n:0,len8:0,same:0,diff:0,ex:{}};
  const s=st[k]; s.n++; if(mic.length===8){s.len8++; if(mic.slice(1,4)===m.slice(2,5)) s.same++; else {s.diff++; const e=`${m}:${mic}`; if(Object.keys(s.ex).length<12) s.ex[e]=1;}}}
for (const [k,v] of Object.entries(st)) console.log(k, JSON.stringify({n:v.n,len8:v.len8,same:v.same,diff:v.diff}), Object.keys(v.ex).join(' '));
process.exit(0);
