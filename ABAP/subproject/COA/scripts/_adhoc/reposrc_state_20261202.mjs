import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer(process.argv[2]);
const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'TRDIR',DELIMITER:'|',OPTIONS:[{TEXT:"NAME = 'ZQMI_COA_ALV'"}],FIELDS:['NAME','UNAM','UDAT','SDATE'].map(f=>({FIELDNAME:f}))}});
(r.result?.DATA??[]).forEach(d=>console.log(d.WA)); if(!r.result) console.log(JSON.stringify(r).slice(0,300));
const l=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'DWINACTIV',DELIMITER:'|',OPTIONS:[{TEXT:"OBJ_NAME = 'ZQMI_COA_ALV'"}],FIELDS:['OBJECT','OBJ_NAME','UNAME'].map(f=>({FIELDNAME:f}))}});
console.log('inactive:',(l.result?.DATA??[]).map(d=>d.WA));
process.exit(0);
