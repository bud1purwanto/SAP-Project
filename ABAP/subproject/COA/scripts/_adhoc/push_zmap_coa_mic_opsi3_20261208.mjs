import fs from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

await serverManager.loadConfig();
await serverManager.setActiveServer('sandbox-new');

const base = fs.readFileSync('/data/Projects/SAP/ABAP/subproject/COA/outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_opsi3_20261208.abap', 'utf8').replace(/\r\n/g, '\n').replace(/\n$/, '').split('\n');
const target = fs.readFileSync('/data/Projects/SAP/ABAP/subproject/COA/src/ZMAP_COA_MIC.abap', 'utf8').replace(/\r\n/g, '\n').replace(/\n$/, '').split('\n');

const readRes = await call_function({
  function_name: 'RPY_PROGRAM_READ',
  parameters: { PROGRAM_NAME: 'ZMAP_COA_MIC' }
});
const liveLines = (readRes.result?.SOURCE_EXTENDED || []).map(r => r.LINE);
if (liveLines.length !== base.length || liveLines.some((l, i) => l !== base[i])) {
  console.error('STOP: Live TRS berbeda dari base!', liveLines.length, 'vs', base.length);
  process.exit(1);
}

const pushRes = await call_function({
  function_name: 'Z_RFC_PROGRAM_UPDATE',
  parameters: {
    IV_PROGRAM_NAME: 'ZMAP_COA_MIC',
    IV_PACKAGE: '$TMP',
    IV_CORRNUMBER: ' ',
    IT_SOURCE: target.map(LINE => ({ LINE }))
  }
});
console.log('EV_SUCCESS:', pushRes.result?.EV_SUCCESS);
console.log('EV_MESSAGE:', pushRes.result?.EV_MESSAGE);
process.exit(0);
