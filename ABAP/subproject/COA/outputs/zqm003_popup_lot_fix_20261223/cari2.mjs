// Read-only sandbox: cari data untuk kasus BLOCKED
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); const t=await serverManager.setActiveServer('sandbox-new'); if(t.server?.name!=='Sandbox New Company') throw Error('target');
const q=async(tb,f,w,n=0)=>{try{const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:tb,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});return (r.result?.DATA||[]).map(x=>x.WA.split('|').map(s=>s.trim()));}catch(e){return [['ERR',e.key||e.message]]}};
const log=(a,b)=>{console.log('\n## '+a+' '+b.length); b.slice(0,40).forEach(x=>console.log(x.join('|')));};
log('ZLOG_COA (override)',await q('ZLOG_COA',[],[],60));
log('ZLOG_PRT_COA',await q('ZLOG_PRT_COA',['VBELN','PRT_SEQ'],[],40));
const z=await q('ZMAP_COA',['MATNR'],["DELETION <> 'X'"]); const m=[...new Set(z.map(x=>x[0]))]; log('material mapping',[[m.join(' ')]]);
const out={}; for(const x of m){const d=await q('LIPS',['VBELN','CHARG','LFIMG','WERKS'],[`MATNR = '${x}' AND CHARG <> ' ' AND LFIMG > 0`],400); for(const r of d){(out[r[0]]??=new Set()).add(x);}}
const l=Object.entries(out).map(([k,v])=>[k,[...v].join(',')]); log('DO bermapping',[[l.length]]); console.log(l.map(x=>x.join(':')).join(' '));
process.exit(0);
