import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
for (const l of ['050001576167','050001577566']) {
 const q=await rt('QALS',['PRUEFLOS','MATNR','CHARG','WERK','PLNNR','ENSTEHDAT','AUFNR'],["PRUEFLOS = '"+l+"'"]);
 await rt('QAMV',['MERKNR','VERWMERKM','TOLERANZUN','TOLERANZOB'],["PRUEFLOS = '"+l+"'"]);
 await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],["PRUEFLOS = '"+l+"'","AND MERKNR <= '0090'"]);
 const b=q[0][2]; const i=await rt('INOB',['CUOBJ','OBJEK'],["KLART = '023'","AND OBTAB = 'MCH1'","AND OBJEK LIKE 'SRAO4I%"+b+"'"]);
 if(i[0]) await rt('AUSP',['ATINN','ATWRT'],["OBJEK = '"+i[0][0]+"'","AND KLART = '023'","AND ATINN IN ('0000000833','0000000844')"]);
 await rt('MSEG',['MBLNR','BWART','MATNR','CHARG','AUFNR'],["CHARG = '"+b+"'","AND BWART IN ('101','309')"]);
}
// JR pemakaian & order slitting per mother roll
for (const j of ['0034414529','0034414530','0034414531']) await rt('MSEG',['MBLNR','BWART','MATNR','CHARG','AUFNR','MENGE'],["CHARG = '"+j+"'","AND BWART IN ('101','261','262')"]);
for (const b of ['0034416626','0034416628','0034416638','0034416614','0034416606','0034416593']) await rt('MSEG',['BWART','CHARG','AUFNR'],["CHARG = '"+b+"'","AND BWART = '101'"]);
await rt('AFPO',['AUFNR','MILL_OC_AUFNR_U','MATNR'],["MILL_OC_AUFNR_U LIKE 'P210154916%'"]);
process.exit(0);
