import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const rt=async(t,f,w,n=500)=>{try{const r=await read_table({table:t,fields:f,where:w,rowcount:n});return r.data||r.rows||[];}catch(e){return [{ERR:e.message.slice(0,120)}]}};
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
for(const tc of ['ZQM002','ZQM005']){const a=await rt('AGR_1251',['AGR_NAME'],[`OBJECT = 'S_TCODE' AND LOW = '${tc}'`],300);console.log('PRD roles',tc,JSON.stringify(a.slice(0,12)).slice(0,600));}
const p=await rt('TSP03D',['PADEST'],[`PADEST = 'LOCL'`]);console.log('PRD LOCL',JSON.stringify(p));
const t=await rt('T000',['MANDT','MTEXT','CCCATEGORY'],[]);console.log('PRD clients',JSON.stringify(t));
process.exit(0);
