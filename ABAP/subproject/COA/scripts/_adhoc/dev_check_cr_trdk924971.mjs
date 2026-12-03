// Cek CR TRDK924971 (fix ZQM003 New Value) di DEV, baca saja (3 Des 2026)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
async function rt(tab, fields, where) {
  const r = await call_function({ function_name:'RFC_READ_TABLE', parameters:{ QUERY_TABLE:tab, DELIMITER:'|',
    FIELDS: fields.map(f=>({FIELDNAME:f})), OPTIONS: where.map(t=>({TEXT:t})) }});
  const rows = (r.result?.DATA||[]).map(d=>d.WA.split('|').map(s=>s.trim()));
  console.log(`== ${tab} ${where.join(' ')}`); rows.forEach(x=>console.log(x.join(' | ')));
  if (r.error || r.result?.ERROR) console.log(r.error||r.result.ERROR);
  return rows;
}
await rt('E070',['TRKORR','TRFUNCTION','TRSTATUS','AS4USER','AS4DATE','AS4TIME','STRKORR'],["TRKORR LIKE 'TRDK92497%' OR STRKORR LIKE 'TRDK92497%'"]);
await rt('E07T',['TRKORR','AS4TEXT'],["TRKORR LIKE 'TRDK92497%'"]);
await rt('E071',['TRKORR','AS4POS','PGMID','OBJECT','OBJ_NAME','LOCKFLAG'],["TRKORR LIKE 'TRDK92497%'"]);
await rt('E071',['TRKORR','AS4POS','PGMID','OBJECT','OBJ_NAME'],["OBJ_NAME = 'ZQMI_COA_ALV'"]);
await rt('TLOCK',['OBJECT','LOCKKEY','TRKORR'],["LOCKKEY LIKE '%ZQMI_COA_ALV%'"]);
process.exit(0);
