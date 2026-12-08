// Harness Width: GET_DATA lalu bandingkan Width lama (batch baris MIC) vs GET_DO_WIDTH (semua roll)
// Usage: node hrn_width.mjs <server> DO...
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, ...dos] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
for (const d of dos) {
const DO = d.padStart(10, '0');
const src = [
'REPORT ZTMP_WIDHRN LINE-SIZE 1023.',
'FIELD-SYMBOLS: <T> TYPE STANDARD TABLE, <W> TYPE ANY, <F> TYPE ANY,',
'               <A> TYPE ANY, <D> TYPE STANDARD TABLE,',
'               <L> TYPE STANDARD TABLE, <R> TYPE ANY.',
'DATA: LR TYPE REF TO DATA, LV_S TYPE STRING, LV_M TYPE MATNR,',
'      LT_M TYPE STANDARD TABLE OF MATNR, LV_X TYPE STRING,',
'      LV_F TYPE F, LV_C TYPE CHAR20, LV_N TYPE I.',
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
"ASSIGN ('(ZQMI_COA)IT_DATA[]') TO <D>.",
"ASSIGN ('(ZQMI_COA)IT_LOT[]') TO <L>.",
'DESCRIBE TABLE <D> LINES LV_N. WRITE: / \'#N DATA\', LV_N.',
'DESCRIBE TABLE <L> LINES LV_N. WRITE: / \'#N LOT\', LV_N.',
'LOOP AT <D> ASSIGNING <R>.',
"  ASSIGN COMPONENT 'COA_MAT' OF STRUCTURE <R> TO <F>.",
'  LV_M = <F>. COLLECT LV_M INTO LT_M.',
'ENDLOOP.',
'LOOP AT LT_M INTO LV_M.',
'  LOOP AT <D> ASSIGNING <R>.',
"    ASSIGN COMPONENT 'CHK' OF STRUCTURE <R> TO <A>.",
"    ASSIGN COMPONENT 'COA_MAT' OF STRUCTURE <R> TO <F>.",
"    IF <F> = LV_M. <A> = 'X'. ELSE. CLEAR <A>. ENDIF.",
'  ENDLOOP.',
'* lama: lebar batch baris MIC yang dicentang',
"  CLEAR LV_X. LV_S = '#OLD'.",
'  DATA: LT_O TYPE STANDARD TABLE OF F WITH HEADER LINE.',
'  REFRESH LT_O.',
"  LOOP AT <D> ASSIGNING <R>.",
"    ASSIGN COMPONENT 'CHK' OF STRUCTURE <R> TO <A>.",
"    CHECK <A> = 'X'.",
"    ASSIGN COMPONENT 'ZZWIDTH' OF STRUCTURE <R> TO <F>.",
'    LT_O = <F>. COLLECT LT_O.',
'  ENDLOOP.',
'  SORT LT_O.',
'  LOOP AT LT_O. WRITE LT_O TO LV_C DECIMALS 0. CONDENSE LV_C.',
"    CONCATENATE LV_S LV_C INTO LV_S SEPARATED BY ';'. ENDLOOP.",
'  WRITE: / LV_M, LV_S.',
`  PERFORM GET_DO_WIDTH IN PROGRAM ZQMI_COA USING '${DO}'.`,
"  ASSIGN ('(ZQMI_COA)IT_WIDTH[]') TO <T>. LV_S = '#NEW'.",
'  LOOP AT <T> ASSIGNING <R>.',
"    ASSIGN COMPONENT 'WIDTH' OF STRUCTURE <R> TO <F>.",
"    CONCATENATE LV_S <F> INTO LV_S SEPARATED BY ';'.",
'  ENDLOOP.',
'  WRITE: / LV_M, LV_S.',
'ENDLOOP.',
];
const bad = src.filter(l => l.length > 72); if (bad.length) throw new Error('>72 ' + bad[0]);
const t0 = Date.now();
try {
  const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })), WRITES: [] } });
  const w = (r.result?.WRITES || []).map(x => x.ZEILE.trimEnd()).filter(l => l.includes('#'));
  console.log(DO, ((Date.now() - t0) / 1000).toFixed(1) + 's', r.result?.ERRORMESSAGE || '');
  w.forEach(l => console.log('   ', l.replace(/\s+/g, ' ')));
} catch (e) { console.log(DO, 'ERR', e.message || e.key); }
}
process.exit(0);
