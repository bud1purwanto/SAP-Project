// Ubah panjang field OUT_ICON layar ZQMI_COA 0100/0200 jadi 60 (vis tetap), via IMPORT/EXPORT/GENERATE DYNPRO.
// node dyn_outicon_len60.mjs <server> [--apply]
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [srv, ap] = process.argv.slice(2); const apply = ap === '--apply';
if (srv !== 'sandbox-new') throw new Error('sandbox-new saja');
await serverManager.loadConfig(); await serverManager.setActiveServer(srv);
for (const [dyn, fld] of [['0100', 'IT_DATA-OUT_ICON'], ['0200', 'IT_DETAIL-OUT_ICON']]) {
  const P = [
  "REPORT ZTMP_DYN_ICO2.",
  "DATA: BEGIN OF K, PROG TYPE D020S-PROG, DNUM TYPE D020S-DNUM,",
  "      END OF K.",
  "DATA: H TYPE D020S, F TYPE TABLE OF D021S WITH HEADER LINE,",
  "      E TYPE TABLE OF D022S, M TYPE TABLE OF D023S,",
  "      L TYPE I, X TYPE X LENGTH 1, MS TYPE STRING, LN TYPE STRING,",
  "      WD TYPE STRING.",
  `K-PROG = 'ZQMI_COA'. K-DNUM = '${dyn}'.`,
  "IMPORT DYNPRO H F E M ID K.",
  "WRITE: / 'IMP', SY-SUBRC.",
  `LOOP AT F WHERE FNAM = '${fld}'.`,
  "  X = F-LENG. L = X. WRITE: / 'OLD LENG', L.",
  "  WRITE: F-FLG1, F-FLG2, F-FLG3.",
  ...(apply ? [
  "  X = 60. F-LENG = X. MODIFY F.",
  "  X = F-LENG. L = X. WRITE: / 'NEW LENG', L."] : []),
  "ENDLOOP.",
  ...(apply ? [
  "EXPORT DYNPRO H F E M ID K.",
  "WRITE: / 'EXP', SY-SUBRC.",
  "GENERATE DYNPRO H F E M ID K MESSAGE MS LINE LN WORD WD.",
  "WRITE: / 'GEN', SY-SUBRC, MS.",
  "COMMIT WORK."] : [])];
  for (const l of P) if (l.length > 72) throw new Error('long ' + l);
  const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: P.map(LINE => ({ LINE })) } });
  console.log(dyn, (r.result?.WRITES || []).map(w => w.ZEILE.trimEnd()).join('\n'), r.result?.ERRORMESSAGE || '', r.error ? JSON.stringify(r.error).slice(0,200) : '');
}
process.exit(0);
