// Read-only: status aktif/inaktif include ZQMI_COA* di REPOSRC. Usage: node chk_repo_state.mjs <server>
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer(process.argv[2]);
const P = ["REPORT ZTMP_RST.",
"DATA: BEGIN OF W, P TYPE PROGNAME, S TYPE R3STATE, U TYPE UNAME,",
"  D TYPE D, T TYPE T, END OF W, LT LIKE TABLE OF W.",
"SELECT PROGNAME R3STATE UNAM UDAT UTIME FROM REPOSRC INTO TABLE LT",
"  WHERE PROGNAME LIKE 'ZQMI_COA%'.",
"LOOP AT LT INTO W. WRITE: / W-P, W-S, W-U, W-D, W-T. ENDLOOP."];
const r = await call_function({ function_name:'RFC_ABAP_INSTALL_AND_RUN', parameters:{ PROGRAM:P.map(LINE=>({LINE})) }});
console.log((r.result?.WRITES||[]).map(w=>w.ZEILE).join('\n'), r.result?.ERRORMESSAGE||''); process.exit(0);
