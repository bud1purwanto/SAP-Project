/** ZGROUP DEV 130 tgl 1-23.12.2026: Shift III 15:30-23:00 -> 15:30-23:59:59 dan baris 23:00 dihapus, karena cut off simulasi 24.12 07:00 (23.12.2026). Backup dulu, 46 baris atau batal. show | ubah */
import { writeFileSync } from 'node:fs';
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await H.set_active_server({ server_ref: 'dev-aix' });
const read = async () => (await Promise.all([['01','10'],['11','20'],['21','31']].map(([a,b]) => H.read_table({ table: 'ZGROUP', where: [`ZZTANGGAL BETWEEN '202612${a}' AND '202612${b}'`], max_rows: 100 })))).flatMap(x => x.rows).map(x => [x.ZZTANGGAL, x.ZZJAM_MASUK, x.ZZJAM_KELUAR, x.ZZGROUP].join(' ')).sort();
const r0 = await read(); if (r0.length !== 124) throw new Error('baris ' + r0.length);
if (process.argv[2] === 'ubah') {
  writeFileSync(new URL('../outputs/zgroup_dev_des2026_backup_before_malam.json', import.meta.url).pathname, JSON.stringify(r0, null, 1), { flag: 'wx' });
  const ab = `REPORT ZTMP_ZG.
DATA: T TYPE TABLE OF ZGROUP, W TYPE ZGROUP, N TYPE I, E TYPE I.
IF SY-SYSID <> 'TRD' OR SY-MANDT <> '130' OR SY-HOST CS 'eccdevlinux'.
  WRITE / 'SALAH SISTEM'. RETURN.
ENDIF.
SELECT * FROM ZGROUP INTO TABLE T
  WHERE ZZTANGGAL BETWEEN '20261201' AND '20261223'
  AND ( ZZJAM_MASUK = '153000' OR ZZJAM_MASUK = '230000' ).
DESCRIBE TABLE T LINES N.
IF N <> 46.
  WRITE: / 'STOP', N. RETURN.
ENDIF.
DELETE ZGROUP FROM TABLE T.
IF SY-DBCNT <> 46. E = 1. ENDIF.
DELETE T WHERE ZZJAM_MASUK = '230000'.
DESCRIBE TABLE T LINES N.
IF N <> 23. E = 1. ENDIF.
LOOP AT T INTO W.
  IF W-ZZJAM_KELUAR <> '230000'. E = 1. ENDIF.
  W-ZZJAM_KELUAR = '235959'.
  INSERT ZGROUP FROM W.
  IF SY-SUBRC <> 0. E = 1. ENDIF.
ENDLOOP.
IF E = 0.
  COMMIT WORK AND WAIT. WRITE / 'OK'.
ELSE.
  ROLLBACK WORK. WRITE / 'GAGAL'.
ENDIF.`.split('\n');
  const r = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: ab.map(LINE => ({ LINE })) }, server: 'dev-aix' });
  console.log(r.active_server, r.sid, r.result.ERRORMESSAGE, r.result.WRITES.map(w => w.ZEILE.trim()).filter(Boolean).join());
  const want = r0.filter(x => !(x < '20261224' && x.includes(' 230000 000000'))).map(x => x < '20261224' ? x.replace(' 153000 230000', ' 153000 235959') : x).sort(), r1 = await read();
  console.log('baris', r1.length, 'berubah', r1.filter(x => !r0.includes(x)).length, 'sesuai rencana', JSON.stringify(want) === JSON.stringify(r1));
}
console.log((await read()).filter(x => /^202612(01|22|23|24)/.test(x)).join('\n')); process.exit(0);
