import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const [server, ...bs] = process.argv.slice(2);
await h.set_active_server({ server_ref: server });
const q=async(t,f,w,n=50)=>(await h.read_table({server,table:t,fields:f,where:w,rowcount:n})).rows||[];
for (const b of bs) {
  const gi=await q('MSEG',['AUFNR','MATNR'],[`CHARG = '${b}' AND BWART = '261'`]);
  for (const g of gi) { const refs=[g.AUFNR,...(await q('AFPO',['MILL_OC_AUFNR_U'],[`AUFNR = '${g.AUFNR}'`])).map(x=>x.MILL_OC_AUFNR_U).filter(Boolean)];
    for (const a of refs) { const gr=await q('MSEG',['MATNR','CHARG'],[`AUFNR = '${a}' AND BWART = '101'`]);
      for (const x of gr) { const l=await q('QALS',['PRUEFLOS'],[`CHARG = '${x.CHARG}' AND ART = 'Z04'`]); console.log(b,g.MATNR,'->',a,x.MATNR,x.CHARG,l.map(y=>y.PRUEFLOS).join(',')); } } }
}
process.exit(0);
