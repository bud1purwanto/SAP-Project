// Read-only PRD: source aktif + data lot DO 85463721
import fs from 'fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); const t = await serverManager.setActiveServer('Production AIX');
if (t.server?.name !== 'Production AIX') throw Error('target');
const D='/data/Projects/SAP/ABAP/subproject/COA/outputs/cek_popup_ewb_prd_20261223'; fs.mkdirSync(D,{recursive:true});
const q = async (tb, f, w, n=300) => { const r = await call_function({ function_name:'RFC_READ_TABLE', parameters:{QUERY_TABLE:tb,DELIMITER:'|',ROWCOUNT:n,FIELDS:f.map(x=>({FIELDNAME:x})),OPTIONS:w.map(x=>({TEXT:x}))}});
 if(r.error) console.log('ERR',tb,r.error); const d=(r.result?.DATA||[]).map(x=>x.WA.split('|').map(s=>s.trim())); console.log('\n##',tb,f.join('|'),d.length); d.forEach(x=>console.log(x.join('|'))); return d;};
try {
 for (const p of ['ZQMI_COA_F01','ZQMI_COA_ALV']) { const r=await call_function({function_name:'RPY_PROGRAM_READ',parameters:{PROGRAM_NAME:p,WITH_LOWERCASE:'X',WITH_INCLUDELIST:''}});
  const s=(r.result?.SOURCE_EXTENDED||[]).map(x=>x.LINE); fs.writeFileSync(D+'/'+p+'_PRD.abap',s.join('\n')); console.log(p,s.length,r.error||''); }
 const l=await q('LIPS',['POSNR','MATNR','CHARG','LFIMG','PSTYV','WERKS'],["VBELN = '0085463721'"]);
 const lots=['050001581685','050001581686','050001581731','050001581770','050001581689','050001581691','050001581730','050001581769'];
 for (const x of lots){ await q('QALS',['PRUEFLOS','MATNR','CHARG','ART','AUFNR','ENSTEHDAT'],[`PRUEFLOS = '${x}'`]);
  const m=await q('QAMV',['VORGLFNR','MERKNR','VERWMERKM'],[`PRUEFLOS = '${x}' AND VERWMERKM LIKE 'SEWB%'`]);
  await q('QAMR',['VORGLFNR','MERKNR','MITTELWERT','ORIGINAL_INPUT','ANZWERTG'],[`PRUEFLOS = '${x}'`]); }
} finally { await serverManager.setActiveServer('sandbox-new'); }
process.exit(0);
