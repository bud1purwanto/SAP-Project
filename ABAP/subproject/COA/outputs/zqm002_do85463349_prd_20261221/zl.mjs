import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'ZMAP_COA',DELIMITER:'|',FIELDS:['MIC','LOWER_LIMIT','UPPER_LIMIT','UOM','METHOD'].map(x=>({FIELDNAME:x})),OPTIONS:[{TEXT:"MATNR = 'SRAPHI'"}]}});
(r.result?.DATA||[]).forEach(x=>console.log(x.WA)); process.exit(0);
