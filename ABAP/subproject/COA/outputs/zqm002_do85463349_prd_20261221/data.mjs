// Read-only PRD: data DO 85463349
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const lips = await rt('LIPS',['POSNR','UECHA','MATNR','CHARG','LFIMG','WERKS'],["VBELN = '0085463349'"]);
await rt('DD03L',['FIELDNAME','POSITION'],["TABNAME = 'ZMAP_COA' AND AS4LOCAL = 'A'"]);
const batches=[...new Set(lips.map(x=>x[3]).filter(Boolean))];
console.log('batches',batches.length);
for (const b of batches.slice(0,5)) await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR','PLNAL','ENSTEHDAT'],[`CHARG = '${b}'`]);
await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR','PLNAL','ENSTEHDAT'],["PRUEFLOS = '040001078434'"]);
await rt('QAMV',['MERKNR','VERWMERKM','KURZTEXT','TOLERANZUN','TOLERANZOB'],["PRUEFLOS = '040001078434'"]);
await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],["PRUEFLOS = '040001078434'"]);
await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR','ENSTEHDAT'],["CHARG = '0034280899'"]);
await rt('AUSP',['ATINN','ATWRT'],["OBJEK = 'SRAPHI' AND KLART = '001'"]);
process.exit(0);
