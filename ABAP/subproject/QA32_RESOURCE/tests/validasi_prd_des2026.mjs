/** Validasi logika rancangan terhadap data PRD (baca saja). */
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await HANDLERS.set_active_server({server_ref:'prod'});
const rd=async(table,fields,where,rowcount=0)=>{const r=await HANDLERS.read_table({table,fields,where,rowcount}); if(r.error) throw new Error(table+' '+r.error); return r.rows};
const inq=async(table,fields,col,vals,extra=[])=>{const u=[...new Set(vals.filter(Boolean))],out=[];for(let i=0;i<u.length;i+=40){const c=u.slice(i,i+40);out.push(...await rd(table,fields,[...c.map((v,j)=>(j?'OR ':'( ')+`${col} = '${v}'`+(j===c.length-1?' )':'')),...extra]))}return out};
const lots=await rd('QALS',['PRUEFLOS','CHARG','ART'],["ENSTEHDAT BETWEEN '20261201' AND '20261223' AND ART IN ('Z04','ZE04')"]);
const ms=await inq('MSEG',['MBLNR','MJAHR','ZEILE','CHARG','AUFNR','BWART','SMBLN','SJAHR','SMBLP'],'CHARG',lots.map(l=>l.CHARG),["AND BWART IN ('101','102','531','532')"]);
const rev=new Set(ms.filter(m=>m.SMBLN).map(m=>m.SMBLN+m.SJAHR+m.SMBLP));const g=new Map();
ms.filter(m=>['101','531'].includes(m.BWART)&&m.AUFNR&&!rev.has(m.MBLNR+m.MJAHR+m.ZEILE)).sort((a,b)=>b.BWART.localeCompare(a.BWART)).forEach(m=>g.set(m.CHARG,m));
const po=new Map((await inq('AFPO',['AUFNR','MILL_OC_AUFNR_U'],'MILL_OC_AUFNR_U',[...g.values()].filter(m=>m.BWART==='101').map(m=>m.AUFNR))).map(p=>[p.MILL_OC_AUFNR_U,p.AUFNR]));
const ru=new Map();(await inq('AFRU',['AUFNR','ARBID','ERSDA','ERZET'],'AUFNR',[...po.values()],["AND STOKZ = ' ' AND STZHL = '00000000'"])).sort((a,b)=>(a.ERSDA+a.ERZET).localeCompare(b.ERSDA+b.ERZET)).forEach(r=>ru.set(r.AUFNR,r.ARBID));
const n={};for(const l of lots){const m=g.get(l.CHARG);const k=!m?'tanpa GR':m.BWART==='531'?'531':ru.has(po.get(m.AUFNR))?'101 terisi':'101 kosong';n[k]=(n[k]||0)+1}
console.log('SR',lots.length,n);
const bad='100007330439';console.log('lot terdampak bug',lots.filter(l=>po.get(g.get(l.CHARG)?.AUFNR)===bad).map(l=>l.PRUEFLOS+'/'+l.CHARG));
for(const id of new Set([ru.get(bad),...(await rd('AFRU',['ARBID'],[`AUFNR = '${bad}'`],1)).map(r=>r.ARBID)])) console.log('ARBID',id,(await rd('CRHD',['ARBPL'],[`OBJTY = 'A' AND OBJID = '${id}'`]))[0]?.ARBPL);
console.log('usulan',ru.get(bad),'| satu baris tanpa filter',JSON.stringify(await rd('AFRU',['ARBID','RMZHL','STOKZ'],[`AUFNR = '${bad}'`],1)));process.exit(0)
