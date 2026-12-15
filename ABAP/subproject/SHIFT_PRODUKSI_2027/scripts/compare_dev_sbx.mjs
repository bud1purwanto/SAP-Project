/** Read-only: compare project 47 programs (+Z includes) Development AIX vs Sandbox New Company. */
import { createHash } from 'node:crypto';
import { writeFileSync, mkdirSync } from 'node:fs';
import { HANDLERS } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
const roots = process.argv.slice(3).length ? process.argv.slice(3) : ['ZMMF_SCARP', 'ZPPR_JR_DAILY_PROCESS_CV_TH_LM', 'ZPPR_JR_DAILY_PRC_CV_TH_LM_TTE',
  'ZTPPR_JR_DAILY_PROCESS_CV_TH', 'ZPPR_SLITTING_REKAP_PC_V2', 'ZPPR_SLITTING_REKAP_PC_TTE_V2'];
const outDir = process.argv[2]; mkdirSync(outDir, { recursive: true });
const hash = l => createHash('sha256').update(l.join('\n')).digest('hex');
async function use(ref, sid) {
  await HANDLERS.set_active_server({ server_ref: ref });
  const s = await HANDLERS.get_system_info({}); if (s.sid !== sid) throw new Error(`${ref} sid ${s.sid}`);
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
  return Array.from(out, l => (l ?? '').trimEnd());
}
const incOf = src => [...new Set(src.map(l => l.match(/^\s*INCLUDE\s+([ZY]\w+)\s*\./i)?.[1]?.toUpperCase()).filter(Boolean))];
const res = [];
for (const root of roots) {
  await use('Development AIX', 'TRD');
  const devRoot = await readSource(root);
  const objs = [root, ...incOf(devRoot ?? [])];
  const dev = {}; for (const o of objs) dev[o] = o === root ? devRoot : await readSource(o);
  await use('sandbox-new', 'TRS');
  for (const o of objs) {
    const sbx = await readSource(o);
    const same = dev[o] && sbx && hash(dev[o]) === hash(sbx);
    if (dev[o]) writeFileSync(`${outDir}/${o}_DEV_AIX.abap`, dev[o].join('\n'));
    if (sbx) writeFileSync(`${outDir}/${o}_SANDBOX_NEW.abap`, sbx.join('\n'));
    res.push({ root, object: o, dev: dev[o]?.length ?? null, sbx: sbx?.length ?? null, same });
    console.log(JSON.stringify(res.at(-1)));
  }
}
writeFileSync(`${outDir}/compare.json`, JSON.stringify(res, null, 1));
