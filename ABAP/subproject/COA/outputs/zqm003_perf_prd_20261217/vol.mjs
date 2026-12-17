// Read-only: volume DO per hari di PRD (LIKP) untuk evaluasi rentang tanggal ZQM003
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); const t = await serverManager.setActiveServer('Production AIX');
console.log('target', t.server?.name, t.connected);
const read = async (tb, f, w = [], rows = 0) => ((await call_function({ function_name: 'RFC_READ_TABLE', parameters: {
  QUERY_TABLE: tb, DELIMITER: '|', ROWCOUNT: rows, FIELDS: f.map(x => ({ FIELDNAME: x })), OPTIONS: w.map(x => ({ TEXT: x })) } })).result?.DATA || []).map(r => r.WA.split('|').map(s => s.trim()));
const likp = await read('LIKP', ['VBELN', 'ERDAT', 'LFART', 'VSTEL'], ["ERDAT >= '20261101'"]);
const per = {}; for (const [v, d, a] of likp) { per[d] ??= {}; per[d][a] = (per[d][a] || 0) + 1; }
for (const d of Object.keys(per).sort()) console.log(d, JSON.stringify(per[d]));
console.log('total DO', likp.length);
const types = {}; for (const r of likp) types[r[2]] = (types[r[2]] || 0) + 1; console.log(types);
await serverManager.setActiveServer('sandbox-new');
process.exit(0);
