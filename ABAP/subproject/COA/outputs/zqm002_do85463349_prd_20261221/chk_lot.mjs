import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const [server, lot] = process.argv.slice(2);
await h.set_active_server({ server_ref: server });
const q = async (t,f,w,n=300)=> (await h.read_table({server,table:t,fields:f,where:w,rowcount:n})).rows;
console.log(JSON.stringify(await q('QALS',['PRUEFLOS','ART','MATNR','CHARG','PLNNR'],[`PRUEFLOS = '${lot}'`])));
const v = await q('QAMV',['MERKNR','VERWMERKM','KURZTEXT'],[`PRUEFLOS = '${lot}'`]);
const r = await q('QAMR',['MERKNR','MITTELWERT','ANZWERTG'],[`PRUEFLOS = '${lot}'`]);
for (const x of v) { const y=r.find(z=>z.MERKNR===x.MERKNR); console.log(x.VERWMERKM, x.KURZTEXT, y?.MITTELWERT, y?.ANZWERTG); }
process.exit(0);
