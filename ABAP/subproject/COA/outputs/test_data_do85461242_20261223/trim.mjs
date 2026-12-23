// batasi DO/SO ke item SRAFDI + SRAO4I
import { readFileSync, writeFileSync } from 'node:fs';
const M=JSON.parse(readFileSync('manifest.json')); const DO='0085461242',SO='0000122252';
M.LIPS=M.LIPS.filter(r=>['SRAFDI','SRAO4I'].includes(r.MATNR)); const dp=new Set(M.LIPS.map(r=>r.POSNR)), sp=new Set(M.LIPS.map(r=>r.VGPOS));
M.VBAP=M.VBAP.filter(r=>sp.has(r.POSNR));
const ok=(v,p)=>p==='000000'||(v===DO?dp.has(p):v===SO?sp.has(p):true);
M.VBUP=M.VBUP.filter(r=>ok(r.VBELN,r.POSNR)); M.VBPA=M.VBPA.filter(r=>ok(r.VBELN,r.POSNR));
M.VBFA=M.VBFA.filter(r=>ok(r.VBELV,r.POSNV)&&ok(r.VBELN,r.POSNN)&&[DO,SO].includes(r.VBELV)&&(r.VBELV===SO?r.VBELN===DO:false));
M.VEPO=M.VEPO.filter(r=>dp.has(r.POSNR)); const vn=new Set(M.VEPO.map(r=>r.VENUM)); M.VEKP=M.VEKP.filter(r=>vn.has(r.VENUM));
delete M.KNMT; delete M.QASE;
for(const t of ['LIPS','VBAP','VBUP','VBPA','VBFA','VEPO','VEKP']) console.log(t,M[t].length);
writeFileSync('manifest_t.json',JSON.stringify(M)); 
