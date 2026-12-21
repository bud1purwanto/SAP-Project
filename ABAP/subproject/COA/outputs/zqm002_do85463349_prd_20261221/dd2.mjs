import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
for (const [server,lot] of [['dev','050000014415'],['sandbox-new','050000012853']]) { await h.set_active_server({ server_ref: server });
const r=(await h.read_table({server,table:'QAMV',fields:['MERKNR','VERWMERKM','SOLLSTPUMF','PRUEFUMF','STEUERKZ'],where:[`PRUEFLOS = '${lot}'`],rowcount:20})).rows;
console.log(server, JSON.stringify(r.filter(x=>/SAAB/.test(x.VERWMERKM))));
const m=(await h.read_table({server,table:'QAMR',fields:['MERKNR','MITTELWERT','ANZWERTG'],where:[`PRUEFLOS = '${lot}'`],rowcount:20})).rows; console.log(JSON.stringify(m)); }
process.exit(0);
