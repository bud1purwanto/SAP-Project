import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await h.set_active_server({ server_ref: 'dev' });
const r=(await h.read_table({server:'dev',table:'DD03L',fields:['FIELDNAME'],where:["TABNAME = 'BAPI2045D2' AND AS4LOCAL = 'A'"],rowcount:80})).rows;
console.log(r.map(x=>x.FIELDNAME).join(' ')); process.exit(0);
