import { use, rt } from './lib.mjs';
for (const s of ['prod', 'sandbox-new', 'Development AIX']) { await use(s);
 const t = await rt('CAWNT', 'ATZHL,ATWTB', ["ATINN = '0000000811' AND SPRAS = 'E'", "AND ATWTB IN ('MZOB-18','1MZOB-18','VOB-18')"]);
 const z = t.map(x => x.ATZHL);
 const c = z.length ? await rt('CAWN', 'ATZHL,ATWRT', ["ATINN = '0000000811'", 'AND ATZHL IN (', z.map(x => `'${x}'`).join(','), ')']) : [];
 console.log(s, JSON.stringify(t), JSON.stringify(c)); }
process.exit(0);
