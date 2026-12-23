/** Uji draf (baca saja): body FM dijadikan FORM di report sementara, sandbox-new. */
import { readFileSync } from 'node:fs';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await HANDLERS.set_active_server({server_ref:'sandbox-new'});
const s=await HANDLERS.get_system_info({}); if(!/Sandbox New/.test(s.active_server)) throw new Error('salah server');
const src=readFileSync(new URL('../src/ZQM_GET_LOT_RESOURCE.abap',import.meta.url),'utf8').split('\n');
const body=src.slice(1).filter(l=>!l.startsWith('*')&&!/^ENDFUNCTION/.test(l)&&l.trim());
const a=['REPORT ZTMP_RES1.','TYPES: BEGIN OF TY_T, ART TYPE QALS-ART,',' PRUEFLOS TYPE QALS-PRUEFLOS, ZRESOURCE TYPE CRHD-ARBPL, END OF TY_T.',
'DATA: T TYPE STANDARD TABLE OF TY_T, S TYPE TY_T, N TYPE I, F TYPE I.','DATA: T1 TYPE I, T2 TYPE I, A TYPE QALS-ART, K TYPE I.',
'SELECT ART PRUEFLOS INTO TABLE T FROM QALS UP TO 5000 ROWS',"  WHERE ENSTEHDAT >= '20260101'.",'GET RUN TIME FIELD T1.','PERFORM GET_RES CHANGING T.','GET RUN TIME FIELD T2.','T2 = ( T2 - T1 ) / 1000.',
'SORT T BY ART ZRESOURCE DESCENDING.','LOOP AT T INTO S.','  AT NEW ART. CLEAR: N, F, K. ENDAT.','  N = N + 1.','  IF S-ZRESOURCE IS NOT INITIAL. F = F + 1.','   IF K < 2. K = K + 1. WRITE: / S-ART, S-PRUEFLOS, S-ZRESOURCE.','   ENDIF. ENDIF.',"  AT END OF ART. WRITE: / 'JML', S-ART, N, F. ENDAT.",'ENDLOOP.',"WRITE: / 'MS', T2.",
'FORM GET_RES CHANGING CT_LOT TYPE STANDARD TABLE.',...body,'ENDFORM.'];
const long=a.filter(l=>l.length>72); if(long.length) throw new Error('>72: '+long[0]);
const r=await HANDLERS.call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:a.map(LINE=>({LINE}))}});
console.log('ERR:',r.result?.ERRORMESSAGE||'-');(r.result?.WRITES||[]).forEach(w=>console.log(w.ZEILE.trim()));process.exit(0)
