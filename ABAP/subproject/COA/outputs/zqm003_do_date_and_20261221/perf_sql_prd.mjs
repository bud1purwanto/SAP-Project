// Read-only: ukur waktu query preselect ZQM003 di PRD lewat RFC_READ_TABLE
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); const t = await serverManager.setActiveServer('Production AIX');
if (t.server?.name !== 'Production AIX') throw Error('target');
const q = async (name, tb, f, w) => { const s = Date.now();
  const r = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: tb, DELIMITER: '|', ROWCOUNT: 0, FIELDS: f.map(x => ({ FIELDNAME: x })), OPTIONS: w.map(x => ({ TEXT: x })) } });
  const n = (r.result?.DATA || []).length; const v = new Set((r.result?.DATA || []).map(x => x.WA.split('|')[0].trim()));
  console.log(JSON.stringify({ name, rows: n, do_unik: v.size, detik: (Date.now() - s) / 1000, err: r.error || '' })); };
try {
  await q('LIKP ERDAT 1 hari (tanpa index)', 'LIKP', ['VBELN'], ["ERDAT = '20261216'"]);
  await q('LIKP ERDAT 1 hari ulang (cache)', 'LIKP', ['VBELN'], ["ERDAT = '20261216'"]);
  await q('LIKP ERDAT 1 bulan (tanpa index)', 'LIKP', ['VBELN'], ["ERDAT BETWEEN '20261117' AND '20261216'"]);
  await q('LIPS ERDAT 1 hari (index Z02)', 'LIPS', ['VBELN'], ["ERDAT = '20261216'"]);
  await q('LIPS ERDAT 1 bulan (index Z02)', 'LIPS', ['VBELN'], ["ERDAT BETWEEN '20261117' AND '20261216'"]);
  await q('LIKP DO + tanggal (primary key)', 'LIKP', ['VBELN'], ["VBELN = '0085461246' AND ERDAT BETWEEN '20261101' AND '20261231'"]);
  await q('LIKP 20 DO + tanggal (primary key)', 'LIKP', ['VBELN'], ["VBELN BETWEEN '0085461230' AND '0085461250' AND ERDAT BETWEEN '20261101' AND '20261231'"]);
} finally { await serverManager.setActiveServer('sandbox-new'); }
process.exit(0);
