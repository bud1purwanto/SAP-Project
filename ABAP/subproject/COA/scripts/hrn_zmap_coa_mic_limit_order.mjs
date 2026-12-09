// Uji CHECK_LIMIT_ORDER (ZMAP_COA_MIC) di sandbox-new tanpa tulis DB.
// Form disalin dari source hasil patch; kasus = data DO 85462026 + tepi.
import { readFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const src = readFileSync(process.argv[2], 'utf8').split(/\r?\n/);
const a = src.findIndex(l => l.startsWith('FORM CHECK_LIMIT_ORDER'));
const b = src.findIndex((l, i) => i > a && l.startsWith('ENDFORM'));
const form = src.slice(a, b + 1);
const cases = [ // [lower, upper, expectError]
  ['100', '30', 'X'], ['2', '0.5', 'X'], ['0.5', '150', ''], ['19', '26', ''],
  ['24.25', '25.75', ''], ['1,5', '2,5', ''], ['2,5', '1,5', 'X'], ['10', '10', ''],
  ['', '30', ''], ['100', '', ''], ['1.000.5', '2', ''], ['0,200', '0.6', ''], ['130', '120', 'X']];
const prog = ['REPORT ZTMP_COA_LIMCHK.', 'TABLES ZMAP_COA.',
  'DATA: LV_MSG TYPE STRING, LV_ERR TYPE C,', '  LV_EXP TYPE C, LV_OK TYPE STRING.'];
for (const [lo, up, ex] of cases) prog.push(
  `ZMAP_COA-LOWER_LIMIT = '${lo}'. ZMAP_COA-UPPER_LIMIT = '${up}'. LV_EXP = '${ex}'.`,
  'PERFORM CHECK_LIMIT_ORDER USING ZMAP_COA-LOWER_LIMIT ZMAP_COA-UPPER_LIMIT CHANGING LV_MSG.',
  "CLEAR LV_ERR. IF LV_MSG IS NOT INITIAL. LV_ERR = 'X'. ENDIF.",
  "IF LV_ERR = LV_EXP. LV_OK = 'OK'. ELSE. LV_OK = 'GAGAL'. ENDIF.",
  `WRITE: / LV_OK, '|${lo}|${up}|', LV_MSG.`);
prog.push(...form);
// RFC_ABAP_INSTALL_AND_RUN: maks 72 char/baris -> pecah di spasi luar literal
const wrap = l => { const out = []; while (l.length > 72) { let q = false, cut = -1;
  for (let i = 0; i < 72; i++) { if (l[i] === "'") q = !q; if (l[i] === ' ' && !q) cut = i; }
  if (cut <= 0) break; out.push(l.slice(0, cut)); l = '  ' + l.slice(cut + 1); }
  out.push(l); return out; };
const lines = prog.flatMap(wrap);
await serverManager.loadConfig();
await serverManager.setActiveServer('sandbox-new');
const c = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: lines.map(LINE => ({ LINE })) } });
console.log((c.result?.WRITES || []).map(w => w.ZEILE.trimEnd()).join('\n'), c.result?.ERRORMESSAGE || '');
