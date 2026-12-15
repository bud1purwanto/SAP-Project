/** Call ZSF_SCARP generated FM with GETOTF (no spool, no print) to prove VAR1 width. */
import { writeFileSync, mkdirSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const outDir = process.argv[2]; mkdirSync(outDir, { recursive: true });
await HANDLERS.set_active_server({ server_ref: 'sandbox-new' });
const res = [];
for (const v of ['IIID', 'IIIA', 'IA', 'III', 'IID']) {
  const a = [
    'REPORT ZTMP_SF_VAR1.',
    'DATA: F TYPE RS38L_FNAM, C TYPE SSFCTRLOP, O TYPE SSFCOMPOP,',
    '      J TYPE SSFCRESCL, L TYPE STANDARD TABLE OF TLINE,',
    '      P TYPE XSTRING, B TYPE STRING, X TYPE STRING, K TYPE I,',
    '      N TYPE I, M TYPE MSEG-MENGE VALUE 100.',
    "CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'",
    "  EXPORTING FORMNAME = 'ZSF_SCARP' IMPORTING FM_NAME = F.",
    "C-NO_DIALOG = 'X'. C-GETOTF = 'X'. C-PREVIEW = ' '.",
    "O-TDDEST = 'LOCL'. O-TDNOPRINT = 'X'.",
    'CALL FUNCTION F',
    '  EXPORTING CONTROL_PARAMETERS = C OUTPUT_OPTIONS = O',
    "    USER_SETTINGS = ' ' MATNR1 = 'TEST' MATNR2 = 'SHIFT'",
    "    MENGE = M MEINS = 'KG' DD = '01' MM = '01' YY = '27'",
    "    WERKS = 'W' WEMPF = '1' VAR1 = '" + v + "'",
    "    MBLNR = '5000099999'",
    '  IMPORTING JOB_OUTPUT_INFO = J EXCEPTIONS OTHERS = 5.',
    "WRITE: / 'RC', SY-SUBRC.",
    "CALL FUNCTION 'CONVERT_OTF'",
    "  EXPORTING FORMAT = 'PDF' IMPORTING BIN_FILE = P",
    '  TABLES OTF = J-OTFDATA LINES = L EXCEPTIONS OTHERS = 1.',
    "CALL FUNCTION 'SCMS_BASE64_ENCODE_STR'",
    '  EXPORTING INPUT = P IMPORTING OUTPUT = B.',
    'N = STRLEN( B ).',
    "WRITE: / 'B64BEGIN'.",
    'WHILE K < N.',
    '  IF K + 70 <= N. X = B+K(70). ELSE. X = B+K. ENDIF.',
    '  WRITE: / X. ADD 70 TO K.',
    'ENDWHILE.',
    "WRITE: / 'B64END'.",
  ];
  if (a.some(l => l.length > 72)) throw new Error('>72 ' + a.find(l => l.length > 72));
  const r = await HANDLERS.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: a.map(LINE => ({ LINE })) } });
  if (r.result.ERRORMESSAGE) throw new Error(r.result.ERRORMESSAGE);
  const w = r.result.WRITES.map(x => x.ZEILE.trim());
  const s = w.indexOf('B64BEGIN'), e = w.indexOf('B64END');
  const pdf = `${outDir}/form_var1_${v}.pdf`;
  writeFileSync(pdf, Buffer.from(w.slice(s + 1, e).join(''), 'base64'));
  const text = execFileSync('pdftotext', ['-layout', pdf, '-']).toString();
  execFileSync('pdftoppm', ['-png', '-r', '100', '-singlefile', pdf, pdf.replace(/\.pdf$/, '')]);
  const found = text.split(/\s+/).includes(v);
  res.push({ var1: v, rc: w.find(x => x.startsWith('RC')), found, text: text.replace(/\s+/g, ' ').trim().slice(0, 150) });
  console.log(JSON.stringify(res.at(-1)));
}
writeFileSync(`${outDir}/form_var1_results.json`, JSON.stringify(res, null, 1));
