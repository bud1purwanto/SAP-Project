// Lengkapi master batch resin di DEV (hilang, ada di PRD) agar ZQM015 bisa trace.
// node dev_batch_resin_20261222.mjs [--commit]   (default: simulasi + rollback)
import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const a=await h.set_active_server({server_ref:'dev'});
if(a.sid!=='TRD'||a.host!=='192.168.2.8'){console.log('SERVER SALAH',a.sid,a.host);process.exit(1)}
const commit=process.argv.includes('--commit');
const B=[['RPC','2000000035'],['RPV','1000000029'],['RPV','1000000057'],['RPV','1000000035'],['RPV','1000000061'],['RPV','1000000031']];
const P=['REPORT ZTMPBT.','DATA: R TYPE TABLE OF BAPIRET2, W TYPE BAPIRET2, E TYPE C.','DATA X TYPE CHARG_D.',
...B.flatMap(([m,c])=>['REFRESH R.',`SELECT SINGLE CHARG FROM MCH1 INTO X WHERE MATNR = '${m}'`,` AND CHARG = '${c}'.`,'IF SY-SUBRC = 0.',` WRITE: / 'SUDAH ADA ${c}'.`,'ELSE.',
" CALL FUNCTION 'BAPI_BATCH_CREATE'",`  EXPORTING MATERIAL = '${m}' BATCH = '${c}'`,"   PLANT = '2000' TABLES RETURN = R.",` WRITE: / 'CREATE ${m} ${c}'.`,'ENDIF.',
'LOOP AT R INTO W.'," WRITE: / W-TYPE, W-ID, W-NUMBER, W-MESSAGE(80)."," IF W-TYPE CA 'EAX'. E = 'X'. ENDIF.",'ENDLOOP.']),
...(commit?["IF E = ' '."," CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING WAIT = 'X'."," WRITE: / 'COMMIT'.",'ELSE.'," CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'."," WRITE: / 'ROLLBACK ERROR'.",'ENDIF.']:["CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.","WRITE: / 'ROLLBACK SIMULASI, ERR:', E."])];
const r=await h.call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:P.map(LINE=>({LINE}))}});
const out=(r.result?.WRITES||[]).map(w=>w.ZEILE);
console.log(r.result?.ERRORMESSAGE||'',out.join('\n'));
if(commit)for(const [m,c] of B)for(const t of ['MCH1','MCHA']){const q=await h.read_table({table:t,fields:t=='MCH1'?['MATNR','CHARG','ERSDA','ERNAM']:['MATNR','CHARG','WERKS'],where:[`MATNR = '${m}' AND CHARG = '${c}'`],rowcount:5});console.log(t,m,c,JSON.stringify(q.rows))}
process.exit(out.some(x=>/ROLLBACK ERROR|ERR: X/.test(x))||!out.length?1:0);
