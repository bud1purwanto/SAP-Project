import { HANDLERS as sap } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tool-registry.js';

const request = 'TRDK925089';
const task = 'TRDK925090';
const existing = 'ZQMI_COA_F01';
const additions = ['ZQMI_COA', 'ZQMI_COA_ALV'];
const scope = [existing, ...additions];

async function read(table, fields, where) {
  const result = await sap.read_table({ table, fields, where, rowcount: 100 });
  if (!Array.isArray(result.rows)) throw new Error(`${table}: ${result.error || 'read failed'}`);
  return result.rows;
}

async function verifyStatus() {
  const rows = await read('E070', ['TRKORR', 'TRFUNCTION', 'TRSTATUS', 'AS4USER', 'STRKORR'],
    [`TRKORR IN ('${request}','${task}')`]);
  if (rows.length !== 2 || rows.some(row => row.TRSTATUS !== 'D' || row.AS4USER !== 'TRSTDEV')
    || !rows.some(row => row.TRKORR === request && row.TRFUNCTION === 'K')
    || !rows.some(row => row.TRKORR === task && row.STRKORR === request && row.TRFUNCTION === 'S')) {
    throw new Error('Request or task is not a modifiable TRSTDEV workbench transport');
  }
  return rows;
}

async function objects() {
  return read('E071', ['TRKORR', 'PGMID', 'OBJECT', 'OBJ_NAME', 'LOCKFLAG'],
    [`TRKORR IN ('${request}','${task}')`]);
}

function isBound(rows, name) {
  return rows.some(row => row.TRKORR === task && row.PGMID === 'R3TR'
    && row.OBJECT === 'PROG' && row.OBJ_NAME === name && row.LOCKFLAG === 'X');
}

try {
  const target = await sap.set_active_server({ server_ref: 'dev' });
  if (target.mode !== 'LIVE' || target.active_server !== 'Development AIX') throw new Error('Wrong server');
  await verifyStatus();
  const before = await objects();
  const locks = await read('E071', ['TRKORR', 'PGMID', 'OBJECT', 'OBJ_NAME', 'LOCKFLAG'],
    ["OBJ_NAME LIKE 'ZQMI_COA%'", "AND LOCKFLAG = 'X'"]);
  if (locks.length >= 100 || locks.some(row => ![request, task].includes(row.TRKORR))) {
    throw new Error('Existing COA lock in another transport or incomplete lock listing');
  }
  if (!isBound(before, existing)) throw new Error('F01 is not bound to the expected task');
  console.log('Before', JSON.stringify(before));

  const missing = additions.filter(name => !isBound(before, name));
  if (missing.length) {
    const lines = [
      'REPORT ZTMP_COA_BIND_003.',
      'DATA: LT_OBJ TYPE STANDARD TABLE OF E071, LS_OBJ TYPE E071,',
      '      LT_KEY TYPE STANDARD TABLE OF E071K, LV_COUNT TYPE I.',
      "IF SY-SYSID <> 'TRD' OR SY-MANDT <> '130' OR",
      "   SY-UNAME <> 'TRSTDEV'.",
      "  WRITE / 'ABORT_WRONG_SESSION'.",
      '  RETURN.',
      'ENDIF.',
      'SELECT COUNT( * ) FROM E070 INTO LV_COUNT',
      `  WHERE TRKORR IN ('${request}', '${task}')`,
      "    AND TRSTATUS = 'D' AND AS4USER = SY-UNAME.",
      'IF LV_COUNT <> 2.',
      "  WRITE / 'ABORT_TRANSPORT_STATUS'.",
      '  RETURN.',
      'ENDIF.',
      "WRITE: / 'START', SY-DATUM, SY-UZEIT.",
      ...missing.flatMap(name => [
        'CLEAR LS_OBJ.',
        `LS_OBJ-TRKORR = '${task}'.`,
        "LS_OBJ-PGMID = 'R3TR'. LS_OBJ-OBJECT = 'PROG'.",
        `LS_OBJ-OBJ_NAME = '${name}'.`,
        'APPEND LS_OBJ TO LT_OBJ.',
      ]),
      "CALL FUNCTION 'TR_APPEND_TO_COMM_OBJS_KEYS'",
      `  EXPORTING WI_TRKORR = '${task}'`,
      '  TABLES WT_E071 = LT_OBJ WT_E071K = LT_KEY',
      '  EXCEPTIONS OTHERS = 1.',
      "WRITE: / 'APPEND_RC', SY-SUBRC.",
      'IF SY-SUBRC <> 0.',
      '  WRITE: / SY-MSGID, SY-MSGNO, SY-MSGV1, SY-MSGV2.',
      '  RETURN.',
      'ENDIF.',
      "CALL FUNCTION 'TR_SORT_AND_COMPRESS_COMM'",
      `  EXPORTING IV_TRKORR = '${task}' IV_DIALOG = ' '`,
      '  EXCEPTIONS OTHERS = 1.',
      "WRITE: / 'COMP_RC', SY-SUBRC.",
      'IF SY-SUBRC <> 0.',
      '  WRITE: / SY-MSGID, SY-MSGNO, SY-MSGV1, SY-MSGV2.',
      'ENDIF.',
    ];
    if (lines.some(line => line.length > 72)) throw new Error('RFC input line exceeds 72 characters');
    const result = await sap.call_function({
      function_name: 'RFC_ABAP_INSTALL_AND_RUN',
      parameters: { PROGRAM: lines.map(LINE => ({ LINE })), WRITES: [] },
    });
    const output = (result.result?.WRITES || []).map(row => row.ZEILE.trim()).join('\n');
    console.log(output, result.result?.ERRORMESSAGE || result.error || '');
    if (!/APPEND_RC\s+0\b/.test(output) || !/COMP_RC\s+0\b/.test(output)) {
      throw new Error('CTS append/compress did not confirm success');
    }
  }

  const after = await objects();
  const statuses = await verifyStatus();
  console.log('After', JSON.stringify(after));
  console.log('Statuses', JSON.stringify(statuses));
  if (scope.some(name => !isBound(after, name))) throw new Error('Missing or unlocked object after readback');
  const inactive = await read('DWINACTIV', ['OBJECT', 'OBJ_NAME'], ["OBJ_NAME LIKE 'ZQMI_COA%'"]);
  console.log('Inactive', JSON.stringify(inactive));
} finally {
  await sap.set_active_server({ server_ref: 'sandbox-new' });
}
