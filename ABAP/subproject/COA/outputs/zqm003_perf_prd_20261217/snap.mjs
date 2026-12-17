// Read-only: dump PRD (SNAP) terkait ZQMI_COA sejak go-live
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const r = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: 'SNAP', DELIMITER: '|', ROWCOUNT: 0,
  FIELDS: ['DATUM','UZEIT','UNAME','FLIST'].map(f => ({ FIELDNAME: f })), OPTIONS: [{ TEXT: "DATUM >= '20261201' AND SEQNO = '000'" }] } });
const rows = (r.result?.DATA || []).map(x => x.WA);
console.log('dump total sejak 1 Des', rows.length, r.error || '');
const hit = rows.filter(x => /TIME_OUT|TSV_TNEW|NO_ROLL|MEMORY_NO|STOP_WITHIN/.test(x));
for (const h of hit) { const p = h.split('|'); const id = (p[3].match(/FC\d{3}([A-Z_]+)/) || [])[1]; console.log(p[0], p[1], p[2].trim(), id, p[3].slice(0,160)); }
const ids = {}; for (const x of rows) { const id = (x.split('|')[3].match(/FC\d{3}([A-Z_]+)/) || [])[1]; ids[id] = (ids[id] || 0) + 1; } console.log(ids);
await serverManager.setActiveServer('sandbox-new'); process.exit(0);
