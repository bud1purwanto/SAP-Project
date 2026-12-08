// Push TOP+F01 (Width Batch List) ke sandbox-new. Cek dulu isi sandbox = salinan sebelum patch.
// Usage: node push_sbx_blwidth.mjs <folder_baru> <folder_pre_patch>
import { readFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [NEW, PRE] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer('sandbox-new');
const rd = (f) => readFileSync(f, 'utf8').replace(/\n$/, '').split('\n').map(l => l.replace(/\s+$/, ''));
const read = async (p) => ((await call_function({ function_name: 'RPY_PROGRAM_READ', parameters: { PROGRAM_NAME: p, WITH_INCLUDELIST: ' ' } })).result?.SOURCE_EXTENDED || []).map(x => x.LINE.replace(/\s+$/, ''));
const same = (a, b) => a.length === b.length && a.every((l, i) => l === b[i]);
const PROGS = { ZQMI_COA_TOP: 'TOP_pre_blwid.abap', ZQMI_COA_F01: 'F01_pre_blwid.abap' };
for (const [p, pre] of Object.entries(PROGS))
  if (!same(await read(p), rd(`${PRE}/${pre}`))) throw new Error(`${p}: sandbox berbeda dari salinan pre-patch, batal`);
for (const p of Object.keys(PROGS)) {
  const lines = rd(`${NEW}/${p}.abap`);
  const r = await call_function({ function_name: 'Z_RFC_PROGRAM_UPDATE', parameters: { IV_PROGRAM_NAME: p, IV_PACKAGE: '$TMP', IV_CORRNUMBER: ' ', IT_SOURCE: lines.map(LINE => ({ LINE })) } });
  console.log(p, r.result?.EV_SUCCESS, r.result?.EV_MESSAGE);
  if (r.result?.EV_SUCCESS !== 'X') throw new Error('push gagal');
  console.log(p, same(await read(p), lines) ? 'READBACK 0 DIFF' : 'READBACK BEDA');
}
process.exit(0);
