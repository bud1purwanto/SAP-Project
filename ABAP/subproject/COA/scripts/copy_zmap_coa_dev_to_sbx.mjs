// Upsert (merge via MODIFY) data ZMAP_COA dari DEV (TRD 130) ke sandbox-new (TRS 130).
// Usage: node scripts/copy_zmap_coa_dev_to_sbx.mjs
import { writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const SOURCE = 'dev';
const TARGET = 'sandbox-new';
if (TARGET !== 'sandbox-new') {
  throw new Error('Target write wajib sandbox-new!');
}

const FIELDS = [
  'MATNR', 'MIC', 'KUNNR', 'MIC_DESC', 'LOWER_LIMIT', 'UPPER_LIMIT',
  'UOM', 'METHOD', 'MAPPING', 'SEQ_NO', 'CPUDT', 'CPUTM', 'USNAM',
  'TERM1', 'AEDAT', 'PSOTM', 'AENAM', 'TERM2', 'DELETION',
];
const DELIM = '\x1F';
const BACKUP_PATH = '/data/Projects/SAP/ABAP/subproject/COA/outputs/ZMAP_COA_sandbox_new_TRS_before_upsert_20261207.json';

function esc(s) {
  return s.replace(/'/g, "''");
}

function makeKey(row) {
  return [row[0].trim(), row[1].trim(), row[2].trim()].join('|');
}

function emitFieldAssign(lines, field, rawVal) {
  if (rawVal === '') return;
  const single = `LS-${field} = '${esc(rawVal)}'.`;
  if (single.length <= 72) {
    lines.push(single);
    return;
  }
  // Pecah string agar setiap baris <= 72 char (ABAP 7.31)
  const chunks = [];
  let idx = 0;
  while (idx < rawVal.length) {
    let take = Math.min(20, rawVal.length - idx);
    // Hindari memotong tepat setelah spasi agar CONCATENATE tidak kehilangan spasi
    while (idx + take < rawVal.length && rawVal[idx + take - 1] === ' ' && take > 1) {
      take--;
    }
    chunks.push(rawVal.slice(idx, idx + take));
    idx += take;
  }
  lines.push(`LS-${field} = '${esc(chunks[0])}'.`);
  for (let i = 1; i < chunks.length; i++) {
    const stmt = `CONCATENATE LS-${field} '${esc(chunks[i])}'`;
    const into = `INTO LS-${field} RESPECTING BLANKS.`;
    if (`${stmt} ${into}`.length <= 72) {
      lines.push(`${stmt} ${into}`);
    } else {
      lines.push(stmt);
      lines.push(`  ${into}`);
    }
  }
}

async function readAll(srv) {
  await serverManager.setActiveServer(srv);
  const res = await call_function({
    function_name: 'RFC_READ_TABLE',
    parameters: {
      QUERY_TABLE: 'ZMAP_COA',
      DELIMITER: DELIM,
      FIELDS: FIELDS.map((FIELDNAME) => ({ FIELDNAME })),
    },
  });
  if (res.error) throw new Error(`${srv} RFC_READ_TABLE error: ${res.error}`);
  const rows = (res.result?.DATA || []).map((d, idx) => {
    const cols = d.WA.split(DELIM).map((v) => v.trimEnd());
    if (cols.length !== FIELDS.length) {
      throw new Error(`${srv} row ${idx} col count ${cols.length} != ${FIELDS.length}`);
    }
    return cols;
  });
  return rows;
}

await serverManager.loadConfig();

const devRows = await readAll(SOURCE);
const sbxBeforeRows = await readAll(TARGET);

console.log(`Initial counts -> ${SOURCE}: ${devRows.length}, ${TARGET}: ${sbxBeforeRows.length}`);
if (devRows.length !== 260) {
  throw new Error(`Expected 260 rows in ${SOURCE}, got ${devRows.length}`);
}
if (sbxBeforeRows.length !== 89) {
  throw new Error(`Expected 89 rows in ${TARGET}, got ${sbxBeforeRows.length}`);
}

const devMap = new Map(devRows.map((r) => [makeKey(r), r]));
const sbxBeforeMap = new Map(sbxBeforeRows.map((r) => [makeKey(r), r]));
const sbxOnlyBefore = sbxBeforeRows.filter((r) => !devMap.has(makeKey(r)));
console.log(`Sandbox-only rows to preserve: ${sbxOnlyBefore.length}`);

// Simpan backup sebelum write
const backupPayload = {
  timestamp: new Date().toISOString(),
  server: TARGET,
  sid: 'TRS',
  client: '130',
  table: 'ZMAP_COA',
  row_count: sbxBeforeRows.length,
  fields: FIELDS,
  rows: sbxBeforeRows,
};
writeFileSync(BACKUP_PATH, JSON.stringify(backupPayload, null, 2));
console.log(`Backup saved: ${BACKUP_PATH}`);

// Upsert per batch (40 baris/batch)
const BATCH_SIZE = 40;
await serverManager.setActiveServer(TARGET);

for (let start = 0; start < devRows.length; start += BATCH_SIZE) {
  const batch = devRows.slice(start, start + BATCH_SIZE);
  const lines = [
    'REPORT ZTMP_ZMAP_COA_UPSERT.',
    'DATA: LT TYPE TABLE OF ZMAP_COA,',
    '      LS TYPE ZMAP_COA.',
  ];
  for (const row of batch) {
    lines.push('CLEAR LS.');
    FIELDS.forEach((f, i) => emitFieldAssign(lines, f, row[i]));
    lines.push('APPEND LS TO LT.');
  }
  lines.push(
    'MODIFY ZMAP_COA FROM TABLE LT.',
    'IF SY-SUBRC <> 0.',
    '  ROLLBACK WORK.',
    "  WRITE: / 'ERR', SY-SUBRC.",
    '  RETURN.',
    'ENDIF.',
    'COMMIT WORK AND WAIT.',
    "WRITE: / 'OK', SY-DBCNT."
  );

  for (const l of lines) {
    if (l.length > 72) {
      throw new Error(`PROGTAB line > 72 chars (${l.length}): ${l}`);
    }
  }

  const r = await call_function({
    function_name: 'RFC_ABAP_INSTALL_AND_RUN',
    parameters: { PROGRAM: lines.map((LINE) => ({ LINE })) },
  });
  if (r.error || r.result?.ERRORMESSAGE) {
    throw new Error(`Batch ${start} error: ${r.error || r.result?.ERRORMESSAGE}`);
  }
  const out = (r.result?.WRITES || []).map((w) => w.ZEILE.replace(/ +/g, ' ').trim()).join(' | ');
  console.log(`Batch ${start + 1}-${start + batch.length}: ${out}`);
  if (!out.startsWith('OK')) {
    throw new Error(`Batch ${start} unexpected output: ${out}`);
  }
}

// Verifikasi ulang dari sandbox-new
const sbxAfterRows = await readAll(TARGET);
const sbxAfterMap = new Map(sbxAfterRows.map((r) => [makeKey(r), r]));
console.log(`Final count in ${TARGET}: ${sbxAfterRows.length}`);

let devMismatch = 0;
for (const [k, dRow] of devMap) {
  const aRow = sbxAfterMap.get(k);
  if (!aRow) {
    devMismatch++;
    console.error('MISSING DEV KEY:', k);
    continue;
  }
  for (let i = 0; i < FIELDS.length; i++) {
    if (dRow[i] !== aRow[i]) {
      devMismatch++;
      console.error(`DEV MISMATCH ${k} [${FIELDS[i]}]: dev=${JSON.stringify(dRow[i])} sbx=${JSON.stringify(aRow[i])}`);
    }
  }
}

let sbxOnlyMismatch = 0;
for (const sRow of sbxOnlyBefore) {
  const k = makeKey(sRow);
  const aRow = sbxAfterMap.get(k);
  if (!aRow) {
    sbxOnlyMismatch++;
    console.error('MISSING SBX-ONLY KEY:', k);
    continue;
  }
  for (let i = 0; i < FIELDS.length; i++) {
    if (sRow[i] !== aRow[i]) {
      sbxOnlyMismatch++;
      console.error(`SBX-ONLY MISMATCH ${k} [${FIELDS[i]}]: before=${JSON.stringify(sRow[i])} after=${JSON.stringify(aRow[i])}`);
    }
  }
}

console.log(`Verification -> total=${sbxAfterRows.length}, devMismatch=${devMismatch}, sbxOnlyMismatch=${sbxOnlyMismatch}`);
if (sbxAfterRows.length !== 335 || devMismatch !== 0 || sbxOnlyMismatch !== 0) {
  throw new Error('Verification failed!');
}
console.log('ALL VERIFIED OK (335 rows, 0 mismatch).');
process.exit(0);
