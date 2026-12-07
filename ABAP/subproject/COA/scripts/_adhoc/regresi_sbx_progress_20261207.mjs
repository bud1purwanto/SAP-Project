// Regresi 3 DO uji COA di sandbox-new (TRS 130) sebelum & sesudah patch progress indicator.
// Usage: node scripts/_adhoc/regresi_sbx_progress_20261207.mjs <harness.abap> <out.txt>
import { readFileSync, writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const [harnessPath, outPath] = process.argv.slice(2);
const DOS = ['0085004908', '0084000047', '0085000140'];
const tpl = readFileSync(harnessPath, 'utf8');

await serverManager.loadConfig();
await serverManager.setActiveServer('sandbox-new');

let fullOut = '';
let totalMic = 0;

for (const d of DOS) {
  const src = tpl.replace("DEFAULT '0085006278'", `DEFAULT '${d}'`);
  const lines = src.split('\n').map((l) => l.replace(/\s+$/, ''));
  const r = await call_function({
    function_name: 'RFC_ABAP_INSTALL_AND_RUN',
    parameters: { PROGRAM: lines.map((LINE) => ({ LINE })), WRITES: [] },
  });
  if (r.error || r.result?.ERRORMESSAGE) {
    throw new Error(`DO ${d} error: ${r.error || r.result?.ERRORMESSAGE}`);
  }
  const writes = (r.result?.WRITES || []).map((w) => w.ZEILE.replace(/\s+$/, ''));
  if (writes.some((w) => w.startsWith('GENERR') || w.startsWith('ERR'))) {
    throw new Error(`DO ${d} failed:\n${writes.join('\n')}`);
  }
  const micLines = writes.filter((w) => w.startsWith('|'));
  totalMic += micLines.length;
  console.log(`DO ${d}: ${micLines.length} MICs`);
  fullOut += `### ${d}\n${writes.join('\n')}\n`;
}

writeFileSync(outPath, fullOut, 'utf8');
console.log(`Saved ${totalMic} MICs to ${outPath}`);
process.exit(0);
