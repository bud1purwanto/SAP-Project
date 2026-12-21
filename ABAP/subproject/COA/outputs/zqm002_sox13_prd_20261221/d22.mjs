import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const v=await rt('QAMV',['MERKNR','VERWMERKM'],["PRUEFLOS = '040001081164'"]); const r=await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],["PRUEFLOS = '040001081164'"]);
console.log('###',v.filter(x=>/TSMD|TSTD|ELMD|ELTD/.test(x[1])).map(x=>{const z=r.find(y=>y[0]===x[0]);return x[1]+'='+(z?(+z[1]).toFixed(2)+'(n'+z[2]+')':'-')}).join(' '));
process.exit(0);
