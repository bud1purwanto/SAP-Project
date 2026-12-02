import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
for (const o of ['ZQMI_COA_ALV','ZQMI_COA_F02']) {
  const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'VRSD',DELIMITER:'|',
    OPTIONS:[{TEXT:`OBJTYPE = 'REPS' AND OBJNAME = '${o}'`}],
    FIELDS:['VERSNO','KORRNUM','AUTHOR','DATUM','ZEIT'].map(f=>({FIELDNAME:f}))}});
  console.log('==',o); (r.result?.DATA??[]).forEach(d=>console.log(d.WA));
  if(!r.result) console.log(JSON.stringify(r).slice(0,300));
}
process.exit(0);
