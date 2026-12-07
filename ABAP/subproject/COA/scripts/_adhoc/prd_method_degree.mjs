// Read-only: cek ZMAP_COA-METHOD yang mengandung derajat (°) di Production AIX
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const read = async (t, f, w = [], rows = 0) => ((await call_function({ function_name: 'RFC_READ_TABLE', parameters: {
  QUERY_TABLE: t, DELIMITER: '|', ROWCOUNT: rows, FIELDS: f.map(x => ({ FIELDNAME: x })), OPTIONS: w.map(x => ({ TEXT: x })) } })).result?.DATA || []).map(r => r.WA);
const lips = await read('LIPS', ['VBELN', 'POSNR', 'MATNR', 'CHARG'], ["VBELN = '0085462011'"]);
console.log('LIPS', lips);
const all = await read('ZMAP_COA', ['MATNR', 'MIC', 'KUNNR', 'METHOD', 'MIC_DESC', 'CREATED_BY'].slice(0,5), ["METHOD LIKE '%1249%' OR METHOD LIKE '%1927%' OR METHOD LIKE '%RH%'"]);
console.log('rows', all.length);
const meth = {};
for (const r of all) { const m = r.split('|')[3]; meth[m] = (meth[m] || 0) + 1; }
for (const [m, n] of Object.entries(meth)) console.log(n, JSON.stringify(m), [...m].filter(c => c.charCodeAt(0) > 126 || c === '#').map(c => c + ' U+' + c.charCodeAt(0).toString(16)).join(','));
const mats = [...new Set(lips.map(l => l.split('|')[2].trim()))];
for (const m of mats) for (const r of await read('ZMAP_COA', ['MATNR', 'MIC', 'KUNNR', 'METHOD'], [`MATNR = '${m}'`])) console.log('MAT', r);
process.exit(0);
