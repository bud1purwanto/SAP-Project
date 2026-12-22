import { serverManager } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/server-manager.js';
import * as Q from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tools/query-tools.js';
import * as A from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tools/abap-tools.js';
import fs from 'fs';
const [inp,out]=process.argv.slice(2); await serverManager.loadConfig(); await serverManager.setActiveServer('prod');
const f=A.call_function||Q.call_function; const all=JSON.parse(fs.readFileSync(inp)); const res=[];let bad=0;const t=Date.now();
for(let i=0;i<all.length;i+=40){const c=all.slice(i,i+40);const o=c.map((v,j)=>({TEXT:(j?'OR ':'( ')+`CHARG = '${v}'`+(j==c.length-1?' )':'')}));o.push({TEXT:"AND BWART IN ('601','602')"});
 const r=await f({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:'MSEG',DELIMITER:'|',FIELDS:['CHARG','BWART','VBELN_IM','BUDAT_MKPF','KUNNR'].map(x=>({FIELDNAME:x})),OPTIONS:o}});
 const d=r.result?.DATA; if(!d){bad++;if(bad<3)console.log(JSON.stringify(r).slice(0,300));continue} d.forEach(x=>res.push(x.WA.split('|').map(y=>y.trim())))}
fs.writeFileSync(out,JSON.stringify(res));console.log(all.length,res.length,'gagal',bad,Date.now()-t);process.exit(0)
