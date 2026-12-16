/** Isi ZGROUP sandbox-new (TRS 130) data uji 30.12.2026-31.01.2027 format Aisyah. Mode: plan|backup|insert|verify */
import { writeFileSync } from 'node:fs';
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const mode = process.argv[2] || 'plan';
const out = '/data/Projects/SAP/ABAP/subproject/SHIFT_PRODUKSI_2027/outputs/zgroup_sandbox_2027_20261216';
const pad = n => String(n).padStart(2, '0');
const rows = [];
const add = (d, a, b, g, k) => rows.push({ ZZTANGGAL: d, ZZJAM_MASUK: a, ZZJAM_KELUAR: b, ZZGROUP: g, KET: k });
// Pra-cutover (format lama, dummy) untuk uji jalur lama
add('20261230', '000000', '070000', 'B', 'lama'); add('20261230', '070000', '153000', 'D', 'lama'); add('20261230', '153000', '235900', 'C', 'lama');
add('20261231', '000000', '070000', 'B', 'lama'); add('20261231', '070000', '153000', 'D', 'lama'); add('20261231', '153000', '230000', 'C', 'lama, akhir 23:00');
// Hari produksi 01..31 Jan: 1-4 = contoh Aisyah, 5-31 = dummy rotasi
const cyc = ['BCA', 'BDA', 'CDB', 'CAB', 'DAC', 'DBC', 'ABD', 'ACD'];
const trip = d => d <= 2 ? 'ABD' : d <= 4 ? 'ACD' : cyc[Math.floor((d - 5) / 2) % 8];
for (let d = 1; d <= 31; d++) {
  const t = trip(d), prev = d === 1 ? '20261231' : `202701${pad(d - 1)}`, cur = `202701${pad(d)}`;
  const k = d <= 4 ? 'Aisyah' : 'dummy';
  add(prev, '230000', '000000', t[0], k);
  add(cur, '000000', '070000', t[0], k); add(cur, '070000', '150000', t[1], k); add(cur, '150000', '230000', t[2], k);
}
add('20270131', '230000', '000000', 'A', 'sambung 01.02 (A, data lama)');
rows.sort((x, y) => (x.ZZTANGGAL + x.ZZJAM_MASUK).localeCompare(y.ZZTANGGAL + y.ZZJAM_MASUK));
await H.set_active_server({ server_ref: 'sandbox-new' });
const si = await H.get_system_info({});
const read = async () => (await H.read_table({ table: 'ZGROUP', fields: ['ZZTANGGAL', 'ZZJAM_MASUK', 'ZZJAM_KELUAR', 'ZZGROUP'],
  where: ["ZZTANGGAL BETWEEN '20261201' AND '20270131'"], rowcount: 1000 })).rows;
if (mode === 'plan') { console.log(rows.length, 'baris'); console.table(rows.slice(0, 20)); process.exit(0); }
if (mode === 'backup') { const r = await read(); writeFileSync(out + '_backup_before.json', JSON.stringify(r, null, 1)); console.log('backup rows', r.length); process.exit(0); }
if (mode === 'insert') {
  const ab = ['REPORT ZTMP_ZG.', 'DATA: WA TYPE ZGROUP, N TYPE I, E TYPE I.'];
  for (const r of rows) ab.push(`WA-ZZTANGGAL = '${r.ZZTANGGAL}'. WA-ZZJAM_MASUK = '${r.ZZJAM_MASUK}'.`,
    `WA-ZZJAM_KELUAR = '${r.ZZJAM_KELUAR}'. WA-ZZGROUP = '${r.ZZGROUP}'.`, 'PERFORM INS USING WA CHANGING N E.');
  ab.push('COMMIT WORK.', "WRITE: / 'INS', N, 'ERR', E.",
    'FORM INS USING P TYPE ZGROUP CHANGING N TYPE I E TYPE I.', ' INSERT ZGROUP FROM P.',
    ' IF SY-SUBRC = 0. N = N + 1. ELSE. E = E + 1.', "  WRITE: / 'DUP', P-ZZTANGGAL, P-ZZJAM_MASUK.", ' ENDIF.', 'ENDFORM.');
  if (ab.some(l => l.length > 72)) throw new Error('line > 72');
  const rep = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: ab.map(LINE => ({ LINE })) }, server: 'sandbox-new' });
  if (rep.sid !== 'TRS') throw new Error('route ' + rep.sid);
  console.log(rep.result.ERRORMESSAGE || '', (rep.result.WRITES || []).map(w => w.ZEILE.trim()).join('\n'));
  process.exit(0);
}
if (mode === 'verify') {
  const r = await read(); writeFileSync(out + '_after.json', JSON.stringify(r, null, 1));
  const key = x => x.ZZTANGGAL + x.ZZJAM_MASUK;
  const m = new Map(r.map(x => [key(x), x]));
  const bad = rows.filter(x => { const y = m.get(key(x)); return !y || y.ZZJAM_KELUAR !== x.ZZJAM_KELUAR || y.ZZGROUP !== x.ZZGROUP; });
  // simulasi aturan baru per menit 31.12 23:00 - 31.01 23:59
  const sec = s => +s.slice(0, 2) * 3600 + +s.slice(2, 4) * 60 + +s.slice(4);
  let miss = 0, multi = 0;
  const days = ['20261231', ...Array.from({ length: 31 }, (_, i) => `202701${pad(i + 1)}`)];
  for (const d of days) for (let t = d === '20261231' ? 82800 : 0; t < 86400; t += 60) {
    const h = r.filter(x => x.ZZTANGGAL === d && sec(x.ZZJAM_MASUK) <= t && (sec(x.ZZJAM_KELUAR) > t || x.ZZJAM_KELUAR === '000000'));
    if (h.length === 0) miss++; else if (h.length > 1) multi++;
  }
  console.log({ total: r.length, expected: rows.length, mismatch: bad.length, miss, multi });
  writeFileSync(out + '_rows.md', '| Tanggal | Masuk | Pulang | Group | Ket |\n|---|---|---|---|---|\n' +
    rows.map(x => `| ${x.ZZTANGGAL} | ${x.ZZJAM_MASUK} | ${x.ZZJAM_KELUAR} | ${x.ZZGROUP} | ${x.KET} |`).join('\n') + '\n');
}
