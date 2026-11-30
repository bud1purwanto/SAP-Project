import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const rt=async(t,f,w,n=500)=>{try{const r=await read_table({table:t,fields:f,where:w,rowcount:n});return r.data||r.rows||[];}catch(e){return [{ERR:e.message.slice(0,120)}]}};
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
for(const tb of ['ZMAP_COA','ZLOG_COA','ZMAP_COA_GRP_COL','ZMAP_COA_GRP_CST']){const f=await rt('DD03L',['FIELDNAME','KEYFLAG','ROLLNAME','DATATYPE','LENG','POSITION'],[`TABNAME = '${tb}' AND AS4LOCAL = 'A'`],100);
 f.sort((a,b)=>a.POSITION-b.POSITION); console.log('DD',tb,f.map(x=>(x.KEYFLAG==='X'?'*':'')+x.FIELDNAME.trim()+':'+x.DATATYPE+x.LENG*1).join(' '));
 const tg=await rt('DD09L',['TABART','TABKAT','BUFALLOW'],[`TABNAME = '${tb}' AND AS4LOCAL = 'A'`]);console.log('  tech',JSON.stringify(tg[0]));
 const kf=f.filter(x=>x.KEYFLAG==='X'&&x.FIELDNAME.trim()!=='MANDT').map(x=>x.FIELDNAME.trim());
 const r=await rt(tb,[kf[0]],[],100000); console.log('  rows',r[0]&&r[0].ERR?r[0].ERR:r.length);}
for(const n of ['ZQM_COA_DYN_ROLL','ZQM_COA_DYN_HDR','ZQMF_COA_BATCH','ZMAP_GLOBAL','ZQMI_COA_TOP','ZQMI_COA_F01']){const e=await rt('E071',['TRKORR','OBJECT'],[`OBJ_NAME = '${n}'`],200);
 const ks=[...new Set(e.map(x=>x.TRKORR))]; const o=[];for(const k of ks){const h=await rt('E070',['TRSTATUS','AS4DATE','STRKORR','TARSYSTEM'],[`TRKORR = '${k}'`]);const h0=h[0]||{};if((h0.AS4DATE||'')>='20261101')o.push(`${k}(${h0.TRSTATUS},${h0.AS4DATE},${(h0.STRKORR||'').trim()||h0.TARSYSTEM})`);}
 console.log('E071',n,o.join(' ')||'(tidak ada TR >= Nov 2026)');}
const h=await rt('E070',['TRKORR','TRSTATUS','TARSYSTEM','AS4DATE'],[`TRKORR = 'TRDK924626'`]);console.log('TRDK924626',JSON.stringify(h));
const z=await rt('TADIR',['OBJECT','OBJ_NAME','DEVCLASS'],[`OBJ_NAME = 'ZMAP_GLOBAL'`]);console.log('ZMAP_GLOBAL',JSON.stringify(z));
const w=await rt('WBCROSSI',['NAME','INCLUDE','MASTER'],[`NAME = 'ZMAP_GLOBAL'`],50);console.log('used by',w.map(x=>x.MASTER.trim()).join(','));
process.exit(0);
