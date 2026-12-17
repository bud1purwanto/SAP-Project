import { use, readFull } from './full.mjs'; import { readFileSync, writeFileSync } from 'node:fs';
await use('prod'); const M = JSON.parse(readFileSync('manifest.json'));
M.CAWN = await readFull('CAWN', ["ATINN = '0000000811' AND ATZHL IN ('0432','1880','0838')"]);
M.CAWNT = await readFull('CAWNT', ["ATINN = '0000000811' AND ATZHL IN ('0432','1880','0838')"]);
console.log(M.CAWN.length, M.CAWNT.length, JSON.stringify(M.CAWN[0]));
writeFileSync('manifest.json', JSON.stringify(M)); process.exit(0);
