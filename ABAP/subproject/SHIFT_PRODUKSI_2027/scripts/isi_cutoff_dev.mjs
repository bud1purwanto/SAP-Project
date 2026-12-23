/** Isi/ubah 1 baris cut off shift di ZMAP_TYPE DEV 130 (izin Baginda 23.12.2026). node isi_cutoff_dev.mjs show | set YYYYMMDD HHMMSS */
import {HANDLERS as H} from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await H.set_active_server({server_ref:'dev-aix'});
const [,,cmd,d,t]=process.argv;
if(cmd==='set'){
 if(!/^20\d{6}$/.test(d)||!/^[0-2]\d[0-5]\d[0-5]\d$/.test(t)) throw new Error('format');
 const a=`REPORT ZTMP_CUT.
DATA W TYPE ZMAP_TYPE.
IF SY-SYSID <> 'TRD' OR SY-MANDT <> '130' OR SY-HOST CS 'eccdevlinux'.
  WRITE / 'SALAH SISTEM'. RETURN.
ENDIF.
SELECT SINGLE * FROM ZMAP_TYPE INTO W WHERE TCODE = SPACE
  AND PROG = 'ZTMAP_SHIFT' AND TYPE = 'SHIFT' AND OPT = 'CUTOFF'
  AND VALUE = '1'.
IF SY-SUBRC <> 0.
  CLEAR W.
  W-PROG = 'ZTMAP_SHIFT'. W-TYPE = 'SHIFT'. W-OPT = 'CUTOFF'.
  W-VALUE = '1'. W-TEXT1 = '${d}'. W-TEXT2 = '${t}'.
  W-CPUDT = SY-DATUM. W-CPUTM = SY-UZEIT. W-USNAM = SY-UNAME.
  INSERT ZMAP_TYPE FROM W.
ELSE.
  W-TEXT1 = '${d}'. W-TEXT2 = '${t}'.
  W-AEDAT = SY-DATUM. W-PSOTM = SY-UZEIT. W-AENAM = SY-UNAME.
  UPDATE ZMAP_TYPE FROM W.
ENDIF.
IF SY-SUBRC = 0 AND SY-DBCNT = 1.
  COMMIT WORK AND WAIT. WRITE / 'OK'.
ELSE.
  ROLLBACK WORK. WRITE / 'GAGAL'.
ENDIF.`.split('\n');
 const r=await H.call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:a.map(LINE=>({LINE}))},server:'dev-aix'});
 console.log(r.active_server,r.sid,r.result.ERRORMESSAGE,r.result.WRITES.map(w=>w.ZEILE.trim()).filter(Boolean).join());
}
const x=await H.read_table({table:'ZMAP_TYPE',where:"PROG = 'ZTMAP_SHIFT'",max_rows:5});
console.log(x.active_server,JSON.stringify(x.rows)); process.exit(0)
