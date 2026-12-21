// Read-only PRD: substitusi komponen SR/JR vs BOM, berbasis DO 0085455000..0085463899 (Okt–Des 2026)
import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const log=(...a)=>console.log(new Date().toISOString().slice(11,19),...a);
async function rt(t,f,opts){ const r=await call_function({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:t,DELIMITER:'|',ROWCOUNT:0,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:opts.map(x=>({TEXT:x}))}});
  if(r.error) throw new Error(t+' '+JSON.stringify(r.error).slice(0,300));
  return (r.result?.DATA||[]).map(x=>{const p=x.WA.split('|').map(s=>s.trim()); const o={}; f.forEach((k,i)=>o[k]=p[i]); return o;}); }
function inOpts(field, vals, extra){ // pecah ke baris <=72 char
  const lines=[]; let cur=`${field} IN (`; vals.forEach((v,i)=>{const s=`'${v}'`+(i<vals.length-1?',':')'); if((cur+s).length>70){lines.push(cur); cur=' ';} cur+=s;}); lines.push(cur); if(extra) lines.push(' AND '+extra); return lines; }
async function chunked(t,f,field,vals,extra,n=60){ const out=[]; for(let i=0;i<vals.length;i+=n) out.push(...await rt(t,f,inOpts(field,vals.slice(i,i+n),extra))); return out; }
function valid(ms){ const canc=new Set(ms.filter(m=>m.SMBLN).map(m=>m.SMBLN+'/'+m.SMBLP)); return ms.filter(m=>!m.SMBLN && !canc.has(m.MBLNR+'/'+m.ZEILE) && !['102','262','902'].includes(m.BWART)); }

// 1. LIPS
let lips=[]; for(let v=55000; v<63900; v+=500){ const a=String(85400000+v).padStart(10,'0'), b=String(85400000+v+499).padStart(10,'0');
  lips.push(...await rt('LIPS',['VBELN','MATNR','CHARG'],[`VBELN BETWEEN '${a}' AND '${b}' AND CHARG <> ''`,` AND MATNR LIKE 'SR%'`])); }
log('LIPS SR batch', lips.length);
const byMat={}; for(const x of lips) (byMat[x.MATNR]??=new Set()).add(x.CHARG);
const doBatches=[]; for(const [m,set] of Object.entries(byMat)){ const arr=[...set].sort(); const k=Math.min(12,arr.length); for(let i=0;i<k;i++) doBatches.push(arr[Math.floor(i*arr.length/k)]); }
log('SR material', Object.keys(byMat).length, 'sampel batch', doBatches.length);
// 2. trace bertingkat
const FM=['MBLNR','ZEILE','SMBLN','SMBLP','BWART','AUFNR','MATNR','CHARG'];
async function orderOf(batches){ const m=valid(await chunked('MSEG',FM,'CHARG',batches,"BWART IN ('101','102')"));
  const res={}; for(const x of m) if(x.AUFNR) res[x.CHARG]={AUFNR:x.AUFNR,MATNR:x.MATNR}; return res; }
async function compsOf(aufnrs){ const coll=await chunked('AFPO',['AUFNR','MILL_OC_AUFNR_U'],'MILL_OC_AUFNR_U',aufnrs);
  const real={}; for(const a of aufnrs) real[a]=a; for(const c of coll) real[c.MILL_OC_AUFNR_U]=c.AUFNR;
  const ms=valid(await chunked('MSEG',FM,'AUFNR',[...new Set(Object.values(real))],"BWART IN ('261','262','901','902')"));
  const by={}; for(const m of ms) if(/^(SR|JR)/.test(m.MATNR)&&m.CHARG){ (by[m.AUFNR]??=new Map()).set(m.MATNR+'|'+m.CHARG,{MATNR:m.MATNR,CHARG:m.CHARG}); }
  const out={}; for(const a of aufnrs) out[a]=[...(by[real[a]]||new Map()).values()]; return out; }
const edges=[]; // {lvl, hdr, aufnr, comp, compBatch}
let level=[...doBatches]; const seen=new Set();
for(let lvl=1; lvl<=3 && level.length; lvl++){
  level=level.filter(b=>!seen.has(b)); level.forEach(b=>seen.add(b));
  const ord=await orderOf(level); const auf=[...new Set(Object.values(ord).map(o=>o.AUFNR))];
  log('lvl',lvl,'batch',level.length,'order',auf.length);
  const comps=await compsOf(auf); const next=new Set();
  const doneOrd=new Set();
  for(const [b,o] of Object.entries(ord)){ if(doneOrd.has(o.AUFNR)) continue; doneOrd.add(o.AUFNR);
    for(const c of comps[o.AUFNR]||[]){ edges.push({lvl,hdr:o.MATNR,aufnr:o.AUFNR,comp:c.MATNR,cb:c.CHARG}); next.add(c.CHARG);} }
  level=[...next];
}
log('edges',edges.length);
// 3. BOM
const hdrs=[...new Set(edges.map(e=>e.hdr))];
const mast=await chunked('MAST',['MATNR','WERKS','STLNR','STLAL'],'MATNR',hdrs);
const stp=await chunked('STPO',['STLNR','IDNRK'],'STLNR',[...new Set(mast.map(m=>m.STLNR))],"STLTY = 'M'");
const bom={}; for(const m of mast) for(const s of stp.filter(s=>s.STLNR===m.STLNR)) (bom[m.MATNR]??=new Set()).add(s.IDNRK);
// 4. ringkas
const agg={};
for(const e of edges){ const inBom=bom[e.hdr]?.has(e.comp); const k=`${e.lvl}|${e.hdr}|${e.comp}|${inBom?'BOM':(bom[e.hdr]?'NOT_IN_BOM':'NO_BOM')}|${e.hdr.slice(2,5)===e.comp.slice(2,5)?'same':'diff'}`;
  (agg[k]??={n:0,ex:[]}).n++; if(agg[k].ex.length<3) agg[k].ex.push(e.aufnr+':'+e.cb); }
const rows=Object.entries(agg).map(([k,v])=>k+'|'+v.n+'|'+v.ex.join(' ')).sort();
writeFileSync('scan_bom_result.txt','lvl|hdr|comp|bom|type|n|contoh\n'+rows.join('\n')+'\n');
writeFileSync('scan_bom_bom.json',JSON.stringify(Object.fromEntries(Object.entries(bom).map(([k,v])=>[k,[...v]]))));
log('done', rows.length); process.exit(0);
