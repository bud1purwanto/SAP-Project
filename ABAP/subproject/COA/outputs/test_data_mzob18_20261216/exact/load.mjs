// node load.mjs <target> <mode:ins|del> TABLE...   (reads manifest.json)
import { use, dd } from './full.mjs'; import { call_function } from './lib.mjs';
import { readFileSync, writeFileSync, existsSync, appendFileSync } from 'node:fs';
const [tgt, mode, ...tabs] = process.argv.slice(2);
const tag = tgt.startsWith('sandbox') ? 'sbx' : 'dev';
const M = JSON.parse(readFileSync(process.env.MAN || 'manifest.json'));
await use('prod'); const DD = {}; for (const t of tabs) DD[t] = await dd(t);
await use(tgt);
const CORE = { sbx: '0000000910', dev: '0000000914' }[tag];
const remap = (t, r) => { r = { ...r }; if (t === 'AUSP' && r.ATINN === '0000000901') r.ATINN = CORE; const zm = JSON.parse(process.env.ZMAP || '{}'); if ((t === 'CAWN' || t === 'CAWNT') && zm[r.ATZHL]) r.ATZHL = zm[r.ATZHL]; return r; };
const numeric = new Set(['P', 'F', 'I', 'N', 'D', 'T', 'b', 's']);
const lit = (s) => s.replace(/`/g, '``');
function prog(table, fields, rows, del) {
  const L = ['REPORT ZCPY.', 'DATA: LT TYPE TABLE OF STRING, LV TYPE STRING.', 'DATA: LR TYPE REF TO DATA, LV_T(30) TYPE C.',
    'DATA: LT_F TYPE TABLE OF STRING, LT_V TYPE TABLE OF STRING.', 'DATA: LV_F TYPE STRING, LV_V TYPE STRING, LV_S TYPE STRING.',
    'DATA: LV_N TYPE I, LV_D TYPE I, LV_I TYPE I, LV_E TYPE I.', 'FIELD-SYMBOLS: <W> TYPE ANY, <F> TYPE ANY.'];
  const put = (s) => { const ch = s.match(/.{1,45}/gs) || ['']; L.push('LV = `' + lit(ch[0]) + '`.'); for (const c of ch.slice(1)) L.push('CONCATENATE LV `' + lit(c) + '` INTO LV.'); L.push('APPEND LV TO LT.'); };
  put(['H', table, ...fields.map(f => f.FIELDNAME)].join('|'));
  for (const [i, r] of rows) put(['R', String(i), ...fields.map(f => { const v = r[f.FIELDNAME] ?? ''; return numeric.has(f.INTTYPE) && /^[\s0.E+\-]*$/.test(v) ? '' : v; })].join('|'));
  L.push('LOOP AT LT INTO LV.', "  IF LV(1) = 'H'.", "    SPLIT LV AT '|' INTO TABLE LT_F.", '    READ TABLE LT_F INTO LV_F INDEX 2.', '    LV_T = LV_F.',
    '    CREATE DATA LR TYPE (LV_T).', '    ASSIGN LR->* TO <W>.', '    CONTINUE.', '  ENDIF.', '  CLEAR <W>.', "  SPLIT LV AT '|' INTO TABLE LT_V.",
    '  READ TABLE LT_V INTO LV_S INDEX 2.', '  LOOP AT LT_V INTO LV_V FROM 3.', '    LV_I = SY-TABIX.', '    CHECK LV_V IS NOT INITIAL.',
    '    READ TABLE LT_F INTO LV_F INDEX LV_I.', '    ASSIGN COMPONENT LV_F OF STRUCTURE <W> TO <F>.', '    CHECK SY-SUBRC = 0.',
    '    TRY.', '        <F> = LV_V.', '      CATCH CX_ROOT.', '        ADD 1 TO LV_E.', "        WRITE: / 'CNV', LV_S, LV_F, LV_V(30).", '    ENDTRY.', '  ENDLOOP.',
    del ? '  DELETE (LV_T) FROM <W>.' : '  INSERT (LV_T) FROM <W>.',
    '  IF SY-SUBRC = 0.', '    ADD 1 TO LV_N.', "    WRITE: / 'OK', LV_S.", '  ELSE.', '    ADD 1 TO LV_D.', "    WRITE: / 'DUP', LV_S.", '  ENDIF.', 'ENDLOOP.', 'COMMIT WORK.',
    "WRITE: / 'SUM', LV_N, LV_D, LV_E.");
  return L;
}
const CH = Number(process.env.CH || 60);
const logf = `log_${tag}.json`; const LOG = existsSync(logf) ? JSON.parse(readFileSync(logf)) : {};
for (const t of tabs) {
  const F = DD[t]; const keys = F.filter(f => f.KEYFLAG === 'X');
  let rows = (M[t] || []).map(r => remap(t, r));
  if (mode === 'del') { const ks = new Set(LOG[t]?.ok || []); rows = rows.filter(r => ks.has(keys.map(k => r[k.FIELDNAME]).join('/'))); }
  const useF = mode === 'del' ? keys : F;
  const idx = rows.map((r, i) => [i, r]); let ok = [], dup = [], cnv = [];
  for (let s = 0; s < idx.length; s += CH) {
    const part = idx.slice(s, s + CH); const L = prog(t, useF, part, mode === 'del');
    const bad = L.find(l => l.length > 72); if (bad) throw new Error('long ' + bad);
    const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: L.map(LINE => ({ LINE })), WRITES: [] } });
    if (r.result?.ERRORMESSAGE) { console.error(t, 'ERR', r.result.ERRORMESSAGE); process.exit(1); }
    for (const w of (r.result?.WRITES || []).map(w => w.ZEILE)) {
      const m = w.match(/^(OK|DUP|CNV)\s+(\d+)/); if (!m) { if (!/^SUM/.test(w)) console.log('  ?', w); continue; }
      const key = keys.map(k => rows[Number(m[2])][k.FIELDNAME]).join('/');
      (m[1] === 'OK' ? ok : m[1] === 'DUP' ? dup : cnv).push(m[1] === 'CNV' ? w : key);
    }
  }
  if (mode === 'ins') LOG[t] = { ok: [...(LOG[t]?.ok || []), ...ok], dup };
  else LOG[t] = { ok: (LOG[t]?.ok || []).filter(k => !ok.includes(k)), dup: LOG[t]?.dup || [], deleted: ok };
  writeFileSync(logf, JSON.stringify(LOG, null, 1));
  console.log(t, mode, 'rows', rows.length, 'ok', ok.length, 'dup', dup.length, 'cnv', cnv.length, cnv.slice(0, 3).join(' ; '), dup.slice(0, 3).join(' ; '));
  appendFileSync(`run_${tag}.log`, `${new Date().toISOString()} ${t} ${mode} rows=${rows.length} ok=${ok.length} dup=${dup.length} cnv=${cnv.length}\n`);
}
process.exit(0);
