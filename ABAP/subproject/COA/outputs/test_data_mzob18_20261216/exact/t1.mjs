import { use, readFull } from './full.mjs';
await use('prod');
const r = await readFull('QAMR', ["PRUEFLOS = '050001568884'"]); console.log(r.length, JSON.stringify(r.slice(0,2)));
const l = await readFull('LIPS', ["VBELN = '0085461246' AND POSNR = '000010'"]); console.log(JSON.stringify(l));
process.exit(0);
