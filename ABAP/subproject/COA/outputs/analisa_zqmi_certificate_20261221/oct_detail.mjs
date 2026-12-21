// Read-only: rincian ST03N ZQM002 Okt 2026 (PRD)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
try {
  const r = await call_function({ function_name: 'SWNC_COLLECTOR_GET_AGGREGATES', parameters: { COMPONENT: 'TOTAL', PERIODTYPE: 'M', PERIODSTRT: '20261001' } });
  const rows = (r.result?.USERTCODE || []).filter(x => x.ENTRY_ID.trim().startsWith('ZQM002'));
  if (rows[0]) console.log('KEYS', Object.keys(rows[0]).join(','));
  for (const x of rows) console.log(JSON.stringify({ user: x.ACCOUNT.trim(), tasktype: x.TASKTYPE, steps: x.COUNT, resp_s: Math.round(x.RESPTI/1000), cpu_s: Math.round((x.CPUTI||0)/1000), db_s: Math.round((x.DBTIME ?? x.READSEQTI ?? 0)/1000), seqread_s: Math.round((x.READSEQTI||0)/1000), dirread_s: Math.round((x.READDIRTI||0)/1000), seqrec: x.READSEQREC, dbcalls: x.DBCALLS, gui_s: Math.round((x.GUITIME||0)/1000), maxbytes: x.MAXBYTES }));
  const days = [];
  for (let d = 1; d <= 31; d++) { const dd = '202610' + String(d).padStart(2, '0');
    try { const q = await call_function({ function_name: 'SWNC_COLLECTOR_GET_AGGREGATES', parameters: { COMPONENT: 'TOTAL', PERIODTYPE: 'D', PERIODSTRT: dd } });
      for (const x of (q.result?.USERTCODE || []).filter(x => x.ENTRY_ID.trim().startsWith('ZQM002'))) days.push(`${dd} ${x.ACCOUNT.trim()} tt=${x.TASKTYPE} steps=${x.COUNT} resp=${Math.round(x.RESPTI/1000)}s seqrec=${x.READSEQREC}`);
    } catch (e) {} }
  console.log(days.join('\n') || 'harian: tidak ada data');
} finally { await serverManager.setActiveServer('sandbox-new'); }
process.exit(0);
