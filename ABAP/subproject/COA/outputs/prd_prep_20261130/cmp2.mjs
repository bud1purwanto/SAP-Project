import { writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table, call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const rt=async(t,f,w,n=500)=>{try{const r=await read_table({table:t,fields:f,where:w,rowcount:n});return r.data||r.rows||[];}catch(e){return [{ERR:e.message.slice(0,120)}]}};
await serverManager.loadConfig();
const fms=['ZQM_GET_BATCH_JR_BY_SR','ZQM_GET_BATCH_SR_BY_JR','Z_GET_PRODUCTION_DATE','ZBC_DOWNLOAD_TEMPLATE'];
for(const sys of ['Development AIX','QA','Production AIX']){
 await serverManager.setActiveServer(sys); console.log('##',sys);
 for(const fm of fms){const fd=await rt('TFDIR',['PNAME','INCLUDE'],[`FUNCNAME = '${fm}'`]);
  const inc=fd[0].PNAME.trim().replace(/^SAPL/,'L')+'U'+fd[0].INCLUDE.trim();
  try{const r=await call_function({function_name:'RPY_PROGRAM_READ',parameters:{PROGRAM_NAME:inc,WITH_LOWERCASE:'X'}});
   const l=(r.result?.SOURCE_EXTENDED||r.result?.SOURCE||[]).map(x=>typeof x==='string'?x:x.LINE);
   writeFileSync(`${'/tmp/claude-1000/-data-Projects-SAP-ABAP/0919a4ba-69e9-4d71-b1ad-85c362c9c117/scratchpad/prd/'}FM_${fm}_${sys.split(' ')[0]}.abap`,l.join('\n'));
   console.log('FM',fm,inc,l.length,createHash('md5').update(l.map(s=>s.trimEnd()).join('\n')).digest('hex').slice(0,8));}catch(e){console.log('FM',fm,'ERR',e.message)}
  const fu=await rt('FUPARAREF',['PARAMETER','PARAMTYPE','STRUCTURE'],[`FUNCNAME = '${fm}'`]); console.log('  params',fu.map(x=>x.ERR||`${x.PARAMTYPE}:${x.PARAMETER.trim()}:${x.STRUCTURE.trim()}`).join(' '));}
 for(const tb of ['ZQMSAP','ZQM_GET_BATCH_SR','ZMAP_TYPE','ZPALLETR','ZHMS','ZBATCHISTORY']){const f=await rt('DD03L',['FIELDNAME','ROLLNAME','LENG'],[`TABNAME = '${tb}' AND AS4LOCAL = 'A'`],300);
  console.log('DD',tb,createHash('md5').update(f.map(x=>x.FIELDNAME+x.ROLLNAME+x.LENG).sort().join('|')).digest('hex').slice(0,8),f.length);}
 for(const tb of ['ZMAP_COA','ZLOG_COA']){const r=await rt(tb,['MANDT'],[],5);console.log('probe',tb,JSON.stringify(r).slice(0,150));}
 const pi=await rt('ZPROGINFO',['PGMNA'],[`PGMNA = 'ZQMI_CERTIFICATE'`]);console.log('ZPROGINFO ZQMI_CERTIFICATE',pi.length);
 const t=await rt('TSTC',['TCODE','PGMNA'],[`PGMNA = 'ZMAP_COA' OR PGMNA = 'ZQMI_COA' OR TCODE = 'ZQM001'`]);console.log('TSTC',t.map(x=>x.TCODE+'>'+x.PGMNA).join(', '));
 const st=await rt('RSMPTEXTS',['PROGNAME','OBJ_TYPE','OBJ_CODE'],[`PROGNAME = 'ZQMI_COA'`],5);console.log('GUI status ZQMI_COA',st.length);
 const dy=await rt('D020S',['PROG','DNUM'],[`PROG = 'ZQMI_COA'`]);console.log('dynpro ZQMI_COA',dy.map(x=>x.DNUM).join(','));
 const dy2=await rt('D020S',['PROG','DNUM'],[`PROG = 'ZMAP_COA_MIC' OR PROG = 'ZMAP_COA_BATCH'`]);console.log('dynpro ZMAP',dy2.map(x=>x.PROG.trim()+':'+x.DNUM).join(','));
 if(sys==='Development AIX'){
  const e=await rt('E071',['TRKORR','OBJECT','OBJ_NAME'],[`OBJ_NAME LIKE 'ZQM%COA%' OR OBJ_NAME LIKE 'ZMAP_COA%' OR OBJ_NAME LIKE 'ZLOG_COA%' OR OBJ_NAME LIKE 'ZQMF_COA%'`],3000);
  const trs=[...new Set(e.map(x=>x.TRKORR))];const hd={};
  for(const k of trs){const h=await rt('E070',['TRKORR','TRFUNCTION','TRSTATUS','TARSYSTEM','AS4USER','AS4DATE','STRKORR'],[`TRKORR = '${k}'`]);const tx=await rt('E07T',['AS4TEXT'],[`TRKORR = '${k}'`]);hd[k]=(h[0]||{});hd[k].T=(tx[0]||{}).AS4TEXT;}
  for(const k of trs.filter(k=>(hd[k].AS4DATE||'')>='20261001')) console.log('TR',k,hd[k].TRFUNCTION,hd[k].TRSTATUS,hd[k].TARSYSTEM,hd[k].AS4USER,hd[k].AS4DATE,hd[k].STRKORR,(hd[k].T||'').trim(),'|',e.filter(x=>x.TRKORR===k).map(x=>x.OBJECT+':'+x.OBJ_NAME.trim()).join(' '));
  const e2=await rt('E071',['TRKORR','PGMID','OBJECT','OBJ_NAME'],[`TRKORR = 'TRDK924627' OR TRKORR = 'TRDK924626'`],500);console.log('TRDK924627 objs',e2.map(x=>x.TRKORR.slice(-3)+':'+x.PGMID+'/'+x.OBJECT+':'+x.OBJ_NAME.trim()).join(' '));
 }
}
process.exit(0);
