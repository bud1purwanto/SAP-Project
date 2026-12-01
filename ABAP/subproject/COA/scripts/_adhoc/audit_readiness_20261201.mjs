import { createHash } from 'node:crypto';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
import { read_program } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/abap-tools.js';

const sha = (s) => createHash('sha256').update(s || '').digest('hex').slice(0, 12);

async function getProg(server, name) {
  await serverManager.setActiveServer(server);
  try {
    const r = await read_program({ program_name: name });
    const src = r?.source || '';
    const lines = src ? src.split(/\r?\n/) : [];
    return { exists: !!src, lines: lines.length, hash: sha(src), src };
  } catch (e) {
    return { exists: false, lines: 0, hash: '-', err: e.message?.slice(0, 80) };
  }
}

async function getRows(server, table, fields, where, max = 500) {
  await serverManager.setActiveServer(server);
  try {
    const r = await read_table({
      table,
      fields,
      where: Array.isArray(where) ? where : (where ? [where] : []),
      rowcount: max,
    });
    if (r?.error) return { error: r.error };
    return r?.rows || [];
  } catch (e) {
    return { error: e.message?.slice(0, 120) };
  }
}

await serverManager.loadConfig();

const out = {
  tables: {},
  tcodes: {},
  smartforms: {},
  crs: {},
  inactive: [],
  wwwdata: {},
  variants: {},
  roles: {},
  tadir_dev: [],
  qa_counts: {},
  dev_counts: {},
  other_open_crs_for_coa: [],
};

// 1. Compare 7 tables (DD03L fields + TADIR package)
const tbls = [
  'ZMAP_COA', 'ZMAP_COA_GRP_COL', 'ZMAP_COA_GRP_CST',
  'ZMAP_COA_HDR_COL', 'ZMAP_COA_HDR_CST', 'ZLOG_COA', 'ZLOG_PRT_COA'
];
for (const t of tbls) {
  const sbxF = await getRows('sandbox-new', 'DD03L', ['FIELDNAME', 'POSITION', 'DATATYPE', 'LENG'], [`TABNAME = '${t}'`, `AND AS4LOCAL = 'A'`]);
  const devF = await getRows('dev', 'DD03L', ['FIELDNAME', 'POSITION', 'DATATYPE', 'LENG'], [`TABNAME = '${t}'`, `AND AS4LOCAL = 'A'`]);
  const qaF = await getRows('qa', 'DD03L', ['FIELDNAME', 'POSITION', 'DATATYPE', 'LENG'], [`TABNAME = '${t}'`, `AND AS4LOCAL = 'A'`]);
  const devTadir = await getRows('dev', 'TADIR', ['OBJECT', 'OBJ_NAME', 'DEVCLASS'], [`PGMID = 'R3TR' AND OBJECT = 'TABL'`, `AND OBJ_NAME = '${t}'`]);
  const norm = (rows) => Array.isArray(rows) ? rows.filter(r => !r.FIELDNAME.startsWith('.')).sort((a,b) => Number(a.POSITION)-Number(b.POSITION)).map(r => `${r.FIELDNAME}:${r.DATATYPE}${r.LENG}`).join(',') : JSON.stringify(rows);
  out.tables[t] = {
    dev_pkg: Array.isArray(devTadir) && devTadir[0] ? devTadir[0].DEVCLASS : 'NONE',
    sbx_fields: norm(sbxF),
    dev_fields: norm(devF),
    qa_fields: norm(qaF),
    sbx_eq_dev: norm(sbxF) === norm(devF),
    dev_eq_qa: norm(devF) === norm(qaF),
  };
  // Row counts (sample up to 500)
  const dc = await getRows('dev', t, [], [], 500);
  const qc = await getRows('qa', t, [], [], 500);
  out.dev_counts[t] = Array.isArray(dc) ? dc.length : dc;
  out.qa_counts[t] = Array.isArray(qc) ? qc.length : qc;
}

// 2. TCODEs in DEV & QA
for (const srv of ['dev', 'qa']) {
  out.tcodes[srv] = await getRows(srv, 'TSTC', ['TCODE', 'PGMNA'], [`TCODE IN ('ZQM001','ZQM001A','ZQM001B','ZQM002','ZQM003','ZQM004')`]);
}

// 3. SmartForms STXFADM + STXFADMI + FUPARAREF + date code check
for (const sf of ['ZQMF_COA', 'ZQMF_COA_EXPORT']) {
  out.smartforms[sf] = {};
  for (const srv of ['sandbox-new', 'dev', 'qa']) {
    const adm = await getRows(srv, 'STXFADM', ['FORMNAME', 'LASTUSER', 'LASTDATE', 'LASTTIME', 'MASTERLANG'], [`FORMNAME = '${sf}'`]);
    const admi = await getRows(srv, 'STXFADMI', ['FORMNAME', 'FMNUMB'], [`FORMNAME = '${sf}'`]);
    let fmName = '';
    let params = [];
    let hasIndoDate = null;
    if (Array.isArray(admi) && admi[0]?.FMNUMB) {
      fmName = `/1BCDWB/SF${admi[0].FMNUMB}`;
      const fp = await getRows(srv, 'FUPARAREF', ['PARAMETER', 'PARAMTYPE', 'STRUCTURE'], [`FUNCNAME = '${fmName}'`, `AND R3STATE = 'A'`]);
      params = Array.isArray(fp)
        ? fp.filter(x => !x.PARAMETER.startsWith('/') && !['ARCHIVE_INDEX','ARCHIVE_INDEX_TAB','ARCHIVE_PARAMETERS','CONTROL_PARAMETERS','MAIL_APPL_OBJ','MAIL_RECIPIENT','MAIL_SENDER','OUTPUT_OPTIONS','USER_SETTINGS','DOCUMENT_OUTPUT_INFO','JOB_OUTPUT_INFO','JOB_OUTPUT_OPTIONS'].includes(x.PARAMETER))
            .map(x => `${x.PARAMETER}(${x.PARAMTYPE}:${x.STRUCTURE})`)
        : [];
      if (sf === 'ZQMF_COA') {
        const tf = await getRows(srv, 'TFDIR', ['FUNCNAME', 'PNAME', 'INCLUDE'], [`FUNCNAME = '${fmName}'`]);
        if (Array.isArray(tf) && tf[0]) {
          const pname = tf[0].PNAME.replace(/^SAPL/, '');
          const f01 = await getProg(srv, `L${pname}F01`);
          hasIndoDate = /DATE_COMPUTE_DAY/.test(f01.src || '') && /Desember/i.test(f01.src || '');
        }
      }
    }
    out.smartforms[sf][srv] = {
      adm: Array.isArray(adm) && adm[0] ? adm[0] : null,
      fm: fmName,
      custom_params: params,
      hasIndoDate,
    };
  }
}

// 4. CRs in DEV (E070 + E071)
const crs = ['TRDK924965','TRDK924966','TRDK924967','TRDK924968','TRDK924969','TRDK924970','TRDK924626','TRDK924627','TRD_P00023'];
out.crs.e070 = await getRows('dev', 'E070', ['TRKORR','TRFUNCTION','TRSTATUS','AS4USER','AS4DATE','AS4TIME','STRKORR'], [`TRKORR IN ('TRDK924965','TRDK924966','TRDK924967','TRDK924968','TRDK924969',`, `'TRDK924970','TRDK924626','TRDK924627','TRD_P00023')`]);
for (const t of ['TRDK924966','TRDK924968','TRDK924970','TRDK924627']) {
  out.crs[t] = await getRows('dev', 'E071', ['AS4POS','PGMID','OBJECT','OBJ_NAME'], [`TRKORR = '${t}'`]);
}
out.crs.TRD_P00023_ZMAP = await getRows('dev', 'E071', ['TRKORR','PGMID','OBJECT','OBJ_NAME'], [`TRKORR = 'TRD_P00023'`, `AND OBJ_NAME LIKE 'ZMAP%'`]);

// Check if any COA objects are locked in E071 of other modifiable CRs
const allCoaE071 = await getRows('dev', 'E071', ['TRKORR','PGMID','OBJECT','OBJ_NAME','LOCKFLAG'], [
  `OBJ_NAME LIKE 'ZQMI_COA%' OR OBJ_NAME LIKE 'ZMAP_COA%'`,
  `OR OBJ_NAME LIKE 'ZQMF_COA%' OR OBJ_NAME LIKE 'ZLOG_%COA%'`,
  `OR OBJ_NAME IN ('ZQM001A','ZQM001B','ZQM002','ZQM003','ZQM004','ZMAP_GLOBAL')`
], 500);
if (Array.isArray(allCoaE071)) {
  const locked = allCoaE071.filter(r => r.LOCKFLAG === 'X');
  out.locked_e071 = locked;
}

// 5. Inactive objects in DEV (DWINACTIV)
out.inactive = await getRows('dev', 'DWINACTIV', ['OBJECT','OBJ_NAME','UNAME'], [
  `OBJ_NAME LIKE 'ZQM%' OR OBJ_NAME LIKE 'ZMAP_COA%'`,
  `OR OBJ_NAME LIKE 'ZLOG_%COA%' OR OBJ_NAME = 'ZMAP_GLOBAL'`
]);

// 6. SMW0 / WWWDATA for ZQM001 template in DEV & QA
for (const srv of ['dev', 'qa']) {
  out.wwwdata[srv] = await getRows(srv, 'WWWDATA', ['RELID','OBJID','SRTF2','TEXT'], [`OBJID LIKE 'ZQM001%'`]);
}

// 7. Variants VARID in DEV & QA
for (const srv of ['dev', 'qa']) {
  out.variants[srv] = await getRows(srv, 'VARID', ['REPORT','VARIANT','ENAME','EDAT','AENAME','AEDAT'], [`REPORT IN ('ZQMI_COA','ZQMI_PENDING_BARRIER')`]);
}

// 8. Roles AGR_1251 for ZQM001A, ZQM001B, ZQM002, ZQM003, ZQM004 in DEV & QA
for (const srv of ['dev', 'qa']) {
  const r = await getRows(srv, 'AGR_1251', ['AGR_NAME','LOW','HIGH'], [
    `OBJECT = 'S_TCODE' AND FIELD = 'TCD'`,
    `AND LOW IN ('ZQM001','ZQM001A','ZQM001B','ZQM002','ZQM003','ZQM004')`
  ], 500);
  const byTcd = {};
  if (Array.isArray(r)) {
    for (const row of r) {
      byTcd[row.LOW] = byTcd[row.LOW] || [];
      if (!byTcd[row.LOW].includes(row.AGR_NAME)) byTcd[row.LOW].push(row.AGR_NAME);
    }
  }
  out.roles[srv] = byTcd;
}

// 9. TADIR check for all COA objects in DEV
out.tadir_dev = await getRows('dev', 'TADIR', ['OBJECT','OBJ_NAME','DEVCLASS'], [
  `PGMID = 'R3TR' AND (OBJ_NAME LIKE 'ZQMI_COA%'`,
  `OR OBJ_NAME LIKE 'ZMAP_COA%' OR OBJ_NAME LIKE 'ZQMF_COA%'`,
  `OR OBJ_NAME IN ('ZQM001A','ZQM001B','ZQM002','ZQM003','ZQM004',`,
  `'ZQMI_PENDING_BARRIER','ZLOG_COA','ZLOG_PRT_COA','ZMAP_GLOBAL'))`
]);

console.log(JSON.stringify(out, null, 2));
process.exit(0);
