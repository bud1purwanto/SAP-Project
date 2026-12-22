import { writeFileSync } from 'node:fs';
import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
for (const server of ['sandbox-new','dev']) { await h.set_active_server({ server_ref: server });
 for (const p of ['ZQMI_COA_TOP','ZQMI_COA_F01','ZQMI_COA_F02','ZQMI_COA_ALV']) {
  const r=await h.call_function({function_name:'RPY_PROGRAM_READ',parameters:{PROGRAM_NAME:p,WITH_LOWERCASE:'X'}});
  const l=(r.result?.SOURCE_EXTENDED||[]).map(x=>x.LINE.replace(/\s+$/,''));
  writeFileSync(`${p}_${server}_orig.abap`, l.join('\n')+'\n'); console.log(server,p,l.length); } }
process.exit(0);
