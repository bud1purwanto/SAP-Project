// Isi ZMAP_COA_HDR_COL / ZMAP_COA_HDR_CST (mapping header COA Export) di sandbox-new / DEV (--server).
// Sumber: 02_Batch_List___Header_COA.xlsx sheet "Map Header" (mbak Alfa, 1 Des 2026),
// KUNNR PRD lihat docs/MAPPING_HEADER_EXPORT_PRD_20261201.md.
// Usage: node load_coa_hdr_map.mjs [--force] [--print-prd] [--server "Development AIX"]
//   default     : group + customer PRD yang KUNNR-nya ada di KNA1 sandbox (nomor sama dengan PRD)
//   --print-prd : hanya cetak baris data PRD (untuk upload saat go-live), tidak menulis apa pun
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const MAIN = [['CUSTOMER_NAME', 'Customer Name'], ['PO_NUMBER', 'PO Number'], ['PI_NUMBER', 'PI Number'],
  ['PRODUCT', 'Product'], ['QUANTITY', 'Quantity']];
const EXTRA = { CONTAINER_NUMBER: 'Container Number', DELIVERY_DATE: 'Delivery Date', THICKNESS: 'Thickness',
  GRAMMAGE: 'Grammage', RAW_MATERIAL_CODE: 'Raw Material Code', LC_NUMBER: 'LC Number', WIDTH: 'Width',
  DATE_SHIPPED: 'Date Goods Shipped', PART_NUMBER: '#Part', MANUFACTURER: 'Manufacturer', SHELF_LIFE: 'Shelf Life' };
// group -> field tambahan (urutan = urutan cetak)
export const GROUPS = {
  'EXP-G': [],
  'EXP-CONT': ['CONTAINER_NUMBER'],
  'EXP-DDAT': ['DELIVERY_DATE'],
  'EXP-THK-GRM': ['THICKNESS', 'GRAMMAGE'],
  'EXP-RAW': ['RAW_MATERIAL_CODE'],
  'EXP-LC': ['LC_NUMBER'],
  'EXP-WID-SHP': ['WIDTH', 'DATE_SHIPPED'],
  'EXP-PART': ['PART_NUMBER'],
  'EXP-WID-MFR': ['WIDTH', 'MANUFACTURER'],
  'EXP-WID': ['WIDTH'],
  'EXP-LIF': ['SHELF_LIFE'],
};
// KUNNR Production AIX -> group
export const CST_PRD = {
  '1800000002': 'EXP-CONT', '1800000005': 'EXP-CONT', '1141100319': 'EXP-CONT', '1141100353': 'EXP-CONT',
  '1141100044': 'EXP-CONT', '1800000006': 'EXP-CONT',
  '1141100551': 'EXP-DDAT', '1141100081': 'EXP-THK-GRM', '1141100082': 'EXP-RAW',
  '1141100071': 'EXP-LC', '1141100079': 'EXP-LC', '1141100443': 'EXP-WID-SHP',
  '1141100208': 'EXP-PART', '1141100239': 'EXP-WID-MFR', '1141100236': 'EXP-WID', '1141100131': 'EXP-LIF',
};

const cols = [];
for (const [g, ex] of Object.entries(GROUPS)) {
  [...MAIN, ...ex.map(f => [f, EXTRA[f]])].forEach(([f, l], i) => cols.push([g, f, l, String(i + 1).padStart(2, '0')]));
}
if (process.argv.includes('--print-prd')) {
  console.log('ZMAP_COA_HDR_COL (COA_GRP;FIELD_NAME;FIELD_LABEL;SEQ_NO;ACTIVE)');
  for (const c of cols) console.log([...c, 'X'].join(';'));
  console.log('ZMAP_COA_HDR_CST (KUNNR;COA_GRP)');
  for (const [k, g] of Object.entries(CST_PRD)) console.log(`${k};${g}`);
  process.exit(0);
}

const force = process.argv.includes('--force');
const si = process.argv.indexOf('--server');
const SRV = si > 0 ? process.argv[si + 1] : 'sandbox-new';
if (/prod/i.test(SRV)) throw new Error('Bukan untuk Production: isi lewat ZQM001');
await serverManager.loadConfig(); await serverManager.setActiveServer(SRV);
console.log('server', SRV);
const read = async (t, f) => ((await call_function({ function_name: 'RFC_READ_TABLE', parameters: {
  QUERY_TABLE: t, DELIMITER: '|', FIELDS: f.map(x => ({ FIELDNAME: x })) } })).result?.DATA || []);
for (const t of ['ZMAP_COA_HDR_COL', 'ZMAP_COA_HDR_CST']) {
  const n = (await read(t, ['MANDT'])).length;
  if (n && !force) throw new Error(`${t} sudah berisi ${n} baris (pakai --force)`);
}
// Customer: KUNNR PRD yang ada di KNA1 server tujuan (tidak ditandai hapus)
const CST_SBX = {}, MISSING = [];
for (const [k, g] of Object.entries(CST_PRD)) {
  const r = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: 'KNA1', DELIMITER: '|',
    FIELDS: [{ FIELDNAME: 'NAME1' }], OPTIONS: [{ TEXT: `KUNNR = '${k}' AND LOEVM = ' '` }] } });
  const row = r.result?.DATA?.[0];
  if (row) { CST_SBX[k] = g; console.log('assign', k, row.WA.trim(), '->', g); } else MISSING.push(k);
}
if (MISSING.length) console.log('tidak ada di KNA1 ' + SRV + ':', MISSING.join(', '));
const esc = s => s.replace(/'/g, "''");
const L = ['REPORT ZTMP_COA_HDR_LOAD.',
  'DATA: LT_C TYPE TABLE OF ZMAP_COA_HDR_COL, LS_C TYPE ZMAP_COA_HDR_COL,',
  '      LT_K TYPE TABLE OF ZMAP_COA_HDR_CST, LS_K TYPE ZMAP_COA_HDR_CST.'];
for (const [g, f, l, s] of cols) {
  L.push('CLEAR LS_C.', `LS_C-COA_GRP = '${g}'.`, `LS_C-FIELD_NAME = '${f}'.`, `LS_C-FIELD_LABEL = '${esc(l)}'.`,
    `LS_C-SEQ_NO = '${s}'.`, "LS_C-COL_SIZE = 'M'.", "LS_C-ACTIVE = 'X'.",
    'LS_C-AENAM = SY-UNAME. LS_C-AEDAT = SY-DATUM.', 'LS_C-AEZET = SY-UZEIT.', 'APPEND LS_C TO LT_C.');
}
for (const [k, g] of Object.entries(CST_SBX)) {
  L.push('CLEAR LS_K.', `LS_K-KUNNR = '${k}'.`, `LS_K-COA_GRP = '${g}'.`,
    'LS_K-AENAM = SY-UNAME. LS_K-AEDAT = SY-DATUM.', 'LS_K-AEZET = SY-UZEIT.', 'APPEND LS_K TO LT_K.');
}
L.push('DELETE FROM ZMAP_COA_HDR_COL WHERE COA_GRP <> SPACE.',
  'DELETE FROM ZMAP_COA_HDR_CST WHERE KUNNR <> SPACE.',
  'INSERT ZMAP_COA_HDR_COL FROM TABLE LT_C.', "WRITE: / 'COL', SY-SUBRC, SY-DBCNT.",
  'INSERT ZMAP_COA_HDR_CST FROM TABLE LT_K.', "WRITE: / 'CST', SY-SUBRC, SY-DBCNT.", 'COMMIT WORK.');
for (const l of L) if (l.length > 72) throw new Error('Line too long: ' + l);
const r = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: L.map(LINE => ({ LINE })) } });
console.log((r.result?.WRITES || []).map(w => w.ZEILE).join(' | '), r.result?.ERRORMESSAGE || '');
console.log('group', Object.keys(GROUPS).length, 'baris kolom', cols.length, 'customer', Object.keys(CST_SBX).length);
process.exit(0);
