import { readFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const load = name => readFileSync(new URL(name, import.meta.url), 'utf8').trimEnd().split('\n');
const RUNNER_ABAP = load(process.argv[2] === 'dev' ? '../zqm003_regresi_dev_aix_20261217/runner.abap' : 'verify_runner.abap');
async function readProg(name) {
  const r = await call_function({
    function_name: 'RPY_PROGRAM_READ',
    parameters: { PROGRAM_NAME: name, WITH_INCLUDELIST: ' ' }
  });
  return (r.result?.SOURCE_EXTENDED || []).map(x => x.LINE.replace(/\s+$/, ''));
}

function buildPoolHarness(inc, pvDefault, f01, alvNew) {
  const out = [];
  const ref = (name, n) => out.push({ inc: name, n });
  const lit = s => out.push({ lit: s });
  lit('PROGRAM ZTMP_MT_POOL.');

  inc.ZQMI_COA_TOP.forEach((l, i) => {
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
    else ref('ZQMI_COA_TOP', i + 1);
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
    inc.ZQMI_COA_F02.forEach((l, i) => {
      if (/^\s*MODULE\s/i.test(l)) inMod = true;
      if (inMod) { if (/^\s*ENDMODULE/i.test(l)) inMod = false; lit('*'); return; }
      ref('ZQMI_COA_F02', i + 1);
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


await serverManager.loadConfig();
const dev = process.argv[2] === 'dev';
const target = await serverManager.setActiveServer(dev ? 'dev' : 'sandbox-new');
if (!target.connected || target.server.name !== (dev ? 'Development AIX' : 'Sandbox New Company')) {
  throw new Error('Wrong target');
}
try {
  const includes = Object.fromEntries(await Promise.all(
    ['ZQMI_COA_TOP','ZQMI_COA_F01','ZQMI_COA_F02','ZQMI_COA_ALV'].map(async n => [n, await readProg(n)])
  ));
  const f01 = load('ZQMI_COA_F01_after.abap');
  const alv = load('ZQMI_COA_ALV_after.abap');
  const marker = f01.findIndex(line => line === '      IF IT_ZMAP[] IS INITIAL.');
  if (marker < 0) throw new Error('Fixture injection point missing');
  if (dev) {
    for (const name of ['ZQMI_COA_F01', 'ZQMI_COA_ALV']) {
      if (includes[name].join('\n') !== load(name + '_before.abap').join('\n')) {
        throw new Error('DEV base differs: ' + name);
      }
    }
    const url = new URL('../zqm003_regresi_dev_aix_20261217/', import.meta.url);
    const deliveries = Object.keys(JSON.parse(readFileSync(new URL('cases.json', url), 'utf8')));
    let mismatch = 0;
    for (const delivery of deliveries) {
      const reportMode = f01.map(line => line.replaceAll("SY-TCODE = 'ZQM003'", "'ZQM003' = 'ZQM003'"));
      const harness = buildPoolHarness(includes, delivery, reportMode, alv);
      const result = await call_function({
        function_name: 'RFC_ABAP_INSTALL_AND_RUN',
        parameters: { PROGRAM: harness.map(LINE => ({ LINE })), WRITES: [] }
      });
      const current = (result.result?.WRITES || []).map(row => row.ZEILE.trimEnd());
      const filename = new URL('after/' + delivery + '.txt', url);
      const baseline = readFileSync(filename, 'utf8').trimEnd().split('\n');
      const normalize = lines => lines.filter(line => /^[ADL]\|/.test(line)).sort().join('\n');
      const equal = !result.result?.ERRORMESSAGE && /^END\|\s*\d+$/.test(current.at(-1) || '') &&
        normalize(current) === normalize(baseline);
      if (!equal) mismatch++;
      console.log(delivery, equal ? 'PASS' : 'DIFF', current.filter(line => line.startsWith('A|')).length);
    }
    if (mismatch) process.exitCode = 1;
  } else {
    const cases = [
      { name: 'Normal', delivery: '0085004908', f: f01, a: alv },
      { name: 'Mixed synthetic', delivery: '0085004908', f: [
        ...f01.slice(0, marker),
        "      IF LV_IND_IDX = 1.",
        '        REFRESH IT_ZMAP.',
        '      ENDIF.',
        ...f01.slice(marker)
      ], a: alv },
      { name: 'All unmapped synthetic', delivery: '0085004908', f: [
        ...f01.slice(0, marker), '      REFRESH IT_ZMAP.', ...f01.slice(marker)
      ], a: alv },
    ];
    const run = async ({name, delivery, f, a}) => {
      const h = buildPoolHarness(includes, delivery, f, a);
      const result = await call_function({
        function_name: 'RFC_ABAP_INSTALL_AND_RUN',
        parameters: { PROGRAM: h.map(LINE => ({ LINE })), WRITES: [] }
      });
      const out = (result.result?.WRITES || []).map(row => row.ZEILE.trim()).filter(Boolean);
      console.log(name, out.join('\n'), result.result?.ERRORMESSAGE || result.error || '');
      const line = out.find(text => text.startsWith('RESULT'));
      if (!line) throw new Error(name + ': no test result');
      return line.match(/\d+/g).map(Number);
    };
    const resultNormal = await run(cases[0]);
    const resultMixed = await run(cases[1]);
    const resultAll = await run(cases[2]);
    if (resultNormal[0] !== 39 || resultNormal[1] !== 0 ||
        resultMixed[0] !== 26 || resultMixed[1] !== 1 ||
        resultAll[0] !== 0 || resultAll[1] !== 3 ||
        [resultNormal, resultMixed, resultAll].some(result => result[2] !== 0)) {
      throw new Error('Unexpected result counts');
    }

  }
} finally {
  await serverManager.setActiveServer('sandbox-new');
}
