import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
async function rt(t, f, w, n=0){ let r; try { r = await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}}); } catch(e){ console.log('ERR',t,e.key); return []; }
  const d=(r.result?.DATA||[]).map(x=>x.WA); console.log(`\n== ${t} [${w.join(' ')}] ${d.length} ${r.error?JSON.stringify(r.error).slice(0,200):''}\n${f.join('|')}`); d.forEach(x=>console.log(x)); return d.map(x=>x.split('|').map(s=>s.trim())); }
const F=['MBLNR','MJAHR','ZEILE','BWART','MATNR','CHARG','WERKS','AUFNR','SMBLN'];
const J={'0034268962':['040001078109','100007254874'],'0034272238':['040001078127','100007254874'],'0034272266':['040001078143','100007254874'],'0034272298':['040001078162','100007254874'],'0034272328':['040001078181','100007254874'],'0033629061':['040001062826','100007120256'],'0034272352':['040001078198','100007254874'],'0034272379':['040001078217','100007254874'],'0034272400':['040001078231','100007254874'],'0034276135':['040001078282','100007254874'],'0034278926':['040001078304','100007254874'],'0034278953':['040001078321','100007254874']};
const lots=Object.values(J).map(x=>`'${x[0]}'`).join(',');
const pg=await rt('QAMV',['PRUEFLOS','VERWMERKM'],[`PRUEFLOS IN (${lots})`,"AND VERWMERKM LIKE 'PG1S%'"]);
console.log('### PG1S* di 12 lot JR conv:',pg.length);
const want=['TH00','TSMD','TSTD','ELMD','ELTD','SHMD','SHTD','G400'];
for (const [jr,[lot,ord]] of Object.entries(J)) {
  const g=await rt('MSEG',F,[`CHARG = '${jr}' AND BWART = '101'`]);
  const bk=(await rt('MKPF',['BKTXT'],[`MBLNR = '${g[0][0]}' AND MJAHR = '${g[0][1]}'`]))[0][0];
  const c=await rt('MSEG',F,[`AUFNR = '${ord}' AND BWART = '261'`]);
  let comp=null;
  const cs=c.filter(x=>x[5]&&/^(SR|JR)/.test(x[4])).sort((a,b)=>b[0].localeCompare(a[0])||b[2].localeCompare(a[2]));
  for (const x of cs){ const m=(await rt('MKPF',['BKTXT'],[`MBLNR = '${x[0]}' AND MJAHR = '${x[1]}'`]))[0]?.[0]; if(m===bk){comp=x;break;} }
  if(!comp){console.log('### JR',jr,'no comp');continue;}
  // SRCCCX 9* -> GR101 order -> 261 SRCCCO -> LICHA TTA SR -> order -> JR TTA lot
  const g2=await rt('MSEG',F,[`CHARG = '${comp[5]}' AND BWART = '101'`]);
  let tta=null;
  const c2=await rt('MSEG',F,[`AUFNR = '${g2[0]?.[7]}' AND BWART = '261'`]);
  const src=c2[0]?c2[0][5]:comp[5];
  tta=(await rt('MCH1',['LICHA'],[`CHARG = '${src}'`]))[0]?.[0];
  const g3=await rt('MSEG',F,[`CHARG = '${tta}' AND BWART = '101'`]);
  const a3=(await rt('AFPO',['AUFNR'],[`MILL_OC_AUFNR_U = '${g3[0]?.[7]}'`]))[0]?.[0];
  const c3=await rt('MSEG',F,[`AUFNR = '${a3}' AND BWART = '261'`]);
  const jt=c3.find(x=>x[4].startsWith('JR'));
  const tl=jt?(await rt('QALS',['PRUEFLOS','MATNR'],[`CHARG = '${jt[5]}'`]))[0]:null;
  let res='';
  if(tl){ const v=await rt('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${tl[0]}'`]); const r=await rt('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${tl[0]}'`]);
    res=want.map(w=>{const m=v.find(x=>x[1].endsWith(w)&&x[1].length===8); const q=m&&r.find(y=>y[0]===m[0]); return `${w}=${q?(+q[1]).toFixed(2)+'(n'+q[2]+')':'-'}`;}).join(' '); }
  console.log('### JR',jr,'lot',lot,'| SRbase',comp[4],comp[5],'| TTA',tta,'| JR TTA',jt?.[4],jt?.[5],'lot',tl?.[0],'|',res);
}
process.exit(0);
