// Read-only: ambil source DEV ke outputs/<INC>_Development AIX_<TAG>.abap. Usage: node fetch_dev_tag.mjs <TAG> INC...
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
import { writeFileSync } from 'node:fs';
const [tag, ...incs] = process.argv.slice(2);
const O = new URL('../../outputs/', import.meta.url).pathname;
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
for (const p of incs) {
  const r = await call_function({ function_name:'RPY_PROGRAM_READ', parameters:{ PROGRAM_NAME:p, WITH_INCLUDELIST:' ' }});
  const L = (r.result?.SOURCE_EXTENDED||[]).map(x=>x.LINE);
  writeFileSync(`${O}${p}_Development AIX_${tag}.abap`, L.join('\n')+'\n'); console.log(p, L.length);
}
process.exit(0);
