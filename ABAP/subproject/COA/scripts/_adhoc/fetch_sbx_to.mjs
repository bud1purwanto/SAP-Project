// Read-only: ambil include COA dari server ke folder. Usage: node fetch_sbx_to.mjs <server> <outdir> PROG...
import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [server, out, ...progs] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer(server);
for (const p of progs) {
  const r = await call_function({ function_name: 'RPY_PROGRAM_READ', parameters: { PROGRAM_NAME: p, WITH_LOWERCASE: 'X' } });
  const lines = (r.result?.SOURCE_EXTENDED || r.result?.SOURCE || []).map(x => typeof x === 'string' ? x : x.LINE);
  writeFileSync(`${out}/${p}.abap`, lines.join('\n') + '\n'); console.log(p, lines.length);
}
process.exit(0);
