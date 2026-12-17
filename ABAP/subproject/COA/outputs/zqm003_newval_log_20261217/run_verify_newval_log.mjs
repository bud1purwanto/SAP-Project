import { readFileSync, writeFileSync } from 'node:fs';
import { serverManager } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/server-manager.js';
import { call_function } from 'file:///var/www/MCP/MCP%20SAP/sap-leader-mcp/src/tools/query-tools.js';

const ALV_AFTER_PATH = '/data/Projects/SAP/ABAP/subproject/COA/outputs/zqm003_newval_log_20261217/ZQMI_COA_ALV_after.abap';
const OUT_TXT_PATH = '/data/Projects/SAP/ABAP/subproject/COA/outputs/zqm003_newval_log_20261217/HASIL_UJI_NEWVAL_LOG.txt';

const alvNew = readFileSync(ALV_AFTER_PATH, 'utf8').replace(/\r/g, '').replace(/\n$/, '').split('\n');

const RUNNER_ABAP = [
  'FORM ZZ_MT_RUN USING PV TYPE LIPS-VBELN.',
  '  DATA: LS_ALVR TYPE TY_ALVR,',
  '        LS_STYL TYPE LVC_S_STYL,',
  '        LV_S    TYPE STRING,',
  '        LV_TOT  TYPE I,',
  '        LV_NV   TYPE I,',
  '        LV_C0   TYPE I,',
  '        LV_C1   TYPE I,',
  '        LV_C2   TYPE I,',
  '        LV_HS   TYPE I,',
  '        LV_BAD  TYPE I,',
  '        LV_SCNT TYPE I,',
  '        LV_SHEX TYPE C LENGTH 8,',
  '        LV_FSTY TYPE STRING.',
  '  TYPES: BEGIN OF TY_DONE,',
  '           MIC     TYPE TY_ALVR-MIC,',
  '           ZLOT    TYPE TY_ALVR-ZLOT,',
  '           KUNNR   TYPE TY_ALVR-KUNNR,',
  '           NEW_VAL TYPE TY_ALVR-NEW_VALUE,',
  '           LOG_CNT TYPE I,',
  '           SCNT    TYPE I,',
  '           FSTY    TYPE C LENGTH 30,',
  '         END OF TY_DONE.',
  '  DATA: LT_DONE TYPE STANDARD TABLE OF TY_DONE,',
  '        LS_DONE TYPE TY_DONE.',
  '  TYPES: BEGIN OF TY_ZLOGD,',
  '           SEQ      TYPE ZLOG_COA-SEQ,',
  '           VALUE1   TYPE ZLOG_COA-VALUE1,',
  '           VALUE2   TYPE ZLOG_COA-VALUE2,',
  '           CPUDT    TYPE ZLOG_COA-CPUDT,',
  '           CPUTM    TYPE ZLOG_COA-CPUTM,',
  '           USNAM    TYPE ZLOG_COA-USNAM,',
  '           TERM1    TYPE ZLOG_COA-TERM1,',
  '           AEDAT    TYPE ZLOG_COA-AEDAT,',
  '           PSOTM    TYPE ZLOG_COA-PSOTM,',
  '           AENAM    TYPE ZLOG_COA-AENAM,',
  '           TERM2    TYPE ZLOG_COA-TERM2,',
  '           DELETION TYPE ZLOG_COA-DELETION,',
  '         END OF TY_ZLOGD.',
  '  TYPES: BEGIN OF TY_UKEY, BNAME TYPE USER_ADDR-BNAME, END OF TY_UKEY.',
  '  TYPES: BEGIN OF TY_USR,',
  '           BNAME TYPE USER_ADDR-BNAME,',
  '           NAME_TEXTC TYPE USER_ADDR-NAME_TEXTC,',
  '         END OF TY_USR.',
  '  DATA: LT_LOG  TYPE STANDARD TABLE OF TY_ZLOGD,',
  '        LS_LOG  TYPE TY_ZLOGD,',
  '        LT_UKEY TYPE STANDARD TABLE OF TY_UKEY,',
  '        LS_UKEY TYPE TY_UKEY,',
  '        LT_USR  TYPE STANDARD TABLE OF TY_USR,',
  '        LS_USR  TYPE TY_USR,',
  '        LV_DEC  TYPE I,',
  '        LV_UOM  TYPE C LENGTH 30,',
  '        LV_STAT TYPE C LENGTH 10,',
  '        LV_NVAL TYPE C LENGTH 25,',
  '        LV_UNAM TYPE USER_ADDR-NAME_TEXTC,',
  '        LV_ANAM TYPE USER_ADDR-NAME_TEXTC,',
  '        LV_CSTR TYPE C LENGTH 10,',
  '        LV_SC   TYPE C LENGTH 10.',
  "  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'",
  "    EXPORTING INPUT = 'ZZNOMORROLL' IMPORTING OUTPUT = ATINN_ROLL.",
  "  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'",
  "    EXPORTING INPUT = 'ZZCODE' IMPORTING OUTPUT = ATINN_CODE.",
  "  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'",
  "    EXPORTING INPUT = 'ZZWIDTH' IMPORTING OUTPUT = ATINN_WIDTH.",
  "  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'",
  "    EXPORTING INPUT = 'ZZLENGTH' IMPORTING OUTPUT = ATINN_LENGTH.",
  "  REFRESH P_VBELN.",
  "  P_VBELN-SIGN = 'I'. P_VBELN-OPTION = 'EQ'. P_VBELN-LOW = PV.",
  '  APPEND P_VBELN.',
  '  PERFORM GET_DATA.',
  '  PERFORM RPT_FILTER.',
  '  PERFORM RPT_BUILD.',
  '  LOOP AT IT_ALVR INTO LS_ALVR.',
  '    LV_TOT = LV_TOT + 1.',
  '    IF LS_ALVR-NEW_VALUE IS NOT INITIAL. LV_NV = LV_NV + 1. ENDIF.',
  '    DESCRIBE TABLE LS_ALVR-CELLTAB LINES LV_SCNT.',
  '    IF LS_ALVR-LOG_CNT = 0.',
  '      LV_C0 = LV_C0 + 1.',
  '    ELSEIF LS_ALVR-LOG_CNT = 1.',
  '      LV_C1 = LV_C1 + 1.',
  '    ELSE.',
  '      LV_C2 = LV_C2 + 1.',
  '    ENDIF.',
  '    IF LV_SCNT > 0.',
  '      LV_HS = LV_HS + 1.',
  '      IF LS_ALVR-LOG_CNT <= 1. LV_BAD = LV_BAD + 1. ENDIF.',
  '    ENDIF.',
  '    CLEAR LV_FSTY.',
  '    READ TABLE LS_ALVR-CELLTAB INTO LS_STYL INDEX 1.',
  '    IF SY-SUBRC = 0.',
  '      LV_SHEX = LS_STYL-STYLE.',
  "      CONCATENATE LS_STYL-FIELDNAME ':' LV_SHEX INTO LV_FSTY.",
  '    ENDIF.',
  '    READ TABLE LT_DONE INTO LS_DONE',
  '      WITH KEY MIC = LS_ALVR-MIC ZLOT = LS_ALVR-ZLOT',
  '               KUNNR = LS_ALVR-KUNNR.',
  '    IF SY-SUBRC <> 0.',
  '      CLEAR LS_DONE.',
  '      LS_DONE-MIC     = LS_ALVR-MIC.',
  '      LS_DONE-ZLOT    = LS_ALVR-ZLOT.',
  '      LS_DONE-KUNNR   = LS_ALVR-KUNNR.',
  '      LS_DONE-NEW_VAL = LS_ALVR-NEW_VALUE.',
  '      LS_DONE-LOG_CNT = LS_ALVR-LOG_CNT.',
  '      LS_DONE-SCNT    = LV_SCNT.',
  '      LS_DONE-FSTY    = LV_FSTY.',
  '      APPEND LS_DONE TO LT_DONE.',
  '    ENDIF.',
  '  ENDLOOP.',
  "  WRITE: / 'SUMMARY', PV, 'TOT=', LV_TOT, 'NV=', LV_NV,",
  "           'LOG0=', LV_C0, 'LOG1=', LV_C1, 'LOG2+=', LV_C2,",
  "           'HOTSPOT_ROWS=', LV_HS, 'BAD_HOTSPOT=', LV_BAD.",
  '  SORT LT_DONE BY LOG_CNT DESCENDING MIC ASCENDING.',
  '  LV_C0 = 0.',
  '  LOOP AT LT_DONE INTO LS_DONE.',
  '    IF LS_DONE-LOG_CNT = 0.',
  '      LV_C0 = LV_C0 + 1.',
  '      IF LV_C0 > 3. CONTINUE. ENDIF.',
  '    ENDIF.',
  '    LV_CSTR = LS_DONE-LOG_CNT. CONDENSE LV_CSTR.',
  '    LV_SC   = LS_DONE-SCNT.    CONDENSE LV_SC.',
  "    CONCATENATE 'ROW' LS_DONE-MIC LS_DONE-ZLOT LS_DONE-KUNNR",
  "                LS_DONE-NEW_VAL LV_CSTR LV_SC LS_DONE-FSTY",
  "      INTO LV_S SEPARATED BY '|'.",
  '    WRITE: / LV_S.',
  '    IF LS_DONE-LOG_CNT > 1 AND LS_DONE-NEW_VAL IS NOT INITIAL.',
  '      REFRESH: LT_LOG, LT_UKEY, LT_USR.',
  '      SELECT SEQ VALUE1 VALUE2 CPUDT CPUTM USNAM TERM1',
  '             AEDAT PSOTM AENAM TERM2 DELETION',
  '        INTO TABLE LT_LOG FROM ZLOG_COA',
  '        WHERE VBELN = PV AND PRUEFLOS = LS_DONE-ZLOT',
  '          AND MIC = LS_DONE-MIC AND KUNNR = LS_DONE-KUNNR.',
  '      SORT LT_LOG BY SEQ DESCENDING.',
  '      LOOP AT LT_LOG INTO LS_LOG.',
  '        IF LS_LOG-USNAM IS NOT INITIAL.',
  '          LS_UKEY-BNAME = LS_LOG-USNAM. APPEND LS_UKEY TO LT_UKEY.',
  '        ENDIF.',
  '        IF LS_LOG-AENAM IS NOT INITIAL.',
  '          LS_UKEY-BNAME = LS_LOG-AENAM. APPEND LS_UKEY TO LT_UKEY.',
  '        ENDIF.',
  '      ENDLOOP.',
  '      SORT LT_UKEY BY BNAME.',
  '      DELETE ADJACENT DUPLICATES FROM LT_UKEY COMPARING BNAME.',
  '      IF LT_UKEY IS NOT INITIAL.',
  '        SELECT BNAME NAME_TEXTC INTO TABLE LT_USR FROM USER_ADDR',
  '          FOR ALL ENTRIES IN LT_UKEY WHERE BNAME = LT_UKEY-BNAME.',
  '        SORT LT_USR BY BNAME.',
  '      ENDIF.',
  '      CLEAR LS_ALVR.',
  '      READ TABLE IT_ALVR INTO LS_ALVR WITH KEY MIC = LS_DONE-MIC.',
  '      PERFORM MICFMT USING LS_ALVR-MIC LS_ALVR-WERKS',
  '              CHANGING LV_DEC LV_UOM.',
  '      LOOP AT LT_LOG INTO LS_LOG.',
  '        CLEAR: LV_STAT, LV_NVAL, LV_UNAM, LV_ANAM.',
  "        IF LS_LOG-DELETION = 'X'. LV_STAT = 'Diganti'.",
  "        ELSE. LV_STAT = 'Aktif'. ENDIF.",
  '        IF LS_LOG-VALUE2 IS NOT INITIAL.',
  '          LV_NVAL = LS_LOG-VALUE2.',
  '        ELSEIF LS_LOG-VALUE1 IS NOT INITIAL.',
  '          WRITE LS_LOG-VALUE1 TO LV_NVAL EXPONENT 0',
  '            DECIMALS LV_DEC LEFT-JUSTIFIED.',
  '        ENDIF.',
  '        READ TABLE LT_USR INTO LS_USR WITH KEY BNAME = LS_LOG-USNAM',
  '          BINARY SEARCH.',
  '        IF SY-SUBRC = 0. LV_UNAM = LS_USR-NAME_TEXTC. ENDIF.',
  '        IF LS_LOG-AENAM IS NOT INITIAL.',
  '          READ TABLE LT_USR INTO LS_USR WITH KEY BNAME = LS_LOG-AENAM',
  '            BINARY SEARCH.',
  '          IF SY-SUBRC = 0. LV_ANAM = LS_USR-NAME_TEXTC. ENDIF.',
  '        ENDIF.',
  "        CONCATENATE 'POPUP' LS_LOG-SEQ LV_STAT LV_NVAL",
  '                    LS_LOG-USNAM LV_UNAM LS_LOG-CPUDT LS_LOG-CPUTM',
  '                    LS_LOG-AENAM LV_ANAM LS_LOG-AEDAT LS_LOG-PSOTM',
  "          INTO LV_S SEPARATED BY '|'.",
  '        WRITE: / LV_S.',
  '      ENDLOOP.',
  '    ENDIF.',
  '  ENDLOOP.',
  'ENDFORM.'
];

async function readProg(name) {
  const r = await call_function({
    function_name: 'RPY_PROGRAM_READ',
    parameters: { PROGRAM_NAME: name, WITH_INCLUDELIST: ' ' }
  });
  return (r.result?.SOURCE_EXTENDED || []).map(x => x.LINE.replace(/\s+$/, ''));
}

function buildPoolHarness(inc, pvDefault) {
  const out = [];
  const ref = (name, n) => out.push({ inc: name, n });
  const lit = s => out.push({ lit: s });
  lit('PROGRAM ZTMP_MT_POOL.');

  inc.ZQMI_COA_TOP.forEach((l, i) => {
    const u = l.trim().toUpperCase();
    let m;
    if (u.startsWith('SELECTION-SCREEN')) {
      if ((m = l.match(/COMMENT\s+\S+\((\d+)\)\s+(\w+)/i))) lit(`DATA ${m[2]}(${m[1]}).`);
      else if ((m = l.match(/PUSHBUTTON\s+\S*?\((\d+)\)\s+(\w+)/i))) lit(`DATA ${m[2]}(${m[1]}).`);
      else if ((m = l.match(/BEGIN OF SCREEN \d+ AS WINDOW TITLE (\w+)/i))) lit(`DATA ${m[1]}(70).`);
      else lit('*');
    } else if ((m = l.match(/^\s*SELECT-OPTIONS:?\s+(\w+)\s+FOR\s+([\w-]+)/i))) lit(`RANGES ${m[1]} FOR ${m[2]}.`);
    else if ((m = l.match(/^\s*PARAMETERS:?\s+(\w+)\s+(.*)$/i))) {
      const rest = m[2].replace(/RADIOBUTTON GROUP \w+/i, 'TYPE C').replace(/AS CHECKBOX/i, 'TYPE C').replace(/VISIBLE LENGTH\s+\d+/i, '').replace(/DEFAULT\s+'X'/i, "VALUE 'X'").replace(/OBLIGATORY/i, '');
      lit(`DATA ${m[1]} ${rest}`);
    } else if (/^\s*CONTROLS:/i.test(l)) lit('DATA: TCERTI TYPE CXTAB_CONTROL,');
    else if (/^\s*TDETAIL TYPE TABLEVIEW/i.test(l)) lit('      TDETAIL TYPE CXTAB_CONTROL.');
    else ref('ZQMI_COA_TOP', i + 1);
  });

  let skip = false;
  inc.ZQMI_COA_F01.forEach((l, i) => {
    const u = l.trim().toUpperCase();
    if (/^(INITIALIZATION|AT SELECTION-SCREEN.*|START-OF-SELECTION)\.$/.test(u)) skip = true;
    if (skip && (/^\*\s*CACHE FORMAT MIC/.test(u) || /^FORM GET_DATA\./.test(u))) skip = false;
    if (skip) { lit('*'); return; }
    if (/CALL SELECTION-SCREEN 9000/i.test(l)) { lit('*'); return; }
    ref('ZQMI_COA_F01', i + 1);
  });

  {
    let inMod = false;
    inc.ZQMI_COA_F02.forEach((l, i) => {
      if (/^\s*MODULE\s/i.test(l)) inMod = true;
      if (inMod) { if (/^\s*ENDMODULE/i.test(l)) inMod = false; lit('*'); return; }
      ref('ZQMI_COA_F02', i + 1);
    });
  }

  // ZQMI_COA_ALV: map alvNew lines against server's live ZQMI_COA_ALV
  const alvLive = inc.ZQMI_COA_ALV;
  const alvMap = [];
  {
    let j = 0;
    for (const l of alvNew) {
      const k = alvLive.indexOf(l, j);
      if (k >= 0 && k < j + 400) { alvMap.push(k + 1); j = k + 1; }
      else alvMap.push(null);
    }
  }
  {
    let inMod = false;
    alvNew.forEach((l, i) => {
      if (/^\s*MODULE\s/i.test(l)) inMod = true;
      if (inMod) { if (/^\s*ENDMODULE/i.test(l)) inMod = false; lit('*'); return; }
      if (alvMap[i]) ref('ZQMI_COA_ALV', alvMap[i]);
      else lit(l);
    });
  }

  RUNNER_ABAP.forEach(lit);

  const H = [];
  H.push('REPORT ZTMP_NVLOG_RUN LINE-SIZE 1023.');
  H.push(`PARAMETERS: PV TYPE LIPS-VBELN DEFAULT '${pvDefault}'.`);
  H.push('TYPES: TY_L TYPE C LENGTH 255.');
  H.push('DATA: LT_P TYPE TABLE OF TY_L, LV_L TYPE TY_L,');
  H.push('      LT_I TYPE TABLE OF TY_L, LV_PROG TYPE PROGNAME,');
  H.push('      LV_MSG TYPE STRING, LV_LIN TYPE I, LV_WRD TYPE STRING.');
  H.push('DATA: LV_SB TYPE STRING.');
  H.push('DATA: BEGIN OF LS_C, N TYPE PROGNAME, T LIKE LT_I, END OF LS_C,');
  H.push('      LT_C LIKE TABLE OF LS_C.');
  H.push('FIELD-SYMBOLS: <C> LIKE LS_C.');
  H.push('DEFINE R.');
  H.push('  READ TABLE LT_C ASSIGNING <C> WITH KEY N = &1.');
  H.push('  IF SY-SUBRC <> 0.');
  H.push('    CLEAR LS_C. LS_C-N = &1. READ REPORT &1 INTO LS_C-T.');
  H.push('    APPEND LS_C TO LT_C. LV_LIN = LINES( LT_C ).');
  H.push('    READ TABLE LT_C ASSIGNING <C> INDEX LV_LIN.');
  H.push('  ENDIF.');
  H.push('  APPEND LINES OF <C>-T FROM &2 TO &3 TO LT_P.');
  H.push('END-OF-DEFINITION.');
  H.push('DEFINE A.');
  H.push('  APPEND &1 TO LT_P.');
  H.push('END-OF-DEFINITION.');
  H.push('DEFINE C.');
  H.push('  CONCATENATE LV_SB &1 INTO LV_SB RESPECTING BLANKS.');
  H.push('END-OF-DEFINITION.');
  H.push('START-OF-SELECTION.');
  const q = s => "'" + s.replace(/'/g, "''") + "'";
  let i = 0;
  while (i < out.length) {
    const o = out[i];
    if (o.inc) {
      let k = i;
      while (k + 1 < out.length && out[k + 1].inc === o.inc && out[k + 1].n === out[k].n + 1) k++;
      H.push(`R '${o.inc}' ${o.n} ${out[k].n}.`);
      i = k + 1;
      continue;
    }
    const s = o.lit.replace(/\s+$/, '');
    if (s.length <= 55 && !s.includes("'")) H.push(`A ${q(s || ' ')}.`);
    else {
      H.push('CLEAR LV_SB.');
      let rest = s;
      while (rest.length) {
        const c = rest.slice(0, 40);
        rest = rest.slice(40);
        H.push(`C ${q(c)}.`);
      }
      H.push('APPEND LV_SB TO LT_P.');
    }
    i++;
  }
  H.push('GENERATE SUBROUTINE POOL LT_P NAME LV_PROG MESSAGE LV_MSG');
  H.push('  LINE LV_LIN WORD LV_WRD.');
  H.push('IF SY-SUBRC <> 0.');
  H.push("  WRITE: / 'GENERR', SY-SUBRC, LV_LIN, LV_WRD.");
  H.push('  WRITE: / LV_MSG.');
  H.push('  READ TABLE LT_P INTO LV_L INDEX LV_LIN. WRITE: / LV_L(120).');
  H.push('  EXIT.');
  H.push('ENDIF.');
  H.push('PERFORM ZZ_MT_RUN IN PROGRAM (LV_PROG) USING PV.');
  for (const [n, l] of H.entries()) {
    if (l.length > 72) throw new Error(`harness line ${n + 1} > 72: ${l}`);
  }
  return H;
}

const logs = [];
await serverManager.loadConfig();
try {
  const targets = [
    { srv: 'dev', label: 'DEV (TRD 130)', dos: ['0085006288', '0085006270'] },
    { srv: 'qa', label: 'QA (TRQ 320)', dos: ['0085051582', '0085051589'] }
  ];
  for (const t of targets) {
    await serverManager.setActiveServer(t.srv);
    const inc = {
      ZQMI_COA_TOP: await readProg('ZQMI_COA_TOP'),
      ZQMI_COA_F01: await readProg('ZQMI_COA_F01'),
      ZQMI_COA_F02: await readProg('ZQMI_COA_F02'),
      ZQMI_COA_ALV: await readProg('ZQMI_COA_ALV')
    };
    for (const d of t.dos) {
      const H = buildPoolHarness(inc, d);
      const res = await call_function({
        function_name: 'RFC_ABAP_INSTALL_AND_RUN',
        parameters: { PROGRAM: H.map(LINE => ({ LINE })), WRITES: [] }
      });
      const out = (res.result?.WRITES || []).map(w => w.ZEILE).join('\n');
      const err = res.result?.ERRORMESSAGE || '';
      const hdr = `\n===== ${t.label} | DO ${d} =====`;
      logs.push(hdr);
      if (err) logs.push('ERR: ' + err);
      logs.push(out);
      console.log(hdr);
      if (err) console.log('ERR:', err);
      console.log(out);
    }
  }
} finally {
  await serverManager.setActiveServer('sandbox-new');
}
writeFileSync(OUT_TXT_PATH, logs.join('\n') + '\n', 'utf8');
console.log('\nSaved:', OUT_TXT_PATH);
