import { readFileSync } from 'node:fs';
import { HANDLERS as sap } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';

const target = await sap.set_active_server({ server_ref: 'sandbox-new' });
if (target.mode !== 'LIVE' || target.active_server !== 'Sandbox New Company') {
  throw new Error('Target uji harus sandbox-new live');
}
const source = readFileSync(new URL('../src/ZMAP_COA_MIC.abap', import.meta.url), 'utf8').trimEnd();
const literal = (value) => "'" + value.replace(/'/g, "''") + "'";
async function run(lines) {
  if (lines.some(line => line.length > 72)) throw new Error('PROGTAB lebih dari 72 karakter');
  const response = await sap.call_function({
    function_name: 'RFC_ABAP_INSTALL_AND_RUN',
    parameters: { PROGRAM: lines.map(LINE => ({ LINE })), WRITES: [] }
  });
  const error = response.error || response.result?.ERRORMESSAGE;
  if (error) throw new Error(error);
  return (response.result?.WRITES ?? []).map(({ ZEILE }) => ZEILE.trim());
}

const syntaxProgram = [
  'REPORT ZCOA_REVIEW_SYNTAX.',
  'TYPES TL(255).',
  'DATA: LT TYPE TABLE OF TL, LS TYPE TL, LV_MSG TYPE STRING,',
  '      LV_LINE TYPE I, LV_WORD TYPE STRING.',
];
for (const line of source.split('\n')) {
  if (line.length > 255) throw new Error('Source lebih dari 255 karakter');
  syntaxProgram.push('CLEAR LS.');
  for (let offset = 0; offset < line.length; offset += 28) {
    const chunk = line.slice(offset, offset + 28);
    syntaxProgram.push(`LS+${offset}(${chunk.length}) = ${literal(chunk)}.`);
  }
  syntaxProgram.push('APPEND LS TO LT.');
}
syntaxProgram.push(
  'SYNTAX-CHECK FOR LT MESSAGE LV_MSG LINE LV_LINE WORD LV_WORD',
  "  PROGRAM 'ZMAP_COA_MIC'.",
  "WRITE: / 'SYNTAX', SY-SUBRC, LV_LINE, LV_MSG."
);
const syntax = await run(syntaxProgram);
console.log(syntax.join('\n'));
if (!syntax.some(line => /^SYNTAX\s+0\s+0/.test(line))) throw new Error('Syntax check gagal');

const sourceBlock = (start, end) => source.slice(source.indexOf(start), source.indexOf(end)).trim();
const form = (name) => {
  const start = source.indexOf('\nFORM ' + name) + 1;
  if (start === 0) throw new Error('FORM tidak ditemukan: ' + name);
  return source.slice(start, source.indexOf('ENDFORM.', start) + 8);
};

const fixture = [
  'REPORT ZCOA_REVIEW_TEST.',
  sourceBlock('TYPES: BEGIN OF TY_NV_ALL.', 'TYPES: BEGIN OF TY_NV_V,'),
  sourceBlock('TYPES: BEGIN OF TY_NV_HISTORY,', 'DATA: GT_NV_ALL'),
  'TYPES TY_NV_T_ID TYPE STANDARD TABLE OF I WITH DEFAULT KEY.',
  'DATA: GT_NV_ALL TYPE TABLE OF TY_NV_ALL, GT_NV_MIC TYPE I,',
  '      GO_NV_GRID_I TYPE I, GV_NV_RO TYPE C, GV_NV_DIRTY TYPE C,',
  '      GV_NV_GCHG TYPE C, GV_POPUP TYPE I, GV_ANSWER TYPE C,',
  '      GV_OK TYPE C, GV_FAIL TYPE I, GS_A TYPE TY_NV_ALL,',
  '      GS_BASE TYPE ZMAP_COA, GS_HIST TYPE TY_NV_HISTORY.',
  'FIELD-SYMBOLS <A> TYPE TY_NV_ALL.',
  'START-OF-SELECTION.',
  "  GS_A-MATNR = 'TEST1'. GS_A-MIC = 'MIC1'. GS_A-STAT = 'U'.",
  "  GS_A-LOWER_LIMIT = '40'. GS_A-ROWID = 1.",
  '  APPEND GS_A TO GT_NV_ALL.',
  '  MOVE-CORRESPONDING GS_A TO GS_BASE.',
  "  GS_BASE-LOWER_LIMIT = '38'.",
  '  INSERT GS_BASE INTO TABLE GT_NV_BASE.',
  '  PERFORM NV_REVIEW_SAVE CHANGING GV_OK.',
  "  IF GV_OK = 'X' AND GV_POPUP = 0. WRITE / 'PASS single'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  "  GS_A-KUNNR = '100'. GS_A-STAT = 'N'. GS_A-ROWID = 2.",
  '  APPEND GS_A TO GT_NV_ALL.',
  '  PERFORM NV_REVIEW_SAVE CHANGING GV_OK.',
  "  IF GV_OK IS INITIAL AND GV_POPUP = 1. WRITE / 'PASS multi'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  '  DELETE GT_NV_ALL INDEX 1.',
  '  PERFORM NV_REVIEW_SAVE CHANGING GV_OK.',
  "  IF GV_OK IS INITIAL AND GV_POPUP = 2. WRITE / 'PASS switch'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  "  GS_A-KUNNR = '100'. GS_A-STAT = 'U'.",
  "  GS_A-DELETION = 'X'. MODIFY GT_NV_ALL FROM GS_A INDEX 1.",
  '  CLEAR GS_A-DELETION. MOVE-CORRESPONDING GS_A TO GS_BASE.',
  '  INSERT GS_BASE INTO TABLE GT_NV_BASE.',
  '  PERFORM NV_REVIEW_SAVE CHANGING GV_OK.',
  "  IF GV_OK IS INITIAL AND GV_POPUP = 3. WRITE / 'PASS fallback'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  '  CLEAR GT_NV_ALL.',
  "  CLEAR GS_A-KUNNR. GS_A-ROWID = 1. GS_A-LOWER_LIMIT = '40'.",
  '  APPEND GS_A TO GT_NV_ALL.',
  "  GS_A-ROWID = 2. GS_A-STAT = 'N'. GS_A-MIC = 'NEW'.",
  '  APPEND GS_A TO GT_NV_ALL.',
  '  PERFORM NV_RESTORE_SELECTED.',
  '  READ TABLE GT_NV_ALL ASSIGNING <A> INDEX 1.',
  "  IF <A>-LOWER_LIMIT = '40'. WRITE / 'PASS cancel'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  "  GV_ANSWER = 'X'.",
  '  PERFORM NV_RESTORE_SELECTED.',
  "  IF <A>-LOWER_LIMIT = '38' AND <A>-STAT IS INITIAL",
  "    AND GV_NV_DIRTY = 'X'. WRITE / 'PASS restore pending'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  '  GO_NV_GRID_I = 2.',
  '  PERFORM NV_RESTORE_SELECTED.',
  "  IF LINES( GT_NV_ALL ) = 1 AND GV_NV_DIRTY IS INITIAL.",
  "    WRITE / 'PASS drop pending insert'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  '  CLEAR: GT_NV_ALL, GT_NV_BASE, GT_NV_HISTORY, GS_A.',
  "  SELECT SINGLE * FROM ZMAP_COA INTO GS_BASE WHERE DELETION = ''.",
  '  IF SY-SUBRC <> 0. ADD 1 TO GV_FAIL. RETURN. ENDIF.',
  '  MOVE-CORRESPONDING GS_BASE TO GS_A.',
  '  GS_A-ROWID = 1. APPEND GS_A TO GT_NV_ALL.',
  '  INSERT GS_BASE INTO TABLE GT_NV_BASE.',
  '  MOVE-CORRESPONDING GS_BASE TO GS_HIST.',
  '  GS_HIST-BEFORE = GS_BASE. GS_HIST-AFTER = GS_BASE.',
  "  IF GS_BASE-LOWER_LIMIT = '38'. GS_HIST-BEFORE-LOWER_LIMIT = '39'.",
  "  ELSE. GS_HIST-BEFORE-LOWER_LIMIT = '38'. ENDIF.",
  '  INSERT GS_HIST INTO TABLE GT_NV_HISTORY.',
  '  GO_NV_GRID_I = 1. PERFORM NV_RESTORE_SELECTED.',
  '  READ TABLE GT_NV_ALL ASSIGNING <A> INDEX 1.',
  '  IF <A>-LOWER_LIMIT = GS_HIST-BEFORE-LOWER_LIMIT',
  "    AND <A>-STAT = 'U'. WRITE / 'PASS restore saved'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  '  MOVE-CORRESPONDING GS_BASE TO <A>. CLEAR <A>-STAT.',
  "  GS_HIST-IS_NEW = 'X'. MODIFY TABLE GT_NV_HISTORY FROM GS_HIST.",
  '  PERFORM NV_RESTORE_SELECTED.',
  "  IF <A>-DELETION = 'X' AND <A>-STAT = 'U'.",
  "    WRITE / 'PASS restore saved insert'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  '  MOVE-CORRESPONDING GS_BASE TO <A>. CLEAR <A>-STAT.',
  "  IF GS_BASE-LOWER_LIMIT = 'ALT'.",
  "    GS_HIST-AFTER-LOWER_LIMIT = 'OTHER'.",
  "  ELSE. GS_HIST-AFTER-LOWER_LIMIT = 'ALT'. ENDIF.",
  '  MODIFY TABLE GT_NV_HISTORY FROM GS_HIST.',
  '  PERFORM NV_RESTORE_SELECTED.',
  "  IF <A>-DELETION <> 'X' AND <A>-STAT IS INITIAL.",
  "    WRITE / 'PASS conflict'.",
  '  ELSE. ADD 1 TO GV_FAIL. ENDIF.',
  "  WRITE: / 'FAILURES', GV_FAIL.",
  form('NV_REVIEW_SAVE'),
  form('NV_RESTORE_SELECTED'),
  form('NV_REVIEW_DIFF'),
  'FORM NV_REVIEW_POPUP USING PV_TITLE TYPE LVC_TITLE',
  '    CHANGING CT_REVIEW TYPE TY_NV_T_REVIEW CV_OK TYPE C.',
  '  IF CT_REVIEW IS NOT INITIAL. ADD 1 TO GV_POPUP. ENDIF.',
  '  CV_OK = GV_ANSWER.',
  'ENDFORM.',
  'FORM NV_GET_SEL USING PV_GRID TYPE I PV_TABLE TYPE I',
  '    CHANGING CT_ID TYPE TY_NV_T_ID.',
  '  IF PV_GRID > 0. APPEND PV_GRID TO CT_ID.',
  '  ELSE. APPEND 1 TO CT_ID. ENDIF.',
  'ENDFORM.',
  'FORM NV_ADD_COL USING PV_FIELD TYPE C PV_COLOR TYPE I',
  '    CHANGING CT_COL TYPE LVC_T_SCOL.',
  'ENDFORM.',
];
const lines = fixture.join('\n').split('\n').filter(line => !line.startsWith('*')).flatMap(line => {
  if (line.length <= 72) return [line];
  const at = line.lastIndexOf(' ', 72);
  if (at <= 5 || line.slice(0, at).split("'").length % 2 === 0) {
    throw new Error('Harness source terlalu panjang: ' + line);
  }
  return [line.slice(0, at), '    ' + line.slice(at + 1)];
});
const result = await run(lines);
console.log(result.join('\n'));
if (result.filter(line => line.startsWith('PASS ')).length !== 10 ||
    !result.some(line => /^FAILURES\s+0$/.test(line))) throw new Error('Ada uji regresi yang gagal');
