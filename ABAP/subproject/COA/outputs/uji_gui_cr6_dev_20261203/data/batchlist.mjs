// node batchlist.mjs DO -> JSON {hdr:[], rows:[[...]]} via FORM ZQMI_COA DEV (GET_DATA + PREPARE_DYNAMIC_ROLL_COLUMNS)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const DO = process.argv[2].padStart(10, '0');
const src = [
'REPORT ZTMP_BLIST LINE-SIZE 1023.',
'FIELD-SYMBOLS: <T> TYPE STANDARD TABLE, <W> TYPE ANY, <F> TYPE ANY,',
'               <A> TYPE ANY.',
'DATA: LR TYPE REF TO DATA, LV_S TYPE STRING, LV_N TYPE NUMC2,',
'      LV_FN TYPE STRING, LV_C TYPE I.',
"PERFORM SET_ITEM_SORT IN PROGRAM ZQMI_COA IF FOUND.",
"DEFINE _AT. ASSIGN ('(ZQMI_COA)&1') TO <A>.",
"  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'",
"    EXPORTING INPUT = &2 IMPORTING OUTPUT = <A>. END-OF-DEFINITION.",
"_AT ATINN_ROLL 'ZZNOMORROLL'. _AT ATINN_CODE 'ZZCODE'.",
"_AT ATINN_WIDTH 'ZZWIDTH'. _AT ATINN_LENGTH 'ZZLENGTH'.",
"ASSIGN ('(ZQMI_COA)P_VBELN[]') TO <T>.",
'CREATE DATA LR LIKE LINE OF <T>. ASSIGN LR->* TO <W>.',
"ASSIGN COMPONENT 'SIGN' OF STRUCTURE <W> TO <F>. <F> = 'I'.",
"ASSIGN COMPONENT 'OPTION' OF STRUCTURE <W> TO <F>. <F> = 'EQ'.",
"ASSIGN COMPONENT 'LOW' OF STRUCTURE <W> TO <F>.",
`<F> = '${DO}'. APPEND <W> TO <T>.`,
'PERFORM GET_DATA IN PROGRAM ZQMI_COA.',
'PERFORM PREPARE_DYNAMIC_ROLL_COLUMNS IN PROGRAM ZQMI_COA',
`  USING '${DO}'.`,
"ASSIGN ('(ZQMI_COA)GV_BATCH_COL_COUNT') TO <A>. LV_C = <A>.",
"ASSIGN ('(ZQMI_COA)GS_DYN_HDR') TO <W>.",
"LV_S = '#H'.",
'DO LV_C TIMES. LV_N = SY-INDEX.',
"  CONCATENATE 'HDR' LV_N INTO LV_FN.",
'  ASSIGN COMPONENT LV_FN OF STRUCTURE <W> TO <F>.',
"  CONCATENATE LV_S <F> INTO LV_S SEPARATED BY '|'.",
'ENDDO. WRITE: / LV_S.',
"ASSIGN ('(ZQMI_COA)GT_DYN_ROLL[]') TO <T>.",
'LOOP AT <T> ASSIGNING <W>.',
"  LV_S = '#R'.",
'  DO LV_C TIMES. LV_N = SY-INDEX.',
"    CONCATENATE 'COL' LV_N INTO LV_FN.",
'    ASSIGN COMPONENT LV_FN OF STRUCTURE <W> TO <F>.',
"    CONCATENATE LV_S <F> INTO LV_S SEPARATED BY '|'.",
'  ENDDO. WRITE: / LV_S.',
'ENDLOOP.',
];
const bad = src.filter(l => l.length > 72); if (bad.length) throw new Error('>72 ' + bad[0]);
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })), WRITES: [] } });
const w = (r.result?.WRITES || []).map(x => x.ZEILE.trimEnd());
if (r.result?.ERRORMESSAGE) console.error('ERR', r.result.ERRORMESSAGE);
const hdr = (w.find(l => l.startsWith('#H')) || '').split('|').slice(1);
const rows = w.filter(l => l.startsWith('#R')).map(l => l.split('|').slice(1).map(s => s.trim()));
console.log(JSON.stringify({ do: DO, hdr, rows }));
process.exit(0);
