import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
import { read_program } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/abap-tools.js';

async function getRows(server, table, fields, where, max = 100) {
  await serverManager.setActiveServer(server);
  const r = await read_table({ table, fields, where: where ? (Array.isArray(where) ? where : [where]) : [], rowcount: max });
  return r?.rows || r;
}

await serverManager.loadConfig();
const res = {};

// 1. E070 status for each CR individually
res.e070 = [];
for (const tr of ['TRDK924965','TRDK924966','TRDK924967','TRDK924968','TRDK924969','TRDK924970','TRDK924626','TRDK924627','TRD_P00023']) {
  const rows = await getRows('dev', 'E070', ['TRKORR','TRFUNCTION','TRSTATUS','TARSYSTEM','AS4USER','AS4DATE','AS4TIME','STRKORR'], `TRKORR = '${tr}'`);
  if (Array.isArray(rows) && rows[0]) res.e070.push(rows[0]);
}

// 2. Check Smart Form ZQMF_COA generated FM source for DATE_COMPUTE_DAY / Desember
res.sf_date = {};
for (const srv of ['sandbox-new', 'dev']) {
  const admi = await getRows(srv, 'STXFADMI', ['FORMNAME','FMNUMB'], `FORMNAME = 'ZQMF_COA'`);
  const fm = `/1BCDWB/SF${admi[0].FMNUMB}`;
  const tf = await getRows(srv, 'TFDIR', ['FUNCNAME','PNAME','INCLUDE'], `FUNCNAME = '${fm}'`);
  const pname = tf[0].PNAME; // e.g. /1BCDWB/SAPLSF00000078
  const base = pname.replace('SAPL', 'L'); // /1BCDWB/LSF00000078
  await serverManager.setActiveServer(srv);
  const f01 = await read_program({ program_name: `${base}F01` });
  const src = f01?.source || '';
  res.sf_date[srv] = {
    fm,
    inc: `${base}F01`,
    lines: src.split(/\r?\n/).length,
    hasDateComputeDay: /DATE_COMPUTE_DAY/.test(src),
    hasDesember: /Desember/i.test(src),
    hasRhGetDateDayname: /RH_GET_DATE_DAYNAME/.test(src),
  };
}

// 3. Check how ZMAP_COA_MIC calls ZBC_DOWNLOAD_TEMPLATE (read matching lines)
await serverManager.setActiveServer('dev');
const mic = await read_program({ program_name: 'ZMAP_COA_MIC' });
const micLines = (mic?.source || '').split(/\r?\n/);
res.template_call = micLines.map((l, i) => ({ line: i + 1, text: l })).filter(x => /TEMPLATE|ZQM001\.xlsx|WWWDATA|SMW0/i.test(x.text));

// 4. Check QA-Z02 work center in DEV & QA (CRHD)
res.qaz02 = {};
for (const srv of ['dev', 'qa']) {
  res.qaz02[srv] = await getRows(srv, 'CRHD', ['OBJID','WERKS','ARBPL','VERWE'], `ARBPL = 'QA-Z02'`);
}

console.log(JSON.stringify(res, null, 2));
process.exit(0);
