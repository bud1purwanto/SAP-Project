import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig();
for (const srv of ['QA','Development AIX']) {
  try {
    await serverManager.setActiveServer(srv);
    const r = await call_function({ function_name:'RFC_READ_TABLE', parameters:{ QUERY_TABLE:'ZLOG_COA', DELIMITER:'|',
      OPTIONS:[{TEXT:"CPUDT >= '20261130'"}],
      FIELDS:['VBELN','PRUEFLOS','MIC','KUNNR','SEQ','VALUE1','VALUE2','DELETION','CPUDT','CPUTM','USNAM'].map(f=>({FIELDNAME:f})) }});
    console.log('==',srv); for (const d of (r.result?.DATA??[])) console.log(d.WA);
    if(!r.result) console.log(JSON.stringify(r).slice(0,400));
  } catch(e){ console.log(srv,'ERR',e.message); }
}
process.exit(0);
