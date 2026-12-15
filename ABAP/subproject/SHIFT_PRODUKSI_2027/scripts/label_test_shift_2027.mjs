/** Label regression ZPP_RE: run ZMMF_SCARP as background job in sandbox-new, read spool OTF -> PDF text. Read-only. */
import { writeFileSync, mkdirSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';

const outDir = process.argv[2];
mkdirSync(outDir, { recursive: true });
await HANDLERS.set_active_server({ server_ref: 'sandbox-new' });
const sys = await HANDLERS.get_system_info({});
if (sys.sid !== 'TRS') throw new Error('Wrong target');
const run = async (abap) => {
  if (abap.some(l => l.length > 72)) throw new Error('>72 ' + abap.find(l => l.length > 72));
  const r = await HANDLERS.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: abap.map(LINE => ({ LINE })) } });
  if (r.result.ERRORMESSAGE) throw new Error(r.result.ERRORMESSAGE);
  return (r.result.WRITES ?? []).map(w => w.ZEILE.trimEnd());
};
const cases = [
  ['5000061559', '2020', 'Legacy 2020 14:38 (Shift II)'],
  ['5000061618', '2020', 'Legacy 2020 10:50'],
  ['5000066438', '2022', 'Legacy 2022 00:27 (Shift I)'],
  ['5000066508', '2022', 'Legacy 2022 17:47 (As-Is: "-" karena range III terbalik)'],
  ['5000070048', '2027', 'Baru 29.04.2027 22:59:26 -> III'],
  ['5000070049', '2027', 'Baru 29.04.2027 23:00:14 -> I'],
  ['5000070055', '2027', 'Baru 29.04.2027 23:38 plant 2000 -> I'],
  ['5000070174', '2027', 'Baru 04.06.2027 14:05 -> II'],
  ['5000070611', '2027', 'Baru 07.09.2027 16:00:16 -> III'],
  ['5000075666', '2029', 'Baru 18.06.2029 00:06 -> I'],
  ['5000075667', '2029', 'Baru 18.06.2029 06:35 -> I'],
];
const results = [];
for (const [mblnr, mjahr, scen] of cases) {
  // expected: independent re-implementation of agreed rule + As-Is rule
  const exp = await run([
    'REPORT ZTMP_LBL_EXP.',
    'DATA: D TYPE D, T TYPE T, X(3), Y TYPE ZGROUP-ZZGROUP,',
    '      V(4), N TYPE I.',
    `SELECT SINGLE CPUDT CPUTM FROM MKPF INTO (D, T)`,
    `  WHERE MBLNR = '${mblnr}' AND MJAHR = '${mjahr}'.`,
    "IF D > '20261231' OR ( D = '20261231' AND T >= '230000' ).",
    "  IF T < '070000' OR T >= '230000'. X = 'I'.",
    "  ELSEIF T < '150000'. X = 'II'. ELSE. X = 'III'. ENDIF.",
    '  SELECT COUNT(*) FROM ZGROUP INTO N WHERE ZZTANGGAL = D',
    '    AND ZZJAM_MASUK <= T AND ZZJAM_KELUAR >= T.',
    '  IF N = 1.',
    '    SELECT SINGLE ZZGROUP FROM ZGROUP INTO Y WHERE ZZTANGGAL = D',
    '      AND ZZJAM_MASUK <= T AND ZZJAM_KELUAR >= T.',
    '  ENDIF.',
    'ELSE.',
    "  IF T BETWEEN '000000' AND '070000'. X = 'I'.",
    "  ELSEIF T BETWEEN '070001' AND '153000'. X = 'II'.",
    "  ELSE. X = '-'. ENDIF.",
    '  SELECT SINGLE ZZGROUP FROM ZGROUP INTO Y WHERE ZZTANGGAL = D',
    '    AND ZZJAM_MASUK <= T AND ZZJAM_KELUAR >= T.',
    'ENDIF.',
    'CONCATENATE X Y INTO V.',
    "WRITE: / 'EXP', D, T, V.",
  ]);
  const e = exp.find(l => l.startsWith('EXP')).trim().split(/\s+/);
  // run report in background
  const job = await run([
    'REPORT ZTMP_LBL_JOB.',
    "DATA: JN TYPE TBTCJOB-JOBNAME VALUE 'ZSHIFT27_LABEL',",
    '      JC TYPE TBTCJOB-JOBCOUNT, ST TYPE TBTCO-STATUS,',
    '      MX TYPE TSP01-RQIDENT, ID TYPE TSP01-RQIDENT.',
    'SELECT MAX( RQIDENT ) FROM TSP01 INTO MX',
    '  WHERE RQOWNER = SY-UNAME.',
    "CALL FUNCTION 'JOB_OPEN' EXPORTING JOBNAME = JN",
    '  IMPORTING JOBCOUNT = JC.',
    'SUBMIT ZMMF_SCARP',
    `  WITH MBLNR = '${mblnr}' WITH MJAHR = '${mjahr}'`,
    '  VIA JOB JN NUMBER JC AND RETURN.',
    "CALL FUNCTION 'JOB_CLOSE' EXPORTING JOBCOUNT = JC JOBNAME = JN",
    "  STRTIMMED = 'X'.",
    'DO 60 TIMES.',
    '  WAIT UP TO 1 SECONDS.',
    '  SELECT SINGLE STATUS FROM TBTCO INTO ST',
    '    WHERE JOBNAME = JN AND JOBCOUNT = JC.',
    "  IF ST = 'F' OR ST = 'A'. EXIT. ENDIF.",
    'ENDDO.',
    'SELECT MAX( RQIDENT ) FROM TSP01 INTO ID',
    '  WHERE RQOWNER = SY-UNAME',
    '  AND RQIDENT > MX.',
    "WRITE: / 'JOB', JC, ST, ID.",
  ]);
  const j = job.find(l => l.trim().startsWith('JOB')).trim().split(/\s+/);
  const spool = j[3];
  let text = '', pdf = '';
  if (spool && spool !== '0') {
    const w = await run([
      'REPORT ZTMP_SP2PDF.',
      `DATA: LV_ID TYPE TSP01-RQIDENT VALUE '${spool}',`,
      '      LT_BUF TYPE STANDARD TABLE OF SOLI,',
      '      LS_BUF TYPE SOLI, LT_OTF TYPE STANDARD TABLE OF ITCOO,',
      '      LS_OTF TYPE ITCOO, LT_L TYPE STANDARD TABLE OF TLINE,',
      '      LV_PDF TYPE XSTRING, LV_B64 TYPE STRING, LV_P TYPE STRING,',
      '      LV_O TYPE I, LV_T TYPE I, LV_TYP TYPE SOODK-OBJTP.',
      "CALL FUNCTION 'RSPO_RETURN_SPOOLJOB'",
      "  EXPORTING RQIDENT = LV_ID DESIRED_TYPE = 'OTF'",
      '  IMPORTING REAL_TYPE = LV_TYP',
      '  TABLES BUFFER = LT_BUF EXCEPTIONS OTHERS = 1.',
      'LOOP AT LT_BUF INTO LS_BUF.',
      '  LS_OTF = LS_BUF-LINE. APPEND LS_OTF TO LT_OTF.',
      'ENDLOOP.',
      "CALL FUNCTION 'CONVERT_OTF'",
      "  EXPORTING FORMAT = 'PDF' IMPORTING BIN_FILE = LV_PDF",
      '  TABLES OTF = LT_OTF LINES = LT_L EXCEPTIONS OTHERS = 1.',
      "CALL FUNCTION 'SCMS_BASE64_ENCODE_STR'",
      '  EXPORTING INPUT = LV_PDF IMPORTING OUTPUT = LV_B64.',
      'LV_T = STRLEN( LV_B64 ).',
      "WRITE: / 'B64BEGIN'.",
      'WHILE LV_O < LV_T.',
      '  IF LV_O + 70 <= LV_T. LV_P = LV_B64+LV_O(70).',
      '  ELSE. LV_P = LV_B64+LV_O. ENDIF.',
      '  WRITE: / LV_P. ADD 70 TO LV_O.',
      'ENDWHILE.',
      "WRITE: / 'B64END'.",
    ]);
    const s = w.indexOf('B64BEGIN'), en = w.indexOf('B64END');
    pdf = `${outDir}/label_${mblnr}_${mjahr}.pdf`;
    writeFileSync(pdf, Buffer.from(w.slice(s + 1, en).map(x => x.trim()).join(''), 'base64'));
    text = execFileSync('pdftotext', ['-layout', pdf, '-']).toString();
    execFileSync('pdftoppm', ['-png', '-r', '80', '-singlefile', pdf, pdf.replace(/\.pdf$/, '')]);
  }
  const tokens = text.split(/\s+/).filter(Boolean);
  const expected = e[3] ?? '';
  const found = tokens.includes(expected);
  results.push({ mblnr, mjahr, scen, cpudt: e[1], cputm: e[2], expected, jobStatus: j[2], spool, found, pdf,
    textSample: text.replace(/\s+/g, ' ').trim().slice(0, 160) });
  console.log(JSON.stringify(results.at(-1)));
}
writeFileSync(`${outDir}/label_results.json`, JSON.stringify(results, null, 1));
