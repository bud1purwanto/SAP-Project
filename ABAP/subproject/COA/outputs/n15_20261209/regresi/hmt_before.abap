REPORT ZTMP_MT_POOLRUN.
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
R 'ZQMI_COA_TOP' 1 194.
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
R 'ZQMI_COA_TOP' 356 571.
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
R 'ZQMI_COA_F01' 837 2744.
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
R 'ZQMI_COA_F02' 766 771.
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
R 'ZQMI_COA_F02' 838 1263.
R 'ZQMI_COA_ALV' 1 635.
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
A '    DO 7 TIMES.'.
A '      CASE SY-INDEX.'.
A '        WHEN 1. ASSIGN IT_DATA-VBELN TO <V>.'.
A '        WHEN 2. ASSIGN IT_DATA-MATNR TO <V>.'.
A '        WHEN 3. ASSIGN IT_DATA-CHK TO <V>.'.
A '        WHEN 4. ASSIGN IT_DATA-NUM TO <V>.'.
A '        WHEN 5. ASSIGN IT_DATA-MIC TO <V>.'.
A '        WHEN 6. ASSIGN IT_DATA-CMICMIT TO <V>.'.
A '        WHEN 7. ASSIGN IT_DATA-INSLOT TO <V>.'.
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
