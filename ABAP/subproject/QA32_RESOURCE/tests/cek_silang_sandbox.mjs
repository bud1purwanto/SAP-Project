/** Hitung ulang logika di luar ABAP untuk sandbox-new, dibandingkan dengan uji_draf_sandbox.mjs (baca saja). */
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await HANDLERS.set_active_server({server_ref:'sandbox-new'});
const s=await HANDLERS.get_system_info({}); if(!/Sandbox New/.test(s.active_server)) throw new Error('salah server');
const rd=async(table,fields,where)=>{const r=await HANDLERS.read_table({table,fields,where,rowcount:0}); if(r.error) throw new Error(table+' '+r.error); return r.rows};
const inq=async(table,fields,col,vals,extra=[])=>{const u=[...new Set(vals.filter(Boolean))],out=[];for(let i=0;i<u.length;i+=40){const c=u.slice(i,i+40);out.push(...await rd(table,fields,[...c.map((v,j)=>(j?'OR ':'( ')+`${col} = '${v}'`+(j===c.length-1?' )':'')),...extra]))}return out};
const lots=await rd('QALS',['PRUEFLOS','ART','CHARG','AUFNR','MBLNR'],["ENSTEHDAT >= '20260101' AND ART IN ('Z02','ZE02','Z04','ZE04')"]);
const jr=lots.filter(l=>/02$/.test(l.ART)),sr=lots.filter(l=>/04$/.test(l.ART));
const ms=await inq('MSEG',['MBLNR','MJAHR','ZEILE','CHARG','AUFNR','BWART','SMBLN','SJAHR','SMBLP'],'CHARG',sr.map(l=>l.CHARG),["AND BWART IN ('101','102','531','532')"]);
const rev=new Set(ms.filter(m=>m.SMBLN).map(m=>m.SMBLN+m.SJAHR+m.SMBLP));const g=new Map();
ms.filter(m=>['101','531'].includes(m.BWART)&&m.AUFNR&&!rev.has(m.MBLNR+m.MJAHR+m.ZEILE)).sort((a,b)=>b.BWART.localeCompare(a.BWART)||(a.MJAHR+a.MBLNR).localeCompare(b.MJAHR+b.MBLNR)).forEach(m=>g.set(m.CHARG,m));
const po=new Map();(await inq('AFPO',['AUFNR','MILL_OC_AUFNR_U'],'MILL_OC_AUFNR_U',[...g.values()].map(m=>m.AUFNR))).forEach(p=>{const o=po.get(p.MILL_OC_AUFNR_U);if(!o||p.AUFNR<o)po.set(p.MILL_OC_AUFNR_U,p.AUFNR)});
const ru=await inq('AFRU',['AUFNR','LTXA1'],'AUFNR',[...jr.map(l=>l.AUFNR),...po.values()],["AND STOKZ = ' ' AND STZHL = '00000000'"]);
const byGr=new Set(ru.map(r=>r.AUFNR+r.LTXA1)),byO=new Set(ru.map(r=>r.AUFNR));
const mk=new Map((await inq('MKPF',['MBLNR','MJAHR','XABLN'],'MBLNR',[...g.values()].filter(m=>m.BWART==='531').map(m=>m.MBLNR))).map(m=>[m.MBLNR+m.MJAHR,m.XABLN]));
const n={};for(const l of lots){let ok;if(/02$/.test(l.ART))ok=l.MBLNR&&byGr.has(l.AUFNR+l.MBLNR);else{const m=g.get(l.CHARG);ok=l.CHARG&&m&&(m.BWART==='531'?mk.get(m.MBLNR+m.MJAHR):byO.has(po.get(m.AUFNR)))}
 (n[l.ART]??=[0,0])[0]++;if(ok)n[l.ART][1]++}
console.log(n);process.exit(0)
