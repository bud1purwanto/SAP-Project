import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
for (const server of ['dev','sandbox-new']) { await h.set_active_server({ server_ref: server });
 const r=(await h.read_table({server,table:'ZMAP_COA',fields:['MIC','KUNNR','MAPPING','CPUDT','USNAM'],where:["MATNR = 'SRAABI'"],rowcount:50})).rows;
 console.log(server, r.length, [...new Set(r.map(x=>x.CPUDT+' '+x.USNAM+' '+x.KUNNR))].join('; ')); }
process.exit(0);
