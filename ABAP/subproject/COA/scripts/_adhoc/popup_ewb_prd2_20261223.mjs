// Read-only PRD: hasil barrier (QASE/QAMR) lot DO 85463721 + lot tetangga
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); const t = await serverManager.setActiveServer('Production AIX');
if (t.server?.name !== 'Production AIX') throw Error('target');
const q = async (tb, f, w, n=300) => { const r = await call_function({ function_name:'RFC_READ_TABLE', parameters:{QUERY_TABLE:tb,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
 if(r.error) console.log('ERR',tb,r.error); return (r.result?.DATA||[]).map(x=>x.WA.split('|').map(s=>s.trim()));};
try {
 console.log('ZMAP', JSON.stringify(await q('ZMAP_COA',['MATNR','MIC','KUNNR','MAPPING','DELETION'],["MATNR = 'SREWBI' AND MIC = 'SEWBMVTR'"])));
 console.log('LIKP', JSON.stringify(await q('LIKP',['VBELN','KUNAG','KUNNR','ERDAT'],["VBELN = '0085463721'"])));
 const lots=await q('QALS',['PRUEFLOS','CHARG','ENSTEHDAT'],["PRUEFLOS BETWEEN '050001581640' AND '050001581800'","AND MATNR = 'SREWBI' AND ART = 'Z04'"]);
 console.log('n lot',lots.length);
 const nom=(await q('CABN',['ATINN','ATNAM'],["ATNAM = 'NOMSR'"])); const atn=nom[0]?.[0]; console.log('CABN',JSON.stringify(nom));
 for (const l of lots){
  const m=await q('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l[0]}' AND MERKNR IN ('0080','0090')`]);
  const s=await q('QASE',['MERKNR','PROBENR','DETAILERG','ATTRIBUT','MESSWERT'],[`PRUEFLOS = '${l[0]}' AND MERKNR IN ('0080','0090')`]);
  const c=await q('MCH1',['CUOBJ_BM'],[`CHARG = '${l[1]}'`]); let r='';
  if(c[0]?.[0]) r=(await q('AUSP',['ATINN','ATWRT'],[`OBJEK = '${c[0][0]}' AND KLART = '023'`,"AND ATWRT LIKE '%EWB %'"])).map(x=>x[1]).join(' ; ');
  console.log(l.join('|'),'|',r,'| QAMR',m.map(x=>x.join('/')).join(' '),'| QASE',s.map(x=>x.join('/')).join(' '));
 }
} finally { await serverManager.setActiveServer('sandbox-new'); }
process.exit(0);
