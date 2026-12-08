// Read-only: field layar ZQMI_COA. Usage: node read_dynpro_fields.mjs <server> <dynnr> [regex]
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, dyn, filt='.'] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
const prog = [
"REPORT ZTMP_DYN_READ.",
"DATA: H TYPE RPY_DYHEAD, C TYPE TABLE OF RPY_DYCATT,",
"      F TYPE TABLE OF RPY_DYFATC WITH HEADER LINE,",
"      FL TYPE TABLE OF RPY_DYFLOW, P TYPE TABLE OF RPY_DYPARA.",
"CALL FUNCTION 'RPY_DYNPRO_READ'",
`  EXPORTING PROGNAME = 'ZQMI_COA' DYNNR = '${dyn}'`,
"  IMPORTING HEADER = H",
"  TABLES CONTAINERS = C FIELDS_TO_CONTAINERS = F",
"    FLOW_LOGIC = FL PARAMS = P",
"  EXCEPTIONS OTHERS = 1.",
"WRITE: / 'RC', SY-SUBRC, H-LINES, H-COLUMNS.",
"LOOP AT F.",
"  WRITE: / F-NAME(30), F-TYPE(8), F-LINE, F-COLUMN,",
"    F-LENGTH, F-VISLENGTH, F-HEIGHT, F-INPUT_FLD, F-OUTPUT_FLD,",
"    F-FORMAT, F-CONT_NAME(15).",
"ENDLOOP."];
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: prog.map(LINE => ({ LINE })) } });
const re = new RegExp(filt);
for (const w of (r.result?.WRITES||[])) if (re.test(w.ZEILE) || w.ZEILE.startsWith('RC')) console.log(w.ZEILE);
console.log(r.result?.ERRORMESSAGE||'');
process.exit(0);
