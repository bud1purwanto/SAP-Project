import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','MJAHR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','SMBLN'];
const lips=await rt('LIPS',['CHARG'],["VBELN = '0085461245'","AND CHARG <> ''"]);
const out=[]; const jrs={};
for (const [b] of lips) {
  const g=await rt('MSEG',F,[`CHARG = '${b}' AND BWART = '101'`]);
  const a=await rt('AFPO',['AUFNR'],[`MILL_OC_AUFNR_U = '${g[0][7]}'`]);
  const c=await rt('MSEG',F,[`AUFNR = '${a[0]?.[0]}' AND BWART = '261'`]);
  const jr=c.find(x=>x[4].startsWith('JR'))?.[5];
  out.push([b,g[0][7],a[0]?.[0],jr]); jrs[jr]=(jrs[jr]||0)+1;
}
console.log('### ROLL->JRconv'); out.forEach(x=>console.log('###',x.join(' ')));
for (const jr of Object.keys(jrs)) {
  const q=await rt('QALS',['PRUEFLOS','PLNNR','PLNAL'],[`CHARG = '${jr}'`]);
  const g=await rt('MSEG',F,[`CHARG = '${jr}' AND BWART = '101'`]);
  const mk=await rt('MKPF',['BKTXT'],[`MBLNR = '${g[0][0]}' AND MJAHR = '${g[0][1]}'`]);
  console.log('### JR',jr,'lot',q.map(x=>x.join('/')).join(','),'order',g[0][7],'BKTXT',mk[0]?.[0]);
}
process.exit(0);
