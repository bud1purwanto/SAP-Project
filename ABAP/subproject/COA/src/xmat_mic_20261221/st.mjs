import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
for (const server of ['dev','sandbox-new']) { await h.set_active_server({ server_ref: server });
const q=async(t,f,w)=>(await h.read_table({server,table:t,fields:f,where:w,rowcount:10})).rows;
console.log(server,'TRDIR',JSON.stringify(await q('TRDIR',['NAME','UNAM','UDAT','SDATE'],["NAME = 'ZQMI_COA_F01'"])));
console.log(server,'INACT',JSON.stringify(await q('DWINACTIV',['OBJECT','OBJ_NAME','UNAME'],["OBJ_NAME = 'ZQMI_COA_F01'"]))); }
process.exit(0);
