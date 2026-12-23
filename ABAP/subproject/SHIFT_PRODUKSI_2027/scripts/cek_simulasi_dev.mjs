/** Shift+Group label dari program ZMMF_SCARP dan Group ZPPI_CHANGE_BOM_PO di DEV untuk simulasi 22-24.12.2026. Baca saja. */
import { HANDLERS as H } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await H.set_active_server({ server_ref: 'dev-aix' });
const T = ['001000', '061000', '065959', '070000', '070100', '130000', '150000', '151000', '152959', '160000', '225959', '230000', '231000'];
const a = ['REPORT ZTMP_LG.', 'DATA: D TYPE D, T TYPE T, X(3), Y(6), Z(6), W, B TYPE TABLE OF T.', ...T.map(t => `APPEND '${t}' TO B.`),
 "D = '20261222'.", 'DO 3 TIMES.', 'LOOP AT B INTO T.', 'CLEAR: X, Y, Z, W.',
 "PERFORM ('F_SHIFT_PRODUKSI_2027') IN PROGRAM ('ZMMF_SCARP')", ' USING D T CHANGING X Y W.',
 "PERFORM ('F_SHIFT_PRODUKSI_2027') IN PROGRAM ('ZPPI_CHANGE_BOM_PO')", ' USING D T CHANGING Z.',
 "WRITE: / D, T, X, Y, Z.", 'ENDLOOP.', 'D = D + 1.', 'ENDDO.'];
const r = await H.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: a.map(LINE => ({ LINE })) }, server: 'dev-aix' });
console.log(r.active_server, r.result.ERRORMESSAGE + '\n' + r.result.WRITES.map(w => w.ZEILE).filter(x => x.trim()).join('\n')); process.exit(0);
