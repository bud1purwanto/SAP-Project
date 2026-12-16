/** ZGROUP sandbox-new: format Aisyah 01.02.2027 s/d tanggal sistem (23.07.2029). Feb 2027 lama (84 baris) diganti, Group Feb dipertahankan,
 *  Maret dst. meneruskan rotasi 20 hari dari data Feb. Mode: plan|run|verify */
import { readFileSync, writeFileSync } from 'node:fs';
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const mode = process.argv[2] || 'plan';
const root = '/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/';
const END = '20290723';
const bak = JSON.parse(readFileSync(root + 'zgroup_sandbox_feb2027_backup_before_aisyah_20261216.json'));
const feb = {}; for (const x of bak) { const s = x.ZZJAM_MASUK < '070000' ? 0 : x.ZZJAM_MASUK < '153000' ? 1 : 2; (feb[x.ZZTANGGAL] ??= [])[s] = x.ZZGROUP; }
const P = Object.keys(feb).sort().slice(0, 20).map(k => feb[k].join(''));
const ymd = d => d.toISOString().slice(0, 10).replace(/-/g, '');
const start = Date.UTC(2027, 1, 1), day = 864e5;
const trip = n => P[n % 20];
const rows = [];
for (let n = 0; ; n++) {
  const d = ymd(new Date(start + n * day)); if (d > END) break;
  const t = trip(n), nx = trip(n + 1);
  if (feb[d] && feb[d].join('') !== t) throw new Error('pola Feb tidak cocok ' + d);
  rows.push([d, '000000', '070000', t[0]], [d, '070000', '150000', t[1]], [d, '150000', '230000', t[2]], [d, '230000', '000000', nx[0]]);
}
await H.set_active_server({ server_ref: 'sandbox-new' });
if (mode === 'plan') { console.log('pola', P.join(' '), 'rows', rows.length, rows.slice(0, 8), rows.at(-1)); process.exit(0); }
const run = async ab => {
  if (ab.some(l => l.length > 72)) throw new Error('line>72');
  const rep = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: ab.map(LINE => ({ LINE })) }, server: 'sandbox-new' });
  if (rep.sid !== 'TRS') throw new Error('route');
  return (rep.result.ERRORMESSAGE || '') + (rep.result.WRITES || []).map(w => w.ZEILE.trim()).join(' | ');
};
const tail = ['FORM I USING A B C D.', ' DATA W TYPE ZGROUP.', ' W-ZZTANGGAL = A. W-ZZJAM_MASUK = B.',
  ' W-ZZJAM_KELUAR = C. W-ZZGROUP = D.', ' INSERT ZGROUP FROM W.', ' IF SY-SUBRC = 0. N = N + 1. ELSE. E = E + 1.',
  "  WRITE: / 'DUP', A, B.", ' ENDIF.', 'ENDFORM.'];
if (mode === 'run') {
  const CH = 600;
  for (let i = 0; i < rows.length; i += CH) {
    const ab = ['REPORT ZTMP_ZG.', 'DATA: N TYPE I, E TYPE I.'];
    if (i === 0) ab.push("DELETE FROM ZGROUP WHERE ZZTANGGAL BETWEEN '20270201'", "  AND '20270228'.",
      'IF SY-DBCNT <> 84.', '  ROLLBACK WORK.', "  WRITE: / 'STOP DEL', SY-DBCNT.", '  RETURN.', 'ENDIF.');
    for (const [a, b, c, d] of rows.slice(i, i + CH)) ab.push(`PERFORM I USING '${a}' '${b}' '${c}' '${d}'.`);
    ab.push('IF E > 0.', '  ROLLBACK WORK.', 'ELSE.', '  COMMIT WORK.', 'ENDIF.', "WRITE: / 'INS', N, 'ERR', E.", ...tail);
    const out = await run(ab); console.log(i, out);
    if (!/ERR\s+0\b/.test(out)) { console.log('BERHENTI'); process.exit(1); }
  }
}
if (mode === 'verify') {
  const r = (await H.read_table({ table: 'ZGROUP', fields: ['ZZTANGGAL', 'ZZJAM_MASUK', 'ZZJAM_KELUAR', 'ZZGROUP'], where: ["ZZTANGGAL >= '20261230'"], rowcount: 20000 })).rows;
  const m = new Map(r.map(x => [x.ZZTANGGAL + x.ZZJAM_MASUK, x]));
  const mis = rows.filter(([a, b, c, d]) => { const y = m.get(a + b); return !y || y.ZZJAM_KELUAR !== c || y.ZZGROUP !== d; });
  const by = {}; for (const x of r) (by[x.ZZTANGGAL] ??= []).push(x);
  const sec = s => +s.slice(0, 2) * 3600 + +s.slice(2, 4) * 60 + +s.slice(4);
  let miss = 0, multi = 0, cont = 0, days = 0;
  for (const d of Object.keys(by).sort()) { if (d < '20261231') continue; days++;
    for (let t = d === '20261231' ? 82800 : 0; t < 86400; t += 60) {
      const h = by[d].filter(x => sec(x.ZZJAM_MASUK) <= t && (sec(x.ZZJAM_KELUAR) > t || x.ZZJAM_KELUAR === '000000'));
      if (!h.length) miss++; else if (h.length > 1) multi++; } }
  // Group 23:00 = Group 00:00 hari berikut
  for (const d of Object.keys(by)) { const n = ymd(new Date(Date.UTC(+d.slice(0, 4), +d.slice(4, 6) - 1, +d.slice(6)) + day));
    const a = by[d].find(x => x.ZZJAM_MASUK === '230000'), b = by[n]?.find(x => x.ZZJAM_MASUK === '000000');
    if (a && b && a.ZZGROUP !== b.ZZGROUP) cont++; }
  console.log({ total_ge_20261230: r.length, expected_new: rows.length, mismatch: mis.length, days, miss, multi, cont_bad: cont, last: r.at(-1) });
  writeFileSync(root + 'zgroup_sandbox_to_now_after_20261216.json', JSON.stringify(r));
}
