// Layar ZQMI_COA 0200: field WIDTH panjang 255, tampil 40 kolom (scroll keyboard); "mm" kolom 117.
// Usage: node dynpro0200_width.mjs <server> [--apply]   (tanpa --apply = baca saja)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, flag] = process.argv.slice(2);
const apply = flag === '--apply';
if (apply && server !== 'sandbox-new') throw new Error('apply hanya sandbox-new');
const P = [
"REPORT ZTMP_DYN_WID.",
"DATA: H TYPE RPY_DYHEAD, C TYPE TABLE OF RPY_DYCATT,",
"      F TYPE TABLE OF RPY_DYFATC WITH HEADER LINE,",
"      FL TYPE TABLE OF RPY_DYFLOW, P TYPE TABLE OF RPY_DYPARA.",
"CALL FUNCTION 'RPY_DYNPRO_READ'",
"  EXPORTING PROGNAME = 'ZQMI_COA' DYNNR = '0200'",
"  IMPORTING HEADER = H",
"  TABLES CONTAINERS = C FIELDS_TO_CONTAINERS = F",
"    FLOW_LOGIC = FL PARAMS = P",
"  EXCEPTIONS OTHERS = 1.",
"WRITE: / 'READ', SY-SUBRC.",
"LOOP AT F WHERE NAME = 'WIDTH' OR NAME = 'MM'.",
"  WRITE: / 'OLD', F-NAME(10), F-TYPE(8), F-LINE, F-COLUMN,",
"    F-LENGTH, F-VISLENGTH.",
...(apply ? [
"  IF F-NAME = 'WIDTH' AND F-TYPE = 'TEMPLATE'.",
"    F-LENGTH = 255. F-VISLENGTH = 40. MODIFY F.",
"  ELSEIF F-NAME = 'MM'.",
"    F-COLUMN = 117. MODIFY F.",
"  ENDIF."] : []),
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
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: P.map(LINE => ({ LINE })) } });
console.log((r.result?.WRITES || []).map(w => w.ZEILE).join('\n'), r.result?.ERRORMESSAGE || '');
process.exit(0);
