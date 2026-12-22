import { serverManager } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/server-manager.js';
import * as Q from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tools/query-tools.js';
import * as A from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tools/abap-tools.js';
import fs from 'fs';
const [inp,out,lim]=process.argv.slice(2); await serverManager.loadConfig(); await serverManager.setActiveServer('prod');
const f=A.call_function||Q.call_function;
async function rd(tab,fl,key,vals,ext){const res=[];for(let i=0;i<vals.length;i+=40){const o=[];const c=vals.slice(i,i+40);
 c.forEach((v,j)=>o.push({TEXT:(j?'OR ':'( ')+`${key} = '${v}'`+(j==c.length-1?' )':'')}));if(ext)o.push({TEXT:ext});
 const r=await f({function_name:'RFC_READ_TABLE',parameters:{QUERY_TABLE:tab,DELIMITER:'|',FIELDS:fl.map(x=>({FIELDNAME:x})),OPTIONS:o}});
 const d=r.result?.DATA; if(!d){console.log(tab,JSON.stringify(r).slice(0,200));continue}
 d.forEach(x=>res.push(x.WA.split('|').map(y=>y.trim())))}return res}
let all=JSON.parse(fs.readFileSync(inp)); if(lim)all=all.slice(0,+lim);
const root={};let cur=new Map(all.map(c=>[c,[c]])); const t=Date.now();
for(let l=0;l<5&&cur.size;l++){
 const u=await rd('AUFM',['CHARG','AUFNR'],'CHARG',[...cur.keys()],"AND BWART = '101'");
 const c2o={};u.forEach(([c,a])=>c2o[c]=a); const os=[...new Set(Object.values(c2o))];
 const p=await rd('AFPO',['MILL_OC_AUFNR_U','AUFNR'],'MILL_OC_AUFNR_U',os); const o2p={};p.forEach(([a,b])=>(o2p[a]??=[]).push(b));
 const src=[...new Set(os.flatMap(o=>o2p[o]||(o[0]=='1'?[o]:[])))];
 const g=await rd('AUFM',['AUFNR','CHARG','MATNR','BWART'],'AUFNR',src,"AND BWART IN ('261','262')"); const p2c={};g.forEach(([a,c,m,b])=>{const k=p2c[a]??={};k[c]??=[m,0];k[c][1]+=b=='261'?1:-1});
 const nx=new Map();
 for(const [c,ro] of cur){const o=c2o[c];for(const s of (o2p[o]||(o&&o[0]=='1'?[o]:[])))for(const [ch,[m,n]] of Object.entries(p2c[s]||{})){if(n<=0||ch==c)continue;
  if(m.startsWith('JR'))ro.forEach(r=>(root[r]??={})[ch]=m);else if(m.startsWith('SR')){if(!nx.has(ch))nx.set(ch,[]);nx.get(ch).push(...ro)}}}
 console.log(l,cur.size,os.length,src.length,g.length,Date.now()-t);cur=nx}
fs.writeFileSync(out,JSON.stringify(root));process.exit(0)
