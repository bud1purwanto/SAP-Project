import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const k=await rt('LIKP',['VBELN','KUNNR'],["VBELN = '0085463572'"]);
await rt('ZMAP_COA',['MATNR','MIC','KUNNR','MAPPING','LOWER_LIMIT','UPPER_LIMIT','SEQ_NO'],["MATNR IN ('SRAOCI','SRAFAI')","AND MIC LIKE '%TH00%'"]);
const z=await rt('QALS',['PRUEFLOS','CHARG','PLNNR','ENSTEHDAT'],["PRUEFLOS = '050001575909'"]);
await rt('QAMV',['MERKNR','VERWMERKM','KURZTEXT'],["PRUEFLOS = '050001575909'"]);
await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],["PRUEFLOS = '050001575909'"]);
process.exit(0);
