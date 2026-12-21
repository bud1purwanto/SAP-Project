import { readFileSync } from 'node:fs';
import { HANDLERS as sap } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const [server, path] = process.argv.slice(2);
const names = { dev: 'trsteccd', 'sandbox-new': 'eccdevli' };
const host = names[server];
if (!host || !path) throw new Error('Server atau file tidak valid');
const target = await sap.set_active_server({ server_ref: server });
if (target.mode !== 'LIVE') throw new Error('SAP bukan mode LIVE');
const info = await sap.call_function({ function_name: 'RFC_SYSTEM_INFO', parameters: {} });
if (info.result?.RFCSI_EXPORT?.RFCHOST?.trim() !== host) throw new Error('Host RFC berbeda');
const code = readFileSync(path, 'utf8').split(/\r?\n/);
const oversized = code.findIndex(line => line.length > 72);
if (oversized !== -1) throw new Error(`Baris ${oversized + 1} melebihi 72 karakter`);
const result = await sap.call_function({
  function_name: 'RFC_ABAP_INSTALL_AND_RUN',
  parameters: { PROGRAM: code.map(LINE => ({ LINE })), WRITES: [] },
});
if (result.error || result.result?.ERRORMESSAGE) {
  throw new Error(result.result?.ERRORMESSAGE || JSON.stringify(result.error));
}
for (const item of result.result?.WRITES ?? []) console.log(item.ZEILE);
process.exit(0);
