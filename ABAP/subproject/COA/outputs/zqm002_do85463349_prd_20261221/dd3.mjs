import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await h.set_active_server({ server_ref: 'dev' });
const r=(await h.read_table({server:'dev',table:'DD03L',fields:['FIELDNAME'],where:["TABNAME = 'QAMV' AND AS4LOCAL = 'A'"],rowcount:200})).rows;
console.log(r.map(x=>x.FIELDNAME).join(' ')); process.exit(0);
