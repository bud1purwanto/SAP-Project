import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','EBELN','SMBLN'];
await rt('PLMK',['PLNNR','PLNKN','MERKNR','VERWMERKM','LOEKZ','ZAEHL'],["PLNNR = 'SPOX.13J'"]);
await rt('PLKO',['PLNNR','PLNAL','DATUV','ANDAT','AEDAT'],["PLNTY = 'Q' AND PLNNR = 'SPOX.13J'"]);
await rt('MCH1',['MATNR','CHARG','LICHA'],["CHARG = '0034244919'"]);
await rt('MSEG',F,["CHARG = '0034244919' AND BWART = '101'"]);
const inob=await rt('INOB',['CUOBJ','OBJEK'],["KLART = '023' AND OBTAB = 'MCH1' AND OBJEK = 'SRCCCX            9034212167'"]);
if(inob[0]) await rt('AUSP',['ATINN','ATWRT'],[`OBJEK = '${inob[0][0]}' AND KLART = '023'`]);
const i2=await rt('INOB',['CUOBJ','OBJEK'],["KLART = '023' AND OBTAB = 'MCH1' AND OBJEK = 'SRCBZX            9034168318'"]);
if(i2[0]) await rt('AUSP',['ATINN','ATWRT'],[`OBJEK = '${i2[0][0]}' AND KLART = '023'`]);
process.exit(0);
