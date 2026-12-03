// Cek objek inaktif ZQMI_COA* di DEV (baca saja)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const r = await call_function({ function_name:'RFC_READ_TABLE', parameters:{ QUERY_TABLE:'DWINACTIV', DELIMITER:'|',
  FIELDS:[{FIELDNAME:'OBJECT'},{FIELDNAME:'OBJ_NAME'},{FIELDNAME:'UNAME'}], OPTIONS:[{TEXT:"OBJ_NAME LIKE 'ZQMI_COA%'"}] }});
console.log('inaktif:', (r.result?.DATA||[]).length, (r.result?.DATA||[]).map(d=>d.WA).join(' ; '));
process.exit(0);
