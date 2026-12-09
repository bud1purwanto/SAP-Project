// Jalankan harness pool (h_asis / h_patch) di DEV untuk daftar DO. Program DEV tidak diubah.
// Usage: node run_pool_reg.mjs <harness.abap> <out.txt> DO...
import { readFileSync, writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [hf, out, ...dos] = process.argv.slice(2);
const tpl = readFileSync(hf, 'utf8');
await serverManager.loadConfig(); await serverManager.setActiveServer('dev');
let all = '';
for (const d of dos) {
  const DO = d.padStart(10, '0');
  const lines = tpl.replace("DEFAULT '0085006278'", `DEFAULT '${DO}'`).split('\n').filter((l, i, a) => i < a.length - 1 || l);
  const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: lines.map(LINE => ({ LINE })), WRITES: [] } });
  const w = (r.result?.WRITES || []).map(x => x.ZEILE.replace(/\s+$/, ''));
  const err = r.error || r.result?.ERRORMESSAGE || (w.find(l => l.startsWith('GENERR')) ? w.join(' | ') : '');
  console.log(DO, err ? 'ERR ' + String(err).slice(0, 300) : `M ${w.filter(l => l.startsWith('#M')).length} A ${w.filter(l => l.startsWith('#A')).length}`);
  all += w.filter(l => l.startsWith('#')).map(l => DO + l).join('\n') + '\n';
}
writeFileSync(out, all);
process.exit(0);
