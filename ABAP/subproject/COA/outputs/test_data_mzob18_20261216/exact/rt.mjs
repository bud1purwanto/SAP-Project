// node rt.mjs server TABLE "F1,F2" "where1|where2" [rowcount]
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const [srv, table, f, w, rc] = process.argv.slice(2);
await serverManager.loadConfig(); await serverManager.setActiveServer(srv);
const r = await read_table({ table, fields: f.split(','), where: w ? w.split('|') : [], rowcount: Number(rc || 0) });
const rows = r.data || r.rows || r;
console.log(JSON.stringify(rows, null, 0));
process.exit(0);
