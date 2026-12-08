import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const srv = process.argv[2] || 'sandbox-new';
await serverManager.loadConfig(); await serverManager.setActiveServer(srv);
const src = [
'REPORT ZTMP_FINDCM LINE-SIZE 255.',
'TYPES: BEGIN OF TY, MATNR TYPE MATNR, KUNNR TYPE KUNNR, END OF TY.',
'DATA: LT TYPE SORTED TABLE OF TY WITH UNIQUE KEY MATNR KUNNR,',
'      LS TYPE TY, LV_G TYPE I, LV_C TYPE I, LV_L TYPE I,',
'      LV_V TYPE LIKP-VBELN, LV_N TYPE I, LV_I TYPE I.',
'SELECT DISTINCT MATNR KUNNR FROM ZMAP_COA INTO TABLE LT',
"  WHERE KUNNR <> ' ' AND DELETION <> 'X'.",
'LOOP AT LT INTO LS.',
"  SELECT COUNT(*) FROM ZMAP_COA INTO LV_G WHERE MATNR = LS-MATNR",
"    AND KUNNR = ' ' AND DELETION <> 'X'.",
"  SELECT COUNT(*) FROM ZMAP_COA INTO LV_L WHERE MATNR = LS-MATNR",
"    AND KUNNR = ' ' AND DELETION <> 'X' AND MIC NOT IN",
'    ( SELECT MIC FROM ZMAP_COA WHERE MATNR = LS-MATNR',
"      AND KUNNR = LS-KUNNR AND DELETION <> 'X' ).",
'  CLEAR: LV_V, LV_N.',
'  SELECT L~VBELN COUNT( DISTINCT P~UECHA ) INTO (LV_V, LV_I)',
'    FROM LIKP AS L INNER JOIN LIPS AS P ON P~VBELN = L~VBELN',
'    WHERE L~KUNAG = LS-KUNNR AND P~MATNR = LS-MATNR',
"      AND P~CHARG <> ' '",
'    GROUP BY L~VBELN.',
'    LV_N = LV_N + 1.',
"    WRITE: / '#D', LS-MATNR, LS-KUNNR, LV_V, LV_I.",
'    IF LV_N >= 3. EXIT. ENDIF.',
'  ENDSELECT.',
"  WRITE: / '#M', LS-MATNR, LS-KUNNR, 'gen', LV_G, 'lost', LV_L.",
'ENDLOOP.'];
const bad = src.filter(l => l.length > 72); if (bad.length) throw new Error('>72 ' + bad[0]);
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })), WRITES: [] } });
console.log(r.result?.ERRORMESSAGE || '');
(r.result?.WRITES || []).map(x => x.ZEILE.trimEnd()).filter(l => l.includes('#')).forEach(l => console.log(l.replace(/\s+/g, ' ')));
process.exit(0);
