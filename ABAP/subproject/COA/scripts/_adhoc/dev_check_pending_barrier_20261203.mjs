// Cek ZQMI_PENDING_BARRIER dan CR terbaru di DEV, baca saja (3 Des 2026)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('Development AIX');
const rt = async (t, w, f) => { try { const r = await call_function({ function_name: 'RFC_READ_TABLE', parameters: { QUERY_TABLE: t, DELIMITER: '|', OPTIONS: w.map(TEXT => ({ TEXT })), FIELDS: f.map(FIELDNAME => ({ FIELDNAME })) } }); return (r.result?.DATA || []).map(x => x.WA.split('|').map(s => s.trim()).join(' | ')); } catch (e) { return ['ERR ' + e.message]; } };
console.log('E071 PENDING_BARRIER', await rt('E071', ["OBJ_NAME LIKE 'ZQMI_PENDING_BARRIER%'"], ['TRKORR','AS4POS','PGMID','OBJECT','OBJ_NAME','LOCKFLAG']));
console.log('TLOCK', await rt('TLOCK', ["LOCKKEY LIKE '%ZQMI_PENDING_BARRIER%'"], ['OBJECT','LOCKKEY','TRKORR']));
console.log('REPOSRC', await rt('REPOSRC', ["PROGNAME = 'ZQMI_PENDING_BARRIER'"], ['PROGNAME','R3STATE','UNAM','UDAT','UTIME']));
console.log('TADIR', await rt('TADIR', ["OBJ_NAME LIKE 'ZQMI_PENDING_BARRIER%'"], ['PGMID','OBJECT','OBJ_NAME','DEVCLASS']));
console.log('E070 terbaru', await rt('E070', ["TRKORR >= 'TRDK924970'", "AND TRFUNCTION IN ('K','S')"], ['TRKORR','TRFUNCTION','TRSTATUS','AS4USER','AS4DATE','AS4TIME','STRKORR']));
console.log('E07T', await rt('E07T', ["TRKORR >= 'TRDK924970'"], ['TRKORR','AS4TEXT']));
console.log('E071 task 976', await rt('E071', ["TRKORR = 'TRDK924976'"], ['AS4POS','PGMID','OBJECT','OBJ_NAME','LOCKFLAG']));
process.exit(0);
