// Regresi 23 DO skenario COA di DEV (Development AIX / TRD 130) setelah enhancement cache & IT_CABN.
// Usage: node scripts/_adhoc/run_dev_regresi_perf_20261207.mjs
import { readFileSync, writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const DOS = [
  '0085006234', '0085006235', '0085006240', '0085006241', '0085006242',
  '0085006243', '0085006244', '0085006245', '0085006270', '0085006271',
  '0085006272', '0085006276', '0085006277', '0085006278', '0085006279',
  '0085006280', '0085006281', '0085006282', '0085006284', '0085006285',
  '0085006286', '0085003757', '0085003759',
];

const harnessTpl = readFileSync('/tmp/mt_dev_perf_20261207.abap', 'utf8');
const outPath = '/data/Projects/SAP/ABAP/subproject/COA/outputs/MT_20261207_dev_after_perf_cache.txt';

await serverManager.loadConfig();
await serverManager.setActiveServer('dev');

let fullOut = '';
let totalMic = 0;
let totalMs = 0;

for (let i = 0; i < DOS.length; i++) {
  const d = DOS[i];
  const src = harnessTpl.replace("DEFAULT '0085006278'", `DEFAULT '${d}'`);
  const lines = src.split('\n').map((l) => l.replace(/\s+$/, ''));
  for (const [idx, l] of lines.entries()) {
    if (l.length > 72) throw new Error(`Line ${idx + 1} > 72 chars: ${l}`);
  }

  const t0 = Date.now();
  const r = await call_function({
    function_name: 'RFC_ABAP_INSTALL_AND_RUN',
    parameters: {
      PROGRAM: lines.map((LINE) => ({ LINE })),
      WRITES: [],
    },
  });
  const dt = Date.now() - t0;
  totalMs += dt;

  if (r.error || r.result?.ERRORMESSAGE) {
    throw new Error(`DO ${d} error: ${r.error || r.result?.ERRORMESSAGE}`);
  }

  const writes = (r.result?.WRITES || []).map((w) => w.ZEILE.replace(/\s+$/, ''));
  if (writes.some((w) => w.startsWith('GENERR') || w.startsWith('ERR'))) {
    throw new Error(`DO ${d} failed:\n${writes.join('\n')}`);
  }

  const micLines = writes.filter((w) => w.startsWith('|'));
  totalMic += micLines.length;
  console.log(`[${i + 1}/${DOS.length}] DO ${d}: ${micLines.length} MICs (${dt} ms)`);
  fullOut += `### ${d}\n${writes.join('\n')}\n`;
}

writeFileSync(outPath, fullOut, 'utf8');
console.log(`\nDONE: ${DOS.length} DO, ${totalMic} MICs, total=${totalMs} ms (avg=${Math.round(totalMs / DOS.length)} ms/DO)`);
console.log(`Saved: ${outPath}`);
process.exit(0);
