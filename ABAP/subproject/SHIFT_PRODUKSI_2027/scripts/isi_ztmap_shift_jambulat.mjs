/** Ganti isi ZTMAP_SHIFT ke jam bulat (perintah Baginda 23 Des 2026). Arg: sandbox-new | dev-aix */
import { writeFileSync, existsSync } from 'node:fs';
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const T = { 'sandbox-new': '192.168.6.243', 'dev-aix': '192.168.2.8' }, ref = process.argv[2];
if (!T[ref]) throw new Error('target');
const a = await H.set_active_server({ server_ref: ref });
if (a.host !== T[ref]) throw new Error('host ' + a.host);
const read = async () => (await H.read_table({ table: 'ZTMAP_SHIFT', rowcount: 50 })).rows.map(r => `${r.START_TIME}-${r.END_TIME}/${String(r.COUNTER).trim()}`).sort();
const OLD = ['070001-150000/2', '150001-225959/3', '230000-070000/1'], NEW = ['070000-150000/2', '150000-230000/3', '230000-070000/1'];
const before = await read(); console.log(ref, 'sebelum', before.join(' | '));
if (before.join() !== OLD.join()) throw new Error('isi berbeda dari yang diharapkan, berhenti');
const bk = `outputs/ztmap_shift_${ref}_backup_before_jambulat_20261223.json`;
if (!existsSync(bk)) writeFileSync(bk, JSON.stringify(before));
const src = `REPORT ZTMP_MAPSHIFT.
DATA: T TYPE TABLE OF ZTMAP_SHIFT, W TYPE ZTMAP_SHIFT, N TYPE I.
CALL FUNCTION 'ENQUEUE_E_TABLE'
  EXPORTING TABNAME = 'ZTMAP_SHIFT'
  EXCEPTIONS OTHERS = 1.
IF SY-SUBRC <> 0. WRITE / 'TERKUNCI'. RETURN. ENDIF.
SELECT COUNT( * ) FROM ZTMAP_SHIFT INTO N.
IF N <> 3. WRITE / 'JUMLAH BERUBAH'. RETURN. ENDIF.
W-START_TIME = '070000'. W-END_TIME = '150000'.
W-COUNTER = 2. APPEND W TO T.
W-START_TIME = '150000'. W-END_TIME = '230000'.
W-COUNTER = 3. APPEND W TO T.
W-START_TIME = '230000'. W-END_TIME = '070000'.
W-COUNTER = 1. APPEND W TO T.
DELETE FROM ZTMAP_SHIFT WHERE COUNTER <= 3.
IF SY-DBCNT <> 3. ROLLBACK WORK. WRITE / 'BATAL HAPUS'. RETURN. ENDIF.
INSERT ZTMAP_SHIFT FROM TABLE T ACCEPTING DUPLICATE KEYS.
IF SY-SUBRC <> 0 OR SY-DBCNT <> 3.
  ROLLBACK WORK. WRITE / 'BATAL ISI'. RETURN.
ENDIF.
COMMIT WORK AND WAIT.
WRITE / 'OK'.`.split('\n');
if (src.some(l => l.length > 72)) throw new Error('>72');
const r = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: src.map(LINE => ({ LINE })) } });
console.log('hasil', r.result?.ERRORMESSAGE, JSON.stringify((r.result?.WRITES ?? []).map(w => w.ZEILE)), r.result ? '' : JSON.stringify(r).slice(0, 400));
const after = await read(); console.log(ref, 'sesudah', after.join(' | '), after.join() === NEW.join() ? 'PASS' : 'FAIL');
process.exit(after.join() === NEW.join() ? 0 : 1);
