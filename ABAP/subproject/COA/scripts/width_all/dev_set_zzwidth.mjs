// Ubah ZZWIDTH roll DO (data uji Width banyak size) di DEV via BAPI_OBJCL_GETDETAIL -> CHANGE (nilai lain dipertahankan).
// Usage: node dev_set_zzwidth.mjs <server> <backup.txt> <w1,w2,...> [--commit]
import { readFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, bak, wl, flag] = process.argv.slice(2);
const W = wl.split(',');
const rows = readFileSync(bak,'utf8').split('\n').filter(l=>l.startsWith('#')).map(l=>l.split(' '));
// # POSNR MATNR CHARG WIDTH CLASS
const data = rows.map((r,i)=>`  _S '${r[2]}' '${r[3]}' '${r[5]}' ${W[i % W.length]}.`);
const P = ["REPORT ZTMP_SZW LINE-SIZE 255.",
"DATA: LT_N TYPE TABLE OF BAPI1003_ALLOC_VALUES_NUM WITH HEADER LINE,",
"  LT_C TYPE TABLE OF BAPI1003_ALLOC_VALUES_CHAR WITH HEADER LINE,",
"  LT_U TYPE TABLE OF BAPI1003_ALLOC_VALUES_CURR WITH HEADER LINE,",
"  LT_R TYPE TABLE OF BAPIRET2 WITH HEADER LINE,",
"  LV_K TYPE BAPI1003_KEY-OBJECT, LV_S TYPE CLSTATUS, LV_E TYPE C,",
"  LV_NC TYPE I, LV_CC TYPE I.",
"DEFINE _S.",
"  REFRESH: LT_N, LT_C, LT_U, LT_R. CLEAR: LV_E, LV_K.",
"  LV_K(18) = &1. LV_K+18(10) = &2.",
"  CALL FUNCTION 'BAPI_OBJCL_GETDETAIL'",
"    EXPORTING OBJECTKEY = LV_K OBJECTTABLE = 'MCH1'",
"      CLASSNUM = &3 CLASSTYPE = '023' UNVALUATED_CHARS = ' '",
"    TABLES ALLOCVALUESNUM = LT_N ALLOCVALUESCHAR = LT_C",
"      ALLOCVALUESCURR = LT_U RETURN = LT_R.",
"  DESCRIBE TABLE LT_N LINES LV_NC. DESCRIBE TABLE LT_C LINES LV_CC.",
"  READ TABLE LT_N WITH KEY CHARACT = 'ZZWIDTH'.",
"  IF SY-SUBRC <> 0. LV_E = 'N'. ELSE.",
"    LT_N-VALUE_FROM = &4. MODIFY LT_N INDEX SY-TABIX. ENDIF.",
"  IF LV_E IS INITIAL.",
"    REFRESH LT_R.",
"    CALL FUNCTION 'BAPI_OBJCL_CHANGE'",
"      EXPORTING OBJECTKEY = LV_K OBJECTTABLE = 'MCH1'",
"        CLASSNUM = &3 CLASSTYPE = '023'",
"      IMPORTING CLASSIF_STATUS = LV_S",
"      TABLES ALLOCVALUESNUMNEW = LT_N ALLOCVALUESCHARNEW = LT_C",
"        ALLOCVALUESCURRNEW = LT_U RETURN = LT_R.",
"    LOOP AT LT_R WHERE TYPE CA 'EAX'. LV_E = 'X'. ENDLOOP.",
"  ENDIF.",
flag === '--commit'
 ? "  IF LV_E IS INITIAL. CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING WAIT = 'X'. ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'. ENDIF."
 : "  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.",
"  WRITE: / '#', &2, &4, 'num', LV_NC, 'char', LV_CC, 'err', LV_E.",
"  LOOP AT LT_R WHERE TYPE CA 'EAX'. WRITE: / '#  ', LT_R-MESSAGE(70).",
"  ENDLOOP.",
"END-OF-DEFINITION.",
...data];
const P2 = P.flatMap(l => l.length <= 72 ? [l] : l.replace(/\. /g, '.\n').split('\n').map(x => x.trim() ? (x.startsWith(' ') ? x : '  ' + x) : x));
const bad = P2.filter(l=>l.length>72); if (bad.length) throw new Error('>72 '+bad[0]);
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
const r = await call_function({ function_name:'RFC_ABAP_INSTALL_AND_RUN', parameters:{ PROGRAM:P2.map(LINE=>({LINE})) }});
(r.result?.WRITES||[]).filter(x=>x.ZEILE.startsWith('#')).forEach(x=>console.log(x.ZEILE.replace(/\s+/g,' ')));
console.log(r.result?.ERRORMESSAGE||''); process.exit(0);
