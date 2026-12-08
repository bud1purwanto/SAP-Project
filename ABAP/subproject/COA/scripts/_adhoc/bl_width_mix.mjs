// Read-only: lebar unik roll di IT_LOT per COA_MAT/VBELN. Usage: node bl_width_mix.mjs <server> DO
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, d] = process.argv.slice(2); const DO = d.padStart(10,'0');
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
const src = [
'REPORT ZTMP_BLWID LINE-SIZE 255.',
'FIELD-SYMBOLS: <T> TYPE STANDARD TABLE, <W> TYPE ANY, <F> TYPE ANY,',
'  <A> TYPE ANY, <L> TYPE STANDARD TABLE, <R> TYPE ANY.',
'TYPES: BEGIN OF TY, V(10), M(18), W(12), N TYPE I, END OF TY.',
'DATA: LR TYPE REF TO DATA, LT TYPE STANDARD TABLE OF TY, LS TYPE TY,',
'  LV(20), LV_N TYPE I.',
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
"ASSIGN ('(ZQMI_COA)IT_LOT[]') TO <L>.",
'LOOP AT <L> ASSIGNING <R>.',
"  ASSIGN COMPONENT 'VBELN' OF STRUCTURE <R> TO <F>. LS-V = <F>.",
"  ASSIGN COMPONENT 'COA_MAT' OF STRUCTURE <R> TO <F>. LS-M = <F>.",
"  ASSIGN COMPONENT 'ZZWIDTH' OF STRUCTURE <R> TO <F>. LV_N = <F>.","  LS-W = LV_N.",
'  LS-N = 1. COLLECT LS INTO LT.',
'ENDLOOP.',
'SORT LT BY V M W.',
'LOOP AT LT INTO LS. LV = LS-W. CONDENSE LV.',
"  WRITE: / '#', LS-V, LS-M, LV, LS-N. ENDLOOP."];
const bad = src.filter(l=>l.length>72); if (bad.length) throw new Error('>72 '+bad[0]);
const r = await call_function({ function_name:'RFC_ABAP_INSTALL_AND_RUN', parameters:{ PROGRAM: src.map(LINE=>({LINE})), WRITES: [] }});
(r.result?.WRITES||[]).filter(x=>x.ZEILE.includes('#')).forEach(x=>console.log(x.ZEILE.replace(/\s+/g,' ')));
console.log(r.result?.ERRORMESSAGE||''); process.exit(0);
