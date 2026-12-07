// Cek objek ZQMF_COA* di transport DEV (read-only)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const q=async(t,o,f)=>{const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',OPTIONS:o.map(x=>({TEXT:x})),FIELDS:f.map(x=>({FIELDNAME:x}))}});return (r.result?.DATA??[JSON.stringify(r).slice(0,300)]).map(x=>x.WA??x);};
const e071 = await q('E071',["OBJ_NAME LIKE 'ZQMF_COA%'"],['TRKORR','AS4POS','PGMID','OBJECT','OBJ_NAME','LOCKFLAG']);
console.log('E071\n'+e071.join('\n'));
const trs=[...new Set(e071.map(r=>r.split('|')[0].trim()))];
for (const t of trs) console.log('E070', await q('E070',[`TRKORR = '${t}'`],['TRKORR','TRFUNCTION','TRSTATUS','STRKORR','AS4USER','AS4DATE','AS4TIME']));
console.log('STXFADM', await q('STXFADM',["FORMNAME LIKE 'ZQMF_COA%'"],['FORMNAME','FORMTYPE','DEVCLASS','LASTUSER','LASTDATE','LASTTIME']));
console.log('E070 hari ini', (await q('E070',["AS4DATE = '20261207'"],['TRKORR','TRFUNCTION','TRSTATUS','STRKORR','AS4USER','AS4TIME'])).join('\n'));
process.exit(0);
