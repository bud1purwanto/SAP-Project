import fs from 'node:fs';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';

const root = 'subproject/ZMAP_TYPE';
const program = 'ZMAP_TYPE';
const base = fs.readFileSync(`${root}/outputs/ZMAP_TYPE_sandbox-new_first_activation_20261222.abap`, 'utf8');
const candidate = fs.readFileSync(`${root}/src/ZMAP_TYPE.abap`, 'utf8');
const target = await HANDLERS.set_active_server({ server_ref: 'sandbox-new' });
if (target.mode !== 'LIVE' || target.active_server !== 'Sandbox New Company' || target.sid !== 'TRS') {
  throw Error('Unexpected SAP target: ' + JSON.stringify(target));
}
async function readCurrent() {
  const current = await HANDLERS.read_program({ program_name: program });
  if (current.mode !== 'LIVE' || current.active_server !== target.active_server || typeof current.source !== 'string') {
    throw Error('Could not verify SAP source');
  }
  return current;
}
if ((await readCurrent()).source !== base) throw Error('SAP source changed since backup');
if (candidate.split('\n').some(line => line.length > 255)) throw Error('ABAPTXT255 limit exceeded');
const write = await HANDLERS.call_function({
  function_name: 'Z_RFC_PROGRAM_UPDATE',
  parameters: {
    IV_PROGRAM_NAME: program, IV_PACKAGE: '$TMP', IV_CORRNUMBER: ' ',
    IT_SOURCE: candidate.split('\n').map(LINE => ({ LINE })),
  },
});
console.log(JSON.stringify({ success: write.result?.EV_SUCCESS, message: write.result?.EV_MESSAGE ?? write.error }));
if (write.result?.EV_SUCCESS !== 'X') throw Error('SAP source activation was not confirmed');
const active = await readCurrent();
const normalize = source => source.split('\n').map(line => line.trimEnd()).join('\n').trimEnd();
if (normalize(active.source) !== normalize(candidate)) throw Error('Readback differs from candidate');
console.log(`Active source verified: ${active.line_count} lines`);

const activateCode = [
  'REPORT ZTMP_ZMAP_CUA_ACT.',
  'DATA LT_OBJECTS TYPE STANDARD TABLE OF DWINACTIV.',
  "SELECT * INTO TABLE LT_OBJECTS FROM DWINACTIV",
  "  WHERE OBJECT = 'CUAD' AND OBJ_NAME = 'ZMAP_TYPE'",
  '    AND UNAME = SY-UNAME.',
  'IF SY-SUBRC <> 0.',
  "  WRITE / 'NO OWN INACTIVE CUA'.",
  '  RETURN.',
  'ENDIF.',
  "CALL FUNCTION 'RS_WORKING_OBJECTS_ACTIVATE'",
  "  EXPORTING WITH_POPUP = SPACE SUPPRESS_ENQUEUE = SPACE",
  '  TABLES OBJECTS = LT_OBJECTS',
  '  EXCEPTIONS EXCECUTION_ERROR = 1 CANCELLED = 2',
  '             INSERT_INTO_CORR_ERROR = 3 OTHERS = 4.',
  "WRITE: / 'CUA ACT RC', SY-SUBRC, SY-MSGID, SY-MSGNO.",
];
const result = await HANDLERS.call_function({
  function_name: 'RFC_ABAP_INSTALL_AND_RUN',
  parameters: { PROGRAM: activateCode.map(LINE => ({ LINE })), WRITES: [] },
});
const messages = result.result?.WRITES?.map(row => row.ZEILE.trim()) ?? [];
console.log(JSON.stringify({ messages, error: result.result?.ERRORMESSAGE ?? result.error }));
if (!messages.some(line => /^CUA ACT RC\s+0(?:\s|$)/.test(line))) {
  throw Error('CUA activation requires verification');
}
