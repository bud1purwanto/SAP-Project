import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

import { createHash } from 'node:crypto';
const RUNNER_ABAP = readFileSync(new URL('runner.abap', import.meta.url), 'utf8').trimEnd().split('\n');
async function readProg(name) {
  const r = await call_function({
    function_name: 'RPY_PROGRAM_READ',
    parameters: { PROGRAM_NAME: name, WITH_INCLUDELIST: ' ' }
  });
  return (r.result?.SOURCE_EXTENDED || []).map(x => x.LINE.replace(/\s+$/, ''));
}

function buildPoolHarness(inc, pvDefault) {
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

  let skip = false;
  inc.ZQMI_COA_F01.forEach((l, i) => {
    const u = l.trim().toUpperCase();
    if (/^(INITIALIZATION|AT SELECTION-SCREEN.*|START-OF-SELECTION)\.$/.test(u)) skip = true;
    if (skip && (/^\*\s*CACHE FORMAT MIC/.test(u) || /^FORM GET_DATA\./.test(u))) skip = false;
    if (skip) { lit('*'); return; }
    if (/CALL SELECTION-SCREEN 9000/i.test(l)) { lit('*'); return; }
    ref('ZQMI_COA_F01', i + 1);
  });

  {
    let inMod = false;
    inc.ZQMI_COA_F02.forEach((l, i) => {
      if (/^\s*MODULE\s/i.test(l)) inMod = true;
      if (inMod) { if (/^\s*ENDMODULE/i.test(l)) inMod = false; lit('*'); return; }
      ref('ZQMI_COA_F02', i + 1);
    });
  }

  inc.ZQMI_COA_ALV.forEach((line, i) => ref('ZQMI_COA_ALV', i + 1));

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

const phase = process.argv[2];
if (!['before', 'after'].includes(phase)) throw new Error('Use before or after');
const output = new URL(phase + '/', import.meta.url);
const manifest = new URL('source.json', output);
const resume = process.argv[3] === '--resume';
if (existsSync(output) && (!resume || !existsSync(manifest))) {
  throw new Error('Snapshot already exists: ' + output.pathname);
}
const previous = existsSync(manifest) ? JSON.parse(readFileSync(manifest, 'utf8')) : null;
const cases = JSON.parse(readFileSync(new URL('cases.json', import.meta.url), 'utf8'));
const includes = ['ZQMI_COA_TOP', 'ZQMI_COA_F01', 'ZQMI_COA_F02', 'ZQMI_COA_ALV'];
async function readIncludes() {
  const source = {};
  for (const name of includes) {
    source[name] = await readProg(name);
    if (!source[name].length) throw new Error('Missing source: ' + name);
  }
  return source;
}
function fingerprint(source) {
  return Object.fromEntries(includes.map(name => [name, {
    lines: source[name].length,
    sha256: createHash('sha256').update(source[name].join('\n')).digest('hex'),
  }]));
}

await serverManager.loadConfig();
try {
  const target = await serverManager.setActiveServer('dev');
  if (!target.connected || target.server.name !== 'Development AIX') {
    throw new Error('DEV AIX live connection unavailable: ' + (target.connect_error || target.server?.name));
  }
  const source = await readIncludes();
  const version = fingerprint(source);
  if (previous && JSON.stringify(previous.includes) !== JSON.stringify(version)) {
    throw new Error('Cannot append to a snapshot from a different source version');
  }
  const started = previous?.started || new Date().toISOString();
  if (!previous) mkdirSync(output);
  for (const delivery of Object.keys(cases)) {
    if (!/^\d{10}$/.test(delivery)) throw new Error('Invalid delivery: ' + delivery);
    if (existsSync(new URL(delivery + '.txt', output))) continue;
    const harness = buildPoolHarness(source, delivery);
    try {
      const result = await call_function({
        function_name: 'RFC_ABAP_INSTALL_AND_RUN',
        parameters: { PROGRAM: harness.map(LINE => ({ LINE })), WRITES: [] }
      });
      const lines = (result.result?.WRITES || []).map(row => row.ZEILE.trimEnd());
      const rows = lines.filter(line => line.startsWith('A|')).length;
      const end = /^END\|\s*(\d+)$/.exec(lines.at(-1) || '');
      if (result.result?.ERRORMESSAGE || !end || Number(end[1]) !== rows) {
        throw new Error(result.result?.ERRORMESSAGE || result.error || lines.slice(-4).join(' ') || 'Missing output');
      }
      writeFileSync(new URL(delivery + '.txt', output), lines.join('\n') + '\n');
      console.log(delivery, rows);
    } catch (error) {
      writeFileSync(new URL(delivery + '.error.txt', output), String(error) + '\n');
      console.error(delivery, String(error));
    }
  }
  if (JSON.stringify(version) !== JSON.stringify(fingerprint(await readIncludes()))) {
    throw new Error('Source changed during snapshot');
  }
  writeFileSync(manifest, JSON.stringify({
    system: 'DEV AIX / TRD 130', started, finished: new Date().toISOString(), includes: version
  }, null, 2) + '\n');
} finally {
  await serverManager.setActiveServer('sandbox-new');
}
