// Hitung ulang mandiri (tanpa ABAP): per JR, sendiri -> mundur 20 (bulan sama), lalu rata-rata antar lot
import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
import { readFileSync } from 'node:fs';
await h.set_active_server({ server_ref: 'dev' });
const q=async(t,f,w)=>(await h.read_table({server:'dev',table:t,fields:f,where:w,rowcount:300})).rows||[];
const at=(await q('CABN',['ATINN'],["ATNAM = 'ZZNOMORROLL'"]))[0].ATINN;
const res={}; const val=async(l,m)=>{ if(!res[l]){const v=await q('QAMV',['MERKNR','VERWMERKM'],[`PRUEFLOS = '${l}'`]);const r=await q('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${l}'`,'AND ANZWERTG > 0']);res[l]=Object.fromEntries(r.map(x=>[v.find(y=>y.MERKNR==x.MERKNR)?.VERWMERKM,+x.MITTELWERT]));} return res[l][m]; };
const [d,mat,...mics]=process.argv.slice(2);
const ins=[...new Set(readFileSync(`out_dev_patch/${d}.txt`,'utf8').split('\n').map(x=>x.split('|')).filter(x=>x[0]=='A'&&x[2]==mat&&x[3]==mics[0]).map(x=>x[12]))].filter(x=>+x);
const cand={};
for(const l of ins){ const c=(await q('QALS',['CHARG'],[`PRUEFLOS = '${l}'`]))[0].CHARG; const m=(await q('MCH1',['CUOBJ_BM'],[`CHARG = '${c}'`]))[0];
 const roll=(await q('AUSP',['ATWRT'],[`OBJEK = '${m.CUOBJ_BM}'`,`AND ATINN = '${at}'`]))[0].ATWRT.trim(); const p=roll.split(/\s+/),s=+p.pop(); cand[l]={roll,seq:[]};
 for(let i=s-1;i>=Math.max(1,s-20);i--){const L=[];for(const a of await q('AUSP',['OBJEK'],[`ATINN = '${at}'`,`AND ATWRT = '${p.join(' ')} ${String(i).padStart(3,'0')}'`,"AND KLART = '023'"]))for(const b of await q('MCH1',['CHARG'],[`CUOBJ_BM = '${a.OBJEK.trim()}'`]))for(const x of await q('QALS',['PRUEFLOS','ART'],[`CHARG = '${b.CHARG}'`]))if(/Z0[23]/.test(x.ART))L.push(x.PRUEFLOS);cand[l].seq.push(L);} }
const out={}; for(const m of mics){ let S=0,N=0; const det=[]; for(const l of ins){let v=await val(l,m),n=0; if(v===undefined){for(const L of cand[l].seq){n++;for(const x of L){v=await val(x,m);if(v!==undefined)break;}if(v!==undefined)break;}} det.push(`${cand[l].roll} [${l.slice(-7)}] ${v===undefined?'kosong':v.toFixed(2)+(n?` (mundur ${n})`:' (sendiri)')}`); if(v!==undefined){S+=v;N++;}} console.log(d,m,'rata2',(S/N).toFixed(3),'|',det.join('; ')); }
process.exit(0);
