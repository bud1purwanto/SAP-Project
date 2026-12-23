// generic full-row reader using RFC_READ_TABLE offsets
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { use, chunks } from './lib.mjs';
export { use };
const ddCache = {};
async function raw(table, fields, options, rowcount = 0) {
  const client = serverManager.getClient();
  const res = await client.invoke('RFC_READ_TABLE', { QUERY_TABLE: table, DELIMITER: '', ROWCOUNT: rowcount, OPTIONS: options.map(t => ({ TEXT: t })), FIELDS: fields.map(f => ({ FIELDNAME: f })) });
  const meta = res.result.FIELDS;
  return { meta, rows: res.result.DATA.map(r => { const o = {}; meta.forEach(m => { o[m.FIELDNAME] = r.WA.substr(Number(m.OFFSET), Number(m.LENGTH)).replace(/\s+$/, ''); }); return o; }) };
}
export async function dd(table) {
  if (ddCache[table]) return ddCache[table];
  const { rows } = await raw('DD03L', ['FIELDNAME', 'KEYFLAG', 'LENG', 'INTTYPE', 'POSITION', 'DATATYPE', 'DECIMALS'], [`TABNAME = '${table}' AND AS4LOCAL = 'A'`]);
  const f = rows.filter(r => !r.FIELDNAME.startsWith('.') && r.DATATYPE !== 'CLNT' && r.INTTYPE).sort((a, b) => a.POSITION - b.POSITION);
  return (ddCache[table] = f);
}
const outLen = (f) => { const l = Number(f.LENG); switch (f.INTTYPE) { case 'P': return l + 2; case 'F': return 24; case 'I': return 11; case 'b': return 3; case 's': return 6; case 'X': return l * 2; case 'g': case 'y': return 9999; default: return l; } };
// where: array of option lines; returns array of full rows
export async function readFull(table, where) {
  const f = await dd(table);
  const keys = f.filter(x => x.KEYFLAG === 'X').map(x => x.FIELDNAME);
  const keyLen = f.filter(x => x.KEYFLAG === 'X').reduce((s, x) => s + outLen(x), 0);
  const groups = []; let cur = [], len = keyLen;
  for (const x of f.filter(x => x.KEYFLAG !== 'X')) {
    const l = outLen(x); if (l > 400) continue; // skip strings
    if (len + l > 500) { groups.push(cur); cur = []; len = keyLen; }
    cur.push(x.FIELDNAME); len += l;
  }
  if (cur.length || !groups.length) groups.push(cur);
  const merged = new Map();
  for (const g of groups) {
    const { rows } = await raw(table, [...keys, ...g], where);
    for (const r of rows) { const k = keys.map(x => r[x]).join('\u0001'); merged.set(k, { ...(merged.get(k) || {}), ...r }); }
  }
  return [...merged.values()];
}
export async function readFullIn(table, field, vals, extra = []) {
  const out = []; const inw = (a) => [`${field} IN (`, ...a.map((x, i) => `'${x}'${i < a.length - 1 ? ',' : ''}`), ')'];
  for (const c of chunks([...new Set(vals)], 25)) out.push(...await readFull(table, [...extra, ...(extra.length ? ['AND'] : []), ...inw(c)]));
  return out;
}
