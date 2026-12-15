/** Read-only: semua include (D010INC, rekursif, union DEV+SBX) project 47, DEV AIX vs sandbox-new. */
import { createHash } from 'node:crypto';
import { writeFileSync, mkdirSync } from 'node:fs';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const outDir = process.argv[2]; mkdirSync(outDir, { recursive: true });
const roots = process.argv.slice(3);
const hash = l => createHash('sha256').update(l.join('\n')).digest('hex');
async function use(ref, sid) { await HANDLERS.set_active_server({ server_ref: ref });
  const s = await HANDLERS.get_system_info({}); if (s.sid !== sid) throw new Error(`${ref} sid ${s.sid}`); }
async function incs(root) {
  const r = await HANDLERS.read_table({ table: 'D010INC', fields: ['INCLUDE'], where: [`MASTER = '${root}'`], rowcount: 5000 });
  const rows = r.rows; if (!rows) throw new Error(JSON.stringify(r).slice(0,300));
  return rows.map(x => x.INCLUDE).filter(n => /^[ZY]/.test(n));
}
async function readSource(o) {
  const a = ['REPORT ZTMP_SHIFT_READ.', 'DATA: T TYPE TABLE OF STRING, S TYPE STRING, O TYPE STRING,',
    '      N(6) TYPE N, P TYPE I, L TYPE I, X TYPE I.', `READ REPORT '${o}' INTO T.`,
    "IF SY-SUBRC <> 0. WRITE / 'NOSRC'. RETURN. ENDIF.", 'LOOP AT T INTO S.',
    '  N = SY-TABIX. L = STRLEN( S ). P = 0.', '  DO.', '    X = L - P. IF X > 60. X = 60. ENDIF.',
    '    IF X > 0. O = S+P(X). ELSE. CLEAR O. ENDIF.', "    CONCATENATE '#' N '|' O '~' INTO O RESPECTING BLANKS.",
    '    WRITE / O.', '    P = P + 60. IF P >= L. EXIT. ENDIF.', '  ENDDO.', 'ENDLOOP.'];
  const r = await HANDLERS.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: a.map(LINE => ({ LINE })) } });
  const d = r.result; if (d.ERRORMESSAGE) throw new Error(d.ERRORMESSAGE);
  if ((d.WRITES ?? []).some(w => w.ZEILE.trim() === 'NOSRC')) return null;
  const out = [];
  for (const row of d.WRITES ?? []) { const m = row.ZEILE.match(/^#\s*(\d+)\|([\s\S]*)~\s*$/); const i = Number(m[1]) - 1; out[i] = (out[i] ?? '') + m[2]; }
  return Array.from(out, l => l ?? '');   // tanpa trimEnd: spasi trailing ikut dibandingkan
}
const res = [];
for (const root of roots) {
  await use('Development AIX', 'TRD'); const di = await incs(root);
  await use('sandbox-new', 'TRS'); const si = await incs(root);
  const objs = [...new Set([root, ...di, ...si])];
  await use('Development AIX', 'TRD'); const dev = {}; for (const o of objs) dev[o] = await readSource(o);
  await use('sandbox-new', 'TRS');
  for (const o of objs) {
    const sbx = await readSource(o);
    const same = !!(dev[o] && sbx && hash(dev[o]) === hash(sbx));
    if (dev[o]) writeFileSync(`${outDir}/${o}_DEV_AIX.abap`, dev[o].join('\n'));
    if (sbx) writeFileSync(`${outDir}/${o}_SANDBOX_NEW.abap`, sbx.join('\n'));
    res.push({ root, object: o, inDevList: o === root || di.includes(o), inSbxList: o === root || si.includes(o), dev: dev[o]?.length ?? null, sbx: sbx?.length ?? null, same });
    console.log(JSON.stringify(res.at(-1)));
  }
}
writeFileSync(`${outDir}/compare.json`, JSON.stringify(res, null, 1));
