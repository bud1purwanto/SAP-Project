import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [srv, prog='ZQMI_COA_ALV', pat='LV_ZLOT'] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer(srv);
const p=['REPORT ZTMP_CNT.','TYPES TL(255). DATA: LT TYPE TABLE OF TL, LV TYPE I, LS TYPE TL.',
`READ REPORT '${prog}' INTO LT.`,'LV = LINES( LT ).',"WRITE: / 'ACTIVE', LV.",
`LOOP AT LT INTO LS WHERE TABLE_LINE CS '${pat}'.`,"WRITE: / 'HIT', LS(60).",'EXIT.','ENDLOOP.'];
const c=await call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:p.map(LINE=>({LINE}))}});
console.log((c.result?.WRITES||[]).map(w=>w.ZEILE).join('\n'), c.result?.ERRORMESSAGE||'');
process.exit(0);
