import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function, read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const OUT='/tmp/claude-1000/-data-Projects-SAP-ABAP/0919a4ba-69e9-4d71-b1ad-85c362c9c117/scratchpad/prd/';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
// find includes of main programs
const mains=['ZQMI_COA','ZMAP_COA','ZMAP_COA_MIC','ZMAP_COA_BATCH'];
let progs=new Set(mains);
for(const m of mains){const r=await read_table({table:'D010INC',fields:['MASTER','INCLUDE'],where:[`MASTER = '${m}'`],rowcount:200});
 for(const x of (r.data||r.rows||[])){const i=x.INCLUDE.trim(); if(i.startsWith('Z')||i.startsWith('Y')) progs.add(i);} console.log(m,'incl',(r.data||r.rows||[]).map(x=>x.INCLUDE.trim()).filter(i=>/^[ZY]/.test(i)).join(','));}
for(const p of progs){try{const res=await call_function({function_name:'RPY_PROGRAM_READ',parameters:{PROGRAM_NAME:p,WITH_LOWERCASE:'X'}});
 const s=res.result?.SOURCE_EXTENDED||res.result?.SOURCE||[];const l=s.map(r=>typeof r==='string'?r:r.LINE);
 writeFileSync(OUT+p+'.abap',l.join('\n'));console.log('OK',p,l.length);}catch(e){console.log('ERR',p,e.message)}}
process.exit(0);
