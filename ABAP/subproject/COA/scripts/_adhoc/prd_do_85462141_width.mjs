// Read-only: ZZWIDTH per batch DO 85462141 di Production AIX
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const read = async (t, f, w = [], rows = 0) => ((await call_function({ function_name: 'RFC_READ_TABLE', parameters: {
  QUERY_TABLE: t, DELIMITER: '|', ROWCOUNT: rows, FIELDS: f.map(x => ({ FIELDNAME: x })), OPTIONS: w.map(x => ({ TEXT: x })) } })).result?.DATA || []).map(r => r.WA.split('|').map(s=>s.trim()));
const lips = (await read('LIPS', ['POSNR','CHARG','UECHA'], ["VBELN = '0085462141' AND CHARG <> ' '"]));
const atinn = (await read('CABN',['ATINN'],["ATNAM = 'ZZWIDTH'"]))[0][0];
const byItem = {};
for (const [posnr, charg, uecha] of lips) {
  const m = await read('MCH1',['CUOBJ_BM'],["MATNR = 'SRIA5I'", `AND CHARG = '${charg}'`]);
  const a = await read('AUSP',['ATWRT','ATFLV'],[`OBJEK = '${m[0][0]}'`, `AND ATINN = '${atinn}'`, "AND KLART = '023'"]);
  (byItem[uecha] ||= new Set()).add(a[0] ? (a[0][0] || Number(a[0][1])) : '-');
}
for (const [k,v] of Object.entries(byItem)) console.log(k, [...v].join(','));
process.exit(0);
