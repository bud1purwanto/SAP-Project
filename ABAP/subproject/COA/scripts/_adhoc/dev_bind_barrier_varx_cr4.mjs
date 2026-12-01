// Ikat LIMU VARX ZQMI_PENDING_BARRIER PENDING ke task TRDK924627 / CR TRDK924626 (atas perintah Baginda 1 Des 2026)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const L = [
  'REPORT ZTMP_COA_BINDVAR.',
  'DATA: LT_E071  TYPE STANDARD TABLE OF E071,',
  '      LS_E071  TYPE E071,',
  '      LT_E071K TYPE STANDARD TABLE OF E071K,',
  '      LV_OBJ   TYPE TROBJ_NAME.',
  "LV_OBJ(40)   = 'ZQMI_PENDING_BARRIER'.",
  "LV_OBJ+40(7) = 'PENDING'.",
  'CLEAR LS_E071.',
  "LS_E071-TRKORR   = 'TRDK924627'.",
  "LS_E071-PGMID    = 'LIMU'.",
  "LS_E071-OBJECT   = 'VARX'.",
  'LS_E071-OBJ_NAME = LV_OBJ.',
  'APPEND LS_E071 TO LT_E071.',
  "CALL FUNCTION 'TR_APPEND_TO_COMM_OBJS_KEYS'",
  '  EXPORTING',
  "    WI_TRKORR = 'TRDK924627'",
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

for (const l of L) if (l.length > 72) throw new Error('line > 72: ' + l);

await serverManager.loadConfig();
await serverManager.setActiveServer('dev');
const r = await call_function({
  function_name: 'RFC_ABAP_INSTALL_AND_RUN',
  parameters: { PROGRAM: L.map((LINE) => ({ LINE })) },
});
console.log('RUN:', (r.result?.WRITES || []).map((w) => w.ZEILE).join('\n'), r.result?.ERRORMESSAGE || '');

// Verify E071 readback
const c = serverManager.getClient();
const v = await c.invoke('RFC_READ_TABLE', {
  QUERY_TABLE: 'E071',
  DELIMITER: '|',
  OPTIONS: [{ TEXT: "TRKORR = 'TRDK924627' AND OBJECT = 'VARX'" }],
  FIELDS: [{ FIELDNAME: 'AS4POS' }, { FIELDNAME: 'PGMID' }, { FIELDNAME: 'OBJECT' }, { FIELDNAME: 'OBJ_NAME' }, { FIELDNAME: 'LOCKFLAG' }],
});
console.log('E071 TRDK924627 VARX:', JSON.stringify(v.result?.DATA || [], null, 2));
process.exit(0);
