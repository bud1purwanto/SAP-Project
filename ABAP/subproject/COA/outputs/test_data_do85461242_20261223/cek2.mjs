import { use, rt, rtIn } from './lib.mjs'; import { readFileSync } from 'node:fs';
const A={}; for(const f of ['manifest_t.json','manifest2.json','manifest3.json','manifest4.json']) for(const [t,r] of Object.entries(JSON.parse(readFileSync(f)))) (A[t]||=[]).push(...r);
const at=[...new Set(A.AUSP.map(a=>a.ATINN))]; const u=(a)=>[...new Set(a)];
for(const s of ['prod','sandbox-new','Development AIX']){ await use(s); console.log('#####',s);
 const c=await rtIn('CABN','ATINN,ATNAM','ATINN',at); globalThis[s]=Object.fromEntries(c.map(x=>[x.ATINN,x.ATNAM]));
 if(s!=='prod'){ const P=globalThis.prod; for(const a of at) if(P[a]!==globalThis[s][a]) { const z=await rt('CABN','ATINN',[`ATNAM = '${P[a]}'`]); console.log('ATINN beda',a,P[a],'->',globalThis[s][a],'| target',JSON.stringify(z)); }
 const n=async(l,t,f,k,v)=>{const r=await rtIn(t,f,k,v); console.log(l,'di target',r.length,'dari',u(v).length,JSON.stringify(r.slice(0,3)));};
 await n('MCH1','MCH1','MATNR,CHARG','CHARG',A.MCH1.map(r=>r.CHARG)); await n('INOB','INOB','CUOBJ','CUOBJ',A.INOB.map(r=>r.CUOBJ));
 await n('QALS','QALS','PRUEFLOS,MATNR','PRUEFLOS',A.QALS.map(r=>r.PRUEFLOS)); await n('MKPF','MKPF','MBLNR,MJAHR','MBLNR',A.MKPF.map(r=>r.MBLNR));
 await n('AFPO','AFPO','AUFNR,MATNR','AUFNR',A.AFPO.map(r=>r.AUFNR)); await n('VEKP','VEKP','VENUM','VENUM',A.VEKP.map(r=>r.VENUM));
 await n('PLKO','PLKO','PLNNR,PLNAL','PLNNR',A.PLKO.map(r=>r.PLNNR)); await n('MARC','MARC','MATNR,WERKS','MATNR',A.MARA.map(r=>r.MATNR)); } }
process.exit(0);
