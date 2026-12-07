// Read-only: daftar baris ZMAP_COA PRD dengan simbol derajat salah (U+2070 / mojibake) -> CSV
import fs from 'fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const F = ['MATNR', 'MIC', 'KUNNR', 'METHOD', 'MIC_DESC'];
const res = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: 'ZMAP_COA', DELIMITER: '|', FIELDS: F.map(x => ({ FIELDNAME: x })) } });
const bad = /⁰|â\u0081°|Â°/;
const fix = s => s.replace(/â\u0081°|Â°|⁰/g, '°');
const out = ['MATNR;MIC;KUNNR;FIELD;NILAI_SEKARANG;NILAI_SEHARUSNYA'];
for (const r of (res.result?.DATA || []).map(x => x.WA.split('|').map(s => s.trim())))
  for (const f of ['METHOD', 'MIC_DESC']) { const v = r[F.indexOf(f)]; if (bad.test(v)) out.push([r[0], r[1], r[2], f, v, fix(v)].join(';')); }
fs.mkdirSync('outputs', { recursive: true });
fs.writeFileSync('outputs/ZMAP_COA_PRD_simbol_derajat_20261207.csv', '﻿' + out.join('\r\n'));
console.log('baris', out.length - 1);
process.exit(0);
