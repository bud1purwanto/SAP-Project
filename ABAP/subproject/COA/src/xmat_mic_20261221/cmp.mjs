import { writeFileSync } from 'node:fs';
import { HANDLERS as h } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
await h.set_active_server({ server_ref: 'dev' });
const r=await h.call_function({function_name:'RPY_PROGRAM_READ',parameters:{PROGRAM_NAME:'ZQMI_COA_F01',WITH_INCLUDELIST:' '}});
writeFileSync('/tmp/claude-1000/-data-Projects-SAP-ABAP/09658ec7-6bae-4342-92e2-431147dadb5b/scratchpad/dev_live.abap',(r.result?.SOURCE_EXTENDED||[]).map(x=>x.LINE.replace(/\s+$/,'')).join('\n')+'\n'); process.exit(0);
