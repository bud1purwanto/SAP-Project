// Read-only: cek apakah source DEV/sandbox sudah berisi patch Width Batch List
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig();
for (const s of ['Development AIX','sandbox-new']) { await serverManager.setActiveServer(s);
 for (const p of ['ZQMI_COA_F01','ZQMI_COA_TOP']) {
  const r = await call_function({ function_name:'RPY_PROGRAM_READ', parameters:{ PROGRAM_NAME:p, WITH_INCLUDELIST:' ' }});
  const src = (r.result?.SOURCE_EXTENDED||[]).map(x=>x.LINE).join('\n');
  console.log(s, p, 'lines', src.split('\n').length, 'GET_BL_WIDTH', (src.match(/GET_BL_WIDTH/g)||[]).length, 'GV_BL_WIDTH', (src.match(/GV_BL_WIDTH/g)||[]).length, 'GET_DO_WIDTH', (src.match(/GET_DO_WIDTH/g)||[]).length);
 }}
process.exit(0);
