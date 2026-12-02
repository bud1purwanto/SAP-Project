import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('sandbox-new');
const p=['REPORT ZTMP_DEL.',"DELETE REPORT 'ZTMP_COA_PUSHTEST'.","WRITE: / 'DEL', SY-SUBRC.",'COMMIT WORK.'];
const c=await call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:p.map(LINE=>({LINE}))}});
console.log((c.result?.WRITES||[]).map(w=>w.ZEILE).join('\n'));
process.exit(0);
