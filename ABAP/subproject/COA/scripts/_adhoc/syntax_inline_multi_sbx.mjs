// Syntax check ZQMI_COA di sandbox-new dengan F01 dari file lokal (inline, tanpa simpan program).
import { readFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const args = process.argv.slice(2); // pairs: INCLUDE file
const incs = []; for (let i=0;i<args.length;i+=2){const src=readFileSync(args[i+1],'utf8').split(/\r?\n/); if(src.at(-1)==='')src.pop(); incs.push([args[i],src]);}
await serverManager.loadConfig(); await serverManager.setActiveServer('sandbox-new');
const lit = s => "'" + s.replace(/'/g,"''") + "'";
const p = ['REPORT ZTMP_SYNF01.','TYPES TL(255).','DATA: LT TYPE TABLE OF TL, LM TYPE TABLE OF TL, LK TYPE TL,',
 '  LS TYPE TL, LX TYPE I, LV_MSG TYPE STRING,','  LV_INC TYPE SYREPID, LV_LINE TYPE SY-TABIX,','  LV_RC TYPE SY-SUBRC.'];
p.push("READ REPORT 'ZQMI_COA' INTO LM.");
for (const [inc,src] of incs) { p.push('REFRESH LT.');
 for (const l of src) { let rest=l, off=0; p.push('CLEAR LS.');
  while (rest.length) { const c=rest.slice(0,50); rest=rest.slice(50); p.push(`LS+${off}(${c.length}) = ${lit(c)}.`); off+=c.length; }
  p.push('APPEND LS TO LT.'); }
 p.push(`LK = 'INCLUDE ${inc}.'.`, 'CLEAR LX.', 'LOOP AT LM INTO LS.', '  TRANSLATE LS TO UPPER CASE. CONDENSE LS.', '  IF LS = LK.', '    LX = SY-TABIX.', '  ENDIF.', 'ENDLOOP.', 'DELETE LM INDEX LX.', 'INSERT LINES OF LT INTO LM INDEX LX.'); }
p.push("CALL FUNCTION 'RS_SYNTAX_CHECK'", "  EXPORTING I_PROGRAM = 'ZQMI_COA'",
 "    I_GLOBAL_PROGRAM = 'ZQMI_COA'",
 "  IMPORTING O_ERROR_INCLUDE = LV_INC", "    O_ERROR_LINE = LV_LINE",
 "    O_ERROR_MESSAGE = LV_MSG", "    O_ERROR_SUBRC = LV_RC",
 "  TABLES I_SOURCE = LM EXCEPTIONS OTHERS = 1.",
 "WRITE: / 'IX', LX, 'RC', LV_RC, LV_INC, LV_LINE.", "WRITE: / LV_MSG.");
const c = await call_function({function_name:'RFC_ABAP_INSTALL_AND_RUN',parameters:{PROGRAM:p.map(LINE=>({LINE}))}});
console.log((c.result?.WRITES||[]).map(w=>w.ZEILE).join('\n'), c.result?.ERRORMESSAGE||'');
process.exit(0);
