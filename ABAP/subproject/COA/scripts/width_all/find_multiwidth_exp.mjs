// Read-only: DO export (ZELF) + material dengan banyak ZZWIDTH berbeda. Usage: node find_multiwidth_do.mjs <server> <min>
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, min = '3'] = process.argv.slice(2);
const P = [
"REPORT ZTMP_FMMX.",
"TYPES: BEGIN OF TY, VBELN TYPE LIPS-VBELN, MATNR TYPE LIPS-MATNR,",
"  ATFLV TYPE AUSP-ATFLV,",
"  END OF TY.",
"DATA: LT TYPE STANDARD TABLE OF TY, LS TYPE TY, LV_AT TYPE ATINN,",
"      LV_N TYPE I, LV_V TYPE LIPS-VBELN.",
"CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'",
"  EXPORTING INPUT = 'ZZWIDTH' IMPORTING OUTPUT = LV_AT.",
"SELECT L~VBELN L~MATNR A~ATFLV INTO TABLE LT",
"  FROM LIPS AS L JOIN LIKP AS K ON K~VBELN = L~VBELN",
"  JOIN MCH1 AS M ON M~MATNR = L~MATNR",
"   AND M~CHARG = L~CHARG",
"  JOIN AUSP AS A ON A~OBJEK = M~CUOBJ_BM",
"  WHERE L~VBELN LIKE '0085%' AND L~CHARG <> SPACE",
"    AND K~LFART = 'ZELF'",
"    AND A~ATINN = LV_AT AND A~KLART = '023'.",
"SORT LT BY VBELN MATNR ATFLV.",
"DELETE ADJACENT DUPLICATES FROM LT COMPARING VBELN MATNR ATFLV.",
"LOOP AT LT INTO LS.",
"  AT NEW MATNR. CLEAR LV_N. ENDAT.",
"  LV_N = LV_N + 1.",
"  AT END OF MATNR.",
`    IF LV_N >= ${min}. WRITE: / LS-VBELN, LS-MATNR, LV_N. ENDIF.`,
"  ENDAT.",
"ENDLOOP."];
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: P.map(LINE => ({ LINE })) } });
console.log((r.result?.WRITES || []).map(w => w.ZEILE).join('\n'), r.result?.ERRORMESSAGE || '');
process.exit(0);
