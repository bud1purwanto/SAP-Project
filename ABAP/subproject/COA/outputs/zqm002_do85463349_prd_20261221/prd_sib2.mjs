import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
for (const l of ['050001569098']) { for (const [t,f] of [['QALS',['ERSTELLER','ENSTEHDAT','PLNAL','LOSMENGE']],['QAMV',['MERKNR','VERWMERKM']],['QAMR',['MERKNR','MITTELWERT','ANZWERTG']]]) {
 const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:[{TEXT:`PRUEFLOS = '${l}'`}]}});
 console.log(t,(r.result?.DATA||[]).map(x=>x.WA.replace(/\s+/g,' ')).join(' ; ')); } }
process.exit(0);
