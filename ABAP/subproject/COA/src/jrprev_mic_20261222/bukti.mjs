import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await h.set_active_server({ server_ref: 'dev' });
const q=async(t,f,w)=>(await h.read_table({server:'dev',table:t,fields:f,where:w,rowcount:300})).rows||[];
if(process.argv[2]=='cr'){ const e=await q('E071',['TRKORR','PGMID','OBJECT','OBJ_NAME','LOCKFLAG'],["OBJ_NAME = 'ZQMI_COA_F01'"]);
 const l=[...new Set(e.map(x=>x.TRKORR))].sort().slice(-6); l.push('TRDK925145','TRDK925146'); for(const t of new Set(l)) console.log(JSON.stringify(e.filter(x=>x.TRKORR==t)),JSON.stringify(await q('E070',['TRKORR','TRFUNCTION','TRSTATUS','STRKORR','AS4USER','AS4DATE','AS4TIME'],[`TRKORR = '${t}'`])));
 console.log('isi CR/task 925145',JSON.stringify(await q('E070',['TRKORR','TRSTATUS','STRKORR'],["STRKORR = 'TRDK925145'"]))); process.exit(0);}
const at=(await q('CABN',['ATINN'],["ATNAM = 'ZZNOMORROLL'"]))[0].ATINN;
for(const roll of process.argv.slice(2)) for(const a of await q('AUSP',['OBJEK'],[`ATINN = '${at}'`,`AND ATWRT = '${roll}'`,"AND KLART = '023'"])) for(const b of await q('MCH1',['CHARG','MATNR','ERSDA'],[`CUOBJ_BM = '${a.OBJEK.trim()}'`])) for(const l of await q('QALS',['PRUEFLOS','ART'],[`CHARG = '${b.CHARG}'`])){ if(!/Z0[23]/.test(l.ART))continue;
 const v=await q('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${l.PRUEFLOS}'`]);const r=await q('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l.PRUEFLOS}'`]);
 console.log(roll,b.CHARG,b.MATNR,b.ERSDA,l.PRUEFLOS,'|',v.filter(x=>/(TH00|TSMD|TSTD|ELMD|ELTD)$/.test(x.VERWMERKM)).map(x=>{const y=r.find(z=>z.MERKNR==x.MERKNR);return x.VERWMERKM.slice(4)+'='+(y&&+y.ANZWERTG>0?(+y.MITTELWERT).toFixed(2)+'(n'+(+y.ANZWERTG)+')':'kosong')}).join(' ')); }
process.exit(0);
