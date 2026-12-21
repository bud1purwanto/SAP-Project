import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const atn=(await rt('CABN',['ATINN'],["ATNAM = 'ZZNOMORROLL'"]))[0][0];
const rolls=[]; for(let i=1;i<=23;i++) rolls.push('Z3 SEK 116 '+String(i).padStart(3,'0')); for(let i=320;i<=345;i++) rolls.push('Z3 SEK 096 '+i);
for (const roll of rolls) {
  const au=await rt('AUSP',['OBJEK'],[`ATINN = '${atn}' AND KLART = '023'`,`AND ATWRT = '${roll}'`]);
  let line=[];
  for (const [o] of au) { const m=await rt('MCH1',['MATNR','CHARG'],[`CUOBJ_BM = '${o}'`]);
    for (const x of m) { if(!x[0].startsWith('JR')) continue; const q=await rt('QALS',['PRUEFLOS'],[`CHARG = '${x[1]}'`,"AND ART IN ('Z02','Z03')"]);
      if(!q.length){line.push(`${x[1]} nolot`);continue;}
      for (const [l] of q) { const v=await rt('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${l}'`,"AND VERWMERKM IN ('PSEKTSMD','PSEKTH00')"]); const r=await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l}'`]);
        const g=c=>{const y=v.find(k=>k[1]===c); const z=y&&r.find(w=>w[0]===y[0]); return z?(+z[2]>0?(+z[1]).toFixed(2):'kosong'):'-';};
        line.push(`${x[1]} ${l} TH=${g('PSEKTH00')} TSMD=${g('PSEKTSMD')}`);} } }
  console.log('###',roll,'|',line.join(' ; ')||'tidak ada batch');
}
process.exit(0);
