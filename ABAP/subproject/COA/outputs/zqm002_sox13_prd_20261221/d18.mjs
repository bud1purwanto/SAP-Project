import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const atn=(await rt('CABN',['ATINN'],["ATNAM = 'ZZNOMORROLL'"]))[0][0];
await rt('ZMAP_COA',['MATNR','MIC','KUNNR','MAPPING','SEQ_NO'],["MATNR IN ('SRAOCI','SRAFAI')","AND MIC LIKE '%TSMD%'"]);
await rt('LIKP',['KUNNR'],["VBELN = '0085463572'"]);
const l=await rt('LIPS',['POSNR','MATNR','CHARG'],["VBELN = '0085463572'","AND CHARG <> ''"]);
for (const [p,m,b] of l) {
  const i=await rt('INOB',['CUOBJ'],["KLART = '023'","AND OBTAB = 'MCH1'",`AND OBJEK LIKE '${m}%${b}'`]);
  const a=i[0]?await rt('AUSP',['ATINN','ATWRT'],[`OBJEK = '${i[0][0]}'`,"AND KLART = '023'"]):[];
  const roll=a.find(x=>x[0]===atn)?.[1]; const alias=a.filter(x=>/MF-?20/.test(x[1])).map(x=>x[0]+'='+x[1]).join(',');
  const z4=await rt('QALS',['PRUEFLOS','PLNNR'],[`CHARG = '${b}'`,"AND ART = 'Z04'"]);
  console.log('###ROLL',b,roll,'alias',alias,'Z04',z4.map(x=>x.join('/')).join(','));
}
process.exit(0);
