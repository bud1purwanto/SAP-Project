import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig();
for (const [srv, tag] of (process.env.SRVS ? JSON.parse(process.env.SRVS) : [['sandbox-new','sbx'],['dev','dev']])) {
  await serverManager.setActiveServer(srv);
  for (const p of (process.env.PROGS ? process.env.PROGS.split(',') : ['ZQMI_COA_F01','ZQMI_COA_F02','ZQMI_COA_TOP'])) {
    const r = await call_function({ function_name: 'RPY_PROGRAM_READ', parameters: { PROGRAM_NAME: p, WITH_LOWERCASE: 'X' } });
    const l = (r.result?.SOURCE_EXTENDED || []).map(x => typeof x === 'string' ? x : x.LINE);
    writeFileSync(`outputs/zqm003_lotpopup_20261209/${p}_${tag}_base.abap`, l.join('\n'));
    console.log(srv, p, l.length);
  }
}
process.exit(0);
