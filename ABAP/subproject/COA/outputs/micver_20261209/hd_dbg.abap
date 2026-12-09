REPORT ZTMP_MT_POOLRUN LINE-SIZE 1023.
PARAMETERS: PV TYPE LIPS-VBELN DEFAULT '0085006278'.
TYPES: TY_L TYPE C LENGTH 255.
DATA: LT_P TYPE TABLE OF TY_L, LV_L TYPE TY_L,
      LT_I TYPE TABLE OF TY_L, LV_PROG TYPE PROGNAME,
      LV_MSG TYPE STRING, LV_LIN TYPE I, LV_WRD TYPE STRING.
DATA: LV_SB TYPE STRING.
DATA: BEGIN OF LS_C, N TYPE PROGNAME, T LIKE LT_I, END OF LS_C,
      LT_C LIKE TABLE OF LS_C.
FIELD-SYMBOLS: <C> LIKE LS_C.
DEFINE R.
  READ TABLE LT_C ASSIGNING <C> WITH KEY N = &1.
  IF SY-SUBRC <> 0.
    CLEAR LS_C. LS_C-N = &1. READ REPORT &1 INTO LS_C-T.
    APPEND LS_C TO LT_C. DESCRIBE TABLE LT_C LINES LV_LIN.
    READ TABLE LT_C ASSIGNING <C> INDEX LV_LIN.
  ENDIF.
  APPEND LINES OF <C>-T FROM &2 TO &3 TO LT_P.
END-OF-DEFINITION.
DEFINE A.
  APPEND &1 TO LT_P.
END-OF-DEFINITION.
DEFINE C.
  CONCATENATE LV_SB &1 INTO LV_SB RESPECTING BLANKS.
END-OF-DEFINITION.
START-OF-SELECTION.
A 'PROGRAM ZTMP_MT_POOL.'.
R 'ZQMI_COA_TOP' 1 6.
CLEAR LV_SB.
C '" 09/12/2026 (no.15): pesan Print ditola'.
C 'k MIC tanpa hasil lot'.
APPEND LV_SB TO LT_P.
A 'DATA: GV_LOT_MSG TYPE STRING.'.
A ' '.
R 'ZQMI_COA_TOP' 7 24.
CLEAR LV_SB.
C '        OUT_ICON TYPE C LENGTH 60, "Ikon'.
C ' Out Limit + tooltip (screen 0100)'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_TOP' 26 52.
CLEAR LV_SB.
C '        " 09/12/2026 (no.15): status MIC'.
C ' tanpa hasil lot'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        " R=belum di-record, L=tidak ada'.
C ' di lot, T=lot tidak ada,'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        " M=tidak ada di plan (mapping s'.
C 'alah); MANUAL=value di-Save'.
APPEND LV_SB TO LT_P.
A '        LOT_ST TYPE C LENGTH 1,'.
A '        LOT_MAP LIKE ZMAP_COA-MAPPING,'.
A '        MANUAL TYPE C LENGTH 1,'.
R 'ZQMI_COA_TOP' 53 84.
CLEAR LV_SB.
C '        LOT_ST TYPE C LENGTH 1,       " '.
C '09/12/2026 (no.15)'.
APPEND LV_SB TO LT_P.
A '        LOT_MAP LIKE ZMAP_COA-MAPPING,'.
R 'ZQMI_COA_TOP' 85 132.
CLEAR LV_SB.
C '        OUT_ICON TYPE C LENGTH 60, "Ikon'.
C ' Out Limit + tooltip (screen 0200)'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_TOP' 134 144.
CLEAR LV_SB.
C '        LOT_ST TYPE C LENGTH 1,       " '.
C '09/12/2026 (no.15)'.
APPEND LV_SB TO LT_P.
A '        LOT_MAP LIKE ZMAP_COA-MAPPING,'.
A '        MANUAL TYPE C LENGTH 1,'.
R 'ZQMI_COA_TOP' 145 194.
A 'DATA: TCERTI TYPE CXTAB_CONTROL,'.
A '      TDETAIL TYPE CXTAB_CONTROL.'.
R 'ZQMI_COA_TOP' 197 200.
A '*'.
A 'RANGES S_ERDAT FOR LIKP-ERDAT.'.
A 'RANGES P_WERKS FOR LIPS-WERKS.'.
A 'RANGES P_CHARG FOR LIPS-CHARG.'.
A 'RANGES P_ATWRT FOR AUSP-ATWRT.'.
A 'RANGES P_MATNR FOR LIPS-MATNR.'.
A 'RANGES P_VBELN FOR LIPS-VBELN.'.
A 'RANGES P_POSNR FOR LIPS-POSNR.'.
A '*'.
A '*'.
A 'DATA INFO(79).'.
R 'ZQMI_COA_TOP' 212 212.
A 'DATA GV_POPT(70).'.
A '*'.
CLEAR LV_SB.
C 'DATA P_XCUS TYPE C VALUE ''X''.'.
APPEND LV_SB TO LT_P.
A 'DATA GV_LCUS(25).'.
A '*'.
A 'DATA P_VCUS TYPE C LENGTH 60.'.
A '*'.
A '*'.
CLEAR LV_SB.
C 'DATA P_XPO TYPE C VALUE ''X''.'.
APPEND LV_SB TO LT_P.
A 'DATA GV_LPO(25).'.
A '*'.
A 'DATA P_VPO TYPE C LENGTH 60.'.
A '*'.
A '*'.
CLEAR LV_SB.
C 'DATA P_XPI TYPE C VALUE ''X''.'.
APPEND LV_SB TO LT_P.
A 'DATA GV_LPI(25).'.
A '*'.
A 'DATA P_VPI TYPE C LENGTH 60.'.
A '*'.
A '*'.
CLEAR LV_SB.
C 'DATA P_XPRD TYPE C VALUE ''X''.'.
APPEND LV_SB TO LT_P.
A 'DATA GV_LPRD(25).'.
A '*'.
A 'DATA P_VPRD TYPE C LENGTH 60.'.
A '*'.
A '*'.
CLEAR LV_SB.
C 'DATA P_XQTY TYPE C VALUE ''X''.'.
APPEND LV_SB TO LT_P.
A 'DATA GV_LQTY(25).'.
A '*'.
A 'DATA P_VQTY TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XCONT TYPE C.'.
A 'DATA GV_LCONT(25).'.
A '*'.
A 'DATA P_VCONT TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XDDAT TYPE C.'.
A 'DATA GV_LDDAT(25).'.
A '*'.
A 'DATA P_VDDAT TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XTHK TYPE C.'.
A 'DATA GV_LTHK(25).'.
A '*'.
A 'DATA P_VTHK TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XGRM TYPE C.'.
A 'DATA GV_LGRM(25).'.
A '*'.
A 'DATA P_VGRM TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XRAW TYPE C.'.
A 'DATA GV_LRAW(25).'.
A '*'.
A 'DATA P_VRAW TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XLC TYPE C.'.
A 'DATA GV_LLC(25).'.
A '*'.
A 'DATA P_VLC TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XWID TYPE C.'.
A 'DATA GV_LWID(25).'.
A '*'.
A 'DATA P_VWID TYPE C LENGTH 132 .'.
A '*'.
A '*'.
A 'DATA P_XSHP TYPE C.'.
A 'DATA GV_LSHP(25).'.
A '*'.
A 'DATA P_VSHP TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XPRT TYPE C.'.
A 'DATA GV_LPRT(25).'.
A '*'.
A 'DATA P_VPRT TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XMFR TYPE C.'.
A 'DATA GV_LMFR(25).'.
A '*'.
A 'DATA P_VMFR TYPE C LENGTH 60.'.
A '*'.
A '*'.
A 'DATA P_XLIF TYPE C.'.
A 'DATA GV_LLIF(25).'.
A '*'.
A 'DATA P_VLIF TYPE C LENGTH 60.'.
A '*'.
A '*'.
R 'ZQMI_COA_TOP' 311 335.
A 'DATA GV_BLT(70).'.
A 'DATA GV_BLQ(40).'.
A '*'.
CLEAR LV_SB.
C 'DATA P_BLOPN TYPE C VALUE ''X''.'.
APPEND LV_SB TO LT_P.
A 'DATA GV_BLO(30).'.
A '*'.
A '*'.
A 'DATA P_BLSAV TYPE C.'.
A 'DATA GV_BLS(30).'.
A '*'.
A '*'.
A 'DATA P_BLBTH TYPE C.'.
A 'DATA GV_BLB(30).'.
A '*'.
A '*'.
A '*'.
CLEAR LV_SB.
C 'DATA P_BLHDR TYPE C VALUE ''X''.'.
APPEND LV_SB TO LT_P.
A 'DATA GV_BLH(30).'.
A '*'.
A '*'.
R 'ZQMI_COA_TOP' 356 572.
R 'ZQMI_COA_F01' 1 3.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F01' 30 123.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F01' 240 528.
CLEAR LV_SB.
C '      " 08/12/2026: mapping customer ber'.
C 'diri sendiri. Bila customer DO'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      " punya mapping material ini, hany'.
C 'a baris customer yang dipakai'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      " (tidak digabung dgn mapping umum'.
C '). Tanpa itu: mapping umum.'.
APPEND LV_SB TO LT_P.
A '      IF IT_ZMAP_CUS[] IS NOT INITIAL.'.
A '        IT_ZMAP[] = IT_ZMAP_CUS[].'.
A '      ELSE.'.
A '        IT_ZMAP[] = IT_ZMAP_GEN[].'.
A '      ENDIF.'.
R 'ZQMI_COA_F01' 553 835.
CLEAR LV_SB.
C '        " 08/12/2026: mapping customer b'.
C 'erdiri sendiri (tanpa fallback umum)'.
APPEND LV_SB TO LT_P.
A '        DATA LV_CUSON TYPE C.'.
A '        PERFORM CUS_MAP_ON USING IT_LOT-MATNR LV_KUNNR'.
A '                           CHANGING LV_CUSON.'.
CLEAR LV_SB.
C '        IF LS_ZMC-METHOD IS INITIAL AND '.
C 'LV_CUSON IS INITIAL.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 837 984.
CLEAR LV_SB.
C '    " 09/12/2026 (no.15): baris tanpa ha'.
C 'sil lot diberi status, bukan'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    " dianggap nilai 0 (dulu 0 pengganti'.
C ' bisa lolos cetak)'.
APPEND LV_SB TO LT_P.
A '    PERFORM SET_LOT_STATUS CHANGING IT_DATA.'.
R 'ZQMI_COA_F01' 985 1056.
A '      " 09/12/2026 (no.15): value sudah di-Save manual'.
CLEAR LV_SB.
C '      IT_DATA-MANUAL = ''X''.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 1057 1105.
CLEAR LV_SB.
C '  " 09/12/2026 (no.15): lot tahap mappin'.
C 'g per MIC, untuk status'.
APPEND LV_SB TO LT_P.
A '  " baris yang MIC-nya tidak ketemu di lot (SEQ 99)'.
A '  TYPES: BEGIN OF LTY_MICINS,'.
A '           MIC  TYPE QPMK-MKMNR,'.
A '           INS  TYPE QALS-PRUEFLOS,'.
A '           QMIC TYPE QPMK-MKMNR,'.
A '         END OF LTY_MICINS.'.
A '  DATA : LT_MICINS TYPE HASHED TABLE OF LTY_MICINS'.
A '           WITH UNIQUE KEY MIC,'.
A '         LS_MICINS TYPE LTY_MICINS.'.
CLEAR LV_SB.
C '  " 09/12/2026: versi MIC jalur cadangan'.
C ' dari inspection plan (PLMK)'.
APPEND LV_SB TO LT_P.
A '  DATA : LS_PLMIC  TYPE PLMK,'.
A '         LV_PLFND  TYPE C LENGTH 1.'.
R 'ZQMI_COA_F01' 1106 1266.
CLEAR LV_SB.
C '    " 09/12/2026 (no.15): simpan lot tah'.
C 'ap mapping (setelah TTA/multi-level)'.
APPEND LV_SB TO LT_P.
A '    CLEAR LS_MICINS.'.
A '    LS_MICINS-MIC  = IT_ZMAP-MIC.'.
A '    LS_MICINS-INS  = INS.'.
A '    LS_MICINS-QMIC = LV_QMIC.'.
A '    INSERT LS_MICINS INTO TABLE LT_MICINS.'.
A ' '.
R 'ZQMI_COA_F01' 1267 1361.
CLEAR LV_SB.
C '      " 09/12/2026: MIC versi inspection'.
C ' plan (lot tahap / material DO);'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      " tidak ada di plan -> master QPMK'.
C '/QPMT seperti sebelumnya'.
APPEND LV_SB TO LT_P.
A '      CLEAR LS_MICINS.'.
A '      READ TABLE LT_MICINS INTO LS_MICINS'.
A '        WITH TABLE KEY MIC = IT_ZMAP-MIC.'.
A '      IF LS_MICINS-QMIC IS INITIAL.'.
A '        LS_MICINS-QMIC = IT_ZMAP-MIC.'.
A '      ENDIF.'.
CLEAR LV_SB.
C '      PERFORM GET_PLAN_MIC USING LS_MICI'.
C 'NS-INS LS_MICINS-QMIC'.
APPEND LV_SB TO LT_P.
A '                                 IT_ZMAP-MAPPING'.
CLEAR LV_SB.
C '                                 IT_DATA'.
C '-MATNR IT_DATA-WERKS'.
APPEND LV_SB TO LT_P.
A '                           CHANGING LS_PLMIC LV_PLFND.'.
CLEAR LV_SB.
C '      WRITE: / ''PLANDBG'', IT_DATA-VBELN,'.
C ' IT_ZMAP-MIC, LS_MICINS-INS,'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        LV_PLFND, LS_PLMIC-PLNNR, LS_PLM'.
C 'IC-MKVERSION, LS_PLMIC-QPMK_ZAEHL,'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        LS_PLMIC-TOLERANZUN, LS_PLMIC-TO'.
C 'LERANZOB, LS_PLMIC-MASSEINHSW,'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        LS_PLMIC-KURZTEXT, ''#ZMAP'', IT_Z'.
C 'MAP-LOWER_LIMIT, IT_ZMAP-UPPER_LIMIT,'.
APPEND LV_SB TO LT_P.
A '        IT_ZMAP-UOM, IT_ZMAP-MIC_DESC.'.
R 'ZQMI_COA_F01' 1362 1363.
CLEAR LV_SB.
C '      ELSEIF LV_PLFND = ''X'' AND LS_PLMIC'.
C '-KURZTEXT IS NOT INITIAL.'.
APPEND LV_SB TO LT_P.
A '        IT_MIC-MICDES = LS_PLMIC-KURZTEXT.'.
R 'ZQMI_COA_F01' 1364 1371.
CLEAR LV_SB.
C '        IF LV_PLFND = ''X''.'.
APPEND LV_SB TO LT_P.
A '          IT_MIC-UOM = LS_PLMIC-MASSEINHSW.'.
A '        ELSE.'.
CLEAR LV_SB.
C '          SELECT SINGLE MASSEINHSW INTO '.
C 'IT_MIC-UOM FROM QPMK WHERE MKMNR = IT_ZM'.
C 'AP-MIC.'.
APPEND LV_SB TO LT_P.
A '        ENDIF.'.
R 'ZQMI_COA_F01' 1373 1375.
CLEAR LV_SB.
C '        IF LV_PLFND = ''X''.'.
APPEND LV_SB TO LT_P.
A '          LV_MIN = LS_PLMIC-TOLERANZUN.'.
A '          LV_MAX = LS_PLMIC-TOLERANZOB.'.
A '        ELSE.'.
R 'ZQMI_COA_F01' 1382 1384.
A '            WHERE MKMNR = IT_ZMAP-MIC'.
A '              AND WERKS = IT_DATA-WERKS.'.
A '          IF SY-SUBRC <> 0.'.
A '            SELECT SINGLE TOLERANZUN TOLERANZOB'.
A '              INTO (LV_MIN, LV_MAX)'.
A '              FROM QPMK'.
A '              WHERE MKMNR = IT_ZMAP-MIC.'.
A '          ENDIF.'.
R 'ZQMI_COA_F01' 1386 1395.
CLEAR LV_SB.
C '      " 09/12/2026 (no.15): L/T/M sesuai'.
C ' lot & inspection plan tahap'.
APPEND LV_SB TO LT_P.
A '      CLEAR LS_MICINS.'.
A '      READ TABLE LT_MICINS INTO LS_MICINS'.
A '        WITH TABLE KEY MIC = IT_ZMAP-MIC.'.
A '      IF LS_MICINS-QMIC IS INITIAL.'.
A '        LS_MICINS-QMIC = IT_ZMAP-MIC.'.
A '      ENDIF.'.
CLEAR LV_SB.
C '      PERFORM NOLOT_STATUS USING LS_MICI'.
C 'NS-INS LS_MICINS-QMIC'.
APPEND LV_SB TO LT_P.
A '                                 IT_ZMAP-MAPPING'.
A '                           CHANGING IT_MIC-LOT_ST.'.
A '      IT_MIC-LOT_MAP = IT_ZMAP-MAPPING.'.
R 'ZQMI_COA_F01' 1396 2744.
A '*'.
R 'ZQMI_COA_F01' 2746 4960.
A '      READ TABLE GT_DATE_CACHE INTO GS_DATE_CACHE'.
A '        WITH KEY CHARG = P_BATCH-CHARG BINARY SEARCH.'.
A '      IF SY-SUBRC = 0.'.
A '        P_RAW_VAL = GS_DATE_CACHE-EXP_DATE.'.
A '      ELSE.'.
CLEAR LV_SB.
C '        P_RAW_VAL = ''''.'.
APPEND LV_SB TO LT_P.
A '      ENDIF.'.
A ' '.
CLEAR LV_SB.
C '    WHEN ''EXPIRED_DAYS''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      " ZZEXPIREDLIVE dalam hari, mis. 1'.
C '80 Days / 365 Days'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 4962 6437.
CLEAR LV_SB.
C '  " 08/12/2026: mapping customer berdiri'.
C ' sendiri (sama dgn as-is)'.
APPEND LV_SB TO LT_P.
A '  IF LT_CUS[] IS NOT INITIAL.'.
A '    LT_GEN[] = LT_CUS[].'.
A '  ENDIF.'.
R 'ZQMI_COA_F01' 6463 6743.
R 'ZQMI_COA_F01' 6750 6751.
CLEAR LV_SB.
C '  " 08/12/2026: mapping customer berdiri'.
C ' sendiri (tanpa limit umum)'.
APPEND LV_SB TO LT_P.
A '  DATA LV_ALCUS TYPE C.'.
CLEAR LV_SB.
C '  PERFORM CUS_MAP_ON USING PS_DATA-MATNR'.
C ' LV_KUN CHANGING LV_ALCUS.'.
APPEND LV_SB TO LT_P.
A '  IF LV_ALCUS IS INITIAL.'.
CLEAR LV_SB.
C '    SELECT SINGLE LOWER_LIMIT UPPER_LIMI'.
C 'T INTO (LV_LOW, LV_UPP)'.
APPEND LV_SB TO LT_P.
A '      FROM ZMAP_COA'.
A '      WHERE MATNR    = PS_DATA-MATNR'.
A '        AND MIC      = PS_DATA-BATCH_MIC'.
CLEAR LV_SB.
C '        AND KUNNR    = '' '''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        AND DELETION NE ''X''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
R 'ZQMI_COA_F01' 6752 7242.
CLEAR LV_SB.
C '    " 08/12/2026: kolom Item = item indu'.
C 'k terkecil material COA. Baris'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    " MIC adalah rata-rata semua item, b'.
C 'ukan milik roll wakil saja.'.
APPEND LV_SB TO LT_P.
A '    IF LS_ISORT-ITEM IS NOT INITIAL.'.
A '      IT_DATA-UECHA = LS_ISORT-ITEM.'.
A '    ENDIF.'.
R 'ZQMI_COA_F01' 7243 7245.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  CUS_MAP_ON'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       08/12/2026: ''X'' bila customer pu'.
C 'nya mapping COA aktif untuk'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       material ini (mapping customer b'.
C 'erdiri sendiri). Cache per'.
APPEND LV_SB TO LT_P.
A '*       material + customer.'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM CUS_MAP_ON USING    P_MATNR TYPE ANY'.
A '                         P_KUNNR TYPE ANY'.
A '                CHANGING P_ON    TYPE C.'.
A '  TYPES: BEGIN OF TY_CMO,'.
A '           MATNR TYPE ZMAP_COA-MATNR,'.
A '           KUNNR TYPE ZMAP_COA-KUNNR,'.
A '           ON    TYPE C,'.
A '         END OF TY_CMO.'.
A '  STATICS: ST_CMO TYPE HASHED TABLE OF TY_CMO'.
A '             WITH UNIQUE KEY MATNR KUNNR.'.
A '  DATA: LS_CMO TYPE TY_CMO,'.
A '        LV_MIC TYPE ZMAP_COA-MIC.'.
A ' '.
A '  CLEAR P_ON.'.
A '  CHECK P_KUNNR IS NOT INITIAL.'.
A '  LS_CMO-MATNR = P_MATNR.'.
A '  LS_CMO-KUNNR = P_KUNNR.'.
A '  READ TABLE ST_CMO INTO LS_CMO'.
A '    WITH TABLE KEY MATNR = LS_CMO-MATNR'.
A '                   KUNNR = LS_CMO-KUNNR.'.
A '  IF SY-SUBRC <> 0.'.
A '    SELECT SINGLE MIC INTO LV_MIC'.
A '      FROM ZMAP_COA'.
A '      WHERE MATNR    = LS_CMO-MATNR'.
A '        AND KUNNR    = LS_CMO-KUNNR'.
CLEAR LV_SB.
C '        AND DELETION NE ''X''.'.
APPEND LV_SB TO LT_P.
A '    IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '      LS_CMO-ON = ''X''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '    INSERT LS_CMO INTO TABLE ST_CMO.'.
A '  ENDIF.'.
A '  P_ON = LS_CMO-ON.'.
A 'ENDFORM.                    " CUS_MAP_ON'.
R 'ZQMI_COA_F01' 7246 7578.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  GET_PLAN_MIC'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* 09/12/2026: MIC jalur cadangan (tidak '.
C 'ada di lot) ikut versi MIC di'.
APPEND LV_SB TO LT_P.
A '* inspection plan, bukan versi acak master QPMK.'.
CLEAR LV_SB.
C '* Plan = plan lot tahap mapping (QALS-PL'.
C 'NNR/PLNAL; kosong -> MAPL'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* material+plant lot). Multi-level: lot '.
C 'silsilah tahap sama'.
APPEND LV_SB TO LT_P.
A '* (GT_MT_LOT). Tanpa lot: plan material+plant DO.'.
CLEAR LV_SB.
C '* Baris PLMK: VERWMERKM = MIC, GUELTIGAB'.
C ' <= hari ini, change state'.
APPEND LV_SB TO LT_P.
A '* terbaru; terhapus (LOEKZ) = tidak ada di plan.'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*      -->P_INS     Lot tahap mapping (boleh kosong)'.
CLEAR LV_SB.
C '*      -->P_QMIC    MIC di lot (TTA: MIC'.
C ' lot, selain itu MIC mapping)'.
APPEND LV_SB TO LT_P.
A '*      -->P_MAP     Teks Mapping for Get Insp.'.
A '*      -->P_MATNR   Material DO (cadangan tanpa lot)'.
A '*      -->P_WERKS   Plant DO'.
A '*      <--PS_PLMK   Baris PLMK terpilih'.
CLEAR LV_SB.
C '*      <--P_FOUND   ''X'' bila MIC ada di '.
C 'plan'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM GET_PLAN_MIC USING    P_INS   TYPE QALS-PRUEFLOS'.
A '                           P_QMIC  TYPE QPMK-MKMNR'.
A '                           P_MAP   TYPE CLIKE'.
A '                           P_MATNR TYPE LIPS-MATNR'.
A '                           P_WERKS TYPE LIPS-WERKS'.
A '                  CHANGING PS_PLMK TYPE PLMK'.
A '                           P_FOUND TYPE C.'.
A '  TYPES: BEGIN OF LTY_PLAN,'.
A '           PLNTY TYPE PLKO-PLNTY,'.
A '           PLNNR TYPE PLKO-PLNNR,'.
A '           PLNAL TYPE PLKO-PLNAL,'.
A '         END OF LTY_PLAN,'.
A '         BEGIN OF LTY_PLMC,'.
A '           PLNTY TYPE PLKO-PLNTY,'.
A '           PLNNR TYPE PLKO-PLNNR,'.
A '           PLNAL TYPE PLKO-PLNAL,'.
A '           MIC   TYPE PLMK-VERWMERKM,'.
A '           FOUND TYPE C LENGTH 1,'.
A '           PLMK  TYPE PLMK,'.
A '         END OF LTY_PLMC.'.
A '  STATICS: ST_PLMC TYPE HASHED TABLE OF LTY_PLMC'.
A '             WITH UNIQUE KEY PLNTY PLNNR PLNAL MIC.'.
A '  DATA: LT_LOT  TYPE STANDARD TABLE OF QALS-PRUEFLOS,'.
A '        LV_LOT  TYPE QALS-PRUEFLOS,'.
A '        LV_STG  TYPE C LENGTH 2,'.
A '        LS_QALS TYPE QALS,'.
A '        LT_PLAN TYPE STANDARD TABLE OF LTY_PLAN,'.
A '        LS_PLAN TYPE LTY_PLAN,'.
A '        LS_PLMC TYPE LTY_PLMC,'.
A '        LT_PLMK TYPE STANDARD TABLE OF PLMK,'.
A '        LS_PLMK TYPE PLMK.'.
A ' '.
A '  CLEAR: PS_PLMK, P_FOUND.'.
A '  CHECK P_QMIC IS NOT INITIAL.'.
A ' '.
A '  " 1. Lot tahap mapping (sama dengan NOLOT_STATUS)'.
A '  IF P_INS IS NOT INITIAL.'.
A '    APPEND P_INS TO LT_LOT.'.
A '  ELSE.'.
CLEAR LV_SB.
C '    IF P_MAP CS ''JR''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      LV_STG = ''JR''.'.
APPEND LV_SB TO LT_P.
A '    ELSE.'.
CLEAR LV_SB.
C '      LV_STG = ''SR''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
CLEAR LV_SB.
C '    LOOP AT GT_MT_LOT INTO GS_MT_LOT WHE'.
C 'RE STAGE = LV_STG.'.
APPEND LV_SB TO LT_P.
A '      APPEND GS_MT_LOT-LOT TO LT_LOT.'.
A '    ENDLOOP.'.
A '  ENDIF.'.
A ' '.
CLEAR LV_SB.
C '  " 2. Plan kandidat: plan lot, MAPL mat'.
C 'erial+plant lot, lalu DO'.
APPEND LV_SB TO LT_P.
A '  LOOP AT LT_LOT INTO LV_LOT.'.
A '    CLEAR LS_QALS.'.
CLEAR LV_SB.
C '    SELECT SINGLE * INTO LS_QALS FROM QA'.
C 'LS WHERE PRUEFLOS = LV_LOT.'.
APPEND LV_SB TO LT_P.
A '    CHECK SY-SUBRC = 0.'.
CLEAR LV_SB.
C '    IF LS_QALS-PLNNR IS NOT INITIAL AND '.
C 'LS_QALS-PLNTY = ''Q''.'.
APPEND LV_SB TO LT_P.
A '      CLEAR LS_PLAN.'.
A '      LS_PLAN-PLNTY = LS_QALS-PLNTY.'.
A '      LS_PLAN-PLNNR = LS_QALS-PLNNR.'.
A '      LS_PLAN-PLNAL = LS_QALS-PLNAL.'.
A '      APPEND LS_PLAN TO LT_PLAN.'.
A '    ENDIF.'.
A '    SELECT PLNTY PLNNR PLNAL APPENDING TABLE LT_PLAN'.
A '      FROM MAPL'.
A '      WHERE MATNR = LS_QALS-MATNR'.
A '        AND WERKS = LS_QALS-WERK'.
CLEAR LV_SB.
C '        AND PLNTY = ''Q'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        AND LOEKZ = '' ''.'.
APPEND LV_SB TO LT_P.
A '  ENDLOOP.'.
A '  IF LT_LOT[] IS INITIAL AND P_MATNR IS NOT INITIAL.'.
A '    SELECT PLNTY PLNNR PLNAL APPENDING TABLE LT_PLAN'.
A '      FROM MAPL'.
A '      WHERE MATNR = P_MATNR'.
A '        AND WERKS = P_WERKS'.
CLEAR LV_SB.
C '        AND PLNTY = ''Q'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        AND LOEKZ = '' ''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A ' '.
A '  " 3. Baris MIC di plan (cache per plan+MIC)'.
A '  LOOP AT LT_PLAN INTO LS_PLAN.'.
A '    READ TABLE ST_PLMC INTO LS_PLMC'.
CLEAR LV_SB.
C '      WITH TABLE KEY PLNTY = LS_PLAN-PLN'.
C 'TY PLNNR = LS_PLAN-PLNNR'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                     PLNAL = LS_PLAN-PLN'.
C 'AL MIC   = P_QMIC.'.
APPEND LV_SB TO LT_P.
A '    IF SY-SUBRC <> 0.'.
A '      CLEAR LS_PLMC.'.
A '      LS_PLMC-PLNTY = LS_PLAN-PLNTY.'.
A '      LS_PLMC-PLNNR = LS_PLAN-PLNNR.'.
A '      LS_PLMC-PLNAL = LS_PLAN-PLNAL.'.
A '      LS_PLMC-MIC   = P_QMIC.'.
A '      REFRESH LT_PLMK.'.
CLEAR LV_SB.
C '      SELECT K~PLNTY K~PLNNR K~PLNKN K~M'.
C 'ERKNR K~ZAEHL K~GUELTIGAB'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '             K~LOEKZ K~VERWMERKM K~QPMK_'.
C 'ZAEHL K~MKVERSION K~KURZTEXT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '             K~TOLERANZUN K~TOLERANZOB K'.
C '~MASSEINHSW K~STELLEN'.
APPEND LV_SB TO LT_P.
A '        INTO CORRESPONDING FIELDS OF TABLE LT_PLMK'.
A '        FROM PLAS AS A INNER JOIN PLMK AS K'.
A '          ON K~PLNTY = A~PLNTY AND K~PLNNR = A~PLNNR'.
A '         AND K~PLNKN = A~PLNKN'.
A '        WHERE A~PLNTY = LS_PLAN-PLNTY'.
A '          AND A~PLNNR = LS_PLAN-PLNNR'.
A '          AND A~PLNAL = LS_PLAN-PLNAL'.
CLEAR LV_SB.
C '          AND A~LOEKZ = '' '''.
APPEND LV_SB TO LT_P.
A '          AND K~VERWMERKM = P_QMIC'.
A '          AND K~GUELTIGAB <= SY-DATUM.'.
A '      " Change state terbaru per karakteristik plan'.
CLEAR LV_SB.
C '      SORT LT_PLMK BY GUELTIGAB DESCENDI'.
C 'NG ZAEHL DESCENDING.'.
APPEND LV_SB TO LT_P.
A '      READ TABLE LT_PLMK INTO LS_PLMK INDEX 1.'.
A '      IF SY-SUBRC = 0 AND LS_PLMK-LOEKZ IS INITIAL.'.
CLEAR LV_SB.
C '        LS_PLMC-FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '        LS_PLMC-PLMK  = LS_PLMK.'.
A '      ENDIF.'.
A '      INSERT LS_PLMC INTO TABLE ST_PLMC.'.
A '    ENDIF.'.
CLEAR LV_SB.
C '    IF LS_PLMC-FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '      PS_PLMK = LS_PLMC-PLMK.'.
CLEAR LV_SB.
C '      P_FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '      RETURN.'.
A '    ENDIF.'.
A '  ENDLOOP.'.
A 'ENDFORM.                    " GET_PLAN_MIC'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  NOLOT_STATUS'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* 09/12/2026 (no.15 tracker COA, Pak Mug'.
C 'i): MIC mapping tidak ketemu di'.
APPEND LV_SB TO LT_P.
A '* lot tahap "Mapping for Get Insp.". Status:'.
CLEAR LV_SB.
C '*  T = lot tahap tidak ditemukan (tidak '.
C 'bisa menilai mapping)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*  M = material lot punya inspection pla'.
C 'n aktif, tapi MIC tidak ada di'.
APPEND LV_SB TO LT_P.
A '*      plan -> mapping ZQM001A salah'.
CLEAR LV_SB.
C '*  L = MIC ada di plan (atau plan tidak '.
C 'ada / barrier) -> lot belum'.
APPEND LV_SB TO LT_P.
A '*      lengkap'.
CLEAR LV_SB.
C '* Multi-level: bila lot tahap utama koso'.
C 'ng, pakai lot silsilah tahap'.
APPEND LV_SB TO LT_P.
A '* yang sama (GT_MT_LOT).'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM NOLOT_STATUS USING    P_INS  TYPE QALS-PRUEFLOS'.
A '                           P_QMIC TYPE QPMK-MKMNR'.
A '                           P_MAP  TYPE CLIKE'.
A '                  CHANGING P_ST   TYPE C.'.
A '  DATA: LT_LOT   TYPE STANDARD TABLE OF QALS-PRUEFLOS,'.
A '        LV_LOT   TYPE QALS-PRUEFLOS,'.
A '        LV_STG   TYPE C LENGTH 2,'.
A '        LV_MATNR TYPE QALS-MATNR,'.
A '        LV_WERK  TYPE QALS-WERK,'.
A '        LV_PLNNR TYPE MAPL-PLNNR,'.
A '        LV_MK    TYPE PLMK-VERWMERKM,'.
A '        LV_PLAN  TYPE C LENGTH 1.'.
A ' '.
CLEAR LV_SB.
C '  P_ST = ''L''.'.
APPEND LV_SB TO LT_P.
A '  IF P_INS IS NOT INITIAL.'.
A '    APPEND P_INS TO LT_LOT.'.
A '  ELSE.'.
CLEAR LV_SB.
C '    IF P_MAP CS ''JR''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      LV_STG = ''JR''.'.
APPEND LV_SB TO LT_P.
A '    ELSE.'.
CLEAR LV_SB.
C '      LV_STG = ''SR''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
CLEAR LV_SB.
C '    LOOP AT GT_MT_LOT INTO GS_MT_LOT WHE'.
C 'RE STAGE = LV_STG.'.
APPEND LV_SB TO LT_P.
A '      APPEND GS_MT_LOT-LOT TO LT_LOT.'.
A '    ENDLOOP.'.
A '  ENDIF.'.
A '  IF LT_LOT[] IS INITIAL.'.
CLEAR LV_SB.
C '    P_ST = ''T''.'.
APPEND LV_SB TO LT_P.
A '    RETURN.'.
A '  ENDIF.'.
CLEAR LV_SB.
C '  " Barrier MVTR/OTR dicocokkan longgar '.
C '(WVTR/O2TR), tidak dinilai'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  IF P_QMIC CS ''MVTR'' OR P_QMIC CS ''OTR'''.
C '.'.
APPEND LV_SB TO LT_P.
A '    RETURN.'.
A '  ENDIF.'.
A ' '.
A '  CLEAR LV_PLAN.'.
A '  LOOP AT LT_LOT INTO LV_LOT.'.
A '    CLEAR: LV_MATNR, LV_WERK.'.
A '    SELECT SINGLE MATNR WERK INTO (LV_MATNR, LV_WERK)'.
A '      FROM QALS WHERE PRUEFLOS = LV_LOT.'.
A '    CHECK SY-SUBRC = 0.'.
A '    CLEAR LV_PLNNR.'.
A '    SELECT SINGLE PLNNR INTO LV_PLNNR FROM MAPL'.
A '      WHERE MATNR = LV_MATNR'.
A '        AND WERKS = LV_WERK'.
CLEAR LV_SB.
C '        AND PLNTY = ''Q'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        AND LOEKZ = '' ''.'.
APPEND LV_SB TO LT_P.
A '    CHECK SY-SUBRC = 0.'.
CLEAR LV_SB.
C '    LV_PLAN = ''X''.'.
APPEND LV_SB TO LT_P.
A '    CLEAR LV_MK.'.
A '    SELECT SINGLE K~VERWMERKM INTO LV_MK'.
A '      FROM MAPL AS M INNER JOIN PLMK AS K'.
A '        ON K~PLNTY = M~PLNTY AND K~PLNNR = M~PLNNR'.
A '      WHERE M~MATNR = LV_MATNR'.
A '        AND M~WERKS = LV_WERK'.
CLEAR LV_SB.
C '        AND M~PLNTY = ''Q'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        AND M~LOEKZ = '' '''.
APPEND LV_SB TO LT_P.
A '        AND K~VERWMERKM = P_QMIC'.
CLEAR LV_SB.
C '        AND K~LOEKZ = '' ''.'.
APPEND LV_SB TO LT_P.
A '    IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '      RETURN.                          "'.
C ' ada di plan -> ''L'''.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '  ENDLOOP.'.
CLEAR LV_SB.
C '  IF LV_PLAN = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    P_ST = ''M''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A 'ENDFORM.                    " NOLOT_STATUS'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  SET_LOT_STATUS'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* 09/12/2026 (no.15): status final baris'.
C ' IT_DATA (sesudah rata-rata).'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* INSLOT kosong = tidak ada roll yang MI'.
C 'C-nya ketemu di lot (status'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* L/T/M dari GET_MIC). INSLOT terisi tap'.
C 'i value kosong/0 pengganti dan'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* QAMR tidak punya hasil = R (belum di-r'.
C 'ecord). 0 hasil uji asli tetap'.
APPEND LV_SB TO LT_P.
A '* sah (tanpa status).'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM SET_LOT_STATUS CHANGING PS_DATA LIKE IT_DATA.'.
A '  DATA: LV_ANZ   TYPE QAMR-ANZWERTG,'.
A '        LV_CODE1 TYPE QAMR-CODE1.'.
A ' '.
A '  IF PS_DATA-INSLOT IS INITIAL.'.
A '    IF PS_DATA-LOT_ST IS INITIAL.'.
CLEAR LV_SB.
C '      PS_DATA-LOT_ST = ''L''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '    RETURN.'.
A '  ENDIF.'.
A '  CLEAR: PS_DATA-LOT_ST, PS_DATA-LOT_MAP.'.
CLEAR LV_SB.
C '  IF NOT ( PS_DATA-CMICMIT IS INITIAL OR'.
C ' PS_DATA-CMICMIT = ''-'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '           OR PS_DATA-CMICMIT = ''0'' ).'.
APPEND LV_SB TO LT_P.
A '    RETURN.'.
A '  ENDIF.'.
A '  CLEAR: LV_ANZ, LV_CODE1.'.
CLEAR LV_SB.
C '  SELECT SINGLE R~ANZWERTG R~CODE1 INTO '.
C '(LV_ANZ, LV_CODE1)'.
APPEND LV_SB TO LT_P.
A '    FROM QAMV AS V INNER JOIN QAMR AS R'.
CLEAR LV_SB.
C '      ON R~PRUEFLOS = V~PRUEFLOS AND R~V'.
C 'ORGLFNR = V~VORGLFNR'.
APPEND LV_SB TO LT_P.
A '     AND R~MERKNR = V~MERKNR'.
A '    WHERE V~PRUEFLOS  = PS_DATA-INSLOT'.
A '      AND V~VERWMERKM = PS_DATA-BATCH_MIC.'.
CLEAR LV_SB.
C '  IF SY-SUBRC <> 0 OR ( LV_ANZ = 0 AND L'.
C 'V_CODE1 IS INITIAL ).'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    PS_DATA-LOT_ST = ''R''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A 'ENDFORM.                    " SET_LOT_STATUS'.
R 'ZQMI_COA_F01' 7579 7579.
R 'ZQMI_COA_F02' 1 8.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 14 18.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 335 371.
A '        LV_COAMAT TYPE MARA-MATNR,'.
R 'ZQMI_COA_F02' 373 385.
CLEAR LV_SB.
C '  " 08/12/2026: centang massal per DO + '.
C 'material COA (1 material bisa'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  " tersebar di beberapa item DO, baris '.
C 'MIC-nya satu kelompok COA)'.
APPEND LV_SB TO LT_P.
A '  LV_COAMAT = IT_DATA-COA_MAT.'.
R 'ZQMI_COA_F02' 387 388.
A '                    AND COA_MAT = LV_COAMAT.'.
R 'ZQMI_COA_F02' 390 396.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 400 402.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 406 408.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 417 730.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 742 744.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 748 750.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 754 759.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 766 771.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 778 780.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 813 817.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 823 827.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 838 1034.
CLEAR LV_SB.
C '        IT_DATA-MANUAL = ''X''.           '.
C '       " 09/12/2026 (no.15)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        MODIFY IT_DATA TRANSPORTING ORIG'.
C '_CMICMIT SAVED_CMICMIT MANUAL'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F02' 1036 1218.
A '  CLEAR: P_EMPTY, P_RANGE, GV_LOT_MSG.'.
CLEAR LV_SB.
C '  " 09/12/2026 (no.15): MIC tanpa hasil '.
C 'lot (belum di-Save manual)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  " tidak boleh tercetak, termasuk 0 pen'.
C 'gganti yang masih dalam limit'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  " Prioritas pesan: M (mapping) > T/L ('.
C 'lot) > R (belum di-record)'.
APPEND LV_SB TO LT_P.
A '  DO 3 TIMES.'.
CLEAR LV_SB.
C '    LOOP AT IT_DETAIL WHERE CHK EQ ''X'' A'.
C 'ND LOT_ST <> SPACE'.
APPEND LV_SB TO LT_P.
A '                        AND MANUAL = SPACE.'.
A '      CASE SY-INDEX.'.
CLEAR LV_SB.
C '        WHEN 1. CHECK IT_DETAIL-LOT_ST ='.
C ' ''M''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        WHEN 2. CHECK IT_DETAIL-LOT_ST ='.
C ' ''T'' OR IT_DETAIL-LOT_ST = ''L''.'.
APPEND LV_SB TO LT_P.
A '      ENDCASE.'.
CLEAR LV_SB.
C '      IF IT_DETAIL-LOT_ST = ''R''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        P_EMPTY = ''X''.'.
APPEND LV_SB TO LT_P.
A '      ELSE.'.
CLEAR LV_SB.
C '        PERFORM BUILD_LOT_MSG USING IT_D'.
C 'ETAIL-LOT_ST IT_DETAIL-MIC'.
APPEND LV_SB TO LT_P.
A '                                    IT_DETAIL-LOT_MAP'.
A '                           CHANGING GV_LOT_MSG.'.
A '      ENDIF.'.
A '      RETURN.'.
A '    ENDLOOP.'.
A '  ENDDO.'.
R 'ZQMI_COA_F02' 1220 1263.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  BUILD_OUT_ICON'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* 09/12/2026 (no.15 tracker COA): ikon k'.
C 'olom Out Limit + tooltip.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*  M (MIC tidak ada di plan)        -> s'.
C 'egitiga peringatan'.
APPEND LV_SB TO LT_P.
A '*  R/L/T (data/lot belum lengkap)   -> LED kuning'.
A '*  di luar limit                    -> LED merah'.
CLEAR LV_SB.
C '*  value sudah di-Save manual       -> i'.
C 'kon status hilang (hanya merah'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*                                      b'.
C 'ila value di luar limit)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM BUILD_OUT_ICON USING    P_ST     TYPE C'.
A '                             P_MANUAL TYPE C'.
A '                             P_RANGE  TYPE C'.
A '                             P_MAP    TYPE CLIKE'.
A '                             P_LOT    TYPE ANY'.
A '                             P_MIN    TYPE CLIKE'.
A '                             P_MAX    TYPE CLIKE'.
A '                    CHANGING P_ICON   TYPE ANY.'.
A '  DATA: LV_NAME TYPE ICON-NAME,'.
A '        LV_INFO TYPE C LENGTH 50,'.
A '        LV_LOT  TYPE C LENGTH 12.'.
A ' '.
A '  CLEAR P_ICON.'.
A '  IF P_ST IS NOT INITIAL AND P_MANUAL IS INITIAL.'.
A '    CASE P_ST.'.
CLEAR LV_SB.
C '      WHEN ''M''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        LV_NAME = ''ICON_WARNING''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        CONCATENATE ''MIC tidak ada di pl'.
C 'an'' P_MAP ''- cek ZQM001A'''.
APPEND LV_SB TO LT_P.
A '          INTO LV_INFO SEPARATED BY SPACE.'.
CLEAR LV_SB.
C '      WHEN ''T''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        LV_NAME = ''ICON_LED_YELLOW''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        CONCATENATE ''Lot'' P_MAP ''tidak d'.
C 'itemukan'''.
APPEND LV_SB TO LT_P.
A '          INTO LV_INFO SEPARATED BY SPACE.'.
CLEAR LV_SB.
C '      WHEN ''R''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        LV_NAME = ''ICON_LED_YELLOW''.'.
APPEND LV_SB TO LT_P.
A '        WRITE P_LOT TO LV_LOT NO-ZERO.'.
A '        CONDENSE LV_LOT.'.
A '        IF LV_LOT IS INITIAL.'.
CLEAR LV_SB.
C '          LV_INFO = ''Hasil belum di-reco'.
C 'rd''.'.
APPEND LV_SB TO LT_P.
A '        ELSE.'.
CLEAR LV_SB.
C '          CONCATENATE ''Hasil belum di-re'.
C 'cord (lot'' LV_LOT INTO LV_INFO'.
APPEND LV_SB TO LT_P.
A '            SEPARATED BY SPACE.'.
CLEAR LV_SB.
C '          CONCATENATE LV_INFO '')'' INTO L'.
C 'V_INFO.'.
APPEND LV_SB TO LT_P.
A '        ENDIF.'.
A '      WHEN OTHERS.'.
CLEAR LV_SB.
C '        LV_NAME = ''ICON_LED_YELLOW''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        CONCATENATE ''MIC tidak ada di lo'.
C 't'' P_MAP'.
APPEND LV_SB TO LT_P.
A '          INTO LV_INFO SEPARATED BY SPACE.'.
A '    ENDCASE.'.
CLEAR LV_SB.
C '  ELSEIF P_RANGE = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    LV_NAME = ''ICON_LED_RED''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    CONCATENATE ''Di luar limit'' P_MIN ''-'.
C ''' P_MAX'.
APPEND LV_SB TO LT_P.
A '      INTO LV_INFO SEPARATED BY SPACE.'.
A '  ELSE.'.
A '    RETURN.'.
A '  ENDIF.'.
A ' '.
CLEAR LV_SB.
C '  CALL FUNCTION ''ICON_CREATE'''.
APPEND LV_SB TO LT_P.
A '    EXPORTING'.
A '      NAME                  = LV_NAME'.
A '      INFO                  = LV_INFO'.
CLEAR LV_SB.
C '      ADD_STDINF            = '' '''.
APPEND LV_SB TO LT_P.
A '    IMPORTING'.
A '      RESULT                = P_ICON'.
A '    EXCEPTIONS'.
A '      ICON_NOT_FOUND        = 1'.
A '      OUTPUTFIELD_TOO_SHORT = 2'.
A '      OTHERS                = 3.'.
A '  IF SY-SUBRC <> 0.'.
A '    CLEAR P_ICON.'.
CLEAR LV_SB.
C '    IF LV_NAME = ''ICON_LED_RED''.'.
APPEND LV_SB TO LT_P.
A '      P_ICON = ICON_LED_RED.'.
CLEAR LV_SB.
C '    ELSEIF LV_NAME = ''ICON_WARNING''.'.
APPEND LV_SB TO LT_P.
A '      P_ICON = ICON_WARNING.'.
A '    ELSE.'.
A '      P_ICON = ICON_LED_YELLOW.'.
A '    ENDIF.'.
A '  ENDIF.'.
A 'ENDFORM.                    " BUILD_OUT_ICON'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  BUILD_LOT_MSG'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* 09/12/2026 (no.15): pesan Print ditola'.
C 'k untuk MIC tanpa hasil lot.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM BUILD_LOT_MSG USING    P_ST  TYPE C'.
A '                            P_MIC TYPE CLIKE'.
A '                            P_MAP TYPE CLIKE'.
A '                   CHANGING P_MSG TYPE STRING.'.
A '  CLEAR P_MSG.'.
A '  CASE P_ST.'.
CLEAR LV_SB.
C '    WHEN ''M''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      CONCATENATE ''MIC'' P_MIC ''tidak ada'.
C ' di inspection plan'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        P_MAP ''. Cek Mapping COA (ZQM001'.
C 'A) atau hubungi Tim QA.'''.
APPEND LV_SB TO LT_P.
A '        INTO P_MSG SEPARATED BY SPACE.'.
CLEAR LV_SB.
C '    WHEN ''T''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      CONCATENATE ''Inspection Lot'' P_MAP'.
C ' ''untuk MIC'' P_MIC'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        ''tidak ditemukan. Isi value & Sa'.
C 've, atau hubungi Tim QA.'''.
APPEND LV_SB TO LT_P.
A '        INTO P_MSG SEPARATED BY SPACE.'.
A '    WHEN OTHERS.'.
CLEAR LV_SB.
C '      CONCATENATE ''MIC'' P_MIC ''tidak dit'.
C 'emukan di Inspection Lot'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        P_MAP ''. Isi value & Save, atau '.
C 'hubungi Tim QA.'''.
APPEND LV_SB TO LT_P.
A '        INTO P_MSG SEPARATED BY SPACE.'.
A '  ENDCASE.'.
CLEAR LV_SB.
C '  REPLACE ALL OCCURRENCES OF '' .'' IN P_M'.
C 'SG WITH ''.''.'.
APPEND LV_SB TO LT_P.
A 'ENDFORM.                    " BUILD_LOT_MSG'.
R 'ZQMI_COA_F02' 1264 1264.
R 'ZQMI_COA_ALV' 1 636.
A 'FORM ZZ_MT_RUN USING PV TYPE LIPS-VBELN.'.
A '  DATA: LV_S TYPE STRING, LV_N TYPE STRING.'.
A '  FIELD-SYMBOLS: <V> TYPE ANY.'.
CLEAR LV_SB.
C '  CALL FUNCTION ''CONVERSION_EXIT_ATINN_I'.
C 'NPUT'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    EXPORTING INPUT = ''ZZNOMORROLL'' IMPO'.
C 'RTING OUTPUT = ATINN_ROLL.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  CALL FUNCTION ''CONVERSION_EXIT_ATINN_I'.
C 'NPUT'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    EXPORTING INPUT = ''ZZCODE'' IMPORTING'.
C ' OUTPUT = ATINN_CODE.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  CALL FUNCTION ''CONVERSION_EXIT_ATINN_I'.
C 'NPUT'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    EXPORTING INPUT = ''ZZWIDTH'' IMPORTIN'.
C 'G OUTPUT = ATINN_WIDTH.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  CALL FUNCTION ''CONVERSION_EXIT_ATINN_I'.
C 'NPUT'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    EXPORTING INPUT = ''ZZLENGTH'' IMPORTI'.
C 'NG OUTPUT = ATINN_LENGTH.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  P_VBELN-SIGN = ''I''. P_VBELN-OPTION = '''.
C 'EQ''. P_VBELN-LOW = PV.'.
APPEND LV_SB TO LT_P.
A '  APPEND P_VBELN.'.
A '  SELECT * FROM CABN INTO TABLE GT_SRJR_CABN'.
CLEAR LV_SB.
C '    WHERE ATNAM IN (''ZZDERIVATIVEMS'', ''Z'.
C 'ZPOSITIONMS'','.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                    ''ZZDERIVATIVESS'', ''Z'.
C 'ZPOSITIONSS'','.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                    ''ZZCRITERIA'', ''ZZWID'.
C 'TH'').'.
APPEND LV_SB TO LT_P.
A '  PERFORM GET_DATA.'.
A '  LOOP AT IT_DATA.'.
A '    CLEAR LV_S.'.
A '    DO 12 TIMES.'.
A '      CASE SY-INDEX.'.
A '        WHEN 1. ASSIGN IT_DATA-VBELN TO <V>.'.
A '        WHEN 2. ASSIGN IT_DATA-MATNR TO <V>.'.
A '        WHEN 3. ASSIGN IT_DATA-CHK TO <V>.'.
A '        WHEN 4. ASSIGN IT_DATA-NUM TO <V>.'.
A '        WHEN 5. ASSIGN IT_DATA-MIC TO <V>.'.
A '        WHEN 6. ASSIGN IT_DATA-CMICMIT TO <V>.'.
A '        WHEN 7. ASSIGN IT_DATA-INSLOT TO <V>.'.
A '        WHEN 8. ASSIGN IT_DATA-MICDES TO <V>.'.
A '        WHEN 9. ASSIGN IT_DATA-UOM TO <V>.'.
A '        WHEN 10. ASSIGN IT_DATA-MICMIN TO <V>.'.
A '        WHEN 11. ASSIGN IT_DATA-MICMAX TO <V>.'.
A '        WHEN 12. ASSIGN IT_DATA-LOT_ST TO <V>.'.
A '      ENDCASE.'.
A '      LV_N = <V>. CONDENSE LV_N.'.
CLEAR LV_SB.
C '      CONCATENATE LV_S LV_N INTO LV_S SE'.
C 'PARATED BY ''|''.'.
APPEND LV_SB TO LT_P.
A '    ENDDO.'.
A '    WRITE: / LV_S.'.
A '  ENDLOOP.'.
A 'ENDFORM.'.
A ' '.
GENERATE SUBROUTINE POOL LT_P NAME LV_PROG MESSAGE LV_MSG
  LINE LV_LIN WORD LV_WRD.
IF SY-SUBRC <> 0.
  WRITE: / 'GENERR', SY-SUBRC, LV_LIN, LV_WRD.
  WRITE: / LV_MSG.
  READ TABLE LT_P INTO LV_L INDEX LV_LIN. WRITE: / LV_L(120).
  EXIT.
ENDIF.
PERFORM ZZ_MT_RUN IN PROGRAM (LV_PROG) USING PV.
