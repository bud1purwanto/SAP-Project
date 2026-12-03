// Ambil ZQMI_COA_ALV dari DEV, QA, sandbox-new untuk validasi fix CR TRDK924971 (baca saja, 3 Des 2026)
import fs from 'fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig();
const out = process.argv[2]; fs.mkdirSync(out, { recursive: true });
for (const [srv, tag] of [['Development AIX','DEV'],['QA','QA'],['sandbox-new','SBX']]) {
  try {
    await serverManager.setActiveServer(srv);
    const r = await call_function({ function_name:'RPY_PROGRAM_READ', parameters:{ PROGRAM_NAME:'ZQMI_COA_ALV', WITH_LOWERCASE:'X' }});
    const src = (r.result?.SOURCE_EXTENDED||r.result?.SOURCE||[]).map(x=>x.LINE).join('\n');
    fs.writeFileSync(`${out}/ZQMI_COA_ALV_${tag}.abap`, src + '\n');
    console.log(tag, src.split('\n').length, 'baris');
    if (tag==='DEV') {
      const s = await call_function({ function_name:'RS_SYNTAX_CHECK_FOR_REPORT', parameters:{} }).catch(()=>null);
    }
  } catch (e) { console.log(tag, 'ERR', e.message || e.key); }
}
process.exit(0);
