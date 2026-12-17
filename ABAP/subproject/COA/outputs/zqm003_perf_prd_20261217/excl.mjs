// Read-only: material di DO per tanggal (PSTYV sesuai ZMAP_TYPE) yang tidak ada di ZMAP_COA -> daftar exclude ZQM003
import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const read = async (tb, f, w = [], rows = 0) => ((await call_function({ function_name: 'RFC_READ_TABLE', parameters: {
  QUERY_TABLE: tb, DELIMITER: '|', ROWCOUNT: rows, FIELDS: f.map(x => ({ FIELDNAME: x })), OPTIONS: w.map(x => ({ TEXT: x })) } })).result?.DATA || []).map(r => r.WA.split('|').map(s => s.trim()));
const pstyv = (await read('ZMAP_TYPE', ['VALUE'], ["PROG = 'ZQMI_COA' AND TYPE = 'ITEM CATEGORY'"])).map(r => r[0]);
if (!pstyv.length) pstyv.push('ZB');
console.log('PSTYV', pstyv.join(','));
const map = new Set((await read('ZMAP_COA', ['MATNR'], ["DELETION <> 'X'"])).map(r => r[0]));
for (const d of process.argv.slice(2)) {
  const dos = (await read('LIKP', ['VBELN'], [`ERDAT = '${d}'`])).map(r => r[0]);
  const mats = {}; let rows = 0;
  for (let i = 0; i < dos.length; i += 40) {
    const w = dos.slice(i, i + 40).map((v, k) => (k ? `OR VBELN = '${v}'` : `( VBELN = '${v}'`)); w[w.length - 1] += ' )';
    const pw = pstyv.map((p, k) => (k ? `OR PSTYV = '${p}'` : `AND ( PSTYV = '${p}'`)); pw[pw.length - 1] += ' )';
    for (const [m] of await read('LIPS', ['MATNR'], [...w, ...pw, "AND CHARG <> ''"])) { rows++; mats[m] = (mats[m] || 0) + 1; }
  }
  const no = Object.keys(mats).filter(m => !map.has(m)).sort();
  const yes = Object.keys(mats).filter(m => map.has(m));
  const rowsYes = yes.reduce((s, m) => s + mats[m], 0);
  writeFileSync(`exclude_${d}.txt`, no.join('\n') + '\n');
  console.log(JSON.stringify({ day: d, DO: dos.length, lips_rows: rows, mat_total: Object.keys(mats).length, mat_mapping: yes.length, rows_mapping: rowsYes, mat_exclude: no.length }));
}
await serverManager.setActiveServer('sandbox-new');
process.exit(0);
