// Tulis include ke sandbox-new: INSERT REPORT + COMMIT WORK, lalu baca ulang (khusus sandbox-new).
import { readFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [prog, file] = process.argv.slice(2);
if (!/^ZQMI_COA_(ALV|F01|F02|TOP)$/.test(prog)) throw new Error('not allowed');
const src = readFileSync(file,'utf8').split(/\r?\n/); if (src.at(-1)==='') src.pop();
await serverManager.loadConfig(); await serverManager.setActiveServer('sandbox-new');
const lit = s => "'" + s.replace(/'/g,"''") + "'";
const p = ['REPORT ZTMP_INSC.','TYPES TL(255). DATA: LT TYPE TABLE OF TL, LV TYPE I, LS TYPE TL.'];
for (const l of src) {
  let rest = l; p.push('CLEAR LS.');
  let off = 0;
  while (rest.length) { const c = rest.slice(0,50); rest = rest.slice(50); p.push(`LS+${off}(${c.length}) = ${lit(c)}.`); off += c.length; }
  p.push('APPEND LS TO LT.');
}
p.push(`INSERT REPORT '${prog}' FROM LT.`, "WRITE: / 'INS', SY-SUBRC.", 'COMMIT WORK AND WAIT.',
  `CLEAR LT. READ REPORT '${prog}' INTO LT.`, "LV = LINES( LT ). WRITE: / 'LINES', LV.");
const c = await call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:p.map(LINE=>({LINE}))}});
console.log((c.result?.WRITES||[]).map(w=>w.ZEILE).join('\n'), c.result?.ERRORMESSAGE||'');
process.exit(0);
