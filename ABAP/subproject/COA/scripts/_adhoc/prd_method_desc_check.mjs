// Read-only: cek pasangan METHOD F1249/F1927 vs MIC/MIC_DESC di ZMAP_COA PRD
import fs from 'fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const F = ['MATNR', 'MIC', 'KUNNR', 'METHOD', 'MIC_DESC', 'UOM'];
const res = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: 'ZMAP_COA', DELIMITER: '|', FIELDS: F.map(x => ({ FIELDNAME: x })) } });
const rows = (res.result?.DATA || []).map(x => x.WA.split('|').map(s => s.trim()));
const is = (r, k) => (r[1] + ' ' + r[4]).toUpperCase().replace(/\s/g, '').includes(k);
const combo = {}, bad = [];
for (const r of rows) {
  const m = r[3], d = r[4].toUpperCase().replace(/\s/g, '');
  const mv = is(r, 'MVTR') || /WVTR|WATERVAPO/.test(d), o2 = is(r, 'O2TR') || /OTR|OXYGEN/.test(d);
  const k1249 = m.includes('1249'), k1927 = m.includes('1927');
  if (k1249 || k1927 || mv || o2) {
    const key = `${m || '(kosong)'} || MIC_DESC=${r[4]} || UOM=${r[5]}`;
    combo[key] = (combo[key] || 0) + 1;
    const ok = (k1249 && mv && !o2) || (k1927 && o2 && !mv);
    if (!ok) bad.push(r);
  }
}
for (const [k, n] of Object.entries(combo).sort()) console.log(String(n).padStart(4), k);
console.log('\nTIDAK COCOK:', bad.length);
for (const r of bad) console.log(r.join(' | '));
fs.writeFileSync('outputs/ZMAP_COA_PRD_method_mvtr_o2tr_cek_20261207.csv', '﻿' + [F.join(';'), ...bad.map(r => r.join(';'))].join('\r\n'));
const g={};for(const r of rows){if(r[3].includes("1249")||r[3].includes("1927")){const k=r[0]+"|"+r[2];g[k]=g[k]||[];g[k].push(r[1]+":"+(r[3].includes("1249")?"MVTR":"O2TR"));}}for(const[k,v]of Object.entries(g))if(v.length!==2)console.log("PASANGAN",k,v);
process.exit(0);
