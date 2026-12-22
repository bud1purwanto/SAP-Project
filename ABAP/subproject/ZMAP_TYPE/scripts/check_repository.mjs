import fs from 'node:fs';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';

const stage = process.argv[2];
if (!['before', 'after', 'inactive', 'p_exclude', 'tiga_panel', 'tambah'].includes(stage)) throw Error('Use before, after, inactive or p_exclude');
const target = await HANDLERS.set_active_server({ server_ref: 'sandbox-new' });
if (target.mode !== 'LIVE' || target.active_server !== 'Sandbox New Company') {
  throw Error('Unexpected target');
}
const bootstrap = `REPORT ZTMP_ZMAP_CUA_CHECK.
DATA: LS_ADM TYPE RSMPE_ADM, LT_STA TYPE TABLE OF RSMPE_STAT,
      LS_STA TYPE RSMPE_STAT, LT_FUN TYPE TABLE OF RSMPE_FUNT,
      LT_MEN TYPE TABLE OF RSMPE_MEN, LT_MTX TYPE TABLE OF RSMPE_MNLT,
      LT_ACT TYPE TABLE OF RSMPE_ACT, LT_BUT TYPE TABLE OF RSMPE_BUT,
      LT_PFK TYPE TABLE OF RSMPE_PFK, LT_SET TYPE TABLE OF RSMPE_STAF,
      LT_DOC TYPE TABLE OF RSMPE_ATRT, LT_TIT TYPE TABLE OF RSMPE_TITT,
      LT_POOL TYPE TABLE OF TEXTPOOL, LV_XML TYPE XSTRING,
      LV_OUT TYPE STRING, LV_CHUNK TYPE C LENGTH 64.
CALL FUNCTION 'RS_CUA_INTERNAL_FETCH'
  EXPORTING PROGRAM = 'ZMAP_TYPE' LANGUAGE = 'E'
    STATE = '${stage === 'inactive' ? 'I' : 'A'}'
  IMPORTING ADM = LS_ADM
  TABLES STA = LT_STA FUN = LT_FUN MEN = LT_MEN MTX = LT_MTX
         ACT = LT_ACT BUT = LT_BUT PFK = LT_PFK SET = LT_SET
         DOC = LT_DOC TIT = LT_TIT
  EXCEPTIONS OTHERS = 1.
IF SY-SUBRC <> 0.
  WRITE / 'CUA FETCH FAILED'.
  RETURN.
ENDIF.
LOOP AT LT_STA INTO LS_STA.
  WRITE: / 'STATUS', LS_STA-CODE.
ENDLOOP.
READ TEXTPOOL 'ZMAP_TYPE' INTO LT_POOL LANGUAGE 'E' STATE 'A'.
CALL TRANSFORMATION ID SOURCE ADM = LS_ADM STA = LT_STA
  FUN = LT_FUN MEN = LT_MEN MTX = LT_MTX ACT = LT_ACT BUT = LT_BUT
  PFK = LT_PFK SETS = LT_SET DOC = LT_DOC TIT = LT_TIT POOL = LT_POOL
  RESULT XML LV_XML.
CALL FUNCTION 'SCMS_BASE64_ENCODE_STR'
  EXPORTING INPUT = LV_XML IMPORTING OUTPUT = LV_OUT.
WHILE STRLEN( LV_OUT ) > 64.
  LV_CHUNK = LV_OUT(64).
  WRITE: / 'XML', LV_CHUNK.
  LV_OUT = LV_OUT+64.
ENDWHILE.
WRITE: / 'XML', LV_OUT.`;
const lines = bootstrap.split('\n');
if (lines.some(line => line.length > 72)) throw Error('PROGTAB line too long');
const r = await HANDLERS.call_function({
  function_name: 'RFC_ABAP_INSTALL_AND_RUN',
  parameters: { PROGRAM: lines.map(LINE => ({ LINE })), WRITES: [] },
});
const writes = r.result?.WRITES?.map(row => row.ZEILE.trim()) ?? [];
const statuses = writes.filter(line => line.startsWith('STATUS'));
const xml = Buffer.from(writes.filter(line => line.startsWith('XML ')).map(line => line.slice(4).trim()).join(''), 'base64').toString('utf8');
if (!xml.includes('</asx:abap>') || statuses.length === 0) {
  throw Error(JSON.stringify({message:r.result?.ERRORMESSAGE, writes:writes.slice(0,6), error:r.error}));
}
fs.writeFileSync(`subproject/ZMAP_TYPE/outputs/ZMAP_TYPE_sandbox-new_${stage}_panel_repository.xml`,xml);
console.log(statuses.join('\n'));
