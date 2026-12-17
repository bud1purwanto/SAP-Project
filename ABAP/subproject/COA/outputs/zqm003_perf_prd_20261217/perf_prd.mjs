// Ukur performa ZQM003 per rentang Delivery Date di PRD (baca saja, pool sementara).
// usage: node perf_prd.mjs <cand: sbx|prd> <ERDAT_LOW> <ERDAT_HIGH> [WERKS]
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
async function readProg(name) {
  const r = await call_function({
    function_name: 'RPY_PROGRAM_READ',
    parameters: { PROGRAM_NAME: name, WITH_INCLUDELIST: ' ' }
  });
  return (r.result?.SOURCE_EXTENDED || []).map(x => x.LINE.replace(/\s+$/, ''));
}

function buildPoolHarness(inc, pvDefault, cand, RUNNER_ABAP) {
  const f01 = cand.ZQMI_COA_F01, alvNew = cand.ZQMI_COA_ALV;
  const out = [];
  const ref = (name, n) => out.push({ inc: name, n });
  const lit = s => out.push({ lit: s });
  lit('PROGRAM ZTMP_MT_POOL.');

  const mapc = (name) => { const live = inc[name]; const res = []; let j = 0;
    for (const l of cand[name]) { const k = live.indexOf(l, j); if (k >= 0 && k < j + 400) { res.push(k + 1); j = k + 1; } else res.push(null); } return res; };
  const topMap = mapc('ZQMI_COA_TOP'), f02Map = mapc('ZQMI_COA_F02');
  cand.ZQMI_COA_TOP.forEach((l, i) => {
    const u = l.trim().toUpperCase();
    let m;
    if (u.startsWith('SELECTION-SCREEN')) {
      if ((m = l.match(/COMMENT\s+\S+\((\d+)\)\s+(\w+)/i))) lit(`DATA ${m[2]}(${m[1]}).`);
      else if ((m = l.match(/PUSHBUTTON\s+\S*?\((\d+)\)\s+(\w+)/i))) lit(`DATA ${m[2]}(${m[1]}).`);
      else if ((m = l.match(/BEGIN OF SCREEN \d+ AS WINDOW TITLE (\w+)/i))) lit(`DATA ${m[1]}(70).`);
      else lit('*');
    } else if ((m = l.match(/^\s*SELECT-OPTIONS:?\s+(\w+)\s+FOR\s+([\w-]+)/i))) lit(`RANGES ${m[1]} FOR ${m[2]}.`);
    else if ((m = l.match(/^\s*PARAMETERS:?\s+(\w+)\s+(.*)$/i))) {
      const rest = m[2].replace(/RADIOBUTTON GROUP \w+/i, 'TYPE C').replace(/AS CHECKBOX/i, 'TYPE C').replace(/VISIBLE LENGTH\s+\d+/i, '').replace(/DEFAULT\s+'X'/i, "VALUE 'X'").replace(/OBLIGATORY/i, '');
      lit(`DATA ${m[1]} ${rest}`);
    } else if (/^\s*CONTROLS:/i.test(l)) lit('DATA: TCERTI TYPE CXTAB_CONTROL,');
    else if (/^\s*TDETAIL TYPE TABLEVIEW/i.test(l)) lit('      TDETAIL TYPE CXTAB_CONTROL.');
    else if (topMap[i]) ref('ZQMI_COA_TOP', topMap[i]); else lit(l);
  });

  function useCandidate(name, candidate, handler) {
    let i = 0;
    candidate.forEach(line => {
      const n = inc[name].indexOf(line, i);
      if (n !== -1 && n < i + 400) {
        i = n + 1;
        handler(line, i);
      } else {
        handler(line, null);
      }
    });
  }
  let skip = false;
  useCandidate('ZQMI_COA_F01', f01, (l, n) => {
    const u = l.trim().toUpperCase();
    if (/^(INITIALIZATION|AT SELECTION-SCREEN.*|START-OF-SELECTION)\.$/.test(u)) skip = true;
    if (skip && (/^\*\s*CACHE FORMAT MIC/.test(u) || /^FORM GET_DATA\./.test(u))) skip = false;
    if (skip) { lit('*'); return; }
    if (/CALL SELECTION-SCREEN 9000/i.test(l)) { lit('*'); return; }
    if (n) ref('ZQMI_COA_F01', n);
    else lit(l);
  });

  {
    let inMod = false;
    cand.ZQMI_COA_F02.forEach((l, i) => {
      if (/^\s*MODULE\s/i.test(l)) inMod = true;
      if (inMod) { if (/^\s*ENDMODULE/i.test(l)) inMod = false; lit('*'); return; }
      if (f02Map[i]) ref('ZQMI_COA_F02', f02Map[i]); else lit(l);
    });
  }

  // ZQMI_COA_ALV: map alvNew lines against server's live ZQMI_COA_ALV
  const alvLive = inc.ZQMI_COA_ALV;
  const alvMap = [];
  {
    let j = 0;
    for (const l of alvNew) {
      const k = alvLive.indexOf(l, j);
      if (k >= 0 && k < j + 400) { alvMap.push(k + 1); j = k + 1; }
      else alvMap.push(null);
    }
  }
  {
    let inMod = false;
    alvNew.forEach((l, i) => {
      if (/^\s*MODULE\s/i.test(l)) inMod = true;
      if (inMod) { if (/^\s*ENDMODULE/i.test(l)) inMod = false; lit('*'); return; }
      if (alvMap[i]) ref('ZQMI_COA_ALV', alvMap[i]);
      else lit(l);
    });
  }

  RUNNER_ABAP.forEach(lit);

  const H = [];
  H.push('REPORT ZTMP_NVLOG_RUN LINE-SIZE 1023.');
  H.push(`PARAMETERS: PV TYPE LIPS-VBELN DEFAULT '${pvDefault}'.`);
  H.push('TYPES: TY_L TYPE C LENGTH 255.');
  H.push('DATA: LT_P TYPE TABLE OF TY_L, LV_L TYPE TY_L,');
  H.push('      LT_I TYPE TABLE OF TY_L, LV_PROG TYPE PROGNAME,');
  H.push('      LV_MSG TYPE STRING, LV_LIN TYPE I, LV_WRD TYPE STRING.');
  H.push('DATA: LV_SB TYPE STRING.');
  H.push('DATA: BEGIN OF LS_C, N TYPE PROGNAME, T LIKE LT_I, END OF LS_C,');
  H.push('      LT_C LIKE TABLE OF LS_C.');
  H.push('FIELD-SYMBOLS: <C> LIKE LS_C.');
  H.push('DEFINE R.');
  H.push('  READ TABLE LT_C ASSIGNING <C> WITH KEY N = &1.');
  H.push('  IF SY-SUBRC <> 0.');
  H.push('    CLEAR LS_C. LS_C-N = &1. READ REPORT &1 INTO LS_C-T.');
  H.push('    APPEND LS_C TO LT_C. LV_LIN = LINES( LT_C ).');
  H.push('    READ TABLE LT_C ASSIGNING <C> INDEX LV_LIN.');
  H.push('  ENDIF.');
  H.push('  APPEND LINES OF <C>-T FROM &2 TO &3 TO LT_P.');
  H.push('END-OF-DEFINITION.');
  H.push('DEFINE A.');
  H.push('  APPEND &1 TO LT_P.');
  H.push('END-OF-DEFINITION.');
  H.push('DEFINE C.');
  H.push('  CONCATENATE LV_SB &1 INTO LV_SB RESPECTING BLANKS.');
  H.push('END-OF-DEFINITION.');
  H.push('START-OF-SELECTION.');
  const q = s => "'" + s.replace(/'/g, "''") + "'";
  let i = 0;
  while (i < out.length) {
    const o = out[i];
    if (o.inc) {
      let k = i;
      while (k + 1 < out.length && out[k + 1].inc === o.inc && out[k + 1].n === out[k].n + 1) k++;
      H.push(`R '${o.inc}' ${o.n} ${out[k].n}.`);
      i = k + 1;
      continue;
    }
    const s = o.lit.replace(/\s+$/, '');
    if (s.length <= 55 && !s.includes("'")) H.push(`A ${q(s || ' ')}.`);
    else {
      H.push('CLEAR LV_SB.');
      let rest = s;
      while (rest.length) {
        const c = rest.slice(0, 40);
        rest = rest.slice(40);
        H.push(`C ${q(c)}.`);
      }
      H.push('APPEND LV_SB TO LT_P.');
    }
    i++;
  }
  H.push('GENERATE SUBROUTINE POOL LT_P NAME LV_PROG MESSAGE LV_MSG');
  H.push('  LINE LV_LIN WORD LV_WRD.');
  H.push('IF SY-SUBRC <> 0.');
  H.push("  WRITE: / 'GENERR', SY-SUBRC, LV_LIN, LV_WRD.");
  H.push('  WRITE: / LV_MSG.');
  H.push('  READ TABLE LT_P INTO LV_L INDEX LV_LIN. WRITE: / LV_L(120).');
  H.push('  EXIT.');
  H.push('ENDIF.');
  H.push('PERFORM ZZ_MT_RUN IN PROGRAM (LV_PROG) USING PV.');
  for (const [n, l] of H.entries()) {
    if (l.length > 72) throw new Error(`harness line ${n + 1} > 72: ${l}`);
  }
  return H;
}

const [candSrc, lo, hi, werks] = process.argv.slice(2);
const NAMES = ['ZQMI_COA_TOP','ZQMI_COA_F01','ZQMI_COA_F02','ZQMI_COA_ALV'];
await serverManager.loadConfig();
const readAll = async () => Object.fromEntries(await Promise.all(NAMES.map(async n => [n, await readProg(n)])));
let cand;
if (candSrc === 'sbx') { await serverManager.setActiveServer('sandbox-new'); cand = await readAll(); }
const t = await serverManager.setActiveServer('Production AIX');
if (!t.connected || t.server.name !== 'Production AIX') throw new Error('Wrong target');
try {
  const inc = await readAll();
  if (!cand) cand = inc;
  const runner = `FORM ZZ_MT_RUN USING PV TYPE LIPS-VBELN.
  DATA: T0 TYPE I, T1 TYPE I, T2 TYPE I, T3 TYPE I, N TYPE I, NR TYPE I,
        NM TYPE I, NI TYPE I.
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING INPUT = 'ZZNOMORROLL' IMPORTING OUTPUT = ATINN_ROLL.
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING INPUT = 'ZZCODE' IMPORTING OUTPUT = ATINN_CODE.
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING INPUT = 'ZZWIDTH' IMPORTING OUTPUT = ATINN_WIDTH.
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING INPUT = 'ZZLENGTH' IMPORTING OUTPUT = ATINN_LENGTH.
  S_ERDAT-SIGN = 'I'. S_ERDAT-OPTION = 'BT'.
  S_ERDAT-LOW = '${lo}'. S_ERDAT-HIGH = '${hi}'. APPEND S_ERDAT.
${werks ? `  P_WERKS-SIGN = 'I'. P_WERKS-OPTION = 'EQ'. P_WERKS-LOW = '${werks}'. APPEND P_WERKS.` : ''}
  SY-TCODE = 'ZQM003'.
  GET RUN TIME FIELD T0.
  PERFORM RPT_PRESELECT.
  N = LINES( P_VBELN ).
  WRITE: / 'PRESEL', N.
  GET RUN TIME FIELD T1.
  PERFORM GET_DATA.
  GET RUN TIME FIELD T2.
  NI = LINES( IT_DATA ).
  PERFORM RPT_FILTER.
  PERFORM RPT_BUILD.
  GET RUN TIME FIELD T3.
  NR = LINES( IT_ALVR ).
  LOOP AT IT_ALVR TRANSPORTING NO FIELDS WHERE MIC IS INITIAL.
    NM = NM + 1.
  ENDLOOP.
  WRITE: / 'PERF', N, NI, NR, NM, T1, T2, T3.
ENDFORM.`.split('\n');
  const H = buildPoolHarness(inc, '0000000000', cand, runner);
  const st = Date.now();
  const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: H.map(LINE => ({ LINE })), WRITES: [] } });
  const sec = ((Date.now() - st) / 1000).toFixed(1);
  const out = (r.result?.WRITES || []).map(w => w.ZEILE.trim()).filter(Boolean);
  console.log(JSON.stringify({ cand: candSrc, lo, hi, werks: werks || '', wall_s: Number(sec), out, err: r.result?.ERRORMESSAGE || r.error || '' }));
} finally {
  await serverManager.setActiveServer('sandbox-new');
}
process.exit(0);
