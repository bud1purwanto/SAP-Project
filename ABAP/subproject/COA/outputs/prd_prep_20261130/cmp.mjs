import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const rt=async(t,f,w,n=500)=>{try{const r=await read_table({table:t,fields:f,where:w,rowcount:n});return r.data||r.rows||[];}catch(e){return [{ERR:e.message.slice(0,80)}]}};
const objs=['ZQMI_COA','ZQMI_COA_TOP','ZQMI_COA_F01','ZQMI_COA_F02','ZQMI_COA_ALV','Z_PROG_INFO','ZMAP_COA_MIC','ZMAP_COA_BATCH','ZMAP_COA','ZMAP_COA_GRP_COL','ZMAP_COA_GRP_CST','ZLOG_COA','ZQM_COA_CUST_COL','ZMAP_TYPE','ZPROGINFO','ZBATCHISTORY','ZPALLETR','ZHMS','ZQMSAP','ZQM_GET_BATCH_SR','ZQM_COA_DYN_ROLL','ZQM_COA_DYN_HDR','ZQM_GET_BATCH_JR_BY_SR','ZQM_GET_BATCH_SR_BY_JR','Z_GET_PRODUCTION_DATE','ZBC_DOWNLOAD_TEMPLATE','ZQMF_COA','ZQMF_COA_BATCH','ZQMF_COA_EXPORT','ZQMF_COA_BATCH_POTRAIT','ZQMF_COA_BATCH_LANDSCAPE','ZQM001','ZQM002','ZQM003','ZQM004','ZQM005','ZEQM015','ZQMI_CERTIFICATE','ZQMI_PENDING_BARRIER','ZCOA_DIR'];
const chars=['ZZCODE','ZZALIAS','ZZTYPE','ZZTHICKNESS','ZZGRAMMAGE','ZZCORE','ZZSPLICE-1','ZZSPLICE-2','ZZSPLICE-3','ZZEXPIREDLIVE','ZZNOMORROLL','ZZWIDTH','ZZLENGTH','ZZPRODLINE'];
await serverManager.loadConfig(); const out={};
const put=(k,s,v)=>{out[k]=out[k]||{};out[k][s]=v;};
for(const sys of ['Development AIX','QA','Production AIX']){
 try{await serverManager.setActiveServer(sys);}catch(e){console.log('NOSYS',sys,e.message);continue;}
 for(const n of objs){
  const t=await rt('TADIR',['OBJECT','DEVCLASS'],[`OBJ_NAME = '${n}'`]);
  let v=t.map(x=>x.ERR?x.ERR:(x.OBJECT+'/'+x.DEVCLASS.trim())).join(' ');
  const fd=await rt('TFDIR',['PNAME','INCLUDE'],[`FUNCNAME = '${n}'`]);
  if(fd.length&&!fd[0].ERR){v+=' FUNC:'+fd[0].PNAME.trim();
    const inc=fd[0].PNAME.trim().replace(/^SAPL/,'L')+'U'+fd[0].INCLUDE.trim();
    const rs=await rt('REPOSRC',['UNAM','UDAT'],[`PROGNAME = '${inc}' AND R3STATE = 'A'`]); if(rs[0]&&!rs[0].ERR)v+=` src:${rs[0].UDAT}/${rs[0].UNAM.trim()}`;}
  if(t.some(x=>x.OBJECT==='PROG')){const rs=await rt('REPOSRC',['UNAM','UDAT'],[`PROGNAME = '${n}' AND R3STATE = 'A'`]); if(rs[0]&&!rs[0].ERR)v+=` src:${rs[0].UDAT}/${rs[0].UNAM.trim()}`;}
  if(t.some(x=>x.OBJECT==='TABL')){const d=await rt('DD02L',['TABCLASS','CONTFLAG','AS4DATE','AS4USER'],[`TABNAME = '${n}' AND AS4LOCAL = 'A'`]); if(d[0]&&!d[0].ERR)v+=` ${d[0].TABCLASS.trim()}/${d[0].CONTFLAG.trim()} dd:${d[0].AS4DATE}`;
    const f=await rt('DD03L',['FIELDNAME'],[`TABNAME = '${n}' AND AS4LOCAL = 'A'`],300); v+=` fld:${f.filter(x=>!x.ERR).length}`;}
  if(t.some(x=>x.OBJECT==='SSFO')){const d=await rt('STXFADM',['LASTDATE','LASTUSER'],[`FORMNAME = '${n}'`]); if(d[0]&&!d[0].ERR)v+=` sf:${d[0].LASTDATE}/${d[0].LASTUSER.trim()}`;}
  if(t.some(x=>x.OBJECT==='TRAN')){const d=await rt('TSTC',['PGMNA','DYPNO'],[`TCODE = '${n}'`]); if(d[0]&&!d[0].ERR)v+=` ->${d[0].PGMNA.trim()}`;}
  put(n,sys,v||'-');
 }
 const tp=await rt('TPARA',['PARAMID'],[`PARAMID = 'ZCOA_DIR'`]); put('PARAM ZCOA_DIR',sys,tp.length?'ada':'-');
 const tx=await rt('TTXID',['TDOBJECT','TDID'],[`TDOBJECT = 'VBBK' AND TDID = 'Z101'`]); put('TEXTID VBBK/Z101',sys,tx.length&&!tx[0].ERR?'ada':JSON.stringify(tx));
 for(const c of chars){const r=await rt('CABN',['ATNAM','ATFOR','ANZST'],[`ATNAM = '${c}'`]); put('CHAR '+c,sys,r.length&&!r[0].ERR?(r[0].ATFOR+' '+r[0].ANZST):'-');}
 for(const a of ['Z02','Z03','Z04']){const r=await rt('TQ30',['ART'],[`ART = '${a}'`]); put('INSPTYPE '+a,sys,r.length&&!r[0].ERR?'ada':'-');}
 for(const a of ['ZELF','ZDLF']){const r=await rt('TVLK',['LFART'],[`LFART = '${a}'`]); put('DLVTYPE '+a,sys,r.length&&!r[0].ERR?'ada':'-');}
 const mt=await rt('ZMAP_TYPE',['PROG','TYPE','VALUE'],[`PROG LIKE 'ZQMI_C%'`]); put('ZMAP_TYPE ZQMI_C*',sys,mt.map(x=>x.ERR||`${x.PROG.trim()}|${x.TYPE.trim()}|${x.VALUE.trim()}`).join('; ')||'-');
 const pi=await rt('ZPROGINFO',['PGMNA'],[`PGMNA LIKE 'ZQMI_C%'`]); put('ZPROGINFO ZQMI_C*',sys,[...new Set(pi.map(x=>x.ERR||x.PGMNA.trim()))].join(',')||'-');
 for(const tb of ['ZMAP_COA','ZMAP_COA_GRP_COL','ZMAP_COA_GRP_CST','ZLOG_COA','ZQM_COA_CUST_COL']){const r=await rt(tb,['MANDT'],[],100000); put('ROWS '+tb,sys,r[0]&&r[0].ERR?'n/a':r.length);}
 const ix=await rt('INDX',['SRTFD'],[`RELID = 'ZC' AND SRTFD LIKE 'COAEXP_%'`],1000); put('INDX ZC COAEXP_*',sys,ix[0]&&ix[0].ERR?ix[0].ERR:ix.length);
 const vr=await rt('VARID',['VARIANT','ENAME'],[`REPORT = 'ZQMI_COA'`]); put('VARIANT ZQMI_COA',sys,vr.map(x=>x.ERR||x.VARIANT.trim()).join(',')||'-');
}
for(const [k,v] of Object.entries(out)) console.log(k,'\t',v['Development AIX']??'-','\t',v['QA']??'-','\t',v['Production AIX']??'-');
writeFileSync('/tmp/claude-1000/-data-Projects-SAP-ABAP/0919a4ba-69e9-4d71-b1ad-85c362c9c117/scratchpad/prd/cmp.json',JSON.stringify(out,null,1));
process.exit(0);
