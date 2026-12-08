// Read-only: CR/task DEV sejak tanggal tertentu + isi objeknya
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [since = '20261201'] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const read = async (t, f, w = [], rows = 0) => ((await call_function({ function_name: 'RFC_READ_TABLE', parameters: {
  QUERY_TABLE: t, DELIMITER: '|', ROWCOUNT: rows, FIELDS: f.map(x => ({ FIELDNAME: x })), OPTIONS: w.map(x => ({ TEXT: x })) } })).result?.DATA || []).map(r => r.WA.split('|').map(s => s.trim()));
const reqs = await read('E070', ['TRKORR','TRFUNCTION','TRSTATUS','AS4USER','AS4DATE','AS4TIME','STRKORR'], [`AS4DATE >= '${since}'`, "AND TRKORR LIKE 'TRDK%'"]);
reqs.sort((a,b)=>(a[4]+a[5]).localeCompare(b[4]+b[5]));
for (const r of reqs) {
  const t = await read('E07T', ['AS4TEXT'], [`TRKORR = '${r[0]}'`]);
  const o = await read('E071', ['PGMID','OBJECT','OBJ_NAME'], [`TRKORR = '${r[0]}'`]);
  console.log(r.join(' '), '|', t[0]?.[0] || '', '| obj:', o.map(x => x[1] + ':' + x[2]).join(', '));
}
process.exit(0);
