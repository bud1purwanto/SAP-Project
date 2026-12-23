/** ZGROUP DEV 130 tgl 23.12.2026: batas Shift II/III 15:00 <-> 15:30 untuk simulasi cut off (izin user 23.12.2026). show | lama | baru(kembalikan) */
import { writeFileSync, existsSync } from 'node:fs';
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await H.set_active_server({ server_ref: 'dev-aix' });
const cmd = process.argv[2] || 'show', bak = new URL('../outputs/zgroup_dev_20261223_backup_before_sim.json', import.meta.url).pathname;
const read = async () => (await H.read_table({ table: 'ZGROUP', where: ["ZZTANGGAL BETWEEN '20261222' AND '20261225'"], max_rows: 50 })).rows;
const r0 = await read();
if (cmd !== 'show') {
  if (!['lama', 'baru'].includes(cmd)) throw new Error('mode');
  if (!existsSync(bak)) writeFileSync(bak, JSON.stringify(r0, null, 1));
  const [a, b] = cmd === 'lama' ? ['150000', '153000'] : ['153000', '150000'];
  const ab = `REPORT ZTMP_ZG.
DATA: T TYPE TABLE OF ZGROUP, W TYPE ZGROUP, N TYPE I, E TYPE I.
IF SY-SYSID <> 'TRD' OR SY-MANDT <> '130' OR SY-HOST CS 'eccdevlinux'.
  WRITE / 'SALAH SISTEM'. RETURN.
ENDIF.
SELECT * FROM ZGROUP INTO TABLE T WHERE ZZTANGGAL = '20261223'
  AND ( ZZJAM_MASUK = '${a}' OR ZZJAM_KELUAR = '${a}' ).
DESCRIBE TABLE T LINES N.
IF N <> 2.
  WRITE: / 'STOP', N. RETURN.
ENDIF.
DELETE ZGROUP FROM TABLE T.
IF SY-DBCNT <> 2. E = 1. ENDIF.
LOOP AT T INTO W.
  IF W-ZZJAM_MASUK = '${a}'. W-ZZJAM_MASUK = '${b}'. ENDIF.
  IF W-ZZJAM_KELUAR = '${a}'. W-ZZJAM_KELUAR = '${b}'. ENDIF.
  INSERT ZGROUP FROM W.
  IF SY-SUBRC <> 0. E = 1. ENDIF.
ENDLOOP.
IF E = 0.
  COMMIT WORK AND WAIT. WRITE / 'OK'.
ELSE.
  ROLLBACK WORK. WRITE / 'GAGAL'.
ENDIF.`.split('\n');
  if (ab.some(l => l.length > 72)) throw new Error('line>72');
  const r = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: ab.map(LINE => ({ LINE })) }, server: 'dev-aix' });
  console.log(r.active_server, r.sid, r.result.ERRORMESSAGE, r.result.WRITES.map(w => w.ZEILE.trim()).filter(Boolean).join());
}
for (const x of await read()) console.log(Object.values(x).join(' '));
process.exit(0);
