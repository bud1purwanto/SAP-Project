// DEV: masukkan objek ke task CR (RS_CORR_INSERT, tanpa dialog). Atas perintah user 8 Des 2026.
// Usage: node dev_add_to_task.mjs <TASK> CLASS:OBJECT ...   (CLASS ABAP=program, DYNP=layar 'PROG(40)+DYNNR')
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [task, ...objs] = process.argv.slice(2);
if (!/^TRDK9249\d\d$/.test(task)) throw new Error('task?');
const P = ['REPORT ZTMP_CORRINS.', 'DATA: LV_OBJ TYPE E071-OBJ_NAME, LV_KORR TYPE TRKORR.'];
for (const o of objs) {
  const [cls, name, dyn] = o.split(':');
  P.push(`LV_KORR = '${task}'.`);
  if (cls === 'DYNP') { P.push(`LV_OBJ = '${name}'.`, `LV_OBJ+40(4) = '${dyn}'.`); }
  else P.push(`LV_OBJ = '${name}'.`);
  P.push("CALL FUNCTION 'RS_CORR_INSERT'",
    "  EXPORTING OBJECT = LV_OBJ",
    `    OBJECT_CLASS = '${cls}' MODE = 'INSERT'`,
    "    GLOBAL_LOCK = 'X' DEVCLASS = 'ZTRD'",
    "    KORRNUM = LV_KORR SUPPRESS_DIALOG = 'X'",
    "    MASTER_LANGUAGE = 'E'",
    "  IMPORTING KORRNUM = LV_KORR",
    "  EXCEPTIONS CANCELLED = 1 PERMISSION_FAILURE = 2",
    "    UNKNOWN_OBJECTCLASS = 3 OTHERS = 4.",
    `WRITE: / '${o}', SY-SUBRC, LV_KORR,`, '  SY-MSGID, SY-MSGNO, SY-MSGV1(30).');
}
P.push('COMMIT WORK.');
const bad = P.filter(l => l.length > 72); if (bad.length) throw new Error('>72 ' + bad[0]);
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: P.map(LINE => ({ LINE })) } });
console.log((r.result?.WRITES || []).map(w => w.ZEILE).join('\n'), r.result?.ERRORMESSAGE || '');
process.exit(0);
