import { use, rt } from './lib.mjs';
const [srv, b] = process.argv.slice(2); await use(srv);
const g = await rt('AUFM', 'MBLNR,MJAHR,ZEILE,AUFNR,BWART', [`CHARG = '${b}' AND BWART = '101'`]);
console.log('GR', JSON.stringify(g));
for (const o of [...new Set(g.map(x => x.AUFNR))]) {
  const af = await rt('AFPO', 'AUFNR,POSNR,MILL_OC_AUFNR_U', [`MILL_OC_AUFNR_U = '${o}'`]); console.log(' AFPO', JSON.stringify(af));
  for (const c of [...new Set(af.map(x => x.AUFNR))]) {
    const m = await rt('MSEG', 'MBLNR,MJAHR,ZEILE,BWART,MATNR,CHARG,SMBLN', [`AUFNR = '${c}'`]);
    console.log('  ', c, JSON.stringify(m.filter(x => x.MATNR.startsWith('JR') || x.MATNR.startsWith('SR'))));
  }
}
process.exit(0);
