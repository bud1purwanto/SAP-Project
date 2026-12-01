// Ikat ZLOG_PRT_COA (DEV) ke paket ZTRD + task TRDK924627 / CR TRDK924626 (atas perintah user 1 Des 2026)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const L = `REPORT ZTMP_COA_BINDCR.
DATA: LV_KORR TYPE TRKORR VALUE 'TRDK924627',
      LV_DEV  TYPE DEVCLASS VALUE 'ZTRD'.
CALL FUNCTION 'RS_CORR_INSERT'
  EXPORTING
    OBJECT              = 'ZLOG_PRT_COA'
    OBJECT_CLASS        = 'TABL'
    MODE                = 'INSERT'
    GLOBAL_LOCK         = 'X'
    DEVCLASS            = LV_DEV
    KORRNUM             = LV_KORR
    MASTER_LANGUAGE     = SY-LANGU
    SUPPRESS_DIALOG     = 'X'
  IMPORTING
    KORRNUM             = LV_KORR
    DEVCLASS            = LV_DEV
  EXCEPTIONS
    CANCELLED           = 1
    PERMISSION_FAILURE  = 2
    UNKNOWN_OBJECTCLASS = 3
    OTHERS              = 4.
WRITE: / 'RC', SY-SUBRC, LV_KORR, LV_DEV.
IF SY-SUBRC <> 0.
  WRITE: / SY-MSGID, SY-MSGNO, SY-MSGV1, SY-MSGV2.
ENDIF.`.split('\n');
for (const l of L) if (l.length > 72) throw new Error('long '+l);
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const r = await call_function({ function_name:'RFC_ABAP_INSTALL_AND_RUN', parameters:{ PROGRAM: L.map(LINE=>({LINE})) }});
console.log((r.result?.WRITES||[]).map(w=>w.ZEILE).join('\n'), r.result?.ERRORMESSAGE||'');
process.exit(0);
