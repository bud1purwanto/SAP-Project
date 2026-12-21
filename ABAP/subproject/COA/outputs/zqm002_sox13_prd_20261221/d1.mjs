// Read-only PRD: DO 85461245 & 85463559
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ const r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
for (const v of ['0085461245','0085463559']) {
  await rt('LIKP',['VBELN','KUNNR','WADAT_IST','ERDAT'],[`VBELN = '${v}'`]);
  const l=await rt('LIPS',['POSNR','UECHA','MATNR','CHARG','LFIMG','WERKS'],[`VBELN = '${v}'`]);
  const bs=[...new Set(l.map(x=>x[3]).filter(Boolean))];
  for (const b of bs.slice(0,3)) { await rt('QALS',['PRUEFLOS','ART','MATNR','CHARG','WERK','PLNNR','PLNAL','AUFNR'],[`CHARG = '${b}'`]);
    await rt('MCH1',['MATNR','CHARG','LICHA','LIFNR'],[`CHARG = '${b}'`]);
    await rt('MSEG',['MBLNR','BWART','MATNR','AUFNR','WERKS','CHARG'],[`CHARG = '${b}' AND BWART = '101'`]); }
}
await rt('ZMAP_COA',['*'.replace('*','MATNR'),'MIC','KUNNR'],["MATNR IN ('SRG1SI','SRCBZX')"]).catch(e=>console.log(e));
process.exit(0);
