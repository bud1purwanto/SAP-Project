// Read-only: jumlah DO/item/batch per hari yang materialnya ada di ZMAP_COA (PRD)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Production AIX');
const read = async (tb, f, w = [], rows = 0) => ((await call_function({ function_name: 'RFC_READ_TABLE', parameters: {
  QUERY_TABLE: tb, DELIMITER: '|', ROWCOUNT: rows, FIELDS: f.map(x => ({ FIELDNAME: x })), OPTIONS: w.map(x => ({ TEXT: x })) } })).result?.DATA || []).map(r => r.WA.split('|').map(s => s.trim()));
const mapMat = new Set((await read('ZMAP_COA', ['MATNR'])).map(r => r[0]));
console.log('material di ZMAP_COA', mapMat.size);
for (const d of ['20261213','20261215','20261216']) {
  const dos = (await read('LIKP', ['VBELN'], [`ERDAT = '${d}'`])).map(r => r[0]);
  let items = 0, film = 0, filmDO = new Set(), batches = new Set(), nomapMat = new Set(), filmLikeDO = new Set();
  for (let i = 0; i < dos.length; i += 40) {
    const chunk = dos.slice(i, i + 40);
    const w = chunk.map((v, k) => (k ? `OR VBELN = '${v}'` : `( VBELN = '${v}'`)); w[w.length - 1] += ' )';
    const rows = await read('LIPS', ['VBELN', 'MATNR', 'CHARG'], [...w, "AND CHARG <> ''"]);
    for (const [v, m, c] of rows) {
      items++;
      if (/^S[RS]/.test(m)) { filmLikeDO.add(v); if (!mapMat.has(m)) nomapMat.add(m); }
      if (mapMat.has(m)) { film++; filmDO.add(v); batches.add(m + c); }
    }
  }
  console.log(JSON.stringify({ day: d, DO_all: dos.length, lips_batch_rows: items, DO_material_mapping: filmDO.size, rows_mapping: film, batch_unik: batches.size, DO_film_SR_SS: filmLikeDO.size, material_SR_SS_tanpa_mapping: [...nomapMat] }));
}
await serverManager.setActiveServer('sandbox-new');
process.exit(0);
