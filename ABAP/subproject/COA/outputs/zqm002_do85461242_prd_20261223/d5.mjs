import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
for (const l of ['050001575037','050001575044','050001575036','040001081368','040001081369','040001081370','040001081371']) {
 await rt('QALS',['PRUEFLOS','MATNR','CHARG','WERK','PLNTY','PLNNR','PLNAL','ENSTEHDAT'],["PRUEFLOS = '"+l+"'"]);
 await rt('QAMV',['MERKNR','VERWMERKM','TOLERANZUN','TOLERANZOB','STELLEN'],["PRUEFLOS = '"+l+"'","AND VERWMERKM LIKE '"+(l[1]=='5'?'S':'P')+"%'"]);
 if(l[1]=='5') await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],["PRUEFLOS = '"+l+"'"]);
}
process.exit(0);
