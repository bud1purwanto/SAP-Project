import { use, rt } from './lib.mjs';
for (const s of ['sandbox-new','Development AIX']) { await use(s); console.log('#####',s);
 const q=async(t,f,w)=>{ try{const r=await rt(t,f,w); console.log(t,w.join(' '),'->',r.length,JSON.stringify(r).slice(0,900));}catch(e){console.log(t,'ERR',String(e.message||e.key).slice(0,100));} };
 await q('LIKP','VBELN',["VBELN = '0085461242'"]); await q('VBAK','VBELN',["VBELN = '0000122252'"]);
 await q('MARA','MATNR,ERSDA',["MATNR IN ('SRAFDI','SRAO4I','JRAFDI','JRAO4I')"]);
 await q('ZMAP_COA','MATNR,MIC,KUNNR,LOWER_LIMIT,UPPER_LIMIT,DELETION',["MATNR IN ('SRAFDI','SRAO4I')"]);
 await q('MAPL','MATNR,WERKS,PLNNR,PLNAL',["PLNTY = 'Q' AND MATNR IN ('SRAFDI','SRAO4I','JRAFDI','JRAO4I')"]);
 await q('CAWNT','ATZHL,ATWTB',["ATINN = '0000000811' AND ATWTB IN ('MFB-20','UMFB-20')"]);
 await q('CAWN','ATZHL,ATWRT',["ATINN = '0000000811' AND ATWRT IN ('AFD','AO4')"]);
 await q('CABN','ATINN,ATNAM',["ATNAM IN ('ZZALIAS','ZZNOMORROLL','ZZCODE','ZZCORETYPE','ZZWIDTH','ZZLENGTH')"]);
 await q('KNA1','KUNNR',["KUNNR = '1800000006'"]);
 await q('QPMK','ZAEHLER,MKMNR',["MKMNR IN ('SAFDFDMT','SAO4FDMT','PAO4ELMD')"]);
}
process.exit(0);
