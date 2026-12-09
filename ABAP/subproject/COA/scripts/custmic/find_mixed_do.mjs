// Cari DO dgn >=2 material: sebagian punya mapping customer, sebagian hanya umum.
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const srv = process.argv[2] || 'sandbox-new';
await serverManager.loadConfig(); await serverManager.setActiveServer(srv);
const src = [
'REPORT ZTMP_FINDMX LINE-SIZE 255.',
'TYPES: BEGIN OF TY, VBELN TYPE VBELN_VL, MATNR TYPE MATNR,',
'  KUNAG TYPE KUNAG, END OF TY.',
'DATA: LT TYPE SORTED TABLE OF TY WITH UNIQUE KEY VBELN MATNR,',
'      LS TYPE TY, LV_C TYPE I, LV_G TYPE I, LV_V TYPE VBELN_VL,',
'      LV_NC TYPE I, LV_NG TYPE I, LV_NM TYPE I, LV_K TYPE I,',
'      LV_TX TYPE STRING, LV_T1 TYPE STRING.',
'SELECT DISTINCT P~VBELN P~MATNR L~KUNAG INTO TABLE LT',
'  FROM LIPS AS P INNER JOIN LIKP AS L ON L~VBELN = P~VBELN',
"  WHERE P~CHARG <> ' ' AND P~VBELN LIKE '0085%'",
'    AND P~MATNR IN ( SELECT MATNR FROM ZMAP_COA ).',
"LV_C = lines( LT ). WRITE: / '#N', LV_C.",
'LOOP AT LT INTO LS.',
'  IF LS-VBELN <> LV_V.',
'    IF LV_NC > 0 AND LV_NG > 0 AND LV_K < 40.',
"      WRITE: / '#X', LV_V, LV_TX. LV_K = LV_K + 1.",
'    ENDIF.',
'    CLEAR: LV_NC, LV_NG, LV_TX. LV_V = LS-VBELN.',
'  ENDIF.',
'  SELECT COUNT(*) FROM ZMAP_COA INTO LV_C WHERE MATNR = LS-MATNR',
"    AND KUNNR = LS-KUNAG AND DELETION <> 'X'.",
'  SELECT COUNT(*) FROM ZMAP_COA INTO LV_G WHERE MATNR = LS-MATNR',
"    AND KUNNR = ' ' AND DELETION <> 'X'.",
'  IF LV_C > 0. LV_NC = LV_NC + 1.',
'  ELSEIF LV_G > 0. LV_NG = LV_NG + 1. ENDIF.',
'  LV_T1 = |{ LS-MATNR }:{ LS-KUNAG }:c{ LV_C }g{ LV_G }|.',
"  CONCATENATE LV_TX LV_T1 INTO LV_TX SEPARATED BY ' '.",
'ENDLOOP.',
'IF LV_NC > 0 AND LV_NG > 0.',
"  WRITE: / '#X', LV_V, LV_TX.",
'ENDIF.'];
const bad = src.filter(l => l.length > 72); if (bad.length) throw new Error('>72 ' + bad[0]);
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })), WRITES: [] } });
console.log(r.result?.ERRORMESSAGE || '');
(r.result?.WRITES || []).map(x => x.ZEILE.trimEnd()).filter(l => l.includes('#')).forEach(l => console.log(l.replace(/\s+/g, ' ')));
process.exit(0);
