// Order sumber slitting (PPA2) lewat COR1 BDC, meniru ZPPC_UPLOAD_SLITROLL (ZPP003P).
// usage: node slit_order.mjs '<json: aufnr, matnr, werks, auart, verid, qty, lgort, width, length>'
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
const a = JSON.parse(process.argv[2]);
const servers = {
  dev: { name: 'Development AIX', host: 'trsteccd' },
  'sandbox-new': { name: 'Sandbox New Company', host: 'eccdevli' },
};
const target = servers[a.server];
if (!target) throw new Error('Target bukan server uji yang diizinkan.');
await serverManager.loadConfig();
await serverManager.setActiveServer(target.name);
const info = await call_function({
  function_name: 'RFC_SYSTEM_INFO', parameters: {},
});
if (info.result?.RFCSI_EXPORT?.RFCHOST?.trim() !== target.host) {
  throw new Error('Host RFC tidak cocok dengan target.');
}

const d = new Date(); const pad = n => String(n).padStart(2, '0');
const dt = a.date ?? `${pad(d.getDate())}.${pad(d.getMonth() + 1)}.${d.getFullYear()}`;
const S = (p, n) => ({ PROGRAM: p, DYNPRO: n, DYNBEGIN: 'X' });
const F = (f, v) => ({ FNAM: f, FVAL: v });
const t = [
  S('SAPLCOKO', '5100'), F('BDC_CURSOR', 'CAUFVD-MATNR'), F('BDC_OKCODE', '=ENTK'),
  F('CAUFVD-MATNR', a.matnr), F('CAUFVD-WERKS', a.werks), F('AUFPAR-PI_AUFART', a.auart),
  S('SAPLCOKO', '5115'), F('BDC_OKCODE', '/00'), F('CAUFVD-GAMNG', '1'), F('CAUFVD-GMEIN', 'ROL'),
  F('CAUFVD-GLTRP', dt), F('CAUFVD-GLUZP', '16:00:00'), F('CAUFVD-GSTRP', dt), F('CAUFVD-GSUZP', '08:00:00'),
  ...(a.sel ? [S('SAPLCOSD', '5132'), F('BDC_CURSOR', 'MDFQ-VERID(01)'), F('BDC_OKCODE', '=AUSW')] : []),
  ...(a.steps ?? ['=FREI', '=BU']).flatMap(o => typeof o === 'string' ? [S('SAPLCOKO', '5115'), F('BDC_OKCODE', o)] : [S(o[0], o[1]), F('BDC_OKCODE', o[2]), ...Object.entries(o[3] ?? {}).map(([k, v]) => F(k, v))]),
];

const r = await call_function({ function_name: 'ABAP4_CALL_TRANSACTION', parameters: { TCODE: 'COR1', MODE_VAL: 'N', UPDATE_VAL: 'S', USING_TAB: t } });
const res = r.result ?? r;
console.log('SUBRC', res.SUBRC);
for (const m of res.MESS_TAB || []) console.log(m.MSGTYP, m.MSGID, m.MSGNR, [m.MSGV1, m.MSGV2, m.MSGV3, m.MSGV4].join('|'), m.DYNAME, m.DYNUMB);
process.exit(0);
