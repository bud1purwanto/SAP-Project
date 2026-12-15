/** Read-only regression harness for the Shift 2027 objects in sandbox-new (TRS 130). */
import { writeFileSync } from 'node:fs';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';

const out = process.argv[2];
await HANDLERS.set_active_server({ server_ref: 'sandbox-new' });
const sys = await HANDLERS.get_system_info({});
if (sys.sid !== 'TRS' || sys.active_server !== 'Sandbox New Company') throw new Error('Wrong target');

async function run(abap) {
  if (abap.some(l => l.length > 72)) throw new Error('line > 72: ' + abap.find(l => l.length > 72));
  const r = await HANDLERS.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN',
    parameters: { PROGRAM: abap.map(LINE => ({ LINE })) } });
  if (r.result.ERRORMESSAGE) throw new Error(r.result.ERRORMESSAGE);
  return (r.result.WRITES ?? []).map(w => w.ZEILE.trim()).filter(Boolean);
}
const results = [];
const add = (id, area, obj, scen, exp, act, note = '') =>
  results.push({ id, area, obj, scen, exp: String(exp), act: String(act),
    status: String(exp) === String(act) ? 'PASS' : 'FAIL', note });

// ---- Slitting: F_SET_PRODUCTION_SHIFT
const slitCases = [
  ['20261231', '225959', '3/20261231', 'Legacy: 31.12 22:59:59 aturan lama'],
  ['20261231', '230000', '1/20270101', 'Cutover 31.12 23:00:00 -> Shift I hari berikutnya'],
  ['20261231', '235959', '1/20270101', '31.12 23:59:59'],
  ['20270101', '000000', '1/20270101', '01.01 00:00:00'],
  ['20270101', '065959', '1/20270101', '06:59:59'],
  ['20270101', '070000', '2/20270101', '07:00:00'],
  ['20270101', '145959', '2/20270101', '14:59:59'],
  ['20270101', '150000', '3/20270101', '15:00:00'],
  ['20270101', '152959', '3/20270101', '15:29:59 (lama = Shift II)'],
  ['20270101', '225959', '3/20270101', '22:59:59'],
  ['20270101', '230000', '1/20270102', '23:00:00 -> hari produksi 02.01'],
  ['20270131', '233000', '1/20270201', 'Lintas bulan 31.01 23:30'],
];
for (const prog of ['ZPPR_SLITTING_REKAP_PC_V2', 'ZPPR_SLITTING_REKAP_PC_TTE_V2']) {
  const a = [
    'REPORT ZTMP_SHIFT_REG1.',
    'DATA: R TYPE REF TO DATA, T TYPE T, N TYPE I, E TYPE C, K TYPE I.',
    'FIELD-SYMBOLS: <M> TYPE ANY, <D> TYPE ANY, <Z> TYPE ANY,',
    '  <B> TYPE ANY, <S> TYPE ANY, <P> TYPE ANY.',
    'DATA TN TYPE STRING.',
    `CONCATENATE '\\PROGRAM=${prog}'`,
    "  '\\TYPE=TY_MSEG' INTO TN.",
    'CREATE DATA R TYPE (TN).',
    'ASSIGN R->* TO <M>.',
    "ASSIGN COMPONENT 'CPUDT' OF STRUCTURE <M> TO <D>.",
    "ASSIGN COMPONENT 'CPUTM' OF STRUCTURE <M> TO <Z>.",
    "ASSIGN COMPONENT 'BUDAT' OF STRUCTURE <M> TO <B>.",
    "ASSIGN COMPONENT 'SHIFT_NO' OF STRUCTURE <M> TO <S>.",
    "ASSIGN COMPONENT 'PROD_DATE' OF STRUCTURE <M> TO <P>.",
    'DEFINE TC.',
    '  CLEAR <M>. <D> = &1. <Z> = &2. <B> = &1.',
    "  PERFORM ('F_SET_PRODUCTION_SHIFT') IN PROGRAM",
    `    ('${prog}') CHANGING <M>.`,
    "  WRITE: / 'C', &1, &2, <S>, <P>.",
    'END-OF-DEFINITION.',
  ];
  for (const [d, t] of slitCases) a.push(`TC '${d}' '${t}'.`);
  // full-day enumeration: legacy day and new-rule day
  a.push(
    'CLEAR N. T = 0.',
    'DO 86400 TIMES.',
    "  CLEAR <M>. <D> = '20261215'. <Z> = T. <B> = <D>.",
    "  PERFORM ('F_SET_PRODUCTION_SHIFT') IN PROGRAM",
    `    ('${prog}') CHANGING <M>.`,
    "  IF T <= '065959'. E = '1'.",
    "  ELSEIF T <= '152959'. E = '2'. ELSE. E = '3'. ENDIF.",
    '  IF <S> <> E OR <P> <> <D>. N = N + 1. ENDIF.',
    '  T = T + 1.',
    'ENDDO.',
    "WRITE: / 'L', N.",
    'CLEAR: N, K. T = 0.',
    'DO 86400 TIMES.',
    "  CLEAR <M>. <D> = '20270105'. <Z> = T. <B> = <D>.",
    "  PERFORM ('F_SET_PRODUCTION_SHIFT') IN PROGRAM",
    `    ('${prog}') CHANGING <M>.`,
    "  IF T <= '065959' OR T >= '230000'. E = '1'.",
    "  ELSEIF T <= '145959'. E = '2'. ELSE. E = '3'. ENDIF.",
    '  IF <S> <> E. N = N + 1. ENDIF.',
    "  IF T >= '230000'.",
    "    IF <P> <> '20270106'. K = K + 1. ENDIF.",
    "  ELSEIF <P> <> '20270105'. K = K + 1. ENDIF.",
    '  T = T + 1.',
    'ENDDO.',
    "WRITE: / 'N', N, K.",
  );
  const w = await run(a);
  const tag = prog.includes('TTE') ? 'ZEPP016N' : 'ZPP016N';
  const cs = w.filter(l => l.startsWith('C'));
  slitCases.forEach(([d, t, exp, sc], i) => {
    const p = cs[i]?.split(/\s+/) ?? [];
    const ymd = (p[4] ?? '').replace(/^(\d\d)\.(\d\d)\.(\d{4})$/, '$3$2$1');
    add(`${tag}-B${String(i + 1).padStart(2, '0')}`, tag, prog, `${sc} (CPUDT ${d} ${t})`, exp, `${p[3]}/${ymd}`);
  });
  const l = w.find(x => x.startsWith('L'))?.split(/\s+/);
  add(`${tag}-L01`, tag, prog, 'Regresi 86.400 detik tanggal lama 15.12.2026 vs batas lama 06:59:59/15:29:59', 0, Number(l?.[1]), 'Jumlah detik yang berbeda dari logika As-Is');
  const n = w.find(x => x.startsWith('N'))?.split(/\s+/);
  add(`${tag}-N01`, tag, prog, 'Enumerasi 86.400 detik 05.01.2027: bucket shift aturan baru', 0, Number(n?.[1]), 'Jumlah detik salah bucket');
  add(`${tag}-N02`, tag, prog, 'Enumerasi 86.400 detik 05.01.2027: hari produksi (23:00 ke 06.01)', 0, Number(n?.[2]), 'Jumlah detik salah tanggal produksi');
}

// ---- ZPP060 family: F_GET_SHIFT_2027_GROUP
const grpCases = [
  ['20270201', '120000', 'B', 'Roster unik 01.02.2027 12:00 -> B'],
  ['20270201', '070000', 'A', 'Batas inklusif 07:00:00 (baris A s/d 07:00:00)'],
  ['20270201', '000000', 'A', 'Tengah malam 00:00:00 (strict lama tidak dapat)'],
  ['20270201', '070030', 'L2', 'Celah roster 07:00:30 -> kode line tetap'],
  ['20270202', '070000', 'L2', 'Overlap A/C 02.02 07:00:00 -> kode line tetap (tidak pilih acak)'],
  ['20270201', '235930', 'L2', 'Celah 23:59:30 (format lama 23:59:00)'],
  ['20261231', '230000', 'L2', 'Cutover tanpa roster 31.12 di TRS -> kode line tetap'],
  ['00000000', '000000', 'L2', 'Konfirmasi kosong -> tidak ubah line'],
];
for (const prog of ['ZPPI_CHANGE_BOM_PO', 'ZPPI_CHANGE_BOM_PO_BC', 'ZTPPI_CHANGE_BOM_PO']) {
  const a = [
    'REPORT ZTMP_SHIFT_REG2.',
    'DATA: D TYPE AFRU-IEDD, Z TYPE AFRU-IEDZ, L(5) TYPE C, O(5) TYPE C,',
    '      N TYPE I, C TYPE I, W TYPE ZGROUP.',
    'DATA: TS TYPE STANDARD TABLE OF T, TT TYPE T.',
    'DEFINE TC.',
    "  D = &1. Z = &2. L = 'L2'.",
    "  PERFORM ('F_GET_SHIFT_2027_GROUP') IN PROGRAM",
    `    ('${prog}') USING D Z CHANGING L.`,
    "  WRITE: / 'C', &1, &2, L.",
    'END-OF-DEFINITION.',
  ];
  for (const [d, t] of grpCases) a.push(`TC '${d}' '${t}'.`);
  a.push(
    '* Legacy equivalence: strict predicate on real roster 2021',
    'CLEAR: N, C.',
    'SELECT * FROM ZGROUP INTO W',
    "  WHERE ZZTANGGAL BETWEEN '20210101' AND '20211231'.",
    '  REFRESH TS.',
    '  TT = W-ZZJAM_MASUK. APPEND TT TO TS.',
    '  TT = W-ZZJAM_MASUK + 1. APPEND TT TO TS.',
    '  TT = W-ZZJAM_MASUK - 1. APPEND TT TO TS.',
    '  TT = W-ZZJAM_KELUAR. APPEND TT TO TS.',
    '  TT = W-ZZJAM_KELUAR - 1. APPEND TT TO TS.',
    '  TT = W-ZZJAM_KELUAR + 1. APPEND TT TO TS.',
    '  LOOP AT TS INTO TT.',
    "    D = W-ZZTANGGAL. Z = TT. L = 'L2'. O = 'L2'.",
    "    PERFORM ('F_GET_SHIFT_2027_GROUP') IN PROGRAM",
    `      ('${prog}') USING D Z CHANGING L.`,
    '    SELECT SINGLE ZZGROUP INTO O FROM ZGROUP',
    '      WHERE ZZTANGGAL = D',
    '      AND ( ZZJAM_MASUK < Z AND ZZJAM_KELUAR > Z ).',
    '    C = C + 1.',
    '    IF L <> O. N = N + 1. ENDIF.',
    '  ENDLOOP.',
    'ENDSELECT.',
    "WRITE: / 'L', N, C.",
  );
  const w = await run(a);
  const tag = prog === 'ZTPPI_CHANGE_BOM_PO' ? 'ZTPP060' : prog.endsWith('_BC') ? 'ZPP060N1' : 'ZPP060';
  const cs = w.filter(l => l.startsWith('C'));
  grpCases.forEach(([d, t, exp, sc], i) => {
    const p = cs[i]?.split(/\s+/) ?? [];
    add(`${tag}-G${String(i + 1).padStart(2, '0')}`, tag, prog, sc, exp, p[3] ?? '(kosong)');
  });
  const l = w.find(x => x.startsWith('L'))?.split(/\s+/);
  add(`${tag}-L01`, tag, prog, `Regresi roster TRS tahun 2021: ${l?.[2]} titik batas (±1 detik) vs predikat strict lama`, 0, Number(l?.[1]), 'Jumlah titik yang berbeda dari As-Is');
}

writeFileSync(out, JSON.stringify(results, null, 1));
const fails = results.filter(r => r.status !== 'PASS');
console.log(`total ${results.length}, fail ${fails.length}`);
for (const f of fails) console.log(JSON.stringify(f));
