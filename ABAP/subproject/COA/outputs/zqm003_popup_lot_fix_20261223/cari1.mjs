// Read-only sandbox: lot Z04 yang punya hasil barrier (QASE) dan DO-nya
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); const t=await serverManager.setActiveServer('sandbox-new'); if(t.server?.name!=='Sandbox New Company') throw Error('target');
const run=async p=>{p.forEach(l=>{if(l.length>72)throw Error(l)}); const r=await call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:p.map(LINE=>({LINE}))}}); console.log((r.result?.WRITES||[]).map(w=>w.ZEILE.trimEnd()).join('\n'),r.result?.ERRORMESSAGE||'',r.error||'');};
await run(`REPORT ZTMP_CARI LINE-SIZE 250.
TYPES: BEGIN OF TY, L TYPE QALS-PRUEFLOS, C TYPE QALS-CHARG,
 M TYPE QALS-MATNR, V TYPE QAMV-VERWMERKM, K TYPE QAMV-MERKNR,
 N TYPE I, END OF TY.
DATA: T TYPE TABLE OF TY, S TYPE TY, N TYPE I, D TYPE LIPS-VBELN.
DATA: BEGIN OF Q, D TYPE QASE-DETAILERG, A TYPE QASE-ATTRIBUT,
 W TYPE QASE-MESSWERT, END OF Q.
DATA: C1(16), O TYPE I.
SELECT A~PRUEFLOS A~CHARG A~MATNR V~VERWMERKM V~MERKNR
 INTO TABLE T FROM QALS AS A INNER JOIN QAMV AS V
 ON V~PRUEFLOS = A~PRUEFLOS
 WHERE A~ART = 'Z04' AND ( V~VERWMERKM LIKE '%MVTR%'
 OR V~VERWMERKM LIKE '%WVTR%' OR V~VERWMERKM LIKE '%OTR%'
 OR V~VERWMERKM LIKE '%O2TR%' ).
N = LINES( T ). WRITE: / 'LOT-MIC BARRIER', N.
LOOP AT T INTO S.
 SELECT COUNT(*) INTO S-N FROM QASE WHERE PRUEFLOS = S-L
  AND MERKNR = S-K.
 MODIFY T FROM S.
ENDLOOP.
DELETE T WHERE N = 0. SORT T BY L V.
N = LINES( T ). WRITE: / 'ADA QASE', N.
LOOP AT T INTO S.
 CLEAR D.
 SELECT VBELN INTO D FROM LIPS UP TO 1 ROWS WHERE CHARG = S-C
  AND MATNR = S-M AND LFIMG > 0. ENDSELECT.
 O = O + 1. IF O > 90. EXIT. ENDIF.
 WRITE: / S-L, S-C, S-M(10), S-V, S-N, D.
ENDLOOP.`.split('\n'));
process.exit(0);
