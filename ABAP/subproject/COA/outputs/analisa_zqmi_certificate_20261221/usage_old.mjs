// Read-only: statistik ST03N ZQM002 lama (ZQMI_CERTIFICATE) per bulan di PRD
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
try {
for (const m of process.argv.slice(2)) {
  let r; try { r = await call_function({ function_name: 'SWNC_COLLECTOR_GET_AGGREGATES', parameters: { COMPONENT: 'TOTAL', PERIODTYPE: 'M', PERIODSTRT: m } }); } catch (e) { console.log(m, 'tidak ada data', e.key || ''); continue; }
  if (r.error) { console.log(m, 'ERR', String(r.error.message || r.error).slice(0,120)); continue; }
  let steps = 0, resp = 0; const users = {};
  for (const x of (r.result?.USERTCODE || [])) if (x.ENTRY_ID.startsWith('ZQM002 ') || x.ENTRY_ID.trim().startsWith('ZQM002')) { steps += +x.COUNT; resp += +x.RESPTI; users[x.ACCOUNT.trim()] = Math.round(+x.RESPTI / 1000); }
  const hits = (r.result?.HITLIST_RESPTIME || []).filter(x => /ZQM002|ZQMI_CERT/.test(x.TCODE + x.REPORT)).map(x => `${x.ENDDATE} ${x.ENDTIME} ${x.ACCOUNT.trim()} ${x.REPORT.trim()} ${Math.round(x.RESPTI/1000)}s`);
  console.log(JSON.stringify({ bulan: m, steps, total_detik: Math.round(resp / 1000), rata_per_step_detik: steps ? +(resp / steps / 1000).toFixed(1) : 0, users, hitlist_lambat: hits }));
}
} finally { await serverManager.setActiveServer('sandbox-new'); }
process.exit(0);
