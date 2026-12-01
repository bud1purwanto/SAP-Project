// Cek ZLOG_PRT_COA di DEV (read-only)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const q=async(t,o,f)=>{const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',OPTIONS:o.map(x=>({TEXT:x})),FIELDS:f.map(x=>({FIELDNAME:x}))}});return (r.result?.DATA??[JSON.stringify(r).slice(0,300)]).map(x=>x.WA??x);};
const T="'ZLOG_PRT_COA'";
console.log('DD02L', await q('DD02L',[`TABNAME = ${T}`],['TABNAME','AS4LOCAL','TABCLASS','CONTFLAG','AS4USER','AS4DATE']));
console.log('DD02T', await q('DD02T',[`TABNAME = ${T}`],['DDLANGUAGE','DDTEXT']));
console.log('DD09L', await q('DD09L',[`TABNAME = ${T}`],['AS4LOCAL','TABART','TABKAT','BUFALLOW']));
console.log((await q('DD03L',[`TABNAME = ${T} AND AS4LOCAL = 'A'`],['POSITION','FIELDNAME','KEYFLAG','ROLLNAME','DATATYPE','LENG'])).join('\n'));
console.log('TADIR', await q('TADIR',[`OBJ_NAME = ${T}`],['PGMID','OBJECT','DEVCLASS','AUTHOR','SRCSYSTEM']));
console.log('E071', await q('E071',[`OBJ_NAME = ${T}`],['TRKORR','AS4POS','PGMID','OBJECT','LOCKFLAG']));
console.log('E070', await q('E070',["TRKORR IN ('TRDK924626','TRDK924627')"],['TRKORR','TRFUNCTION','TRSTATUS','STRKORR','AS4USER']));
const c=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'ZLOG_PRT_COA',FIELDS:[{FIELDNAME:'VBELN'}],ROWCOUNT:5}});
console.log('DATA', JSON.stringify(c.result?.DATA ?? c.error ?? c).slice(0,300));
process.exit(0);
