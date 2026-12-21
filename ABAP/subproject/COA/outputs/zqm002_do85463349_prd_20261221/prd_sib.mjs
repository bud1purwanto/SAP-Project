// Read-only PRD: sibling SR dari JR 0034280899 + lot Z04
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t,f,w){ const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
 if(r.error) console.log('ERR',t,JSON.stringify(r.error).slice(0,200)); return (r.result?.DATA||[]).map(x=>{const p=x.WA.split('|').map(s=>s.trim());const o={};f.forEach((k,i)=>o[k]=p[i]);return o;});}
const gi=await rt('MSEG',['MBLNR','ZEILE','BWART','AUFNR','CHARG','MENGE','SMBLN'],["CHARG = '0034280899' AND MATNR = 'JRATBI'"]);
console.log('JR movements', gi);
const ords=[...new Set(gi.filter(x=>x.BWART==='261').map(x=>x.AUFNR))];
for (const o of ords){ const ref=await rt('AFPO',['AUFNR','MATNR','MILL_OC_AUFNR_U'],[`AUFNR = '${o}'`]); console.log('order',o,ref);
  const refs=[o, ...ref.map(r=>r.MILL_OC_AUFNR_U).filter(Boolean)];
  for(const a of refs){ const gr=await rt('MSEG',['MBLNR','ZEILE','BWART','MATNR','CHARG','SMBLN'],[`AUFNR = '${a}' AND BWART = '101'`]); console.log(' GR on',a, gr.length);
   for(const g of gr){ const q=await rt('QALS',['PRUEFLOS','ART','MATNR','PLNNR','HERKUNFT'],[`CHARG = '${g.CHARG}'`]); console.log('  ',g.MBLNR,g.ZEILE,g.MATNR,g.CHARG, JSON.stringify(q)); } } }
process.exit(0);
