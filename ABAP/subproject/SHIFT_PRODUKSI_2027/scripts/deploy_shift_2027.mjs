/** Validate and deploy only the approved Shift 2027 objects to Sandbox New Company. */
import { createHash, randomUUID } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { basename, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const phase = process.argv[2];
const only = process.argv.slice(3).map(name => name.toUpperCase());
const sourceObjects = new Map([
  ['ZPPR_JR_DAILY_F01', 'ZPPR_JR_DAILY_PROCESS_CV_TH_LM'],
  ['ZPPR_JR_DAILY_TTE_F01', 'ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE'],
  ['ZTPPR_JR_DAILY_PROCESS_CV_TH', 'ZTPPR_JR_DAILY_PROCESS_CV_TH'],
  ['ZPPR_SLITTING_REKAP_PC_V2_TOP', 'ZPPR_SLITTING_REKAP_PC_V2'],
  ['ZPPR_SLITTING_REKAP_PC_V2_F01', 'ZPPR_SLITTING_REKAP_PC_V2'],
  ['ZPPR_SLITTING_REKAP_PC_TTE_TOP', 'ZPPR_SLITTING_REKAP_PC_TTE_V2'],
  ['ZPPR_SLITTING_REKAP_PC_TTE_F01', 'ZPPR_SLITTING_REKAP_PC_TTE_V2'],
  ['ZPPI_CHANGE_BOM_PO_F01', 'ZPPI_CHANGE_BOM_PO'],
  ['ZPPI_CHANGE_BOM_PO_BC_F01', 'ZPPI_CHANGE_BOM_PO_BC'],
  ['ZTPPI_CHANGE_BOM_PO', 'ZTPPI_CHANGE_BOM_PO'],
  ['ZMMF_SCARP', 'ZMMF_SCARP'],
  ['ZTPPR_REC_EXEC_REPORT', 'ZTPPR_REC_EXEC_REPORT'],
  ['ZTPPI_RM_CONS_AGS', 'ZTPPI_RM_CONS_AGS'],
]);
const smartForm = 'ZSF_SCARP';
const serverRef = 'sandbox-new';
const host = '192.168.6.243';
const suffix = process.env.BACKUP_SUFFIX || '_sandbox_new_TRS_before_shift2027_20261215';

function emit(test, object, status, details = {}) {
  console.log(JSON.stringify({ test, object, status, ...details }));
}

function sourceLines(source) {
  const result = source.replaceAll('\r\n', '\n').split('\n');
  // RPY_PROGRAM_READ strips trailing blank columns. Keep indentation and blank source rows.
  if (result.at(-1) === '') result.pop();
  return result.map(line => line.trimEnd());
}

function sourceHash(lines) {
  return createHash('sha256').update(lines.join('\n')).digest('hex');
}

function artifactPath(object, extension, backup = false) {
  return backup
    ? resolve(root, 'outputs', `${object}${suffix}.${extension}`)
    : resolve(root, 'src', `${object}.${extension}`);
}

async function rfc(function_name, parameters = {}) {
  const reply = await HANDLERS.call_function({ function_name, parameters, server: serverRef });
  if (reply.mode !== 'LIVE' || reply.active_server !== 'Sandbox New Company' || reply.sid !== 'TRS') {
    throw new Error(`Unexpected SAP route for ${function_name}`);
  }
  return reply.result;
}

async function verifyDestination() {
  await HANDLERS.set_active_server({ server_ref: serverRef });
  const sys = await HANDLERS.get_system_info({});
  if (sys.mode !== 'LIVE' || sys.sid !== 'TRS' || sys.active_server !== 'Sandbox New Company' ||
      sys.system_info?.RFCIPADDR !== host || sys.system_info?.RFCSAPRL !== '731') {
    throw new Error('Target endpoint does not match the Sandbox New Company project configuration');
  }
  const client = await HANDLERS.read_table({
    table: 'T000', fields: ['MANDT', 'CCCATEGORY'], where: ["MANDT = '130'"], rowcount: 1,
  });
  if (client.rows?.[0]?.MANDT !== '130' || client.rows?.[0]?.CCCATEGORY !== 'C') {
    throw new Error('Client 130 is not verified as a customizing client on the target');
  }
  emit('Destination', serverRef, 'PASS', { endpoint: host, aliasSid: sys.sid, rfcSid: sys.system_info.RFCSYSID, client: '130' });
}

async function readSource(object) {
  // RPY_PROGRAM_READ upper-cases some native SQL lines; READ REPORT returns the stored text.
  if (!/^[A-Z0-9_\/]+$/.test(object)) throw new Error(`Invalid object name ${object}`);
  const abap = [
    'REPORT ZTMP_SHIFT_READ.',
    'DATA: T TYPE TABLE OF STRING, S TYPE STRING, O TYPE STRING,',
    '      N(6) TYPE N, P TYPE I, L TYPE I, X TYPE I.',
    `READ REPORT '${object}' INTO T.`,
    "IF SY-SUBRC <> 0. WRITE / 'NOSRC'. RETURN. ENDIF.",
    'LOOP AT T INTO S.',
    '  N = SY-TABIX. L = STRLEN( S ). P = 0.',
    '  DO.',
    '    X = L - P. IF X > 60. X = 60. ENDIF.',
    "    IF X > 0. O = S+P(X). ELSE. CLEAR O. ENDIF.",
    "    CONCATENATE '#' N '|' O '~' INTO O RESPECTING BLANKS.",
    '    WRITE / O.',
    '    P = P + 60. IF P >= L. EXIT. ENDIF.',
    '  ENDDO.',
    'ENDLOOP.',
  ];
  const data = await rfc('RFC_ABAP_INSTALL_AND_RUN', { PROGRAM: abap.map(LINE => ({ LINE })) });
  if (data.ERRORMESSAGE) throw new Error(`READ REPORT failed for ${object}: ${data.ERRORMESSAGE}`);
  const rows = (data.WRITES ?? []).map(row => row.ZEILE);
  if (rows.some(r => r.trim() === 'NOSRC') || !rows.length) throw new Error(`No active source for ${object}`);
  const lines = [];
  for (const row of rows) {
    const m = row.match(/^#\s*(\d+)\|([\s\S]*)~\s*$/);
    if (!m) throw new Error(`Unexpected READ REPORT row for ${object}: ${row.slice(0, 40)}`);
    const i = Number(m[1]) - 1;
    lines[i] = (lines[i] ?? '') + m[2];
  }
  return Array.from(lines, l => (l ?? '').trimEnd());
}

async function exportSmartForm() {
  const data = await rfc('Z_RFC_SSF_EXPORT', { IV_OBJECT_TYPE: 'SMARTFORM', IV_OBJECT_NAME: smartForm });
  if (data.EV_STATE !== 'FOUND' || data.EV_ACTIVE !== 'X' || !data.EV_CHANGE_TOKEN || !Buffer.isBuffer(data.EV_CONTENT)) {
    throw new Error(`Cannot export active Smart Form: ${JSON.stringify(data.ET_MESSAGES ?? [])}`);
  }
  return data;
}

function formNormalized(xml) {
  // Z_RFC_SSF_EXPORT renumbers internal node IDs on every export.
  return xml.toString('utf8').replace(/ ID="\d+\s*"/g, ' ID=""');
}

function formParameter(xml) {
  return xml.toString('utf8').match(/<NAME>VAR1<\/NAME><TYPING>TYPE<\/TYPING><TYPENAME>([^<]+)<\/TYPENAME>/)?.[1];
}

async function syntaxCheck(program, lines) {
  const abap = [
    'PROGRAM ZSYNTAX_CHK_TMP LINE-SIZE 255 NO STANDARD PAGE HEADING.',
    'DATA: T TYPE TABLE OF STRING, S TYPE STRING,',
    '      M TYPE STRING, L TYPE I, W TYPE STRING.',
  ];
  for (const line of lines) {
    const escaped = line.match(/[\s\S]{1,22}/g)?.map(part => part.replaceAll("'", "''")) ?? [];
    abap.push('CLEAR S.');
    for (const part of escaped) {
      abap.push('CONCATENATE S');
      abap.push(` '${part}' INTO S RESPECTING BLANKS.`);
    }
    abap.push('APPEND S TO T.');
  }
  abap.push(
    'SYNTAX-CHECK FOR T MESSAGE M LINE L WORD W',
    ` PROGRAM '${program}'.`,
    'IF SY-SUBRC = 0.',
    "  WRITE / 'SYNTAXOK'.",
    'ELSE.',
    "  WRITE: / 'SYNTAXERR', L, W.",
    '  WRITE / M.',
    'ENDIF.',
  );
  if (abap.some(line => line.length > 72)) throw new Error('PROGTAB line is too long');
  const data = await rfc('RFC_ABAP_INSTALL_AND_RUN', { PROGRAM: abap.map(LINE => ({ LINE })) });
  const messages = (data.WRITES ?? []).map(row => row.ZEILE.trim());
  const pass = messages.includes('SYNTAXOK') && !data.ERRORMESSAGE;
  emit('Syntax', program, pass ? 'PASS' : 'FAIL', {
    lines: lines.length, messages, wrapperError: data.ERRORMESSAGE || undefined,
  });
  return pass;
}

function combineWithCandidates(program, lines, changed) {
  const included = new Set();
  const joined = lines.flatMap(line => {
    const name = line.match(/^\s*INCLUDE\s+(\w+)\s*\./i)?.[1]?.toUpperCase();
    if (!name || !changed.has(name) || sourceObjects.get(name) !== program) return [line];
    included.add(name);
    return changed.get(name);
  });
  for (const object of changed.keys()) {
    if (object !== program && sourceObjects.get(object) === program && !included.has(object)) {
      throw new Error(`Could not resolve include ${object} in ${program}`);
    }
  }
  return joined;
}

async function pushProgram(object, lines, backup) {
  const latest = await readSource(object);
  if (sourceHash(latest) !== sourceHash(backup)) throw new Error(`Concurrent source change in ${object}; push stopped`);
  const result = await rfc('Z_RFC_PROGRAM_UPDATE', {
    IV_PROGRAM_NAME: object, IV_PACKAGE: '$TMP', IV_CORRNUMBER: ' ',
    IT_SOURCE: lines.map(LINE => ({ LINE })),
  });
  if (result.EV_SUCCESS !== 'X') {
    emit('Push', object, 'FAIL', { evSuccess: result.EV_SUCCESS, message: result.EV_MESSAGE });
    throw new Error(`Z_RFC_PROGRAM_UPDATE rejected ${object}`);
  }
  const readback = await readSource(object);
  const pass = sourceHash(readback) === sourceHash(lines);
  emit('Push', object, pass ? 'PASS' : 'FAIL', {
    evSuccess: result.EV_SUCCESS, lines: readback.length, sha256: sourceHash(readback), message: result.EV_MESSAGE,
  });
  if (!pass) throw new Error(`Source readback mismatch: ${object}`);
}

async function freshSession() {
  // Export node IDs are numbered per RFC session; the import token is computed the same way.
  const r = await HANDLERS.set_active_server({ server_ref: serverRef });
  if (r.success === false) throw new Error('Cannot reopen sandbox-new session');
}

async function pushForm(candidate, backup) {
  await freshSession();
  const live = await exportSmartForm();
  if (formNormalized(live.EV_CONTENT) !== formNormalized(backup)) throw new Error('Concurrent Smart Form change; push stopped');
  const pattern = /(<NAME>VAR1<\/NAME><TYPING>TYPE<\/TYPING><TYPENAME>)CHAR3(<\/TYPENAME>)/;
  const liveXml = live.EV_CONTENT.toString('utf8');
  if ((liveXml.match(new RegExp(pattern.source, 'g')) ?? []).length !== 1) throw new Error('VAR1 CHAR3 not unique in live form');
  const content = Buffer.from(liveXml.replace(pattern, '$1CHAR4$2'), 'utf8');
  if (formNormalized(content) !== formNormalized(candidate)) throw new Error('Rebuilt Smart Form differs from reviewed candidate');
  await freshSession();
  const result = await rfc('Z_RFC_SSF_IMPORT', {
    IV_OBJECT_TYPE: 'SMARTFORM', IV_OBJECT_NAME: smartForm, IV_CONTENT: content,
    IV_EXPECTED_TARGET_TOKEN: live.EV_CHANGE_TOKEN, IV_REQUEST_ID: randomUUID(),
    ...(process.env.SSF_TR ? { IV_TRANSPORT_REQUEST: process.env.SSF_TR } : {}),
  });
  if (result.EV_SAVED !== 'X' || result.EV_ACTIVE !== 'X' || result.EV_ACTIVATED !== 'X') {
    emit('Push', smartForm, 'FAIL', { saved: result.EV_SAVED, active: result.EV_ACTIVE,
      activated: result.EV_ACTIVATED, errorCode: result.EV_ERROR_CODE, messages: result.ET_MESSAGES });
    throw new Error('Smart Form save/activation was not fully confirmed');
  }
  await freshSession();
  const form = await exportSmartForm();
  const pass = formParameter(form.EV_CONTENT) === 'CHAR4' && formNormalized(form.EV_CONTENT) === formNormalized(candidate);
  emit('Push', smartForm, pass ? 'PASS' : 'FAIL', { saved: result.EV_SAVED, active: result.EV_ACTIVE,
    activated: result.EV_ACTIVATED, var1: formParameter(form.EV_CONTENT) });
  if (!pass) throw new Error('Active Smart Form readback mismatch');
}

async function checkAndPush(changed, backups, formCandidate, formBackup) {
  const roots = [...new Set([...changed.keys()].map(object => sourceObjects.get(object)))];
  let checksPassed = true;
  for (const program of roots) {
    const lines = phase === 'verify' ? await readSource(program) : changed.get(program) ??
      combineWithCandidates(program, await readSource(program), changed);
    if (!await syntaxCheck(program, lines)) checksPassed = false;
  }
  if (!checksPassed) throw new Error('One or more ABAP syntax checks failed');
  if (phase !== 'push') return;
  for (const [object, lines] of changed) {
    if (object === 'ZMMF_SCARP' && formCandidate) await pushForm(formCandidate, formBackup);
    await pushProgram(object, lines, backups.get(object));
  }
}

async function main() {
  if (!['check', 'push', 'verify', 'backup'].includes(phase)) throw new Error(`Usage: ${basename(process.argv[1])} check|push|verify|backup`);
  if (phase === 'backup') {
    if (!only.length || !process.env.BACKUP_SUFFIX) throw new Error('backup needs object list and BACKUP_SUFFIX');
    await verifyDestination();
    for (const object of only) {
      const lines = await readSource(object);
      const path = artifactPath(object, 'abap', true);
      if (existsSync(path)) throw new Error(`Backup exists: ${path}`);
      writeFileSync(path, lines.join('\n'));
      emit('Backup', object, 'PASS', { lines: lines.length, sha256: sourceHash(lines) });
    }
    return;
  }
  const brief = readFileSync(resolve(root, 'docs/BRIEF_SHIFT_PRODUKSI_2027.md'), 'utf8');
  if (!brief.includes('| Status | AGREED')) throw new Error('Implementation brief is not AGREED');
  if (phase === 'push' && !brief.includes('> Konfirmasi Baginda: “push sesuai markdown project, sandbox new company”')) {
    throw new Error('Target write confirmation is missing in the project brief');
  }
  await verifyDestination();
  const changed = new Map();
  const backups = new Map();
  for (const object of sourceObjects.keys()) {
    if (only.length && !only.includes(object)) continue;
    const isOptional = object.endsWith('_TOP');
    const path = artifactPath(object, 'abap');
    if (isOptional && !existsSync(path)) continue;
    const candidate = sourceLines(readFileSync(path, 'utf8'));
    const backup = sourceLines(readFileSync(artifactPath(object, 'abap', true), 'utf8'));
    if (candidate.some(line => line.length > 255)) throw new Error(`Source line exceeds 255: ${object}`);
    if (sourceHash(candidate) === sourceHash(backup)) {
      if (isOptional) continue;
      throw new Error(`Missing candidate change: ${object}`);
    }
    const live = await readSource(object);
    const expected = phase === 'verify' ? candidate : backup;
    const pass = sourceHash(live) === sourceHash(expected);
    emit(phase === 'verify' ? 'Active readback' : 'Source preflight', object, pass ? 'PASS' : 'FAIL',
      { lines: live.length, sha256: sourceHash(live) });
    if (!pass) throw new Error(`Source differs from expected object ${object}`);
    changed.set(object, candidate);
    backups.set(object, backup);
  }
  if ((only.length && !only.includes('ZMMF_SCARP')) || process.env.SKIP_FORM === '1') { await checkAndPush(changed, backups); return; }
  const formCandidate = readFileSync(artifactPath(smartForm, 'xml'));
  const formBackup = readFileSync(artifactPath(smartForm, 'xml', true));
  if (formParameter(formCandidate) !== 'CHAR4' || formParameter(formBackup) !== 'CHAR3') {
    throw new Error('Unexpected Smart Form parameter changes');
  }
  const form = await exportSmartForm();
  const formPass = phase === 'verify' ? formParameter(form.EV_CONTENT) === 'CHAR4' : formNormalized(form.EV_CONTENT) === formNormalized(formBackup);
  emit(phase === 'verify' ? 'Active readback' : 'Source preflight', smartForm, formPass ? 'PASS' : 'FAIL',
    { var1: formParameter(form.EV_CONTENT), active: form.EV_ACTIVE });
  if (!formPass) throw new Error('Unexpected active Smart Form');
  await checkAndPush(changed, backups, formCandidate, formBackup);
}

try {
  await main();
} catch (error) {
  emit('Gate', phase, 'FAIL', { message: error.message });
  process.exitCode = 1;
}
