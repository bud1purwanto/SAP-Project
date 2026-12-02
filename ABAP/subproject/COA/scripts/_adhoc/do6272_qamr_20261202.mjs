import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
async function q(t,opt,f){const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',OPTIONS:opt.map(x=>({TEXT:x})),FIELDS:f.map(x=>({FIELDNAME:x}))}});return (r.result?.DATA??[]).map(d=>d.WA);}
for (const lot of ['040000020683','040000020690']) {
  console.log('LOT',lot, (await q('QALS',[`PRUEFLOS = '${lot}'`],['MATNR','CHARG','ENSTEHDAT']))[0]);
  const mv=await q('QAMV',[`PRUEFLOS = '${lot}'`],['MERKNR','VERWMERKM']);
  const mr=await q('QAMR',[`PRUEFLOS = '${lot}'`],['MERKNR','MITTELWERT','ANZWERTG']);
  const m=Object.fromEntries(mr.map(x=>{const a=x.split('|');return [a[0].trim(),a[1].trim()+' n='+a[2].trim()]}));
  mv.forEach(x=>{const a=x.split('|'); if(/PAH8/.test(a[1])) console.log('  ',a[1].trim(), m[a[0].trim()]);});
}
process.exit(0);
