import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await h.set_active_server({ server_ref: 'dev' });
const t=(await h.read_table({server:'dev',table:'TFDIR',fields:['FUNCNAME','PNAME','INCLUDE'],where:["FUNCNAME = 'ZQM_GET_BATCH_SR_BY_JR'"],rowcount:2})).rows;
console.log(JSON.stringify(t));
const inc=t[0].PNAME.replace(/^SAPL/,'L')+'U'+t[0].INCLUDE;
const r=await h.call_function({function_name:'RPY_PROGRAM_READ',parameters:{PROGRAM_NAME:inc,WITH_LOWERCASE:'X'}});
console.log((r.result?.SOURCE_EXTENDED||[]).map(x=>x.LINE).join('\n'));
process.exit(0);
