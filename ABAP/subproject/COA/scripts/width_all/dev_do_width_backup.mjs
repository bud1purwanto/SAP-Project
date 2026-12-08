// Read-only: roll DO + ZZWIDTH (AUSP) + kelas batch. Usage: node dev_do_width_backup.mjs <server> DO > backup.txt
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, d] = process.argv.slice(2); const DO = d.padStart(10,'0');
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
const P = ["REPORT ZTMP_DWB LINE-SIZE 255.",
"DATA: LV_AT TYPE ATINN, LV_CL TYPE KLASSE_D.",
"DATA: BEGIN OF W, POSNR TYPE LIPS-POSNR, MATNR TYPE LIPS-MATNR,",
"  CHARG TYPE LIPS-CHARG, CUOBJ TYPE MCH1-CUOBJ_BM, END OF W,",
"  LT LIKE TABLE OF W, LV_F TYPE AUSP-ATFLV, LV_I TYPE I.",
"CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'",
"  EXPORTING INPUT = 'ZZWIDTH' IMPORTING OUTPUT = LV_AT.",
"SELECT L~POSNR L~MATNR L~CHARG M~CUOBJ_BM INTO TABLE LT",
"  FROM LIPS AS L JOIN MCH1 AS M ON M~MATNR = L~MATNR",
"   AND M~CHARG = L~CHARG",
`  WHERE L~VBELN = '${DO}' AND L~CHARG <> SPACE.`,
"LOOP AT LT INTO W.",
"  CLEAR: LV_F, LV_CL.",
"  SELECT SINGLE ATFLV INTO LV_F FROM AUSP WHERE OBJEK = W-CUOBJ",
"    AND ATINN = LV_AT AND KLART = '023'.",
"  SELECT SINGLE K~CLASS INTO LV_CL FROM KSSK AS S",
"    JOIN KLAH AS K ON K~CLINT = S~CLINT",
"    WHERE S~OBJEK = W-CUOBJ AND S~KLART = '023'.",
"  LV_I = LV_F.",
"  WRITE: / '#', W-POSNR, W-MATNR, W-CHARG, LV_I, LV_CL.",
"ENDLOOP."];
const r = await call_function({ function_name:'RFC_ABAP_INSTALL_AND_RUN', parameters:{ PROGRAM:P.map(LINE=>({LINE})) }});
(r.result?.WRITES||[]).filter(x=>x.ZEILE.startsWith('#')).forEach(x=>console.log(x.ZEILE.replace(/\s+/g,' ').trim()));
console.log(r.result?.ERRORMESSAGE||''); process.exit(0);
