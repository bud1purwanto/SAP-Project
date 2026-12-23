let F01MAP = null;
import { readFileSync, writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';


const RUNNER_ABAP = readFileSync(new URL('./runner_full.abap', import.meta.url), 'utf8').trimEnd().split('\n');
async function readProg(name) {
  const r = await call_function({
    function_name: 'RPY_PROGRAM_READ',
    parameters: { PROGRAM_NAME: name, WITH_INCLUDELIST: ' ' }
  });
  return (r.result?.SOURCE_EXTENDED || []).map(x => x.LINE.replace(/\s+$/, ''));
}

function buildPoolHarness(inc, pvDefault, transaction) {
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
    if (F01MAP) { if (F01MAP[i]) ref('ZQMI_COA_F01', F01MAP[i]); else lit(l); } else ref('ZQMI_COA_F01', i + 1);
  });

  {
    let inMod = false, inEx = false;
    inc.ZQMI_COA_F02.forEach((l, i) => {
      if (/^\s*MODULE USER_COMMAND_0100 INPUT/i.test(l)) { inEx = true; lit('FORM ZZ_EXEC.'); return; }
      if (inEx) {
        if (/^\s*ENDMODULE/i.test(l)) { inEx = false; lit('ENDFORM.'); return; }
        const mm = l.match(/^\s*MESSAGE\s+(.+?)\s+TYPE\s+'.'.*$/i);
        if (mm) lit(`WRITE: / 'X|MSG|', ${mm[1]}.`);
        else if (/CALL SCREEN 0200/i.test(l)) lit("WRITE: / 'X|SCREEN0200'.");
        else ref('ZQMI_COA_F02', i + 1);
        return;
      }
      if (/^\s*MODULE\s/i.test(l)) inMod = true;
      if (inMod) { if (/^\s*ENDMODULE/i.test(l)) inMod = false; lit('*'); return; }
      ref('ZQMI_COA_F02', i + 1);
    });
  }

  inc.ZQMI_COA_ALV.forEach((line, i) => ref('ZQMI_COA_ALV', i + 1));

  RUNNER_ABAP.forEach(line => lit(line.replace('@@TCODE@@', transaction)));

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



import { execFileSync } from 'node:child_process';
import { mkdtempSync, mkdirSync, existsSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
function mapLines(o, nw) {
  const d = mkdtempSync(join(tmpdir(), 'mtp'));
  writeFileSync(join(d, 'o'), o.join('\n') + '\n'); writeFileSync(join(d, 'n'), nw.join('\n') + '\n');
  let txt; try { txt = execFileSync('diff', ['--unchanged-line-format=U %dn\n', '--old-line-format=', '--new-line-format=N\n', join(d, 'o'), join(d, 'n')], { encoding: 'utf8', maxBuffer: 1 << 26 }); }
  catch (e) { if (e.status === 1) txt = e.stdout; else throw e; }
  return txt.split('\n').filter(Boolean).map(x => x.startsWith('U ') ? +x.slice(2) : null);
}

const cases = [
  ['26', '0085463349', 'before26'],
  ['27', '0085463572', 'before27'],
  ['27', '0085463559', 'before27'],
  ['28', '0085461242', 'before28'],
  ['control', '0085463721', 'before26'],
];
const path = name => new URL(name, import.meta.url);
const localSource = name => readFileSync(path(name), 'utf8').trimEnd()
  .split('\n').map(line => line.trimEnd());
const baselines = {
  before26: localSource('../zqm002_do85463349_prd_20261221/src_prd_ZQMI_COA_F01.abap'),
  before27: localSource('../../src/alias_limit_20261223/qa/ZQMI_COA_F01_QA_patch.abap'),
  before28: localSource('../../src/alias_limit_20261223/ZQMI_COA_F01_dev_orig.abap'),
};
await serverManager.loadConfig();
const target = await serverManager.setActiveServer('Production AIX');
if (!target.connected || target.server?.name !== 'Production AIX') throw Error('Wrong server');
const live = {};
for (const name of ['ZQMI_COA_TOP', 'ZQMI_COA_F01', 'ZQMI_COA_F02', 'ZQMI_COA_ALV']) {
  live[name] = await readProg(name);
  if (!live[name].length) throw Error('Source unavailable: ' + name);
}
if (JSON.stringify(live.ZQMI_COA_F01) !== JSON.stringify(localSource('../../src/alias_limit_20261223/ZQMI_COA_F01_dev_patch.abap'))) {
  throw Error('Active PRD F01 differs from transported source');
}
let failed = false;
for (const [caseId, delivery, baseline] of cases) {
  for (const transaction of ['ZQM002', 'ZQM003']) {
    for (const variant of [baseline, 'active']) {
      const source = { ...live, ZQMI_COA_F01: baselines[variant] || live.ZQMI_COA_F01 };
      F01MAP = variant === 'active' ? null : mapLines(live.ZQMI_COA_F01, source.ZQMI_COA_F01);
      const tag = Date.now().toString(36).slice(-7);
      const program = buildPoolHarness(source, delivery, transaction);
      try {
        const r = await call_function({
          function_name: 'RFC_ABAP_INSTALL_AND_RUN',
          parameters: { PROGRAM: program.map(LINE => ({ LINE: LINE.replace('@@TAG@@', tag) })), WRITES: [] },
        });
        const lines = (r.result?.WRITES || []).map(x => x.ZEILE.trimEnd());
        const marker = lines.find(line => line.startsWith('V|TAG|')) || '';
        const valid = marker.includes(delivery) && marker.includes(tag) && lines.includes('END|');
        const error = r.result?.ERRORMESSAGE || r.error || lines.find(line => /GENERR|WRONG_SYSTEM/.test(line));
        writeFileSync(path([caseId, delivery, transaction, variant].join('_') + '.txt'), lines.join('\n') + '\n');
        console.log(caseId, delivery, transaction, variant, valid ? 'OK' : 'INVALID', lines.filter(line => /^N\|IT_(DATA|ALVR)/.test(line)).join(' '), error || '');
        failed ||= !valid || Boolean(error);
      } catch (error) {
        console.error(caseId, delivery, transaction, variant, error.message);
        failed = true;
      }
      await new Promise(resolve => setTimeout(resolve, 1100));
    }
  }
}
process.exit(failed ? 1 : 0);
