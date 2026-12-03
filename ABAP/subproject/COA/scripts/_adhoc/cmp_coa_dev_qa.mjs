// Bandingkan source program COA DEV vs QA (baca saja, 3 Des 2026)
import crypto from 'crypto';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig();
const progs = ['ZQMI_COA','ZQMI_COA_TOP','ZQMI_COA_F01','ZQMI_COA_F02','ZQMI_COA_ALV','ZMAP_COA','ZMAP_COA_MIC','ZMAP_COA_BATCH','ZMAP_GLOBAL','ZQMI_PENDING_BARRIER'];
const h = {};
for (const srv of ['Development AIX','QA']) { await serverManager.setActiveServer(srv);
  for (const p of progs) { const r = await call_function({ function_name:'RPY_PROGRAM_READ', parameters:{ PROGRAM_NAME:p, WITH_LOWERCASE:'X' }});
    const s = (r.result?.SOURCE_EXTENDED||r.result?.SOURCE||[]).map(x=>x.LINE.trimEnd()).join('\n');
    (h[p] ||= {})[srv] = crypto.createHash('md5').update(s).digest('hex').slice(0,8) + '/' + s.split('\n').length; } }
for (const p of progs) console.log(p.padEnd(22), h[p]['Development AIX'], h[p]['QA'], h[p]['Development AIX']===h[p]['QA']?'SAMA':'BEDA');
process.exit(0);
