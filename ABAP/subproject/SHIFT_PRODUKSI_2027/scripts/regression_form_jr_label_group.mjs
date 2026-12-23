/** Regresi FORM F_SHIFT_PRODUKSI_2027: JR (data AFRU asli), label ZMMF_SCARP & program Group (detik per detik).
 *  Pembanding = logika sebelum refactor (jam hardcode jadwal baru / predikat lama per program). Baca saja. */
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
// CUTOFF=YYYYMMDD,HHMMSS: uji cut off lain, baris ZMAP_TYPE diubah lalu di-ROLLBACK
const [CD, CT] = (process.env.CUTOFF || '20261231,230000').split(',');
const setCut = process.env.CUTOFF ? [
  `UPDATE ZMAP_TYPE SET TEXT1 = '${CD}' TEXT2 = '${CT}'`,
  "  WHERE TCODE = SPACE AND PROG = 'ZTMAP_SHIFT' AND TYPE = 'SHIFT'",
  "  AND OPT = 'CUTOFF' AND VALUE = '1'.",
  "IF SY-DBCNT <> 1. WRITE / 'NOROW'. ROLLBACK WORK. RETURN. ENDIF."] : [];
const res = [];
// ---------- JR: ambil sampel GR dari AFRU (baru & lama)
const pick = async where => (await H.read_table({ table: 'AFRU', fields: ['AUFNR', 'LTXA1', 'IEDD', 'IEDZ', 'WERKS'], where, rowcount: 400 })).rows
  .filter(r => /^\d{10}$/.test(r.LTXA1));
const nw = await pick(["IEDD >= '20261231'", "AND STOKZ = ' '", "AND STZHL = '00000000'"]);
const od = await pick(["IEDD BETWEEN '20260101' AND '20261230'", "AND STOKZ = ' '", "AND STZHL = '00000000'"]);
const n1 = await pick(["IEDD >= '20270101'", "AND STOKZ = ' '", "AND STZHL = '00000000'", "AND ( IEDZ >= '230000' OR IEDZ <= '070001' )"]);
console.log('sampel jam Shift 1 jadwal baru', n1.length);
const uniq = a => [...new Map(a.map(r => [r.AUFNR + r.LTXA1, r])).values()];
const samples = [...uniq(n1).slice(0, 40), ...uniq(nw).slice(0, 60), ...uniq(od).slice(0, 30)];
for (const prog of ['ZPPR_JR_DAILY_PROCESS_CV_TH_LM', 'ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE', 'ZTPPR_JR_DAILY_PROCESS_CV_TH']) {
  const a = ['REPORT ZTMP_JR.',
    'DATA: R TYPE REF TO DATA, TN TYPE STRING, NIK TYPE AFRU-PERNR,',
    '  W1 TYPE C, W2 TYPE C, ES(6) TYPE C, EG TYPE ZGROUP-ZZGROUP,',
    '  NEW TYPE C, T TYPE T, D TYPE D, S TYPE STRING.',
    'FIELD-SYMBOLS: <L> TYPE ANY, <F> TYPE ANY.',
    `CONCATENATE '\\PROGRAM=${prog}'`, "  '\\TYPE=IT_JUMBO' INTO TN.",
    'CREATE DATA R TYPE (TN). ASSIGN R->* TO <L>.',
    'DEFINE SETF. ASSIGN COMPONENT &1 OF STRUCTURE <L> TO <F>.',
    '  <F> = &2. END-OF-DEFINITION.',
    'DEFINE GETF. ASSIGN COMPONENT &1 OF STRUCTURE <L> TO <F>.',
    '  &2 = <F>. END-OF-DEFINITION.',
    'DEFINE TC.',
    "  CLEAR: <L>, NIK, W1, W2. SETF 'AUFNR' &1. SETF 'MBLNR' &2.",
    "  SETF 'BUDAT' &3. SETF 'CPUTM' &4.",
    "  PERFORM ('F_SHIFT_PRODUKSI_2027') IN PROGRAM",
    `    ('${prog}') CHANGING <L> NIK W1 W2.`,
    "  GETF 'IEDZ' T. CLEAR: ES, EG, NEW, D.",
    "  ASSIGN COMPONENT 'IEDD' OF STRUCTURE <L> TO <F>.",
    "  IF SY-SUBRC = 0. D = <F>. ELSE.",
    "    SELECT IEDD INTO D FROM AFRU UP TO 1 ROWS",
    "      WHERE AUFNR = &1 AND LTXA1 = &2 AND STOKZ = SPACE",
    "      AND STZHL = '00000000' AND IEDD <> '00000000'",
    "      ORDER BY IEDD DESCENDING IEDZ DESCENDING.",
    "    ENDSELECT.",
    "    IF D IS INITIAL. D = &3. ENDIF.",
    "  ENDIF.",
    `  IF D > '${CD}' OR ( D = '${CD}' AND T >= '${CT}' ).`,
    "    NEW = 'X'.",
    `    IF T < '${M3 ? '070001' : '070000'}' OR T >= '230000'. ES = 'Shift1'.`,
    `    ELSEIF T < '${M3 ? '150001' : '150000'}'. ES = 'Shift2'. ELSE. ES = 'Shift3'. ENDIF.`,
    '    SELECT SINGLE ZZGROUP INTO EG FROM ZGROUP WHERE ZZTANGGAL = D',
    '      AND ZZJAM_MASUK <= T',
    "      AND ( ZZJAM_KELUAR > T OR ZZJAM_KELUAR = '000000' ).",
    '  ELSE.',
    "    IF T BETWEEN '000001' AND '070000'. ES = 'Shift1'.",
    "    ELSEIF T BETWEEN '070001' AND '153000'. ES = 'Shift2'.",
    "    ELSEIF T BETWEEN '153001' AND '240000'. ES = 'Shift3'.",
    "    ELSEIF T = '000000'. ES = 'Shift1'. ENDIF.",
    '    SELECT SINGLE ZZGROUP INTO EG FROM ZGROUP',
    '      WHERE ZZTANGGAL = &3 AND ZZJAM_MASUK <= T',
    '      AND ZZJAM_KELUAR >= T.',
    '  ENDIF.',
    "  GETF 'ZSHIFT' ES+0. ",
    'END-OF-DEFINITION.'];
  // simpler: print actual & expected
  a.splice(a.length - 2, 1,
    "  ASSIGN COMPONENT 'ZSHIFT' OF STRUCTURE <L> TO <F>.",
    "  CONCATENATE 'R' &1 &2 D T NEW ES EG <F> INTO S SEPARATED BY '|'.",
    "  ASSIGN COMPONENT 'ZGROUP' OF STRUCTURE <L> TO <F>.",
    "  CONCATENATE S <F> W1 W2 INTO S SEPARATED BY '|'.",
    "  WRITE: / S.");
  a.push(...setCut);
  for (const s of samples) a.push(`TC '${s.AUFNR}' '${s.LTXA1}'`, `   '${s.IEDD}' '${s.IEDZ}'.`);
  if (setCut.length) a.push('ROLLBACK WORK.');
  const w = await run(a);
  for (const l of w.filter(x => x.startsWith('R|'))) {
    const [, aufnr, mblnr, d, t, nw, es, eg, as, ag, w1, w2] = l.split('|');
    res.push({ area: 'JR', prog, aufnr, mblnr, iedd: d, iedz: t, jadwal: nw === 'X' ? 'baru' : 'lama',
      exp: es + '/' + eg, act: as + '/' + ag, warn: w1 + w2, status: es === as && eg === ag ? 'PASS' : 'FAIL' });
  }
  if (!w.some(x => x.startsWith('R|'))) throw new Error(prog + ': tidak ada output ' + w.slice(0, 3));
}
writeFileSync(process.argv[2] || '/dev/stdout', JSON.stringify(res, null, 1));
