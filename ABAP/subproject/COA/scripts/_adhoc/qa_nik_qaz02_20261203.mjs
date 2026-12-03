// Baca saja: NIK terdaftar di work center QA-Z02 per plant di QA (3 Des 2026)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const srv = process.argv[2] || 'QA';
const L = `REPORT ZTMP_QAZ02.
DATA: LT_P TYPE TABLE OF OBJECT_PERSON_ASSIGNMENT,
      LS_P TYPE OBJECT_PERSON_ASSIGNMENT,
      LT_W TYPE TABLE OF CRHD-WERKS, LV_W TYPE CRHD-WERKS,
      LV_N TYPE I.
SELECT DISTINCT WERKS INTO TABLE LT_W FROM CRHD
  WHERE ARBPL = 'QA-Z02' AND OBJTY = 'A'.
LOOP AT LT_W INTO LV_W.
  REFRESH LT_P.
  CALL FUNCTION 'CR_PERSONS_OF_WORKCENTER'
    EXPORTING ARBPL = 'QA-Z02' WERKS = LV_W DATE = SY-DATUM
    TABLES OUT_PERSONS = LT_P EXCEPTIONS OTHERS = 4.
  DESCRIBE TABLE LT_P LINES LV_N.
  WRITE: / 'PLANT', LV_W, 'RC', SY-SUBRC, 'PERS', LV_N.
  LOOP AT LT_P INTO LS_P.
    WRITE: / 'P', LV_W, LS_P-PERNR, LS_P-STEXT(40).
  ENDLOOP.
ENDLOOP.`.split('\n');
for (const l of L) if (l.length > 72) throw new Error('long: '+l);
await serverManager.loadConfig(); await serverManager.setActiveServer(srv);
const r = await call_function({ function_name:'RFC_ABAP_INSTALL_AND_RUN', parameters:{ PROGRAM: L.map(LINE=>({LINE})) }});
console.log((r.result?.WRITES||[]).map(w=>w.ZEILE).join('\n'), r.result?.ERRORMESSAGE||'', r.error||'');
process.exit(0);
