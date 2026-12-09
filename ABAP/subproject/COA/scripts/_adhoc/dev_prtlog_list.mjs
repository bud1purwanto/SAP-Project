import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const r = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: 'ZLOG_PRT_COA', DELIMITER: '|', ROWCOUNT: 30, FIELDS: ['VBELN','PRT_SEQ','CPUDT'].map(x=>({FIELDNAME:x})), OPTIONS: [] } });
console.log((r.result?.DATA||[]).map(x=>x.WA).join('\n')); process.exit(0);
