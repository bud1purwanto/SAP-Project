import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('sandbox-new');
const p=['REPORT ZTMP_INSP.','TYPES TL(255). DATA: LT TYPE TABLE OF TL, LV TYPE I, LS TYPE TL.',
"READ REPORT 'ZQMI_COA_ALV' INTO LT.","LV = LINES( LT ). WRITE: / 'BEFORE', LV.",
"APPEND '* ZZPROBE2' TO LT.","INSERT REPORT 'ZQMI_COA_ALV' FROM LT.","WRITE: / 'INS', SY-SUBRC.",
"CLEAR LT. READ REPORT 'ZQMI_COA_ALV' INTO LT.","LV = LINES( LT ). WRITE: / 'AFTER-SAME', LV.",
"ROLLBACK WORK.","CLEAR LT. READ REPORT 'ZQMI_COA_ALV' INTO LT.","LV = LINES( LT ). WRITE: / 'AFTER-ROLLBACK(test only)', LV."];
const c=await call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:p.map(LINE=>({LINE}))}});
console.log((c.result?.WRITES||[]).map(w=>w.ZEILE).join('\n'), c.result?.ERRORMESSAGE||'');
process.exit(0);
