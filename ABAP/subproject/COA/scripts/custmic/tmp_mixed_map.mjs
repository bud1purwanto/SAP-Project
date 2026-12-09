// node tmp_mixed_map.mjs add|del|show  -> mapping customer SEMENTARA SRAABI/1141100118 (sandbox-new)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const mode = process.argv[2];
await serverManager.loadConfig(); await serverManager.setActiveServer('sandbox-new');
const head = ['REPORT ZTMP_MIXMAP.',
'DATA: LT TYPE STANDARD TABLE OF ZMAP_COA, LS TYPE ZMAP_COA, LV_N TYPE I.'];
const add = [
"SELECT COUNT(*) FROM ZMAP_COA INTO LV_N WHERE MATNR = 'SRAABI'",
"  AND KUNNR = '1141100118'.",
"IF LV_N > 0. WRITE: / '#ERR sudah ada', LV_N. RETURN. ENDIF.",
"SELECT * FROM ZMAP_COA INTO TABLE LT WHERE MATNR = 'SRAABI'",
"  AND KUNNR = ' ' AND DELETION <> 'X'.",
"DELETE LT WHERE MIC = 'PAABTH00'.",
'LOOP AT LT INTO LS.',
"  LS-KUNNR = '1141100118'. LS-USNAM = 'ZTMPMIX'.",
"  LS-CPUDT = SY-DATUM. LS-CPUTM = SY-UZEIT.",
"  IF LS-MIC = 'SAABSTTR'.",
"    LS-SEQ_NO = '001'. LS-LOWER_LIMIT = '39'. LS-UPPER_LIMIT = '43'.",
'  ENDIF.',
'  MODIFY LT FROM LS.',
'ENDLOOP.',
'INSERT ZMAP_COA FROM TABLE LT.',
"WRITE: / '#ADD', SY-SUBRC, SY-DBCNT. COMMIT WORK."];
const del = [
"DELETE FROM ZMAP_COA WHERE MATNR = 'SRAABI' AND KUNNR = '1141100118'",
"  AND USNAM = 'ZTMPMIX'.",
"WRITE: / '#DEL', SY-SUBRC, SY-DBCNT. COMMIT WORK."];
const show = [
"SELECT * FROM ZMAP_COA INTO TABLE LT WHERE KUNNR = '1141100118'.",
"LV_N = lines( LT ). WRITE: / '#ROWS', LV_N.",
'LOOP AT LT INTO LS.',
"  WRITE: / '#R', LS-MATNR, LS-MIC, LS-SEQ_NO, LS-LOWER_LIMIT,",
'    LS-UPPER_LIMIT, LS-USNAM.',
'ENDLOOP.'];
const src = [...head, ...({add, del, show}[mode])];
if (src.some(l => l.length > 72)) throw new Error('>72');
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })), WRITES: [] } });
console.log(r.result?.ERRORMESSAGE || '');
(r.result?.WRITES || []).map(x => x.ZEILE.trimEnd()).filter(l => l.includes('#')).forEach(l => console.log(l.replace(/\s+/g, ' ')));
process.exit(0);
