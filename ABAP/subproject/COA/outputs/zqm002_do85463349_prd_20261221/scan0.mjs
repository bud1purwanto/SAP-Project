import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
for (const v of ['0085455000','0085458000','0085460000','0085462000','0085463900']) {
 const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'LIKP',DELIMITER:'|',ROWCOUNT:1,FIELDS:['VBELN','ERDAT','WADAT_IST'].map(x=>({FIELDNAME:x})),OPTIONS:[{TEXT:`VBELN >= '${v}' AND VBELN LIKE '0085%'`}]}});
 console.log(v, r.result?.DATA?.[0]?.WA, r.error?'ERR':''); }
process.exit(0);
