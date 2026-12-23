// Read-only sandbox: QALS/QAMV/QAMR/QASE untuk semua lot yang tampil di popup
import fs from 'fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); const t=await serverManager.setActiveServer('sandbox-new'); if(t.server?.name!=='Sandbox New Company') throw Error('target');
const q=async(tb,f,lots,ex='')=>{const o=[];for(let i=0;i<lots.length;i+=20){const c=lots.slice(i,i+20);const w=c.map((l,j)=>(j?'OR ':'( ')+`PRUEFLOS = '${l}'`+(j===c.length-1?' )':''));if(ex)w.push(ex);
 const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:tb,DELIMITER:'|',ROWCOUNT:0,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});o.push(...(r.result?.DATA||[]).map(x=>x.WA.split('|').map(s=>s.trim())));}return o;};
const lots=fs.readFileSync('lots_z3.txt','utf8').split('\n').filter(Boolean);
const d={QALS:await q('QALS',['PRUEFLOS','ART','MATNR','CHARG'],lots),QAMV:await q('QAMV',['PRUEFLOS','VORGLFNR','MERKNR','VERWMERKM'],lots),QAMR:await q('QAMR',['PRUEFLOS','VORGLFNR','MERKNR','MITTELWERT','ANZWERTG','CODE1'],lots),QASE:await q('QASE',['PRUEFLOS','MERKNR','DETAILERG','ATTRIBUT','MESSWERT'],lots)};
fs.writeFileSync('sumber_z3.json',JSON.stringify(d)); console.log(lots.length,Object.entries(d).map(([k,v])=>k+' '+v.length).join(', ')); process.exit(0);
