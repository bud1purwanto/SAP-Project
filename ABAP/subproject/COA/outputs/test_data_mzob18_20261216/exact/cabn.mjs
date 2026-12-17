import { use, rt, rtIn } from './lib.mjs'; import { readFileSync } from 'node:fs';
const M = JSON.parse(readFileSync('manifest.json'));
const at = [...new Set(M.AUSP.map(a => a.ATINN))];
const kl = [...new Set(M.KSSK.map(a => a.CLINT))];
const res = {};
for (const s of ['prod', process.argv[2]]) { await use(s); res[s] = { cabn: await rtIn('CABN', 'ATINN,ATNAM', 'ATINN', at), klah: await rtIn('KLAH', 'CLINT,CLASS,KLART', 'CLINT', kl) }; }
const [p, t] = ['prod', process.argv[2]];
const tm = Object.fromEntries(res[t].cabn.map(c => [c.ATINN, c.ATNAM]));
for (const c of res[p].cabn) if (tm[c.ATINN] !== c.ATNAM) console.log('ATINN diff', c.ATINN, c.ATNAM, '->', tm[c.ATINN]);
const tk = Object.fromEntries(res[t].klah.map(c => [c.CLINT, c.CLASS]));
for (const c of res[p].klah) if (tk[c.CLINT] !== c.CLASS) console.log('CLINT diff', c.CLINT, c.CLASS, '->', tk[c.CLINT]);
console.log('ATINN', at.length, 'CLINT', kl.length, JSON.stringify(res[p].klah));
process.exit(0);
