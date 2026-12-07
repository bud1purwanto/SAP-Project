// Render ZQMF_COA (domestik) & ZQMF_COA_EXPORT ke PDF di sandbox, simpan PDF
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
import { writeFileSync } from 'node:fs';
const form = process.argv[2], out = process.argv[3];
const exp = form === 'ZQMF_COA_EXPORT';
const L = ['REPORT ZTMP_COA_DTREN.',
'DATA: LV_FM TYPE RS38L_FNAM, LS_CTRL TYPE SSFCTRLOP,',
'      LS_OUT TYPE SSFCOMPOP, LS_JOB TYPE SSFCRESCL,',
'      LT_L TYPE STANDARD TABLE OF TLINE,',
'      LT_Q TYPE STANDARD TABLE OF QAMV, LS_Q TYPE QAMV,',
'      LV_PDF TYPE XSTRING, LV_B64 TYPE STRING,',
'      LV_P TYPE C LENGTH 70, LV_O TYPE I, LV_T TYPE I.',
`CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'`,
`  EXPORTING FORMNAME = '${form}' IMPORTING FM_NAME = LV_FM.`,
"LS_CTRL-NO_DIALOG = 'X'. LS_CTRL-GETOTF = 'X'.",
"LS_OUT-TDDEST = 'LOCL'.",
"LS_Q-KURZTEXT = 'Thickness'. LS_Q-STEUERKZ = 'um'.",
"LS_Q-FORMEL1 = '48.50'. LS_Q-FORMEL2 = '51.50'.",
"LS_Q-DUMMY20 = '50.14'. DO 60 TIMES. APPEND LS_Q TO LT_Q. ENDDO.",
'CALL FUNCTION LV_FM EXPORTING',
'  CONTROL_PARAMETERS = LS_CTRL OUTPUT_OPTIONS = LS_OUT',
"  USER_SETTINGS = ' ' CUSTOMER = 'TEST' DELIVERY = '85006272'",
"  PRODUCT = 'MZOB-50' QUANTITY = '1' WIDTH = '1'",
"  COMPANYTXT = 'PT Trias Sentosa, Tbk.'",
...(exp ? ["  H_LABEL1 = 'Customer' H_LABEL2 = 'PO'"] : []),
'  IMPORTING JOB_OUTPUT_INFO = LS_JOB',
'  TABLES IT_QAMV = LT_Q EXCEPTIONS OTHERS = 1.',
"WRITE: / 'RC', SY-SUBRC.",
"CALL FUNCTION 'CONVERT_OTF' EXPORTING FORMAT = 'PDF'",
'  IMPORTING BIN_FILE = LV_PDF',
'  TABLES OTF = LS_JOB-OTFDATA LINES = LT_L EXCEPTIONS OTHERS = 1.',
"CALL FUNCTION 'SCMS_BASE64_ENCODE_STR'",
'  EXPORTING INPUT = LV_PDF IMPORTING OUTPUT = LV_B64.',
'LV_T = STRLEN( LV_B64 ).',
'WHILE LV_O < LV_T.',
'  IF LV_O + 70 <= LV_T. LV_P = LV_B64+LV_O(70).',
'  ELSE. LV_P = LV_B64+LV_O. ENDIF.',
'  WRITE: / LV_P. ADD 70 TO LV_O.',
'ENDWHILE.'];
for (const l of L) if (l.length>72) throw new Error('long '+l);
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const r = await call_function({ function_name:'RFC_ABAP_INSTALL_AND_RUN', parameters:{ PROGRAM:L.map(LINE=>({LINE})) }});
const w=(r.result?.WRITES||[]).map(x=>x.ZEILE.trim());
console.log(form, w[0], r.result?.ERRORMESSAGE||'');
writeFileSync(out, Buffer.from(w.slice(1).join(''),'base64')); process.exit(0);
