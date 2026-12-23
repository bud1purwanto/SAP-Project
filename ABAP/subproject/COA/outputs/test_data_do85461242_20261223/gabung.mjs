import { readFileSync, writeFileSync } from 'node:fs'; import { dd, use } from './full.mjs';
await use('prod'); const A={};
const R=f=>JSON.parse(readFileSync(f)); const M2=R('manifest2.json');
const keep=new Set(M2.QALS.map(r=>r.CHARG)); const cu=new Set(M2.MCH1.filter(r=>keep.has(r.CHARG)).map(r=>r.CUOBJ_BM));
for(const t of ['MCH1','MCHA']) M2[t]=M2[t].filter(r=>keep.has(r.CHARG)); M2.INOB=M2.INOB.filter(r=>cu.has(r.CUOBJ)); for(const t of ['KSSK','AUSP']) M2[t]=M2[t].filter(r=>cu.has(r.OBJEK));
for(const m of [R('manifest_t.json'),M2,R('manifest3.json'),R('manifest4.json')]) for(const [t,r] of Object.entries(m)) (A[t]||=[]).push(...r);
const O4=new Set(['SRAO4I','JRAO4I']);
for(const t of ['MARA','MAKT','MARC','MARM','MVKE','MAPL']) A[t]=A[t].filter(r=>O4.has(r.MATNR));
for(const t of ['PLKO','PLAS','PLPO','PLMK']) A[t]=A[t].filter(r=>/^UMFB-20/.test(r.PLNNR));
for(const t of ['QPMK','QPMT']) A[t]=A[t].filter(r=>/^[SPA]AO4/.test(r.MKMNR));
for(const t in A){ const k=(await dd(t)).filter(f=>f.KEYFLAG==='X').map(f=>f.FIELDNAME); const m=new Map(A[t].map(r=>[k.map(x=>r[x]).join('/'),r])); A[t]=[...m.values()]; if(!A[t].length) delete A[t]; }
console.log(Object.entries(A).map(([t,r])=>t+' '+r.length).join(', ')); writeFileSync('muat.json',JSON.stringify(A)); process.exit(0);
