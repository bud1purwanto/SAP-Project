/** Regresi FORM F_SHIFT_PRODUKSI_2027 ZMMF_SCARP + 5 program Group: tiap menit + jam batas, 6 tanggal.
 *  Pembanding = logika sebelum refactor ditulis ulang inline. Baca saja. */
import { writeFileSync } from 'node:fs';
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const M3 = process.env.MAP === '3'; // isi ZTMAP_SHIFT: 3 baris (23 Des 2026) atau 4 baris
await H.set_active_server({ server_ref: 'sandbox-new' });
const run = async a => {
  const bad = a.find(l => l.length > 72); if (bad) throw new Error('>72: ' + bad);
  const r = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: a.map(LINE => ({ LINE })) }, server: 'sandbox-new' });
  if (r.sid !== 'TRS') throw new Error('route'); if (r.result.ERRORMESSAGE) throw new Error(r.result.ERRORMESSAGE);
  return (r.result.WRITES ?? []).map(w => w.ZEILE.trim()).filter(Boolean);
};
const dates = process.env.DATES?.split(',') ?? ['20261230', '20261231', '20270101', '20270105', '20270301', '20290723'];
const progs = { ZMMF_SCARP: 'label', ZTPPR_REC_EXEC_REPORT: 'incl', ZPPI_CHANGE_BOM_PO: 'strict',
  ZPPI_CHANGE_BOM_PO_BC: 'strict', ZTPPI_CHANGE_BOM_PO: 'strict', ZTPPI_RM_CONS_AGS: 'strict' };
// CUTOFF=YYYYMMDD,HHMMSS: uji cut off lain, baris ZMAP_TYPE diubah lalu di-ROLLBACK
const [CD, CT] = (process.env.CUTOFF || '20261231,230000').split(',');
const setCut = process.env.CUTOFF ? [
  `UPDATE ZMAP_TYPE SET TEXT1 = '${CD}' TEXT2 = '${CT}'`,
  "  WHERE TCODE = SPACE AND PROG = 'ZTMAP_SHIFT' AND TYPE = 'SHIFT'",
  "  AND OPT = 'CUTOFF' AND VALUE = '1'.",
  "IF SY-DBCNT <> 1. WRITE / 'NOROW'. ROLLBACK WORK. RETURN. ENDIF."] : [];
const res = [];
for (const [prog, kind] of Object.entries(progs)) for (const d of dates) {
  const a = ['REPORT ZTMP_LG.',
    'DATA: T TYPE T, D TYPE D VALUE ' + `'${d}'` + ', N TYPE I, F TYPE I,',
    '  XS(3) TYPE C, YS(6) TYPE C, W TYPE C, ES(3) TYPE C, EG(6) TYPE C,',
    '  LG TYPE STANDARD TABLE OF ZGROUP-ZZGROUP, G TYPE ZGROUP-ZZGROUP,',
    '  NEW TYPE C, S TYPE I, B TYPE STANDARD TABLE OF T.',
    ...setCut,
    "APPEND '065959' TO B. APPEND '070000' TO B. APPEND '070001' TO B.",
    "APPEND '145959' TO B. APPEND '150000' TO B. APPEND '152959' TO B.",
    "APPEND '153000' TO B. APPEND '153001' TO B. APPEND '225959' TO B.",
    "APPEND '230000' TO B. APPEND '230001' TO B. APPEND '235959' TO B.",
    'DO 1440 TIMES. T = ( SY-INDEX - 1 ) * 60. APPEND T TO B. ENDDO.',
    'LOOP AT B INTO T.',
    '  CLEAR: XS, YS, W, ES, EG, NEW, G, LG.',
    kind === 'label'
      ? `  PERFORM ('F_SHIFT_PRODUKSI_2027') IN PROGRAM ('${prog}')`
      : `  PERFORM ('F_SHIFT_PRODUKSI_2027') IN PROGRAM ('${prog}')`,
    kind === 'label' ? '    USING D T CHANGING XS YS W.' : '    USING D T CHANGING YS.',
    `  IF D > '${CD}' OR ( D = '${CD}' AND T >= '${CT}' ).`,
    "    NEW = 'X'.",
    ...(kind === 'label' ? [
      `    IF T < '${M3 ? '070001' : '070000'}' OR T >= '230000'. ES = 'I'.`,
      `    ELSEIF T < '${M3 ? '150001' : '150000'}'. ES = 'II'. ELSE. ES = 'III'. ENDIF.`,
      '    SELECT ZZGROUP INTO TABLE LG UP TO 2 ROWS FROM ZGROUP',
      '      WHERE ZZTANGGAL = D AND ZZJAM_MASUK <= T',
      "      AND ( ZZJAM_KELUAR > T OR ZZJAM_KELUAR = '000000' ).",
      '    IF LINES( LG ) = 1. READ TABLE LG INTO G INDEX 1. ENDIF.',
      "    IF STRLEN( G ) = 1 AND G(1) CO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.",
      '      EG = G. ENDIF.',
      '  ELSE.',
      "    IF T BETWEEN '000000' AND '070000'. ES = 'I'.",
      "    ELSEIF T BETWEEN '070001' AND '153000'. ES = 'II'.",
      "    ELSEIF T BETWEEN '153001' AND '140000'. ES = 'III'.",
      "    ELSE. ES = '-'. ENDIF.",
      '    SELECT SINGLE ZZGROUP INTO EG FROM ZGROUP WHERE ZZTANGGAL = D',
      '      AND ZZJAM_MASUK <= T AND ZZJAM_KELUAR >= T.',
    ] : [
      '    SELECT SINGLE ZZGROUP INTO EG FROM ZGROUP WHERE ZZTANGGAL = D',
      '      AND ZZJAM_MASUK <= T',
      "      AND ( ZZJAM_KELUAR > T OR ZZJAM_KELUAR = '000000' ).",
      '  ELSE.',
      '    SELECT SINGLE ZZGROUP INTO EG FROM ZGROUP WHERE ZZTANGGAL = D',
      kind === 'incl' ? '      AND ZZJAM_MASUK <= T AND ZZJAM_KELUAR >= T.'
                      : '      AND ZZJAM_MASUK < T AND ZZJAM_KELUAR > T.',
    ]),
    '  ENDIF.',
    '  N = N + 1.',
    '  IF XS <> ES OR YS <> EG.',
    '    F = F + 1.',
    "    IF F <= 5. WRITE: / 'X', T, ES, XS, EG, YS. ENDIF.",
    '  ENDIF.',
    "  IF T = '070000' OR T = '150000' OR T = '230000' OR T = '153000'.",
    "    WRITE: / 'S', T, NEW, XS, YS.",
    '  ENDIF.',
    'ENDLOOP.',
    "WRITE: / 'N', N, F.", ...(setCut.length ? ['ROLLBACK WORK.'] : [])];
  if (kind !== 'label') { const i = a.findIndex(l => l.includes('IF XS <> ES')); a[i] = '  IF YS <> EG.'; }
  const w = await run(a);
  const [, n, f] = (w.find(x => x.startsWith('N ')) || 'N -1 -1').split(/\s+/);
  res.push({ prog, date: d, cases: +n, fail: +f, samples: w.filter(x => x.startsWith('S ')), diffs: w.filter(x => x.startsWith('X ')) });
  console.log(prog, d, 'cases', n, 'fail', f, w.filter(x => x.startsWith('S ')).join(' ; '));
}
writeFileSync(process.argv[2], JSON.stringify(res, null, 1));
