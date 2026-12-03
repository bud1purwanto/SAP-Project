// Cek pemasangan CR TRDK924975 (CR 6 revisi QA) di DEV, baca saja (3 Des 2026)
import { readFileSync, writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const OUT = '/data/Projects/SAP/ABAP/subproject/COA/outputs';
const rt = async (t, w, f) => { try { const r = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: t, DELIMITER: '|', OPTIONS: w.map(TEXT => ({ TEXT })), FIELDS: f.map(FIELDNAME => ({ FIELDNAME })) } }); return (r.result?.DATA || []).map(x => x.WA.split('|').map(s => s.trim()).join(' | ')); } catch (e) { return ['ERR ' + e.message]; } };
const norm = a => { const x = a.map(l => l.replace(/\s+$/, '')); while (x.length && x[x.length - 1] === '') x.pop(); return x; };
const files = { ZQMI_COA_TOP: 'ZQMI_COA_TOP_shelflife_patch.abap', ZQMI_COA_F01: 'ZQMI_COA_F01_totroll_patch.abap', ZQMI_COA_F02: 'ZQMI_COA_F02_outlim_patch.abap', ZMAP_COA_BATCH: 'ZMAP_COA_BATCH_shelflife_patch.abap' };
console.log('== Source DEV vs file patch');
for (const [p, f] of Object.entries(files)) {
  const r = await call_function({ function_name: 'RPY_PROGRAM_READ', parameters: { PROGRAM_NAME: p, WITH_LOWERCASE: 'X', ONLY_SOURCE: 'X' } });
  const dev = norm((r.result?.SOURCE_EXTENDED || r.result?.SOURCE || []).map(x => x.LINE ?? ''));
  const pat = norm(readFileSync(`${OUT}/${f}`, 'utf8').split('\n'));
  writeFileSync(`${OUT}/dev_check_cr6_20261203/${p}_DEV_20261203.abap`, dev.join('\n') + '\n');
  let diff = 0, first = -1; const n = Math.max(dev.length, pat.length);
  for (let i = 0; i < n; i++) if ((dev[i] ?? '') !== (pat[i] ?? '')) { diff++; if (first < 0) first = i + 1; }
  console.log(`${p}: DEV ${dev.length} baris, patch ${pat.length}, baris beda ${diff}${first > 0 ? ' (pertama baris ' + first + ': DEV="' + (dev[first - 1] ?? '') + '" patch="' + (pat[first - 1] ?? '') + '")' : ''}`);
}
const prog = [
  'REPORT ZTMP_CR6CHK LINE-SIZE 255.',
  'DATA: LT TYPE STANDARD TABLE OF STRING, LM TYPE STRING, LL TYPE I,',
  '      LW TYPE STRING, LF TYPE RS38L_FNAM, LP TYPE TFDIR-PNAME,',
  '      LV_PRE TYPE STRING, LT_INC TYPE STANDARD TABLE OF TRDIR-NAME,',
  '      LV_INC TYPE TRDIR-NAME, LV_HIT TYPE I, LV_DAY TYPE I,',
  '      LT_P TYPE STANDARD TABLE OF PROGNAME, LV_PG TYPE PROGNAME.',
  "APPEND 'ZQMI_COA' TO LT_P. APPEND 'ZMAP_COA_BATCH' TO LT_P.",
  'LOOP AT LT_P INTO LV_PG.',
  '  READ REPORT LV_PG INTO LT.',
  '  SYNTAX-CHECK FOR LT MESSAGE LM LINE LL WORD LW PROGRAM LV_PG.',
  "  WRITE: / '#SYN', LV_PG, SY-SUBRC, LL, LM.",
  'ENDLOOP.',
  "DATA LT_F TYPE STANDARD TABLE OF TDSFNAME. DATA LV_F TYPE TDSFNAME.",
  "APPEND 'ZQMF_COA' TO LT_F. APPEND 'ZQMF_COA_EXPORT' TO LT_F.",
  'LOOP AT LT_F INTO LV_F.',
  '  CLEAR: LF, LP, LV_HIT, LV_DAY.',
  "  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'",
  '    EXPORTING FORMNAME = LV_F IMPORTING FM_NAME = LF',
  '    EXCEPTIONS OTHERS = 1.',
  '  SELECT SINGLE PNAME FROM TFDIR INTO LP WHERE FUNCNAME = LF.',
  "  CONCATENATE LP+0(8) 'L' LP+12 '%' INTO LV_PRE.",
  '  SELECT NAME FROM TRDIR INTO TABLE LT_INC WHERE NAME LIKE LV_PRE.',
  '  LOOP AT LT_INC INTO LV_INC.',
  '    READ REPORT LV_INC INTO LT.',
  "    FIND ALL OCCURRENCES OF 'Surabaya' IN TABLE LT",
  '      IN CHARACTER MODE MATCH COUNT LL.',
  '    LV_HIT = LV_HIT + LL.',
  "    FIND ALL OCCURRENCES OF 'DATE_COMPUTE_DAY' IN TABLE LT",
  '      IN CHARACTER MODE MATCH COUNT LL.',
  '    LV_DAY = LV_DAY + LL.',
  '  ENDLOOP.',
  "  WRITE: / '#SF', LV_F, LF, LP, 'Surabaya', LV_HIT,",
  "    'DATE_COMPUTE_DAY', LV_DAY.",
  'ENDLOOP.',
];
for (const l of prog) if (l.length > 72) throw new Error('>72 ' + l);
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: prog.map(LINE => ({ LINE })), WRITES: [] } });
console.log('== Syntax & smartform', r.result?.ERRORMESSAGE || '');
for (const w of r.result?.WRITES || []) console.log(w.ZEILE.trimEnd());
console.log('== STXFADM', await rt('STXFADM', ["FORMNAME LIKE 'ZQMF_COA%'"], ['FORMNAME', 'LASTUSER', 'LASTDATE', 'LASTTIME']));
console.log('== STXSHEAD', await rt('STXSHEAD', ["STYLENAME = 'ZQMF_COA'"], ['ACTIVE', 'VARI', 'TDLUSER', 'TDLDATE', 'TDLTIME']));
console.log('== STXSPARA', await rt('STXSPARA', ["STYLENAME = 'ZQMF_COA'"], ['ACTIVE', 'VARI', 'TDPARGRAPH', 'TDHEIGHT']));
console.log('== REPOSRC', await rt('REPOSRC', ["PROGNAME IN ('ZQMI_COA_TOP','ZQMI_COA_F01','ZQMI_COA_F02','ZMAP_COA_BATCH')"], ['PROGNAME', 'R3STATE', 'UNAM', 'UDAT', 'UTIME']));
console.log('== DWINACTIV', await rt('DWINACTIV', ["OBJ_NAME LIKE 'Z%COA%'"], ['OBJECT', 'OBJ_NAME', 'UNAME']));
console.log('== E070', await rt('E070', ["TRKORR IN ('TRDK924975','TRDK924976')"], ['TRKORR', 'TRSTATUS', 'AS4DATE', 'AS4TIME']));
console.log('== E071 976', await rt('E071', ["TRKORR = 'TRDK924976'"], ['AS4POS', 'PGMID', 'OBJECT', 'OBJ_NAME', 'LOCKFLAG']));
console.log('== VRSD hari ini', await rt('VRSD', ["DATUM >= '20261203'", "AND ( OBJNAME LIKE 'ZQM%' OR OBJNAME LIKE 'ZMAP_COA%' )"], ['OBJTYPE', 'OBJNAME', 'VERSNO', 'KORRNUM', 'AUTHOR', 'DATUM', 'ZEIT']));
process.exit(0);
