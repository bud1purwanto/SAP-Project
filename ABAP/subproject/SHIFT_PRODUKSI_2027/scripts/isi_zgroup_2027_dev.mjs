/** Isi ZGROUP 2027 di DEV (TRD 130) dari Kalender Shift 2027_REV.xlsx (Aisyah). Mode: insert | verify.
 *  Hanya INSERT, berhenti bila sudah ada baris 2027. Sebelum 2027 tidak disentuh. */
import { readFileSync, writeFileSync } from 'node:fs';
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const mode = process.argv[2], out = new URL('../outputs/', import.meta.url).pathname;
const rows = JSON.parse(readFileSync(out + 'zgroup_2027_dari_aisyah_20261223.json'));
const T = ['000000', '070000', '150000', '230000'], day = {};
for (const [d, a, , g] of rows) (day[d] ??= {})[a] = g;
if (rows.length !== 1460 || Object.keys(day).length !== 365) throw new Error('data');
const s = await H.set_active_server({ server_ref: 'dev-aix' });
const run = async ab => {
  if (ab.some(l => l.length > 72)) throw new Error('line > 72');
  const r = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: ab.map(LINE => ({ LINE })) }, server: 'dev-aix' });
  if (r.sid !== 'TRD' || r.active_server !== 'Development AIX') throw new Error('route ' + JSON.stringify(r).slice(0, 300));
  return [r.result.ERRORMESSAGE || '', ...(r.result.WRITES || []).map(w => w.ZEILE.trim())].filter(Boolean);
};
if (mode === 'insert') {
  const ab = ['REPORT ZTMP_ZG.', 'DATA: WA TYPE ZGROUP, LT TYPE TABLE OF ZGROUP, N TYPE I.',
    "IF SY-SYSID <> 'TRD' OR SY-MANDT <> '130'.", " WRITE: / 'STOP SISTEM', SY-SYSID, SY-MANDT. EXIT.", 'ENDIF.',
    "SELECT COUNT(*) FROM ZGROUP INTO N WHERE ZZTANGGAL >= '20270101'.",
    'IF N > 0.', " WRITE: / 'STOP SUDAH ADA', N. EXIT.", 'ENDIF.'];
  for (const d of Object.keys(day).sort()) ab.push(`PERFORM A USING '${d}' '${T.map(t => day[d][t]).join('')}'.`);
  ab.push('INSERT ZGROUP FROM TABLE LT ACCEPTING DUPLICATE KEYS.', 'N = SY-DBCNT.',
    'IF SY-SUBRC = 0 AND N = 1460.', " COMMIT WORK. WRITE: / 'COMMIT', N.",
    'ELSE.', " ROLLBACK WORK. WRITE: / 'ROLLBACK', N.", 'ENDIF.',
    'FORM A USING D G.', ' CLEAR WA. WA-MANDT = SY-MANDT. WA-ZZTANGGAL = D.',
    ...T.flatMap((t, i) => [` WA-ZZJAM_MASUK = '${t}'. WA-ZZJAM_KELUAR = '${T[(i + 1) % 4]}'.`, ` WA-ZZGROUP = G+${i}(1). APPEND WA TO LT.`]), 'ENDFORM.');
  console.log(await run(ab));
}
const got = [];
for (let m = 1; m <= 12; m++) { const p = `2027${String(m).padStart(2, '0')}`;
  got.push(...(await H.read_table({ table: 'ZGROUP', where: [`ZZTANGGAL BETWEEN '${p}01' AND '${p}31'`], max_rows: 200, rowcount: 200 })).rows); }
const key = r => r.join('|'), A = new Set(rows.map(key)), B = new Set(got.map(r => key([r.ZZTANGGAL, r.ZZJAM_MASUK, r.ZZJAM_KELUAR, r.ZZGROUP])));
const des = (await H.read_table({ table: 'ZGROUP', where: ["ZZTANGGAL BETWEEN '20261227' AND '20261231'"], max_rows: 200 })).rows;
writeFileSync(out + `zgroup_dev_2027_${mode}_20261223.json`, JSON.stringify(got));
console.log({ file: A.size, dev: got.length, kurang: [...A].filter(x => !B.has(x)).length, lebih: [...B].filter(x => !A.has(x)).length, des27_31: des.length });
process.exit(0);
