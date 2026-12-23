/** Uji cut off dari ZMAP_TYPE: 11 program x berbagai isi baris. Data uji ditulis dalam satu LUW lalu ROLLBACK. */
import { writeFileSync } from 'node:fs';
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await H.set_active_server({ server_ref: 'sandbox-new' });
const run = async a => {
  const bad = a.find(l => l.length > 72); if (bad) throw new Error('>72: ' + bad);
  const r = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: a.map(LINE => ({ LINE })) }, server: 'sandbox-new' });
  if (r.sid !== 'TRS') throw new Error('route'); if (r.result.ERRORMESSAGE) throw new Error(r.result.ERRORMESSAGE);
  return (r.result.WRITES ?? []).map(w => w.ZEILE.trim()).filter(Boolean);
};
const DEF = ['20261231', '230000'];
const set = (d, t, x = '') => [`UPDATE ZMAP_TYPE SET TEXT1 = '${d}' TEXT2 = '${t}'`, `  DELETION = '${x}'`];
// [nama, statement, cut off yang diharapkan]
const scen = [
  ['Baris asli tersimpan', null, DEF],
  ['23.12.2026 13:00', set('20261223', '130000'), ['20261223', '130000']],
  ['01.01.2027 07:00', set('20270101', '070000'), ['20270101', '070000']],
  ['01.01.2026 00:00', set('20260101', '000000'), ['20260101', '000000']],
  ['15.07.2027 23:00', set('20270715', '230000'), ['20270715', '230000']],
  ['Baris tidak ada', ['DELETE FROM ZMAP_TYPE'], DEF],
  ['Baris ditandai hapus', set('20261201', '070000', 'X'), DEF],
  ['Format 01.12.2026', set('01.12.2026', '070000'), DEF],
  ['Tanggal 20261341', set('20261341', '070000'), DEF],
  ['Tanggal 00000000', set('00000000', '070000'), DEF],
  ['Tanggal kosong', set('', '070000'), DEF],
  ['Jam 250000', set('20261201', '250000'), DEF],
  ['Jam 07:00:00', set('20261201', '07:00:00'), DEF],
  ['Jam kosong', set('20261201', ''), DEF],
];
const progs = { ZMMF_SCARP: 'label', ZTPPR_REC_EXEC_REPORT: 'grp', ZPPI_CHANGE_BOM_PO: 'grp', ZPPI_CHANGE_BOM_PO_BC: 'grp',
  ZTPPI_CHANGE_BOM_PO: 'grp', ZTPPI_RM_CONS_AGS: 'grp', ZPPR_SLITTING_REKAP_PC_V2: 'slit', ZPPR_SLITTING_REKAP_PC_TTE_V2: 'slit',
  ZPPR_JR_DAILY_PROCESS_CV_TH_LM: 'jr', ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE: 'jr', ZTPPR_JR_DAILY_PROCESS_CV_TH: 'jr' };
const shiftSec = ([d, t], s) => {
  const x = new Date(Date.UTC(+d.slice(0, 4), +d.slice(4, 6) - 1, +d.slice(6), +t.slice(0, 2), +t.slice(2, 4), +t.slice(4)) + s * 1000);
  const i = x.toISOString().replace(/[-:T]/g, ''); return [i.slice(0, 8), i.slice(8, 14)];
};
const res = [];
for (const [prog, kind] of Object.entries(progs)) {
  const t0 = Date.now(); let fail = 0, n = 0;
  for (const [nama, stmt, cut] of scen) {
    const probes = [-43200, -1, 0, 1, 43200].map(s => [...shiftSec(cut, s), s >= 0]);
    const F = [`  PERFORM ('F_SHIFT_PRODUKSI_2027') IN PROGRAM`, `    ('${prog}')`];
    const a = ['REPORT ZTMP_CUT.', 'DATA: D TYPE D, T TYPE T, X(3) TYPE C, G(6) TYPE C, W TYPE C, W2 TYPE C,',
      '  N TYPE C, Z TYPE ZGROUP, TN TYPE STRING, R TYPE REF TO DATA,', '  NIK TYPE AFRU-PERNR.',
      'FIELD-SYMBOLS: <L> TYPE ANY, <F> TYPE ANY.'];
    if (stmt) a.push(...stmt, "  WHERE TCODE = SPACE AND PROG = 'ZTMAP_SHIFT' AND TYPE = 'SHIFT'", "  AND OPT = 'CUTOFF' AND VALUE = '1'.",
      "IF SY-DBCNT <> 1. WRITE / 'NOROW'. ROLLBACK WORK. RETURN. ENDIF.");
    if (kind === 'slit' || kind === 'jr') a.push(`CONCATENATE '\\PROGRAM=${prog}'`, `  '\\TYPE=${kind === 'jr' ? 'IT_JUMBO' : 'TY_MSEG'}' INTO TN.`,
      'CREATE DATA R TYPE (TN). ASSIGN R->* TO <L>.', 'DEFINE SETF. ASSIGN COMPONENT &1 OF STRUCTURE <L> TO <F>.', '  <F> = &2. END-OF-DEFINITION.');
    for (const [d, t] of probes) {
      a.push(`D = '${d}'. T = '${t}'. CLEAR: X, G, W, W2, N.`);
      if (kind === 'label' || kind === 'grp') // Group Z hanya ditemukan oleh cabang jadwal baru
        a.push('DELETE FROM ZGROUP WHERE ZZTANGGAL = D. CLEAR Z.', "Z-ZZTANGGAL = D. Z-ZZJAM_MASUK = T. Z-ZZJAM_KELUAR = '000000'.",
          "Z-ZZGROUP = 'Z'. INSERT ZGROUP FROM Z.", ...F, `    USING D T CHANGING ${kind === 'label' ? 'X G W' : 'G'}.`, "IF G = 'Z'. N = 'X'. ENDIF.");
      else if (kind === 'slit') // jadwal lama memakai BUDAT, jadwal baru CPUDT
        a.push("CLEAR <L>. SETF 'CPUDT' D. SETF 'CPUTM' T.", "SETF 'BUDAT' '20200101'.", ...F, '    CHANGING <L>.',
          "ASSIGN COMPONENT 'PROD_DATE' OF STRUCTURE <L> TO <F>.", "IF <F> <> '20200101'. N = 'X'. ENDIF.");
      else // tanpa konfirmasi: peringatan hanya di jadwal baru
        a.push("CLEAR <L>. SETF 'AUFNR' '999999999999'.", "SETF 'MBLNR' '9999999999'. SETF 'BUDAT' D. SETF 'CPUTM' T.", ...F,
          '    CHANGING <L> NIK W W2.', 'N = W.');
      a.push("CONCATENATE 'P' D T N '.' INTO TN SEPARATED BY '|'. WRITE / TN.".replace('TN', 'TN'));
    }
    a.push('ROLLBACK WORK.');
    const w = (await run(a)).filter(l => l.startsWith('P|')).map(l => l.split('|'));
    if (w.length !== 5) throw new Error(prog + ' ' + nama + ' output ' + w.length);
    w.forEach(([, d, t, nw], i) => { n++; const ok = (nw === 'X') === probes[i][2]; if (!ok) { fail++; console.log('FAIL', prog, nama, d, t, nw); }
      res.push({ prog, skenario: nama, cutoff: cut.join(' '), tanggal: d, jam: t, harap: probes[i][2] ? 'baru' : 'lama', hasil: nw === 'X' ? 'baru' : 'lama', status: ok ? 'PASS' : 'FAIL' }); });
  }
  console.log(prog, 'cases', n, 'fail', fail, (Date.now() - t0) + 'ms');
}
const row = (await H.read_table({ table: 'ZMAP_TYPE', where: "PROG = 'ZTMAP_SHIFT'", max_rows: 5 })).rows;
console.log('baris akhir', row.map(r => [r.TYPE, r.OPT, r.VALUE, r.TEXT1, r.TEXT2, r.DELETION].join('|')).join(' ; '));
writeFileSync(process.argv[2], JSON.stringify(res, null, 1));
