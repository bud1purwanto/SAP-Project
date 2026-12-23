import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA);  return d.map(x=>x.split('|').map(s=>s.trim())); }
const ord={'...531 (218)':['P21015491669','P21015491670','P21015491671','P21015491672','P21015491673'],'...530 (217)':['P21015491674','P21015491680'],'...529 (216)':['P21015491675','P21015491676','P21015491681','P21015491682']};
for (const k in ord) for (const o of ord[k]) { const bs=await rt('MSEG',['CHARG','MATNR','BWART'],["AUFNR = '"+o+"'","AND BWART IN ('101','102')"]);
 console.log(k,o,bs.map(x=>x[1]+' '+x[0]+' '+x[2]).join(', '));
 for (const [b,m] of bs) for (const [l,a,qm,d,p] of await rt('QALS',['PRUEFLOS','ART','MATNR','ENSTEHDAT','PLNNR'],["CHARG = '"+b+"'"])) {
  const v=await rt('QAMV',['MERKNR','VERWMERKM','TOLERANZUN','TOLERANZOB'],["PRUEFLOS = '"+l+"'"]); const r=await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],["PRUEFLOS = '"+l+"'"]);
  console.log('   LOT',l,a,qm,b,d,p,v.filter(x=>/TH00|FDMT|STMT|STNM/.test(x[1])).map(x=>{const z=r.find(y=>y[0]==x[0]);return x[1]+' '+(+x[2])+'-'+(+x[3])+' val '+(z?+z[1]+' n'+z[2]:'-')}).join(' ; ')); } }
process.exit(0);
