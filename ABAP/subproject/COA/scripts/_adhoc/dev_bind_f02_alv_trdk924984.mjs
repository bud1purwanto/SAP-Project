// Ikat R3TR PROG ZQMI_COA_F02 dan ZQMI_COA_ALV ke task TRDK924984 (CR TRDK924983) di DEV (perintah Baginda 7 Des 2026)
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

console.log('E071 task TRDK924984 sebelum:', await rt('E071', ["TRKORR = 'TRDK924984'"], ['AS4POS', 'PGMID', 'OBJECT', 'OBJ_NAME', 'LOCKFLAG']));

const L = [
  'REPORT ZTMP_COA_BIND_984.',
  'DATA: LT_E071  TYPE STANDARD TABLE OF E071,',
  '      LS_E071  TYPE E071,',
  '      LT_E071K TYPE STANDARD TABLE OF E071K.',
  'CLEAR LS_E071.',
  "LS_E071-TRKORR   = 'TRDK924984'.",
  "LS_E071-PGMID    = 'R3TR'.",
  "LS_E071-OBJECT   = 'PROG'.",
  "LS_E071-OBJ_NAME = 'ZQMI_COA_F02'.",
  'APPEND LS_E071 TO LT_E071.',
  'CLEAR LS_E071.',
  "LS_E071-TRKORR   = 'TRDK924984'.",
  "LS_E071-PGMID    = 'R3TR'.",
  "LS_E071-OBJECT   = 'PROG'.",
  "LS_E071-OBJ_NAME = 'ZQMI_COA_ALV'.",
  'APPEND LS_E071 TO LT_E071.',
  "CALL FUNCTION 'TR_APPEND_TO_COMM_OBJS_KEYS'",
  '  EXPORTING',
  "    WI_TRKORR = 'TRDK924984'",
  '  TABLES',
  '    WT_E071   = LT_E071',
  '    WT_E071K  = LT_E071K',
  '  EXCEPTIONS',
  '    OTHERS    = 1.',
  "WRITE: / 'RC', SY-SUBRC.",
  'IF SY-SUBRC <> 0.',
  '  WRITE: / SY-MSGID, SY-MSGNO, SY-MSGV1, SY-MSGV2.',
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
console.log('E071 task TRDK924984 sesudah:', await rt('E071', ["TRKORR = 'TRDK924984'"], ['AS4POS', 'PGMID', 'OBJECT', 'OBJ_NAME', 'LOCKFLAG']));
process.exit(0);
