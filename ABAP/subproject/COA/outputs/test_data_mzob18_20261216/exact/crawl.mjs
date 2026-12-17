import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { read_table } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
import { writeFileSync } from 'node:fs';
await serverManager.loadConfig(); await serverManager.setActiveServer('prod');
const rt = async (table, f, where) => { const r = await read_table({ table, fields: f.split(','), where, rowcount: 0 }); return r.data || r.rows || r; };
const inw = (f, a) => [`${f} IN (`, ...a.map((x, i) => `'${x}'${i < a.length - 1 ? ',' : ''}`), ')'];
const chunks = (a, n = 20) => { const o = []; for (let i = 0; i < a.length; i += n) o.push(a.slice(i, i + n)); return o; };
const lips = await rt('LIPS', 'CHARG', ["VBELN = '0085461246' AND PSTYV = 'ZB'"]);
let todo = lips.map(r => r.CHARG); const seen = new Set(); const orders = new Set(); const mseg = []; const edges = [];
for (let depth = 0; depth < 8 && todo.length; depth++) {
  const next = new Set();
  todo = todo.filter(b => !seen.has(b)); todo.forEach(b => seen.add(b));
  for (const c of chunks(todo)) {
    const ms = await rt('MSEG', 'MBLNR,MJAHR,ZEILE,BWART,MATNR,WERKS,CHARG,AUFNR,SMBLN,MENGE', inw('CHARG', c));
    mseg.push(...ms);
    const ords = [...new Set(ms.filter(m => ['101', '102'].includes(m.BWART) && m.AUFNR).map(m => m.AUFNR))].filter(o => !orders.has(o));
    ords.forEach(o => orders.add(o));
    if (ords.length) {
      const af = await rt('AFPO', 'AUFNR,MILL_OC_AUFNR_U', inw('AUFNR', ords));
      const af2 = await rt('AFPO', 'AUFNR,MILL_OC_AUFNR_U', inw('MILL_OC_AUFNR_U', ords));
      const allo = new Set([...ords, ...af.map(a => a.MILL_OC_AUFNR_U).filter(x => x && x.trim()), ...af2.map(a => a.AUFNR)]);
      allo.forEach(o => orders.add(o));
      for (const oc of chunks([...allo])) {
        const cm = await rt('MSEG', 'MBLNR,MJAHR,ZEILE,BWART,MATNR,WERKS,CHARG,AUFNR,SMBLN,MENGE', inw('AUFNR', oc));
        mseg.push(...cm);
        cm.filter(m => ['261', '262', '901', '902', '101'].includes(m.BWART) && m.CHARG).forEach(m => next.add(m.CHARG));
      }
    }
    const mc = await rt('MCH1', 'MATNR,CHARG,LICHA', inw('CHARG', c));
    mc.filter(m => m.LICHA && m.LICHA.trim()).forEach(m => { next.add(m.LICHA.trim()); edges.push(['LICHA', m.CHARG, m.LICHA]); });
  }
  console.log('depth', depth, 'batches', seen.size, 'orders', orders.size, 'mseg', mseg.length, 'next', next.size);
  todo = [...next];
}
writeFileSync('crawl.json', JSON.stringify({ batches: [...seen], orders: [...orders], mseg, edges }));
process.exit(0);
