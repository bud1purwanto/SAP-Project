// Ubah/lengkapi LIMU REPS ZMAP_COA_MIC -> R3TR PROG ZMAP_COA_MIC di task TRDK925090 (CR TRDK925089) DEV (perintah Baginda 17 Des 2026)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

await serverManager.loadConfig();
await serverManager.setActiveServer('Development AIX');

const rt = async (t, w, f) => {
  const r = await call_function({
    function_name: 'RFC_READ_TABLE',
    parameters: {
      QUERY_TABLE: t,
      DELIMITER: '|',
      OPTIONS: w.map((TEXT) => ({ TEXT })),
      FIELDS: f.map((FIELDNAME) => ({ FIELDNAME })),
    },
  });
  return (r.result?.DATA || []).map((x) => x.WA.split('|').map((s) => s.trim()).join(' | '));
};

const e070Before = await rt('E070', ["TRKORR IN ('TRDK925089','TRDK925090')"], ['TRKORR', 'TRFUNCTION', 'TRSTATUS', 'AS4USER', 'STRKORR']);
console.log('E070 sebelum:', e070Before);
for (const row of e070Before) {
  const parts = row.split(' | ');
  if (parts[2] !== 'D') {
    throw new Error('Abort: request/task bukan Modifiable (D): ' + row);
  }
}
if (e070Before.length !== 2) {
  throw new Error('Abort: E070 tidak lengkap: ' + JSON.stringify(e070Before));
}

console.log('E071 task TRDK925090 sebelum:', await rt('E071', ["TRKORR = 'TRDK925090'"], ['AS4POS', 'PGMID', 'OBJECT', 'OBJ_NAME', 'LOCKFLAG']));

const L = [
  'REPORT ZTMP_COA_BIND_90.',
  'DATA: LT_E071  TYPE STANDARD TABLE OF E071,',
  '      LS_E071  TYPE E071,',
  '      LT_E071K TYPE STANDARD TABLE OF E071K.',
  'CLEAR LS_E071.',
  "LS_E071-TRKORR   = 'TRDK925090'.",
  "LS_E071-PGMID    = 'R3TR'.",
  "LS_E071-OBJECT   = 'PROG'.",
  "LS_E071-OBJ_NAME = 'ZMAP_COA_MIC'.",
  'APPEND LS_E071 TO LT_E071.',
  "CALL FUNCTION 'TR_APPEND_TO_COMM_OBJS_KEYS'",
  '  EXPORTING',
  "    WI_TRKORR = 'TRDK925090'",
  '  TABLES',
  '    WT_E071   = LT_E071',
  '    WT_E071K  = LT_E071K',
  '  EXCEPTIONS',
  '    OTHERS    = 1.',
  "WRITE: / 'APPEND_RC', SY-SUBRC.",
  'IF SY-SUBRC <> 0.',
  '  WRITE: / SY-MSGID, SY-MSGNO, SY-MSGV1, SY-MSGV2.',
  'ELSE.',
  "  CALL FUNCTION 'TR_SORT_AND_COMPRESS_COMM'",
  '    EXPORTING',
  "      IV_TRKORR = 'TRDK925090'",
  "      IV_DIALOG = ' '",
  '    EXCEPTIONS',
  '      OTHERS    = 1.',
  "  WRITE: / 'COMP_RC', SY-SUBRC.",
  '  IF SY-SUBRC <> 0.',
  '    WRITE: / SY-MSGID, SY-MSGNO, SY-MSGV1, SY-MSGV2.',
  '  ENDIF.',
  'ENDIF.',
];

for (const l of L) {
  if (l.length > 72) throw new Error('line > 72: ' + l);
}

const r = await call_function({
  function_name: 'RFC_ABAP_INSTALL_AND_RUN',
  parameters: { PROGRAM: L.map((LINE) => ({ LINE })), WRITES: [] },
});
console.log('RUN:', (r.result?.WRITES || []).map((w) => w.ZEILE.trim()).join(' / '), r.result?.ERRORMESSAGE || '');
console.log('E071 task TRDK925090 sesudah:', await rt('E071', ["TRKORR = 'TRDK925090'"], ['AS4POS', 'PGMID', 'OBJECT', 'OBJ_NAME', 'LOCKFLAG']));
console.log('E071 ZMAP_COA_MIC lock:', await rt('E071', ["OBJ_NAME LIKE 'ZMAP_COA_MIC%'", "AND LOCKFLAG = 'X'"], ['TRKORR', 'AS4POS', 'PGMID', 'OBJECT', 'OBJ_NAME', 'LOCKFLAG']));
process.exit(0);
