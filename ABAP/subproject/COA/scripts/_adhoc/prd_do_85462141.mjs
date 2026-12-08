// Read-only: cek item DO 85462141 di Production AIX (keluhan Width/size tidak lengkap, 8 Des)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const read = async (t, f, w = [], rows = 0) => ((await call_function({ function_name: 'RFC_READ_TABLE', parameters: {
  QUERY_TABLE: t, DELIMITER: '|', ROWCOUNT: rows, FIELDS: f.map(x => ({ FIELDNAME: x })), OPTIONS: w.map(x => ({ TEXT: x })) } })).result?.DATA || []).map(r => r.WA);
const lips = await read('LIPS', ['POSNR','MATNR','CHARG','LFIMG','VRKME','UECHA','PSTYV','VGBEL','VGPOS'], ["VBELN = '0085462141'"]);
lips.forEach(r=>console.log('LIPS', r));
process.exit(0);
