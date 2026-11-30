import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const rt=async(t,f,w,n=500)=>{try{const r=await read_table({table:t,fields:f,where:w,rowcount:n});return r.data||r.rows||[];}catch(e){return [{ERR:e.message.slice(0,120)}]}};
await serverManager.loadConfig();
await serverManager.setActiveServer('Development AIX');
const m=await rt('ZMAP_COA',['MATNR','MIC','KUNNR','DELETION'],[],10000);
const u=(a)=>[...new Set(a)];
console.log('ZMAP_COA rows',m.length,'del',m.filter(x=>x.DELETION.trim()).length,'MATNR',u(m.map(x=>x.MATNR)).length,'MIC',u(m.map(x=>x.MIC)).length,'KUNNR',u(m.map(x=>x.KUNNR.trim())).length,'KUNNR blank',m.filter(x=>!x.KUNNR.trim()).length);
console.log('KUNNR list',u(m.map(x=>x.KUNNR.trim())).join(','));
const c=await rt('ZMAP_COA_GRP_CST',['KUNNR','COA_GRP'],[],1000);console.log('GRP_CST groups',JSON.stringify(Object.entries(c.reduce((a,x)=>{a[x.COA_GRP.trim()]=(a[x.COA_GRP.trim()]||0)+1;return a},{}))));
const g=await rt('ZMAP_COA_GRP_COL',['COA_GRP','FIELD_NAME'],[],1000);console.log('GRP_COL groups',JSON.stringify(Object.entries(g.reduce((a,x)=>{a[x.COA_GRP.trim()]=(a[x.COA_GRP.trim()]||0)+1;return a},{}))));
const vc=await rt('VARID',['VARIANT','ENAME','AEDAT'],[`REPORT = 'ZQMI_COA'`]);console.log('VARID',JSON.stringify(vc));
await serverManager.setActiveServer('Production AIX');
const e=await rt('E071',['TRKORR','OBJECT'],[`OBJ_NAME = 'ZQMF_COA'`],200);
for(const k of [...new Set(e.map(x=>x.TRKORR))]){const h=await rt('E070',['AS4DATE','AS4USER','TRFUNCTION'],[`TRKORR = '${k}'`]);const t=await rt('E07T',['AS4TEXT'],[`TRKORR = '${k}'`]);console.log('PRD hist ZQMF_COA',k,JSON.stringify(h[0]),(t[0]||{}).AS4TEXT);}
const ad=await rt('STXFADM',['FORMNAME','FIRSTDATE','LASTDATE','LASTUSER','DEVCLASS'],[`FORMNAME = 'ZQMF_COA'`]);console.log('PRD STXFADM',JSON.stringify(ad));
for(const tc of ['ZQM002','ZQM005']){const a=await rt('AGR_TCODES',['AGR_NAME'],[`LOW = '${tc}'`],200);console.log('PRD roles',tc,a.length,u(a.map(x=>x.AGR_NAME.trim())).slice(0,15).join(','));}
const p=await rt('TSP03D',['PADEST','PATYPE'],[`PADEST = 'LOCL'`]);console.log('PRD LOCL',JSON.stringify(p));
await serverManager.setActiveServer('Development AIX');
const ad2=await rt('STXFADM',['FORMNAME','FIRSTDATE','LASTDATE','LASTUSER'],[`FORMNAME = 'ZQMF_COA'`]);console.log('DEV STXFADM',JSON.stringify(ad2));
process.exit(0);
