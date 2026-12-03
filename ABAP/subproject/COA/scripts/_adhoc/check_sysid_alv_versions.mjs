// Pastikan SID per koneksi + versi ZQMI_COA_ALV (VRSD) dan import CR ke QA (baca saja, 3 Des 2026)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig();
const rt = async (tab, fields, where) => ((await call_function({ function_name:'RFC_READ_TABLE', parameters:{ QUERY_TABLE:tab, DELIMITER:'|',
  FIELDS: fields.map(f=>({FIELDNAME:f})), OPTIONS: where.map(t=>({TEXT:t})) }})).result?.DATA||[]).map(d=>d.WA.replace(/\s*\|\s*/g,' | ').trim());
for (const srv of ['Development AIX','QA','sandbox-new']) {
  await serverManager.setActiveServer(srv);
  const si = await call_function({ function_name:'RFC_SYSTEM_INFO', parameters:{} });
  console.log('##', srv, si.result?.RFCSI_EXPORT?.RFCSYSID, si.result?.RFCSI_EXPORT?.RFCDEST);
  console.log((await rt('VRSD',['OBJNAME','VERSNO','KORRNUM','AUTHOR','DATUM','ZEIT'],["OBJTYPE = 'REPS' AND OBJNAME = 'ZQMI_COA_ALV'"])).slice(-5).join('\n'));
}
process.exit(0);
