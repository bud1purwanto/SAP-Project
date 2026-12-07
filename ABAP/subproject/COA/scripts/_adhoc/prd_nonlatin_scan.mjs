// Read-only: scan seluruh ZMAP_COA PRD untuk karakter di luar Latin-1 (tidak tercetak di Smartform)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const F = ['MATNR', 'MIC', 'KUNNR', 'METHOD', 'UOM', 'MIC_DESC'];
const res = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: 'ZMAP_COA', DELIMITER: '|', FIELDS: F.map(x => ({ FIELDNAME: x })) } });
const rows = (res.result?.DATA || []).map(r => r.WA.split('|'));
console.log('total', rows.length);
const hit = {};
for (const r of rows) F.forEach((f, i) => { for (const c of r[i] || '') { const u = c.codePointAt(0); if (u > 126) { const k = `${f} ${c} U+${u.toString(16).padStart(4,'0')} ${u > 255 ? 'NON-LATIN1' : 'latin1'}`; hit[k] = hit[k] || { n: 0, ex: r[i].trim(), mats: new Set() }; hit[k].n++; hit[k].mats.add(r[0].trim()); } } });
for (const [k, v] of Object.entries(hit)) console.log(k, '| rows', v.n, '| material', v.mats.size, '| contoh', JSON.stringify(v.ex));
process.exit(0);
