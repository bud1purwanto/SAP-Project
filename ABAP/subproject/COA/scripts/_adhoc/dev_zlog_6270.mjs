import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const f=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'ZLOG_COA',DELIMITER:'|',NO_DATA:'X'}});
const flds=(f.result?.FIELDS||[]).map(x=>x.FIELDNAME); console.log(flds.join(','));
for (const lot of ['x']) {
 const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'ZLOG_COA',DELIMITER:'|',OPTIONS:[{TEXT:`VBELN IN ('0085006234','0085006270')`}],FIELDS:flds.slice(0,10).map(x=>({FIELDNAME:x}))}});
 console.log(lot, (r.result?.DATA||[JSON.stringify(r).slice(0,200)]).map(x=>x.WA??x).join('\n'));
}
process.exit(0);
