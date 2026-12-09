// Field ikon OUT_ICON layar ZQMI_COA 0100/0200: LENGTH 60 (tooltip), lebar tampil tetap.
// node _n15_dyn.mjs [--apply]   (sandbox-new saja)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const apply = process.argv[2] === '--apply';
await serverManager.loadConfig(); await serverManager.setActiveServer('sandbox-new');
for (const [dyn, fld] of [['0100', 'IT_DATA-OUT_ICON'], ['0200', 'IT_DETAIL-OUT_ICON']]) {
  const P = [
  "REPORT ZTMP_DYN_ICO.",
  "DATA: H TYPE RPY_DYHEAD, C TYPE TABLE OF RPY_DYCATT,",
  "      F TYPE TABLE OF RPY_DYFATC WITH HEADER LINE,",
  "      FL TYPE TABLE OF RPY_DYFLOW, P TYPE TABLE OF RPY_DYPARA.",
  "CALL FUNCTION 'RPY_DYNPRO_READ'",
  `  EXPORTING PROGNAME = 'ZQMI_COA' DYNNR = '${dyn}'`,
  "  IMPORTING HEADER = H",
  "  TABLES CONTAINERS = C FIELDS_TO_CONTAINERS = F",
  "    FLOW_LOGIC = FL PARAMS = P",
  "  EXCEPTIONS OTHERS = 1.",
  "WRITE: / 'READ', SY-SUBRC.",
  `LOOP AT F WHERE NAME = '${fld}'.`,
  "  WRITE: / 'OLD', F-NAME(20), F-TYPE(8), F-LENGTH, F-VISLENGTH,",
  "    F-HEIGHT, F-COLUMN, F-WITH_ICON.",
  ...(apply ? [
  "  F-LENGTH = 60. MODIFY F.",
  "  WRITE: / 'NEW', F-LENGTH, F-VISLENGTH."] : []),
  "ENDLOOP.",
  ...(apply ? [
  "CALL FUNCTION 'RPY_DYNPRO_INSERT'",
  "  EXPORTING HEADER = H SUPPRESS_EXIST_CHECKS = 'X'",
  "            SUPPRESS_CORR_CHECKS = 'X'",
  "  TABLES CONTAINERS = C FIELDS_TO_CONTAINERS = F",
  "    FLOW_LOGIC = FL PARAMS = P",
  "  EXCEPTIONS OTHERS = 1.",
  "WRITE: / 'INSERT', SY-SUBRC.",
  "COMMIT WORK."] : [])];
  for (const l of P) if (l.length > 72) throw new Error('long ' + l);
  const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: P.map(LINE => ({ LINE })) } });
  console.log(dyn, (r.result?.WRITES || []).map(w => w.ZEILE.trimEnd()).join('\n'), r.result?.ERRORMESSAGE || '');
}
process.exit(0);
