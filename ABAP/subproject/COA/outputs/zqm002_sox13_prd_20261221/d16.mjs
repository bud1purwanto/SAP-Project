import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const atn=(await rt('CABN',['ATINN'],["ATNAM = 'ZZNOMORROLL'"]))[0][0];
for (const roll of ['6 AOC 126 017','6 AOC 116 210','6 AOC 126 014','Z3 SEK 116 009']) {
  const au=await rt('AUSP',['OBJEK'],[`ATINN = '${atn}' AND KLART = '023'`,`AND ATWRT = '${roll}'`]);
  for (const [o] of au) { const m=await rt('MCH1',['MATNR','CHARG','ERSDA'],[`CUOBJ_BM = '${o}'`]);
    for (const x of m) { const q=await rt('QALS',['PRUEFLOS','ART','PLNNR'],[`CHARG = '${x[1]}'`,"AND ART IN ('Z02','Z03')"]);
      for (const l of q) { const v=await rt('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${l[0]}'`]); const r=await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l[0]}'`]);
        const s=v.filter(y=>/TH00|TSMD|TSTD|ELMD|ELTD/.test(y[1])).map(y=>{const z=r.find(w=>w[0]===y[0]);return y[1]+'='+(z?(+z[1]).toFixed(2)+'(n'+z[2]+')':'-')}).join(' ');
        console.log('###',roll,x[0],x[1],l[0],l[2],s); } } }
}
await rt('LIPS',['MATNR','CHARG'],["VBELN = '0085463572'","AND CHARG <> ''"]);
process.exit(0);
