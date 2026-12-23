import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('QA');
const rd=async(t,f,w,n=0)=>{const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(FIELDNAME=>({FIELDNAME})),OPTIONS:w.map(TEXT=>({TEXT}))}});return (r.result?.DATA||[]).map(x=>x.WA.split('|').map(s=>s.trim()))};
const [q]=await rd('QALS',['PRUEFLOS','MATNR','CHARG','ART','WERK'],["PRUEFLOS = '040000140744'"]); console.log('lot asal',q);
const lots=await rd('QALS',['PRUEFLOS','CHARG','ART','ENSTEHDAT'],[`MATNR = '${q[1]}' AND WERK = '${q[4]}'`,`AND ART = '${q[3]}'`]);
lots.sort((a,b)=>b[1].localeCompare(a[1]));
const i=lots.findIndex(l=>l[0]===q[0]); console.log('jumlah lot',lots.length,'posisi',i);
for(const l of lots.slice(Math.max(0,i-1),i+12)){
 const v=await rd('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${l[0]}'`,"AND VERWMERKM LIKE 'PAH8%'"]);
 const r=await rd('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l[0]}'`]);
 console.log(l.join(' '),v.filter(x=>/TS|EL/.test(x[1])).map(x=>{const y=r.find(z=>z[0]===x[0]);return x[1]+'='+(y&&+y[2]>0?+y[1]:'-')}).join(' '));}
process.exit(0);
