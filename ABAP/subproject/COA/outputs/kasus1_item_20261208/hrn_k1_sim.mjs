// Read-only simulasi Kasus 1 (UECHA = ITEM_SORT di memori setelah GET_DATA).
// Usage: node hrn_k1_sim.mjs <server> <outfile> DO...
import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, out, ...dos] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
const all = [];
for (const d of dos) { const DO = d.padStart(10, '0');
const src = [
'REPORT ZTMP_K1SIM LINE-SIZE 1023.',
'FIELD-SYMBOLS: <T> TYPE STANDARD TABLE, <W> TYPE ANY, <F> TYPE ANY,',
'  <A> TYPE ANY, <D> TYPE STANDARD TABLE, <R> TYPE ANY, <F2> TYPE ANY.',
'DATA: LR TYPE REF TO DATA, LV_S TYPE STRING, LV_V TYPE STRING.',
'DATA: LT_F TYPE STANDARD TABLE OF STRING, LV_FN TYPE STRING.',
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
'LOOP AT <D> ASSIGNING <R>.',
"  ASSIGN COMPONENT 'ITEM_SORT' OF STRUCTURE <R> TO <F2>.",
"  ASSIGN COMPONENT 'UECHA' OF STRUCTURE <R> TO <F>.",
'  IF <F2> IS NOT INITIAL. <F> = <F2>. ENDIF.',
'ENDLOOP.',
...'UECHA COA_MAT MATNR COA_PATH CHK NUMMIC NUM MIC BATCH_MIC INSLOT CMICMIT MICMIN MICMAX METHOD UOM RANGE_FLAG'.split(' ').map(f => `APPEND '${f}' TO LT_F.`),
'LOOP AT <D> ASSIGNING <R>.',
"  LV_S = '#M'.",
'  LOOP AT LT_F INTO LV_FN.',
'    ASSIGN COMPONENT LV_FN OF STRUCTURE <R> TO <F>.',
'    LV_V = <F>. CONDENSE LV_V.',
"    CONCATENATE LV_S LV_V INTO LV_S SEPARATED BY '|'.",
'  ENDLOOP.',
'  WRITE: / LV_S.',
'ENDLOOP.',
'PERFORM RPT_FILTER IN PROGRAM ZQMI_COA.',
'PERFORM RPT_BUILD IN PROGRAM ZQMI_COA.',
"ASSIGN ('(ZQMI_COA)IT_ALVR[]') TO <D>.",
'REFRESH LT_F.',
...'POSNR CHARG MATNR MIC CMICMIT MICMIN MICMAX NUM'.split(' ').map(f => `APPEND '${f}' TO LT_F.`),
'LOOP AT <D> ASSIGNING <R>.',
"  LV_S = '#A'.",
'  LOOP AT LT_F INTO LV_FN.',
'    ASSIGN COMPONENT LV_FN OF STRUCTURE <R> TO <F>.',
'    LV_V = <F>. CONDENSE LV_V.',
"    CONCATENATE LV_S LV_V INTO LV_S SEPARATED BY '|'.",
'  ENDLOOP.',
'  WRITE: / LV_S.',
'ENDLOOP.'];
const bad = src.filter(l => l.length > 72); if (bad.length) throw new Error('>72 ' + bad[0]);
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })), WRITES: [] } });
const lines = (r.result?.WRITES || []).map(x => x.ZEILE.trimEnd()).filter(l => l.startsWith('#'));
console.log(DO, r.result?.ERRORMESSAGE || '', 'M', lines.filter(l=>l.startsWith('#M')).length, 'A', lines.filter(l=>l.startsWith('#A')).length);
all.push(...lines.map(l => DO + l));
}
writeFileSync(out, all.join('\n') + '\n');
process.exit(0);