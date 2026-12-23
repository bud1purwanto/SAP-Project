// Read-only: ambil source aktif. args: <server> <outdir> <suffix> prog...
import fs from 'fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [srv,dir,suf,...ps]=process.argv.slice(2);
await serverManager.loadConfig(); const t=await serverManager.setActiveServer(srv); if(!t.server?.name) throw Error('target');
console.log(srv,t.server?.host||t.server?.ashost||'');
try{ for(const p of ps){ const r=await call_function({function_name:'RPY_PROGRAM_READ',parameters:{PROGRAM_NAME:p,WITH_LOWERCASE:'X',WITH_INCLUDELIST:''}});
 const s=(r.result?.SOURCE_EXTENDED||[]).map(x=>x.LINE.replace(/\s+$/,"")); fs.writeFileSync(`${dir}/${p}_${suf}.abap`,s.join('\n')+'\n'); console.log(p,s.length,r.error||'');} }
finally{ await serverManager.setActiveServer('sandbox-new'); } process.exit(0);
