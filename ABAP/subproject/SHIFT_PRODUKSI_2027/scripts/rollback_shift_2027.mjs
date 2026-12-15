/** Rollback Shift 2027 objects in sandbox-new to *_before_shift2027_20261215, saving live versions as *_after_shift2027_20261215 first. */
import { createHash, randomUUID } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const phase = process.argv[2]; // backup | rollback | verify
const TR = 'TRDK921890';
const objects = ['ZPPR_JR_DAILY_F01', 'ZPPR_JR_DAILY_TTE_F01', 'ZTPPR_JR_DAILY_PROCESS_CV_TH',
  'ZPPR_SLITTING_REKAP_PC_V2_TOP', 'ZPPR_SLITTING_REKAP_PC_V2_F01', 'ZPPR_SLITTING_REKAP_PC_TTE_TOP',
  'ZPPR_SLITTING_REKAP_PC_TTE_F01', 'ZPPI_CHANGE_BOM_PO_F01', 'ZPPI_CHANGE_BOM_PO_BC_F01', 'ZTPPI_CHANGE_BOM_PO', 'ZMMF_SCARP'];
const before = o => resolve(root, 'outputs', `${o}_sandbox_new_TRS_before_shift2027_20261215.abap`);
const after = o => resolve(root, 'outputs', `${o}_sandbox_new_TRS_after_shift2027_20261215.abap`);
const formBefore = resolve(root, 'outputs', 'ZSF_SCARP_sandbox_new_TRS_before_shift2027_20261215.xml');
const formAfter = resolve(root, 'outputs', 'ZSF_SCARP_sandbox_new_TRS_after_shift2027_20261215.xml');
const emit = (test, object, status, d = {}) => console.log(JSON.stringify({ test, object, status, ...d }));
const lines = t => { const r = t.replaceAll('\r\n', '\n').split('\n'); if (r.at(-1) === '') r.pop(); return r.map(l => l.trimEnd()); };
const hash = l => createHash('sha256').update(l.join('\n')).digest('hex');
const norm = x => x.toString('utf8').replace(/ ID="\d+\s*"/g, ' ID=""');
const var1 = x => x.toString('utf8').match(/<NAME>VAR1<\/NAME><TYPING>TYPE<\/TYPING><TYPENAME>([^<]+)</)?.[1];

async function fresh() {
  await HANDLERS.set_active_server({ server_ref: 'sandbox-new' });
  const s = await HANDLERS.get_system_info({});
  if (s.sid !== 'TRS' || s.active_server !== 'Sandbox New Company' || s.system_info?.RFCIPADDR !== '192.168.6.243') throw new Error('Wrong target');
}
async function rfc(fn, p) {
  const r = await HANDLERS.call_function({ function_name: fn, parameters: p, server: 'sandbox-new' });
  if (r.sid !== 'TRS') throw new Error('Wrong route'); return r.result;
}
async function readSource(o) {
  const a = ['REPORT ZTMP_SHIFT_READ.', 'DATA: T TYPE TABLE OF STRING, S TYPE STRING, O TYPE STRING,',
    '      N(6) TYPE N, P TYPE I, L TYPE I, X TYPE I.', `READ REPORT '${o}' INTO T.`,
    "IF SY-SUBRC <> 0. WRITE / 'NOSRC'. RETURN. ENDIF.", 'LOOP AT T INTO S.',
    '  N = SY-TABIX. L = STRLEN( S ). P = 0.', '  DO.', '    X = L - P. IF X > 60. X = 60. ENDIF.',
    '    IF X > 0. O = S+P(X). ELSE. CLEAR O. ENDIF.', "    CONCATENATE '#' N '|' O '~' INTO O RESPECTING BLANKS.",
    '    WRITE / O.', '    P = P + 60. IF P >= L. EXIT. ENDIF.', '  ENDDO.', 'ENDLOOP.'];
  const d = await rfc('RFC_ABAP_INSTALL_AND_RUN', { PROGRAM: a.map(LINE => ({ LINE })) });
  if (d.ERRORMESSAGE) throw new Error(d.ERRORMESSAGE);
  const out = [];
  for (const row of d.WRITES ?? []) {
    const m = row.ZEILE.match(/^#\s*(\d+)\|([\s\S]*)~\s*$/); if (!m) throw new Error('bad row ' + o);
    const i = Number(m[1]) - 1; out[i] = (out[i] ?? '') + m[2];
  }
  if (!out.length) throw new Error('No source ' + o);
  return Array.from(out, l => (l ?? '').trimEnd());
}
async function exportForm() {
  const d = await rfc('Z_RFC_SSF_EXPORT', { IV_OBJECT_TYPE: 'SMARTFORM', IV_OBJECT_NAME: 'ZSF_SCARP' });
  if (d.EV_STATE !== 'FOUND' || d.EV_ACTIVE !== 'X') throw new Error('form export failed'); return d;
}

await fresh();
if (phase === 'backup') {
  for (const o of objects) {
    if (existsSync(after(o))) throw new Error('exists ' + after(o));
    const live = await readSource(o);
    const cand = lines(readFileSync(resolve(root, 'src', `${o}.abap`), 'utf8'));
    writeFileSync(after(o), live.join('\n'));
    emit('Backup after', o, hash(live) === hash(cand) ? 'PASS' : 'WARN', { lines: live.length, sha256: hash(live), sameAsSrc: hash(live) === hash(cand) });
  }
  const f = await exportForm();
  writeFileSync(formAfter, f.EV_CONTENT);
  emit('Backup after', 'ZSF_SCARP', var1(f.EV_CONTENT) === 'CHAR4' ? 'PASS' : 'WARN', { var1: var1(f.EV_CONTENT), bytes: f.EV_CONTENT.length });
} else if (phase === 'rollback') {
  // Smart Form first, then programs (ZMMF_SCARP immediately after form)
  for (const o of objects) {
    const live = await readSource(o);
    if (hash(live) !== hash(lines(readFileSync(after(o), 'utf8')))) throw new Error('Live changed since backup: ' + o);
  }
  await fresh(); const live = await exportForm();
  if (norm(live.EV_CONTENT) !== norm(readFileSync(formAfter))) throw new Error('Form changed since backup');
  await fresh();
  const r = await rfc('Z_RFC_SSF_IMPORT', { IV_OBJECT_TYPE: 'SMARTFORM', IV_OBJECT_NAME: 'ZSF_SCARP',
    IV_CONTENT: readFileSync(formBefore), IV_EXPECTED_TARGET_TOKEN: live.EV_CHANGE_TOKEN, IV_REQUEST_ID: randomUUID(), IV_TRANSPORT_REQUEST: TR });
  emit('Rollback', 'ZSF_SCARP', r.EV_SAVED === 'X' && r.EV_ACTIVATED === 'X' && r.EV_ACTIVE === 'X' ? 'PASS' : 'FAIL',
    { errorCode: r.EV_ERROR_CODE, messages: (r.ET_MESSAGES ?? []).map(m => m.MESSAGE) });
  if (r.EV_SAVED !== 'X') throw new Error('Form rollback failed');
  await fresh();
  for (const o of ['ZMMF_SCARP', ...objects.filter(x => x !== 'ZMMF_SCARP')]) {
    const src = lines(readFileSync(before(o), 'utf8'));
    const u = await rfc('Z_RFC_PROGRAM_UPDATE', { IV_PROGRAM_NAME: o, IV_PACKAGE: '$TMP', IV_CORRNUMBER: ' ', IT_SOURCE: src.map(LINE => ({ LINE })) });
    const rb = await readSource(o);
    emit('Rollback', o, u.EV_SUCCESS === 'X' && hash(rb) === hash(src) ? 'PASS' : 'FAIL', { lines: rb.length, sha256: hash(rb), message: u.EV_MESSAGE });
    if (u.EV_SUCCESS !== 'X') throw new Error('Rollback failed ' + o);
  }
} else if (phase === 'verify') {
  for (const o of objects) {
    const rb = await readSource(o); const src = lines(readFileSync(before(o), 'utf8'));
    emit('Verify original', o, hash(rb) === hash(src) ? 'PASS' : 'FAIL', { lines: rb.length });
  }
  await fresh(); const f = await exportForm();
  emit('Verify original', 'ZSF_SCARP', norm(f.EV_CONTENT) === norm(readFileSync(formBefore)) ? 'PASS' : 'FAIL', { var1: var1(f.EV_CONTENT) });
} else throw new Error('phase?');
