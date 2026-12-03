// node spool2pdf.mjs "<RQTITLE>" out.pdf  -> ambil spool OTF terbaru dgn judul tsb, CONVERT_OTF ke PDF
import { writeFile } from 'node:fs/promises';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [title, out] = process.argv.slice(2);
const src = [
'REPORT ZTMP_SP2PDF.',
'DATA: LV_ID TYPE TSP01-RQIDENT, LT_BUF TYPE STANDARD TABLE OF SOLI,',
'      LS_BUF TYPE SOLI, LT_OTF TYPE STANDARD TABLE OF ITCOO,',
'      LS_OTF TYPE ITCOO, LT_L TYPE STANDARD TABLE OF TLINE,',
'      LV_PDF TYPE XSTRING, LV_B64 TYPE STRING, LV_P TYPE STRING,',
'      LV_O TYPE I, LV_T TYPE I, LV_TYP TYPE SOODK-OBJTP.',
'SELECT MAX( RQIDENT ) FROM TSP01 INTO LV_ID',
`  WHERE RQTITLE = '${title}'.`,
"WRITE: / 'SPOOL', LV_ID.",
"CALL FUNCTION 'RSPO_RETURN_SPOOLJOB'",
"  EXPORTING RQIDENT = LV_ID DESIRED_TYPE = 'OTF'",
'  IMPORTING REAL_TYPE = LV_TYP',
'  TABLES BUFFER = LT_BUF EXCEPTIONS OTHERS = 1.',
"WRITE: / 'RET', SY-SUBRC, LV_TYP.",
'LOOP AT LT_BUF INTO LS_BUF.',
'  LS_OTF = LS_BUF-LINE. APPEND LS_OTF TO LT_OTF.',
'ENDLOOP.',
"CALL FUNCTION 'CONVERT_OTF'",
"  EXPORTING FORMAT = 'PDF' IMPORTING BIN_FILE = LV_PDF",
'  TABLES OTF = LT_OTF LINES = LT_L EXCEPTIONS OTHERS = 1.',
"WRITE: / 'PDF_RC', SY-SUBRC.",
"CALL FUNCTION 'SCMS_BASE64_ENCODE_STR'",
'  EXPORTING INPUT = LV_PDF IMPORTING OUTPUT = LV_B64.',
'LV_T = STRLEN( LV_B64 ).',
"WRITE: / 'B64BEGIN'.",
'WHILE LV_O < LV_T.',
'  IF LV_O + 70 <= LV_T. LV_P = LV_B64+LV_O(70).',
'  ELSE. LV_P = LV_B64+LV_O. ENDIF.',
'  WRITE: / LV_P. ADD 70 TO LV_O.',
'ENDWHILE.',
"WRITE: / 'B64END'.",
];
if (src.some(l => l.length > 72)) throw new Error('>72');
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })), WRITES: [] } });
const w = (r.result?.WRITES || []).map(x => x.ZEILE.trimEnd());
const s = w.indexOf('B64BEGIN'), e = w.indexOf('B64END');
console.log(r.result?.ERRORMESSAGE || '', w.slice(0, s).join(' / '));
const b = Buffer.from(w.slice(s + 1, e).join(''), 'base64');
await writeFile(out, b); console.log('pdf bytes', b.length);
process.exit(0);
