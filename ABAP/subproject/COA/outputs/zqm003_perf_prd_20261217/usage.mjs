// Read-only: statistik workload PRD (ST03N) untuk ZQM003/ZQM002 bulan Des 2026
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const r = await call_function({ function_name: 'SWNC_COLLECTOR_GET_AGGREGATES', parameters: { COMPONENT: 'TOTAL', PERIODTYPE: 'M', PERIODSTRT: '20261201' } });
if (r.error) console.log('ERR', r.error);
const res = r.result || {};
console.log(Object.keys(res).map(k => k + ':' + (Array.isArray(res[k]) ? res[k].length : '')).join(' '));
const hl=res.HITLIST_RESPTIME||[]; if(hl[0]) console.log('KEYS', Object.keys(hl[0]).join(',')); const rts=hl.map(x=>Number(x.RESPTI||x.RESPTIME||0)).sort((a,b)=>a-b); console.log('HL n',hl.length,'min',rts[0],'max',rts.at(-1));
for (const row of hl) {
  if (/ZQM00[23]|ZQMI_COA/.test(JSON.stringify(row))) console.log('HIT', JSON.stringify(row).slice(0, 600));
}
for (const row of (res.USERTCODE || [])) {
  if (/ZQM00[123]/.test(row.ENTRY_ID)) console.log(JSON.stringify({ tcode: row.ENTRY_ID.trim(), user: row.ACCOUNT, steps: row.COUNT, resp_ms: row.RESPTI, max_ms: row.RESPTIMAX ?? '' }));
}
await serverManager.setActiveServer('sandbox-new'); process.exit(0);
