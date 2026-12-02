import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
async function q(t,opt,f){const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',OPTIONS:opt.map(x=>({TEXT:x})),FIELDS:f.map(x=>({FIELDNAME:x}))}});return (r.result?.DATA??[]).map(d=>d.WA);}
console.log('LIPS'); const lips=await q('LIPS',["VBELN = '0085006272'"],['POSNR','MATNR','CHARG','UECHA','LFIMG']); lips.forEach(l=>console.log(l));
console.log('QALS 20690'); (await q('QALS',["PRUEFLOS = '040000020690'"],['PRUEFLOS','MATNR','CHARG','WERK','ART'])).forEach(l=>console.log(l));
for (const l of lips){const ch=l.split('|')[2].trim(); if(!ch) continue;
 (await q('QALS',[`CHARG = '${ch}'`],['PRUEFLOS','MATNR','CHARG','ART'])).forEach(x=>console.log('  lot',x));}
console.log('ZLOG all 6272'); (await q('ZLOG_COA',["VBELN = '0085006272'"],['PRUEFLOS','MIC','SEQ','VALUE2','DELETION','CPUDT','CPUTM'])).forEach(l=>console.log(l));
process.exit(0);
