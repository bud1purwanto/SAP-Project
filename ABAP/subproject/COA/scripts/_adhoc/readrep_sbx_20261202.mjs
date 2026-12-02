import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
import { writeFileSync } from 'node:fs';
const [prog, srv, out] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer(srv);
const r = await call_function({ function_name:'RPY_PROGRAM_READ', parameters:{ PROGRAM_NAME: prog, WITH_LOWERCASE:'X', ONLY_SOURCE:'X' }});
const src = (r.result?.SOURCE_EXTENDED || r.result?.SOURCE || []).map(x => x.LINE ?? x.ZEILE ?? '');
writeFileSync(out, src.join('\n') + '\n'); console.log(prog, srv, src.length, r.error || '');
process.exit(0);
