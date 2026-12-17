import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table, call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
export async function use(s) { await serverManager.loadConfig(); await serverManager.setActiveServer(s); }
export const rt = async (table, f, where) => { const r = await read_table({ table, fields: f.split(','), where, rowcount: 0 }); return r.data || r.rows || r; };
export const inw = (f, a) => [`${f} IN (`, ...a.map((x, i) => `'${x}'${i < a.length - 1 ? ',' : ''}`), ')'];
export const chunks = (a, n = 20) => { const o = []; for (let i = 0; i < a.length; i += n) o.push(a.slice(i, i + n)); return o; };
export async function rtIn(table, f, field, vals, extra = []) { const out = []; for (const c of chunks([...new Set(vals)])) { if (!c.length) continue; out.push(...await rt(table, f, [...(extra.length ? [...extra, 'AND'] : []), ...inw(field, c)])); } return out; }
export { call_function };
