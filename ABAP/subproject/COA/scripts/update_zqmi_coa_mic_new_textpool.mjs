// Populate TEXTPOOL (bahasa 'E') untuk ZQMI_COA_MIC_NEW di sandbox-new (TRS 130)
// dari baseline ZMAP_COA_MIC (21 entri) + TEXT-UPL + S_NMAT (total 23 entri).
// Usage: node scripts/update_zqmi_coa_mic_new_textpool.mjs
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const TARGET = 'sandbox-new';
if (TARGET !== 'sandbox-new') {
  throw new Error('Target write wajib sandbox-new!');
}

const source = [
  'REPORT ZTMP_ZQMI_COA_MIC_NEW_TP.',
  'DATA: LT_TP    TYPE STANDARD TABLE OF TEXTPOOL,',
  '      LT_CHECK TYPE STANDARD TABLE OF TEXTPOOL,',
  '      LS_TP    TYPE TEXTPOOL,',
  '      LV_CNT   TYPE I,',
  '      LV_INS   TYPE SY-SUBRC,',
  '      LV_GEN   TYPE SY-SUBRC,',
  '      LV_RB    TYPE SY-SUBRC.',
  "READ TEXTPOOL 'ZMAP_COA_MIC' INTO LT_TP LANGUAGE 'E'.",
  'IF SY-SUBRC <> 0.',
  "  WRITE: / 'BASE_READ_ERR', SY-SUBRC.",
  '  RETURN.',
  'ENDIF.',
  'DESCRIBE TABLE LT_TP LINES LV_CNT.',
  'IF LV_CNT < 20.',
  "  WRITE: / 'BASE_COUNT_ERR', LV_CNT.",
  '  RETURN.',
  'ENDIF.',
  "READ TABLE LT_TP TRANSPORTING NO FIELDS WITH KEY ID = 'I' KEY = 'UPL'.",
  'IF SY-SUBRC <> 0.',
  '  CLEAR LS_TP.',
  "  LS_TP-ID     = 'I'.",
  "  LS_TP-KEY    = 'UPL'.",
  "  LS_TP-ENTRY  = 'Upload File'.",
  '  LS_TP-LENGTH = 11.',
  '  APPEND LS_TP TO LT_TP.',
  'ENDIF.',
  "READ TABLE LT_TP TRANSPORTING NO FIELDS",
  "  WITH KEY ID = 'S' KEY = 'S_NMAT'.",
  'IF SY-SUBRC <> 0.',
  '  CLEAR LS_TP.',
  "  LS_TP-ID     = 'S'.",
  "  LS_TP-KEY    = 'S_NMAT'.",
  "  LS_TP-ENTRY+8(30) = 'Material'.",
  '  LS_TP-LENGTH = 16.',
  '  APPEND LS_TP TO LT_TP.',
  'ENDIF.',
  'SORT LT_TP BY ID KEY.',
  "INSERT TEXTPOOL 'ZQMI_COA_MIC_NEW' FROM LT_TP LANGUAGE 'E'.",
  'LV_INS = SY-SUBRC.',
  'COMMIT WORK AND WAIT.',
  "GENERATE REPORT 'ZQMI_COA_MIC_NEW'.",
  'LV_GEN = SY-SUBRC.',
  "READ TEXTPOOL 'ZQMI_COA_MIC_NEW' INTO LT_CHECK LANGUAGE 'E'.",
  'LV_RB = SY-SUBRC.',
  'DESCRIBE TABLE LT_CHECK LINES LV_CNT.',
  "WRITE: / 'INSERT_RC', LV_INS.",
  "WRITE: / 'GEN_RC', LV_GEN.",
  "WRITE: / 'READBACK_RC', LV_RB.",
  "WRITE: / 'TOTAL_COUNT', LV_CNT.",
  'LOOP AT LT_CHECK INTO LS_TP.',
  "  WRITE: / LS_TP-ID, '|', LS_TP-KEY, '|', LS_TP-ENTRY.",
  'ENDLOOP.',
];

for (const line of source) {
  if (line.length > 72) {
    throw new Error(`ABAP line exceeds 72 chars (${line.length}): ${line}`);
  }
}

await serverManager.loadConfig();
const srv = await serverManager.setActiveServer(TARGET);
if (!srv.connected) {
  throw new Error(srv.connect_error || 'SAP not connected');
}

const res = await call_function({
  function_name: 'RFC_ABAP_INSTALL_AND_RUN',
  parameters: { PROGRAM: source.map((LINE) => ({ LINE })), WRITES: [] },
});

if (res.error || res.result?.ERRORMESSAGE) {
  throw new Error(res.error || res.result?.ERRORMESSAGE);
}

const writes = (res.result?.WRITES || []).map((w) => w.ZEILE.trimEnd());
console.log(writes.join('\n'));
process.exit(0);
