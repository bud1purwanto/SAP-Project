// Read-only PRD: hasil MIC non-barrier per lot DO 85463721 + sibling
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); const t = await serverManager.setActiveServer('Production AIX');
if (t.server?.name !== 'Production AIX') throw Error('target');
const q = async (tb, f, w, n=300) => { const r = await call_function({ function_name:'RFC_READ_TABLE', parameters:{QUERY_TABLE:tb,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
 if(r.error) console.log('ERR',tb,r.error); return (r.result?.DATA||[]).map(x=>x.WA.split('|').map(s=>s.trim()));};
try {
 console.log('ZMAP'); (await q('ZMAP_COA',['MIC','KUNNR','MAPPING','DELETION'],["MATNR = 'SREWBI'"])).forEach(x=>console.log(x.join('|')));
 const lots=await q('QALS',['PRUEFLOS','CHARG'],["CHARG BETWEEN '0034541830' AND '0034541862'","AND ART = 'Z04'"]);
 for (const l of lots){
  const c=await q('MCH1',['CUOBJ_BM'],[`CHARG = '${l[1]}'`]);
  const r=c[0]?.[0]?(await q('AUSP',['ATWRT'],[`OBJEK = '${c[0][0]}' AND KLART = '023'`,"AND ATWRT LIKE '% EWB %'"])).map(x=>x[0]).join(';'):'';
  const v=Object.fromEntries((await q('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${l[0]}'`])));
  const m=await q('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l[0]}'`]);
  console.log(l.join('|'),'|',r,'|',m.filter(x=>v[x[0]]&&+x[2]>0).map(x=>v[x[0]]+'='+(+x[1]).toFixed(4)).join(' '));
 }
} finally { await serverManager.setActiveServer('sandbox-new'); }
process.exit(0);
