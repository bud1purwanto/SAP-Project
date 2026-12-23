import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA);  return d.map(x=>x.split('|').map(s=>s.trim())); }
const seen=[];
for (const mr of ['6 AO4 116 216','6 AO4 116 217','6 AO4 116 218']) {
 const a=await rt('AUSP',['OBJEK','ATWRT'],["ATINN = '0000000833'","AND ATWRT LIKE '"+mr+"%'","AND KLART = '023'"]);
 for (const [o,w] of a){ const i=await rt('INOB',['OBJEK'],["CUOBJ = '"+o+"'"]); const s=i[0]?.[0]||''; const m=s.slice(0,18).trim(), b=s.slice(18).trim();
  const q=b?await rt('QALS',['PRUEFLOS','ART','MATNR','ENSTEHDAT','PLNNR'],["CHARG = '"+b+"'"]):[];
  const h=b?await rt('ZBATCHISTORY',['CHARG','NCHARG','BUDAT'],["CHARG = '"+b+"' OR NCHARG = '"+b+"'"]):[];
  console.log(w,'|',m,b,'|',JSON.stringify(q),h.length?JSON.stringify(h):''); for(const x of q) if(x[1]=='Z04') seen.push([x[0],m,b,w]); } }
for (const [l,m,b,w] of seen){ const v=await rt('QAMV',['MERKNR','VERWMERKM','TOLERANZUN','TOLERANZOB'],["PRUEFLOS = '"+l+"'"]); const r=await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],["PRUEFLOS = '"+l+"'"]);
 console.log('LOT',l,m,b,w,v.filter(x=>/TH00|FDMT|STMT/.test(x[1])).map(x=>{const z=r.find(y=>y[0]==x[0]);return x[1]+' '+(+x[2])+'-'+(+x[3])+' val '+(z?+z[1]+' n'+z[2]:'-')}).join(' ; ')); }
process.exit(0);
