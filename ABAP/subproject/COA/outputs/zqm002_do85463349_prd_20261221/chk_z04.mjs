import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
for (const server of ['dev','sandbox-new']) { await h.set_active_server({ server_ref: server });
 const q=async(t,f,w,n=20)=>(await h.read_table({server,table:t,fields:f,where:w,rowcount:n})).rows;
 const l=await q('QALS',['PRUEFLOS','HERKUNFT','CHARG','PLNNR','PLNAL','ERSTELLER','ENSTEHDAT','WERK'],["MATNR = 'SRAABI' AND ART = 'Z04'"],5);
 console.log(server,'Z04 SRAABI',JSON.stringify(l));
 const all=await q('QALS',['HERKUNFT','ERSTELLER'],["ART = 'Z04'"],400);
 const c={}; all.forEach(x=>c[x.HERKUNFT+'/'+x.ERSTELLER]=(c[x.HERKUNFT+'/'+x.ERSTELLER]||0)+1); console.log(server,'Z04 by origin/user',JSON.stringify(c));
 const m=await q('MAPL',['PLNTY','PLNNR','PLNAL','WERKS','LOEKZ'],["MATNR = 'SRAABI' AND PLNTY = 'Q'"],40); console.log(server,'MAPL Q',JSON.stringify(m));
}
process.exit(0);
