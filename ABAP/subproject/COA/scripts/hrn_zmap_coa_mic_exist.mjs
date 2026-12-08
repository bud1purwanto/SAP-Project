// Harness uji F_CREATE_DATA (ZMAP_COA_MIC sandbox-new) dua kali, tanpa commit (ROLLBACK di akhir).
// Usage: node _tmp_hrn_exist.mjs [--nosaved]   (--nosaved = matikan skip SAVED, meniru program lama)
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';
await serverManager.loadConfig(); await serverManager.setActiveServer('sandbox-new');
const P = [];
const L = s => P.push(s);
// teks baris pool yang panjang dipotong <= 60 char per literal
const lit = (v, s) => { L(`CLEAR ${v}.`); for (let i = 0; i < s.length; i += 30) { L(`CONCATENATE ${v}`); L(`'${s.slice(i, i + 30).replace(/'/g, "''")}'`); L(`INTO ${v} RESPECTING BLANKS.`); } };
L('REPORT ZTMP_COA_HRN.');
L('DATA: LT_SRC TYPE STANDARD TABLE OF ABAPTXT255,');
L('      LT_POOL TYPE STANDARD TABLE OF ABAPTXT255,');
L('      LS TYPE ABAPTXT255, LV_IN TYPE C, LV_U TYPE STRING,');
L('      LV_PROG TYPE STRING, LV_MSG TYPE STRING, LV_LIN TYPE I,');
L('      LV_X TYPE STRING.');
L("READ REPORT 'ZMAP_COA_MIC' INTO LT_SRC.");
const head = ['PROGRAM ZPOOL.', 'DATA GRID1 TYPE REF TO CL_GUI_ALV_GRID.'];
for (const h of head) { lit('LV_X', h); L('LS-LINE = LV_X. APPEND LS TO LT_POOL.'); }
// salin blok deklarasi ITAB, V_MSG, FORM F_CREATE_DATA, FORM NORMALIZE_UOM
L('LOOP AT LT_SRC INTO LS.');
L('  LV_U = LS-LINE. TRANSLATE LV_U TO UPPER CASE. CONDENSE LV_U.');
L("  IF LV_U CP 'DATA: BEGIN OF ITAB OCCURS 0*' OR LV_U CP 'DATA: V_MSG*'");
L("     OR LV_U CP 'FORM F_CREATE_DATA*' OR LV_U CP 'FORM NORMALIZE_UOM*'.");
L("    LV_IN = 'X'.");
L('  ENDIF.');
L('  IF LV_IN = SPACE. CONTINUE. ENDIF.');
L("  IF LV_U CP 'COMMIT WORK*'. LS-LINE = 'SY-SUBRC = 0.'. ENDIF.");
L('  APPEND LS TO LT_POOL.');
L("  IF LV_U CP 'DATA: END OF ITAB*' OR LV_U CP 'ENDFORM*'");
L("     OR LV_U CP '*V_OK *TYPE C LENGTH 4.*'.");
L('    CLEAR LV_IN.');
L('  ENDIF.');
L('ENDLOOP.');
const run = [
 'FORM RUN.',
 'DATA: LV_I TYPE I, LS_Z TYPE ZMAP_COA.',
 "ITAB-MATNR = 'SRKPNI'. ITAB-MIC = 'PCDRELTD'. ITAB-KUNNR = '1141000026'.",
 "ITAB-MAPPING = 'JR Base Film'. ITAB-LOWER_LIMIT = '1.4'. ITAB-UPPER_LIMIT = '2'.",
 "ITAB-SEQ_NO = '005'. ITAB-METHOD = 'ASTM TEST'. ITAB-MIC_DESC = 'HRN NEW'. APPEND ITAB.",
 "CLEAR ITAB. ITAB-MATNR = 'SRKPNI'. ITAB-MIC = 'PCDRSHMD'. ITAB-KUNNR = '1141000223'.",
 "ITAB-MAPPING = 'JR Base Film'. ITAB-SEQ_NO = '001'. APPEND ITAB.",
 "CLEAR ITAB. ITAB-MATNR = 'SRKPNI'. ITAB-MIC = 'PKPNFDMZ'. ITAB-KUNNR = '1141000223'.",
 "ITAB-MAPPING = 'SR Converting'. APPEND ITAB.",
 'DO 2 TIMES.',
 ' LV_I = SY-INDEX.',
 ' PERFORM F_CREATE_DATA.',
 ' LOOP AT ITAB.',
 "  WRITE: / 'RUN', LV_I, ITAB-MIC, ITAB-KUNNR, ITAB-LINE_COLOR, ITAB-REMARK.",
 ' ENDLOOP.',
 'ENDDO.',
 "SELECT SINGLE * INTO LS_Z FROM ZMAP_COA WHERE MATNR = 'SRKPNI' AND MIC = 'PCDRELTD' AND KUNNR = '1141000026'.",
 "WRITE: / 'DB', SY-SUBRC, LS_Z-SEQ_NO, LS_Z-LOWER_LIMIT, LS_Z-UPPER_LIMIT, LS_Z-MAPPING.",
 'ROLLBACK WORK.',
 "SELECT SINGLE * INTO LS_Z FROM ZMAP_COA WHERE MATNR = 'SRKPNI' AND MIC = 'PCDRELTD' AND KUNNR = '1141000026'.",
 "WRITE: / 'AFTER ROLLBACK SUBRC', SY-SUBRC.",
 'ENDFORM.'];
for (const r of run) { lit('LV_X', r); L('LS-LINE = LV_X. APPEND LS TO LT_POOL.'); }
L('GENERATE SUBROUTINE POOL LT_POOL NAME LV_PROG');
L('  MESSAGE LV_MSG LINE LV_LIN.');
L("IF SY-SUBRC <> 0. WRITE: / 'GEN ERR', LV_LIN, LV_MSG. EXIT. ENDIF.");
L("PERFORM ('RUN') IN PROGRAM (LV_PROG).");
L('ROLLBACK WORK.');
if (P.some(l => l.length > 72)) { console.log(P.filter(l => l.length > 72)); throw new Error('line>72'); }
const c = await call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN', parameters: { PROGRAM: P.map(LINE => ({ LINE })) } });
console.log((c.result?.WRITES || []).map(w => w.ZEILE).join('\n'), c.result?.ERRORMESSAGE || '');
process.exit(0);
