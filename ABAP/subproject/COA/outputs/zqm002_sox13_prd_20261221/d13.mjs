import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','SMBLN'];
const q=s=>s;
const lots={};
for (const b of ['9034168318','9034168339','9034130884','9034130886','9034168408','9034168386']) {
  const g=await rt('MSEG',F,[`CHARG = '${b}' AND BWART = '101'`]);
  const c=await rt('MSEG',F,[`AUFNR = '${g[0][6]}' AND BWART = '261'`]);
  const lic=await rt('MCH1',['MATNR','CHARG','LICHA'],[`CHARG = '${c[0][4]}'`]);
  const tb=lic[0][2];
  const g2=await rt('MSEG',F,[`CHARG = '${tb}' AND BWART = '101'`]);
  const a=await rt('AFPO',['AUFNR','MATNR','MILL_OC_AUFNR_U'],[`MILL_OC_AUFNR_U = '${g2[0][6]}'`]);
  const jc=await rt('MSEG',F,[`AUFNR = '${a[0][0]}' AND BWART = '261'`]);
  const jl=await rt('QALS',['PRUEFLOS','MATNR','CHARG'],[`CHARG = '${jc[0][4]}'`]);
  console.log('### CHAIN',b,'<-',c[0][4],'<- TTA',tb,'<- JR',jc[0][4],'lot',jl[0]?.[0]);
  if (jl[0]) lots[jl[0][0]]=1;
}
for (const l of Object.keys(lots)) { await rt('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${l}'`]); await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l}'`]); }
process.exit(0);
