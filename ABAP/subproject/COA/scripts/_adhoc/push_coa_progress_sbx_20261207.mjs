// Push ZQMI_COA_F01, ZQMI_COA_F02, ZQMI_COA_ALV ke sandbox-new (TRS 130) via Z_RFC_PROGRAM_UPDATE + readback check.
import { readFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const TARGET = 'sandbox-new';
const PROGRAMS = ['ZQMI_COA_F02', 'ZQMI_COA_F01', 'ZQMI_COA_ALV'];

await serverManager.loadConfig();
await serverManager.setActiveServer(TARGET);

for (const prog of PROGRAMS) {
  const srcPath = `/data/Projects/SAP/ABAP/subproject/COA/src/${prog}.abap`;
  const lines = readFileSync(srcPath, 'utf8').replace(/\n$/, '').split('\n').map((l) => l.replace(/\r$/, ''));

  for (const [idx, l] of lines.entries()) {
    if (l.length > 255) throw new Error(`${prog} line ${idx + 1} > 255 chars`);
  }

  const res = await call_function({
    function_name: 'Z_RFC_PROGRAM_UPDATE',
    parameters: {
      IV_PROGRAM_NAME: prog,
      IV_PACKAGE: '$TMP',
      IV_CORRNUMBER: ' ',
      IT_SOURCE: lines.map((LINE) => ({ LINE })),
    },
  });

  if (res.error) throw new Error(`${prog} RFC error: ${res.error}`);
  const evSuccess = res.result?.EV_SUCCESS;
  const evMessage = res.result?.EV_MESSAGE;
  console.log(`${prog}: EV_SUCCESS=${evSuccess}, EV_MESSAGE=${evMessage}, sentLines=${lines.length}`);
  if (evSuccess !== 'X') {
    throw new Error(`${prog} push failed: ${evMessage}`);
  }

  // Pull ulang untuk verifikasi 0 diff
  const rb = await call_function({
    function_name: 'RPY_PROGRAM_READ',
    parameters: { PROGRAM_NAME: prog, WITH_INCLUDELIST: ' ' },
  });
  if (rb.error) throw new Error(`${prog} readback error: ${rb.error}`);
  const rbLines = (rb.result?.SOURCE_EXTENDED || []).map((x) => x.LINE.replace(/\s+$/, ''));
  const sentTrim = lines.map((l) => l.replace(/\s+$/, ''));
  if (rbLines.length !== sentTrim.length) {
    throw new Error(`${prog} readback line count ${rbLines.length} != ${sentTrim.length}`);
  }
  for (let i = 0; i < sentTrim.length; i++) {
    if (rbLines[i] !== sentTrim[i]) {
      throw new Error(`${prog} readback diff at line ${i + 1}:\nsent=${sentTrim[i]}\nread=${rbLines[i]}`);
    }
  }
  console.log(`${prog}: READBACK 0 DIFF (${rbLines.length} lines)`);
}
process.exit(0);
