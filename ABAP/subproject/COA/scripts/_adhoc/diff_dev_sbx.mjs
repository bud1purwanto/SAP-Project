// Read-only: diff source DEV vs sandbox-new. Usage: node diff_dev_sbx.mjs PROG...
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
import { writeFileSync } from 'node:fs';
await serverManager.loadConfig();
const SP = process.env.SP;
for (const p of process.argv.slice(2)) for (const s of ['Development AIX','sandbox-new']) {
  await serverManager.setActiveServer(s);
  const r = await call_function({ function_name:'RPY_PROGRAM_READ', parameters:{ PROGRAM_NAME:p, WITH_INCLUDELIST:' ' }});
  writeFileSync(`${SP}/${p}.${s.split(' ')[0]}.abap`, (r.result?.SOURCE_EXTENDED||[]).map(x=>x.LINE.trimEnd()).join('\n')+'\n');
}
process.exit(0);
