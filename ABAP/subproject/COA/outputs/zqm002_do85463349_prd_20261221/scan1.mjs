// Read-only PRD: uji ukuran data MSEG 261/901 komponen SR/JR
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const t0=Date.now();
const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'MSEG',DELIMITER:'|',ROWCOUNT:0,
 FIELDS:['AUFNR','MATNR','BWART','SMBLN','BUDAT_MKPF'].map(x=>({FIELDNAME:x})),
 OPTIONS:[{TEXT:"BUDAT_MKPF BETWEEN '20261201' AND '20261207' AND BWART IN ('261','901')"},{TEXT:" AND ( MATNR LIKE 'JR%' OR MATNR LIKE 'SR%' )"}]}});
const d=(r.result?.DATA||[]); console.log(d.length, (Date.now()-t0)/1000+'s', r.error?JSON.stringify(r.error).slice(0,300):''); console.log(d.slice(0,5).map(x=>x.WA).join('\n'));
process.exit(0);
