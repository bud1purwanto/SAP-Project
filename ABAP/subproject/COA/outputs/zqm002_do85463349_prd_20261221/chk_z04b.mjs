import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await h.set_active_server({ server_ref: 'dev' });
const r=(await h.read_table({server:'dev',table:'QALS',fields:['PRUEFLOS','MATNR','CHARG','PLNNR','PLNAL','ENSTEHDAT','ERSTELDAT'],where:["ART = 'Z04' AND ERSTELLER = 'TRSTDEV'"],rowcount:30})).rows;
console.log(JSON.stringify(r.slice(-8)));
process.exit(0);
