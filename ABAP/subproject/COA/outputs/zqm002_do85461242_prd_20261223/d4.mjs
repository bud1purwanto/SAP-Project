import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
for (const o of ['P21015491659','P21015491660','P21015491661','P21015491662','P21015491663']) { await rt('MSEG',['BWART','MATNR','CHARG','AUFNR'],["AUFNR = '"+o+"'","AND BWART IN ('101','261','102','262')"]); await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','AUFNR','ENSTEHDAT'],["AUFNR = '"+o+"'"]);}
await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','AUFNR','ENSTEHDAT'],["CHARG IN ('0034416608','0034416587','0034416628')"]);
process.exit(0);
