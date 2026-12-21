// Read-only PRD: source ZQMI_COA*
import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
for (const p of ['ZQMI_COA','ZQMI_COA_TOP','ZQMI_COA_F01','ZQMI_COA_F02','ZQMI_COA_ALV']) {
  const r = await call_function({ function_name:'RPY_PROGRAM_READ', parameters:{ PROGRAM_NAME:p, WITH_LOWERCASE:'X' }});
  const l = (r.result?.SOURCE_EXTENDED||r.result?.SOURCE||[]).map(x=>typeof x==='string'?x:x.LINE);
  writeFileSync(`src_prd_${p}.abap`, l.join('\n')); console.log(p, l.length, r.error||'');
}
process.exit(0);
