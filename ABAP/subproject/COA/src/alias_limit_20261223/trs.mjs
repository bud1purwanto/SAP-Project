import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('dev');
const q=async(t,f,w)=>{const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',FIELDS:f.map(FIELDNAME=>({FIELDNAME})),OPTIONS:w.map(TEXT=>({TEXT}))}});console.log(t,(r.result?.DATA||[]).map(x=>x.WA).join('\n')||JSON.stringify(r).slice(0,300));};
await q('E070',['TRKORR','TRFUNCTION','TRSTATUS','STRKORR','AS4USER'],["TRKORR = 'TRDK925146' OR STRKORR = 'TRDK925146'"]);await q('E07T',['TRKORR','AS4TEXT'],["TRKORR >= 'TRDK925145' AND TRKORR <= 'TRDK925146'"]);
process.exit(0);
