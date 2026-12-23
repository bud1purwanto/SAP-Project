import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
for (const p of ['MFB20S','UMFB-20S','MFB20J','UMFB-20J']) await rt('PLMK',['VERWMERKM','TOLERANZUN','TOLERANZOB','LOEKZ'],["PLNTY = 'Q' AND PLNNR = '"+p+"'"]);
for (const [m,b] of [['SRAFDI','0034061679'],['SRAFDI','0034061680'],['SRAFDI','0034061669'],['SRAFDI','0033679641'],['SRAFDI','0033679642'],['SRAO4I','0034416608'],['SRAO4I','0034416600'],['SRAO4I','0034416617'],['SRAO4I','0034416587'],['SRAO4I','0034416613'],['SRAO4I','0034416628'],['SRAO4I','0034416648'],['SRAO4I','0034416638']]) {
 const i=await rt('INOB',['CUOBJ'],["KLART = '023'","AND OBTAB = 'MCH1'","AND OBJEK LIKE '"+m+"%"+b+"'"]);
 for (const x of i) await rt('AUSP',['ATINN','ATWRT'],["OBJEK = '"+x[0]+"' AND KLART = '023'","AND ATINN IN ('0000000844','0000000811','0000000812')"]);
}
process.exit(0);
