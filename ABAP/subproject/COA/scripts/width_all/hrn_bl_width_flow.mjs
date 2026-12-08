// Harness alur asli export: Width COA (material dicentang) vs Width header Batch List (semua roll).
// Usage: node hrn_bl_width.mjs <server> DO...
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, ...dos] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
for (const d of dos) { const DO = d.padStart(10, '0');
const src = [
'REPORT ZTMP_BLWHRN LINE-SIZE 1023.',
'FIELD-SYMBOLS: <T> TYPE STANDARD TABLE, <W> TYPE ANY, <F> TYPE ANY,',
'  <A> TYPE ANY, <D> TYPE STANDARD TABLE, <R> TYPE ANY,',
'  <H> TYPE STANDARD TABLE.',
'DATA: LR TYPE REF TO DATA, LV_M TYPE MATNR, LV_S TYPE STRING,',
'  LT_M TYPE STANDARD TABLE OF MATNR, LV_B TYPE CHAR255.',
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
"ASSIGN ('(ZQMI_COA)VBELN') TO <A>.",
`<A> = '${DO}'.`,
"ASSIGN ('(ZQMI_COA)IT_DATA[]') TO <D>.",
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
`  PERFORM GET_DO_WIDTH IN PROGRAM ZQMI_COA USING '${DO}'.`,
"  ASSIGN ('(ZQMI_COA)IT_WIDTH[]') TO <T>. LV_S = '#COA'.",
'  LOOP AT <T> ASSIGNING <R>.',
"    ASSIGN COMPONENT 'WIDTH' OF STRUCTURE <R> TO <F>.",
"    CONCATENATE LV_S <F> INTO LV_S SEPARATED BY ';'.",
'  ENDLOOP.',
'  WRITE: / LV_M, LV_S.',
"  PERFORM GET_BL_WIDTH IN PROGRAM ZQMI_COA CHANGING LV_B.",
"  WRITE: / LV_M, '#BL', LV_B.",
"  ASSIGN ('(ZQMI_COA)WIDTH') TO <F>.",
"  LOOP AT <T> ASSIGNING <R>. ASSIGN COMPONENT 'WIDTH' OF STRUCTURE",
"    <R> TO <A>. <F> = <A>. EXIT. ENDLOOP.",
"  WRITE: / LV_M, '#WIDTHGLB', <F>.",
"  ASSIGN ('(ZQMI_COA)P_VWID') TO <F>. CLEAR <F>.",
"  ASSIGN ('(ZQMI_COA)P_XWID') TO <F>. <F> = 'X'.",
'  DATA: LV_Q TYPE CHAR12 VALUE \'1\', LV_P TYPE CHAR80,',
'    LV_K TYPE LIKP-KUNAG, LV_V TYPE LIKP-VBELN.',
`  LV_V = '${DO}'. LV_P = LV_M.`,
"  PERFORM FILL_EXP_HDR_VALUES IN PROGRAM ZQMI_COA",
"    USING LV_V LV_Q LV_P CHANGING LV_K.",
"  ASSIGN ('(ZQMI_COA)P_VWID') TO <F>.",
"  WRITE: / LV_M, '#PVWID', <F>.",
"  ASSIGN ('(ZQMI_COA)GV_BL_WIDTH') TO <A>.",
"  PERFORM GET_BL_WIDTH IN PROGRAM ZQMI_COA CHANGING <A>.",
'  DATA: BEGIN OF LS_HL, L(30), V(255), END OF LS_HL,',
'        LT_HL LIKE TABLE OF LS_HL.',
"  PERFORM GET_EXP_HDR_LINES IN PROGRAM ZQMI_COA CHANGING LT_HL.",
"  LOOP AT LT_HL INTO LS_HL.",
"    WRITE: / LV_M, '#EXPHDR', LS_HL-L, LS_HL-V(80). ENDLOOP.",
"  CLEAR <A>.",
'ENDLOOP.'];
const bad = src.filter(l => l.length > 72); if (bad.length) throw new Error('>72 ' + bad[0]);
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })), WRITES: [] } });
console.log(DO, r.result?.ERRORMESSAGE || '');
(r.result?.WRITES || []).map(x => x.ZEILE.trimEnd()).filter(l => l.includes('#')).forEach(l => console.log('   ', l.replace(/\s+/g, ' ')));
}
process.exit(0);
