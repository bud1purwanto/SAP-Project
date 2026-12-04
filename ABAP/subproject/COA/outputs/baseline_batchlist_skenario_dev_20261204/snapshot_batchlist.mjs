// Snapshot Batch List DEV (baca saja): node snapshot_batchlist.mjs [paralel=2] [DO...]
// Per DO: GET_DATA + PREPARE_DYNAMIC_ROLL_COLUMNS di ZQMI_COA (Development AIX),
// simpan raw/<DO>.json = {do, status, err, t_getdata_us, t_prepare_us, grp, cfg[], hdr[], rows[][]}
import fs from 'fs'; import path from 'path';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const DIR = path.dirname(new URL(import.meta.url).pathname);
const RAW = path.join(DIR, 'raw'); fs.mkdirSync(RAW, { recursive: true });
const PAR = Number(process.argv[2] || 2);
let dos = process.argv.slice(3);
if (!dos.length) dos = fs.readFileSync(path.join(DIR, 'do_list_raw.txt'), 'utf8')
  .split('\n').map(l => l.trim().split(/\s+/)[0]).filter(x => /^\d+$/.test(x));
dos = dos.map(d => d.padStart(10, '0'));
const prog = DO => [
'REPORT ZTMP_BLSNAP LINE-SIZE 1023.',
'FIELD-SYMBOLS: <T> TYPE STANDARD TABLE, <W> TYPE ANY, <F> TYPE ANY,',
'               <A> TYPE ANY.',
'DATA: LR TYPE REF TO DATA, LV_S TYPE STRING, LV_N TYPE NUMC2,',
'      LV_FN TYPE STRING, LV_C TYPE I, T0 TYPE I, T1 TYPE I, T2 TYPE I.',
'DATA: LT_CFG TYPE STANDARD TABLE OF ZMAP_COA_GRP_COL,',
'      LS_CFG TYPE ZMAP_COA_GRP_COL, LV_V TYPE LIKP-VBELN.',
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
`<F> = '${DO}'. APPEND <W> TO <T>. LV_V = '${DO}'.`,
'GET RUN TIME FIELD T0.',
'PERFORM GET_DATA IN PROGRAM ZQMI_COA. GET RUN TIME FIELD T1.',
'PERFORM PREPARE_DYNAMIC_ROLL_COLUMNS IN PROGRAM ZQMI_COA',
`  USING '${DO}'.`,
'GET RUN TIME FIELD T2. T2 = T2 - T1. T1 = T1 - T0.',
"WRITE: / '#T', T1, T2.",
'PERFORM GET_BATCH_COL_CFG IN PROGRAM ZQMI_COA USING LV_V',
'  CHANGING LT_CFG.',
'LOOP AT LT_CFG INTO LS_CFG.',
"  WRITE: / '#C', '|', LS_CFG-COA_GRP, '|', LS_CFG-SEQ_NO, '|',",
"    LS_CFG-FIELD_NAME, '|', LS_CFG-FIELD_LABEL, '|', LS_CFG-COL_SIZE.",
'ENDLOOP.',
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
const bad = prog('0000000000').filter(l => l.length > 72); if (bad.length) throw new Error('>72 ' + bad[0]);
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
async function one(DO) {
  const f = path.join(RAW, DO + '.json'); if (fs.existsSync(f)) return 'skip';
  let out = { do: DO, status: 'OK', err: '', t_getdata_us: null, t_prepare_us: null, grp: '', cfg: [], hdr: [], rows: [] };
  try {
    const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: prog(DO).map(LINE => ({ LINE })), WRITES: [] } });
    const w = (r.result?.WRITES || []).map(x => x.ZEILE.trimEnd());
    if (r.result?.ERRORMESSAGE) { out.status = 'ERROR'; out.err = String(r.result.ERRORMESSAGE).trim(); }
    if (!r.result) { out.status = 'ERROR'; out.err = JSON.stringify(r).slice(0, 500); }
    const t = w.find(l => l.startsWith('#T'));
    if (t) { const n = t.slice(2).trim().split(/\s+/).map(s => Number(s.replace(/[,.]/g, ''))); out.t_getdata_us = n[0]; out.t_prepare_us = n[1]; }
    out.cfg = w.filter(l => l.startsWith('#C')).map(l => { const p = l.split('|').slice(1).map(s => s.trim()); return { grp: p[0], seq: p[1], field: p[2], label: p[3], size: p[4] }; });
    out.grp = out.cfg[0]?.grp || '';
    out.hdr = (w.find(l => l.startsWith('#H')) || '').split('|').slice(1).map(s => s.trim());
    out.rows = w.filter(l => l.startsWith('#R')).map(l => l.split('|').slice(1).map(s => s.trim()));
    if (out.status === 'OK' && !out.rows.length) out.status = 'EMPTY';
  } catch (e) { out.status = 'ERROR'; out.err = String(e?.message || e).slice(0, 500); }
  fs.writeFileSync(f, JSON.stringify(out));
  return out.status;
}
let i = 0, done = 0; const cnt = {}; const t0 = Date.now();
async function worker() { while (i < dos.length) { const d = dos[i++]; const s = await one(d); cnt[s] = (cnt[s] || 0) + 1; done++;
  if (done % 50 === 0 || done === dos.length) console.log(new Date().toISOString(), done + '/' + dos.length, JSON.stringify(cnt), Math.round((Date.now() - t0) / 1000) + 's'); } }
await Promise.all(Array.from({ length: PAR }, worker));
console.log('SELESAI', JSON.stringify(cnt)); process.exit(0);
