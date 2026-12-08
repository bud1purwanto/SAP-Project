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
A 'DATA P_VWID TYPE C LENGTH 60.'.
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
R 'ZQMI_COA_TOP' 311 332.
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
R 'ZQMI_COA_TOP' 353 568.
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
R 'ZQMI_COA_F01' 30 118.
CLEAR LV_SB.
C '* Perf 08/12/2026 (#2,#4,#5): cache QAMV'.
C ', ZBATCHISTORY, QALS Z04, LIKP.'.
APPEND LV_SB TO LT_P.
A '  TYPES: BEGIN OF TY_QAMV_CACHE,'.
A '           PRUEFLOS   TYPE QAMV-PRUEFLOS,'.
A '           VERWMERKM  TYPE QAMV-VERWMERKM,'.
A '           KURZTEXT   TYPE QAMV-KURZTEXT,'.
A '           TOLERANZUN TYPE QAMV-TOLERANZUN,'.
A '           TOLERANZOB TYPE QAMV-TOLERANZOB,'.
A '           MERKNR     TYPE QAMV-MERKNR,'.
A '           STELLEN    TYPE QAMV-STELLEN,'.
A '         END OF TY_QAMV_CACHE,'.
A '         BEGIN OF TY_BATCH_MAP,'.
A '           CHARG  TYPE CHARG_D,'.
A '           RCHARG TYPE CHARG_D,'.
A '         END OF TY_BATCH_MAP,'.
A '         BEGIN OF TY_QALS_Z04,'.
A '           CHARG    TYPE CHARG_D,'.
A '           PRUEFLOS TYPE QALS-PRUEFLOS,'.
A '         END OF TY_QALS_Z04,'.
A '         BEGIN OF TY_LIKP_KUN,'.
A '           VBELN TYPE LIKP-VBELN,'.
A '           KUNAG TYPE LIKP-KUNAG,'.
A '         END OF TY_LIKP_KUN.'.
CLEAR LV_SB.
C '  DATA: GT_QAMV_LOT    TYPE HASHED TABLE'.
C ' OF QALS-PRUEFLOS'.
APPEND LV_SB TO LT_P.
A '                         WITH UNIQUE KEY TABLE_LINE,'.
CLEAR LV_SB.
C '        GT_QAMV_CACHE  TYPE HASHED TABLE'.
C ' OF TY_QAMV_CACHE'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                         WITH UNIQUE KEY'.
C ' PRUEFLOS VERWMERKM,'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        GT_ORIG_CACHE  TYPE HASHED TABLE'.
C ' OF TY_BATCH_MAP'.
APPEND LV_SB TO LT_P.
A '                         WITH UNIQUE KEY CHARG,'.
CLEAR LV_SB.
C '        GT_NEWEST_CACHE TYPE HASHED TABL'.
C 'E OF TY_BATCH_MAP'.
APPEND LV_SB TO LT_P.
A '                         WITH UNIQUE KEY CHARG,'.
A '        GT_QALS_Z04    TYPE HASHED TABLE OF TY_QALS_Z04'.
A '                         WITH UNIQUE KEY CHARG,'.
A '        GT_LIKP_CACHE  TYPE HASHED TABLE OF TY_LIKP_KUN'.
A '                         WITH UNIQUE KEY VBELN.'.
R 'ZQMI_COA_F01' 119 123.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F01' 240 436.
A '  REFRESH: GT_QAMV_LOT, GT_QAMV_CACHE, GT_ORIG_CACHE,'.
A '           GT_NEWEST_CACHE, GT_QALS_Z04, GT_LIKP_CACHE.'.
R 'ZQMI_COA_F01' 437 496.
A '      PERFORM CACHED_LIKP_KUNAG USING IT_DATA-VBELN'.
A '                                CHANGING LV_KUNNR.'.
R 'ZQMI_COA_F01' 500 507.
A '      PERFORM CACHED_LIKP_KUNAG USING IT_DATA-VBELN'.
A '                                CHANGING LV_KUNNR.'.
R 'ZQMI_COA_F01' 511 1241.
A '    DATA: LS_QAMV_C  TYPE TY_QAMV_CACHE,'.
A '          LV_QAMV_RC TYPE SY-SUBRC.'.
R 'ZQMI_COA_F01' 1242 1243.
A '      LV_QAMV_RC = 4.'.
R 'ZQMI_COA_F01' 1244 1244.
A '        PERFORM CACHED_QAMV_READ USING INS IT_ZMAP-MIC'.
CLEAR LV_SB.
C '                                 CHANGIN'.
C 'G LS_QAMV_C LV_QAMV_RC.'.
APPEND LV_SB TO LT_P.
A '        IF LV_QAMV_RC = 0.'.
A '          LV_MT_MK = LS_QAMV_C-MERKNR.'.
A '        ENDIF.'.
R 'ZQMI_COA_F01' 1248 1248.
A '      IF INS IS INITIAL OR LV_QAMV_RC <> 0.'.
R 'ZQMI_COA_F01' 1250 1255.
CLEAR LV_SB.
C '          PERFORM CACHED_QAMV_READ USING'.
C ' GS_MT_LOT-LOT IT_ZMAP-MIC'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                   CHANG'.
C 'ING LS_QAMV_C LV_QAMV_RC.'.
APPEND LV_SB TO LT_P.
A '          IF LV_QAMV_RC = 0.'.
A '            LV_MT_MK = LS_QAMV_C-MERKNR.'.
R 'ZQMI_COA_F01' 1260 1267.
A '      PERFORM CACHED_QAMV_READ USING INS LV_QMIC'.
CLEAR LV_SB.
C '                               CHANGING '.
C 'LS_QAMV_C LV_QAMV_RC.'.
APPEND LV_SB TO LT_P.
A '      IF LV_QAMV_RC EQ 0.'.
A '        IT_MIC-MIC     = LS_QAMV_C-VERWMERKM.'.
A '        IT_MIC-MICDES  = LS_QAMV_C-KURZTEXT.'.
A '        IT_MIC-MICMIN  = LS_QAMV_C-TOLERANZUN.'.
A '        IT_MIC-MICMAX  = LS_QAMV_C-TOLERANZOB.'.
A '        IT_MIC-MERKNR  = LS_QAMV_C-MERKNR.'.
A '        IT_MIC-STELLEN = LS_QAMV_C-STELLEN.'.
R 'ZQMI_COA_F01' 1275 2720.
A '*'.
R 'ZQMI_COA_F01' 2722 3218.
A 'DATA: GT_TRACE_DATA TYPE HASHED TABLE OF TY_TRACE_DATA'.
A '        WITH UNIQUE KEY MOTHER_ROLL,'.
R 'ZQMI_COA_F01' 3220 3280.
A '  READ TABLE GT_TRACE_DATA INTO GS_TRACE_DATA'.
A '    WITH TABLE KEY MOTHER_ROLL = L_MOTHER_ROLL.'.
R 'ZQMI_COA_F01' 3283 3337.
A '      PERFORM PRELOAD_SR_BATCHES TABLES LT_SR.'.
R 'ZQMI_COA_F01' 3338 3343.
CLEAR LV_SB.
C '        PERFORM CACHED_QALS_Z04 USING LV'.
C '_LATEST_SR CHANGING LV_TMP_LOT.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 3345 3348.
CLEAR LV_SB.
C '            PERFORM CACHED_QALS_Z04 USIN'.
C 'G LV_SEARCH_SR CHANGING LV_TMP_LOT.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 3350 3554.
A '  INSERT GS_TRACE_DATA INTO TABLE GT_TRACE_DATA.'.
R 'ZQMI_COA_F01' 3556 3561.
A '  DATA: LV_OLD_BATCH TYPE CHARG_D,'.
A '        LS_BM        TYPE TY_BATCH_MAP.'.
A '  READ TABLE GT_ORIG_CACHE INTO LS_BM'.
A '    WITH TABLE KEY CHARG = P_BATCH.'.
A '  IF SY-SUBRC = 0.'.
A '    P_ORIGINAL_BATCH = LS_BM-RCHARG.'.
A '    RETURN.'.
A '  ENDIF.'.
R 'ZQMI_COA_F01' 3563 3576.
A '  LS_BM-CHARG  = P_BATCH.'.
A '  LS_BM-RCHARG = P_ORIGINAL_BATCH.'.
A '  INSERT LS_BM INTO TABLE GT_ORIG_CACHE.'.
R 'ZQMI_COA_F01' 3577 3582.
A '  DATA: LV_NEW_BATCH TYPE CHARG_D,'.
A '        LS_BM        TYPE TY_BATCH_MAP.'.
A '  READ TABLE GT_NEWEST_CACHE INTO LS_BM'.
A '    WITH TABLE KEY CHARG = P_BATCH.'.
A '  IF SY-SUBRC = 0.'.
A '    P_NEWEST_BATCH = LS_BM-RCHARG.'.
A '    RETURN.'.
A '  ENDIF.'.
R 'ZQMI_COA_F01' 3584 3597.
A '  LS_BM-CHARG  = P_BATCH.'.
A '  LS_BM-RCHARG = P_NEWEST_BATCH.'.
A '  INSERT LS_BM INTO TABLE GT_NEWEST_CACHE.'.
R 'ZQMI_COA_F01' 3598 7225.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*& Perf 08/12/2026 (#2,#4,#5): helper ca'.
C 'che QAMV, LIKP, QALS Z04 & LT_SR.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C 'FORM CACHED_QAMV_READ USING    P_INS   T'.
C 'YPE QALS-PRUEFLOS'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                               P_MIC   T'.
C 'YPE QAMV-VERWMERKM'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                      CHANGING PS_QAMV T'.
C 'YPE TY_QAMV_CACHE'.
APPEND LV_SB TO LT_P.
A '                               P_RC    TYPE SY-SUBRC.'.
A '  DATA: LT_Q TYPE STANDARD TABLE OF TY_QAMV_CACHE,'.
A '        LS_Q TYPE TY_QAMV_CACHE.'.
A '  CLEAR PS_QAMV.'.
A '  READ TABLE GT_QAMV_LOT TRANSPORTING NO FIELDS'.
A '    WITH TABLE KEY TABLE_LINE = P_INS.'.
A '  IF SY-SUBRC <> 0.'.
A '    INSERT P_INS INTO TABLE GT_QAMV_LOT.'.
CLEAR LV_SB.
C '    SELECT PRUEFLOS VERWMERKM KURZTEXT T'.
C 'OLERANZUN TOLERANZOB'.
APPEND LV_SB TO LT_P.
A '           MERKNR STELLEN'.
A '      FROM QAMV INTO TABLE LT_Q'.
A '      WHERE PRUEFLOS = P_INS.'.
A '    LOOP AT LT_Q INTO LS_Q.'.
A '      INSERT LS_Q INTO TABLE GT_QAMV_CACHE.'.
A '    ENDLOOP.'.
A '  ENDIF.'.
A '  READ TABLE GT_QAMV_CACHE INTO PS_QAMV'.
A '    WITH TABLE KEY PRUEFLOS  = P_INS'.
A '                   VERWMERKM = P_MIC.'.
A '  P_RC = SY-SUBRC.'.
A 'ENDFORM.                    " CACHED_QAMV_READ'.
A ' '.
A 'FORM CACHED_LIKP_KUNAG USING    P_VBELN TYPE LIKP-VBELN'.
CLEAR LV_SB.
C '                       CHANGING P_KUNAG '.
C 'TYPE LIKP-KUNAG.'.
APPEND LV_SB TO LT_P.
A '  DATA: LS_LK TYPE TY_LIKP_KUN.'.
A '  READ TABLE GT_LIKP_CACHE INTO LS_LK'.
A '    WITH TABLE KEY VBELN = P_VBELN.'.
A '  IF SY-SUBRC <> 0.'.
A '    CLEAR LS_LK.'.
A '    LS_LK-VBELN = P_VBELN.'.
A '    SELECT SINGLE KUNAG INTO LS_LK-KUNAG'.
A '      FROM LIKP'.
A '      WHERE VBELN = P_VBELN.'.
A '    INSERT LS_LK INTO TABLE GT_LIKP_CACHE.'.
A '  ENDIF.'.
A '  P_KUNAG = LS_LK-KUNAG.'.
A 'ENDFORM.                    " CACHED_LIKP_KUNAG'.
A ' '.
A 'FORM CACHED_QALS_Z04 USING    P_CHARG TYPE CHARG_D'.
CLEAR LV_SB.
C '                     CHANGING P_LOT   TY'.
C 'PE QALS-PRUEFLOS.'.
APPEND LV_SB TO LT_P.
A '  DATA: LS_QZ TYPE TY_QALS_Z04.'.
A '  READ TABLE GT_QALS_Z04 INTO LS_QZ'.
A '    WITH TABLE KEY CHARG = P_CHARG.'.
A '  IF SY-SUBRC <> 0.'.
A '    CLEAR LS_QZ.'.
A '    LS_QZ-CHARG = P_CHARG.'.
A '    SELECT SINGLE PRUEFLOS INTO LS_QZ-PRUEFLOS'.
A '      FROM QALS'.
A '      WHERE CHARG = P_CHARG'.
CLEAR LV_SB.
C '        AND ART   = ''Z04''.'.
APPEND LV_SB TO LT_P.
A '    INSERT LS_QZ INTO TABLE GT_QALS_Z04.'.
A '  ENDIF.'.
A '  P_LOT = LS_QZ-PRUEFLOS.'.
A 'ENDFORM.                    " CACHED_QALS_Z04'.
A ' '.
CLEAR LV_SB.
C 'FORM PRELOAD_SR_BATCHES TABLES PT_SR STR'.
C 'UCTURE ZQM_GET_BATCH_SR.'.
APPEND LV_SB TO LT_P.
A '  TYPES: BEGIN OF TY_CH,'.
A '           CHARG TYPE CHARG_D,'.
A '         END OF TY_CH.'.
A '  DATA: LT_MISS  TYPE STANDARD TABLE OF TY_CH,'.
A '        LS_MISS  TYPE TY_CH,'.
CLEAR LV_SB.
C '        LT_HAS   TYPE HASHED TABLE OF CH'.
C 'ARG_D WITH UNIQUE KEY TABLE_LINE,'.
APPEND LV_SB TO LT_P.
A '        LS_SR    TYPE ZQM_GET_BATCH_SR,'.
A '        LS_BM    TYPE TY_BATCH_MAP,'.
A '        LT_QMISS TYPE STANDARD TABLE OF TY_CH,'.
A '        LT_QZ    TYPE STANDARD TABLE OF TY_QALS_Z04,'.
A '        LS_QZ    TYPE TY_QALS_Z04,'.
A '        LV_NEW   TYPE CHARG_D,'.
CLEAR LV_SB.
C '        LT_SEEN  TYPE HASHED TABLE OF CH'.
C 'ARG_D WITH UNIQUE KEY TABLE_LINE.'.
APPEND LV_SB TO LT_P.
A '  LOOP AT PT_SR INTO LS_SR.'.
A '    CHECK LS_SR-CHARG IS NOT INITIAL.'.
A '    READ TABLE GT_NEWEST_CACHE TRANSPORTING NO FIELDS'.
A '      WITH TABLE KEY CHARG = LS_SR-CHARG.'.
A '    IF SY-SUBRC <> 0.'.
A '      INSERT LS_SR-CHARG INTO TABLE LT_SEEN.'.
A '      IF SY-SUBRC = 0.'.
A '        LS_MISS-CHARG = LS_SR-CHARG.'.
A '        APPEND LS_MISS TO LT_MISS.'.
A '      ENDIF.'.
A '    ENDIF.'.
A '  ENDLOOP.'.
A '  IF LT_MISS IS NOT INITIAL.'.
A '    SELECT CHARG FROM ZBATCHISTORY INTO TABLE LT_HAS'.
A '      FOR ALL ENTRIES IN LT_MISS'.
A '      WHERE CHARG = LT_MISS-CHARG.'.
A '    LOOP AT LT_MISS INTO LS_MISS.'.
A '      READ TABLE LT_HAS TRANSPORTING NO FIELDS'.
A '        WITH TABLE KEY TABLE_LINE = LS_MISS-CHARG.'.
A '      IF SY-SUBRC <> 0.'.
A '        LS_BM-CHARG  = LS_MISS-CHARG.'.
A '        LS_BM-RCHARG = LS_MISS-CHARG.'.
A '        INSERT LS_BM INTO TABLE GT_NEWEST_CACHE.'.
A '      ENDIF.'.
A '    ENDLOOP.'.
A '  ENDIF.'.
A '  REFRESH LT_SEEN.'.
A '  LOOP AT PT_SR INTO LS_SR.'.
A '    CHECK LS_SR-CHARG IS NOT INITIAL.'.
CLEAR LV_SB.
C '    PERFORM GET_NEWEST_BATCH USING LS_SR'.
C '-CHARG CHANGING LV_NEW.'.
APPEND LV_SB TO LT_P.
A '    READ TABLE GT_QALS_Z04 TRANSPORTING NO FIELDS'.
A '      WITH TABLE KEY CHARG = LV_NEW.'.
A '    IF SY-SUBRC <> 0.'.
A '      INSERT LV_NEW INTO TABLE LT_SEEN.'.
A '      IF SY-SUBRC = 0.'.
A '        LS_MISS-CHARG = LV_NEW.'.
A '        APPEND LS_MISS TO LT_QMISS.'.
A '      ENDIF.'.
A '    ENDIF.'.
A '  ENDLOOP.'.
A '  IF LT_QMISS IS NOT INITIAL.'.
A '    SELECT CHARG PRUEFLOS FROM QALS INTO TABLE LT_QZ'.
A '      FOR ALL ENTRIES IN LT_QMISS'.
A '      WHERE CHARG = LT_QMISS-CHARG'.
CLEAR LV_SB.
C '        AND ART   = ''Z04''.'.
APPEND LV_SB TO LT_P.
A '    LOOP AT LT_QZ INTO LS_QZ.'.
A '      INSERT LS_QZ INTO TABLE GT_QALS_Z04.'.
A '    ENDLOOP.'.
A '    LOOP AT LT_QMISS INTO LS_MISS.'.
A '      READ TABLE GT_QALS_Z04 TRANSPORTING NO FIELDS'.
A '        WITH TABLE KEY CHARG = LS_MISS-CHARG.'.
A '      IF SY-SUBRC <> 0.'.
A '        CLEAR LS_QZ.'.
A '        LS_QZ-CHARG = LS_MISS-CHARG.'.
A '        INSERT LS_QZ INTO TABLE GT_QALS_Z04.'.
A '      ENDIF.'.
A '    ENDLOOP.'.
A '  ENDIF.'.
A 'ENDFORM.                    " PRELOAD_SR_BATCHES'.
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
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 374 435.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 439 441.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 445 447.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 456 769.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 781 783.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 787 789.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 793 798.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 805 810.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 817 819.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 852 856.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 862 866.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 877 1302.
R 'ZQMI_COA_ALV' 1 635.
A 'FORM ZZ_MT_RUN USING PV TYPE LIPS-VBELN.'.
A '  DATA: LV_S TYPE STRING, LV_N TYPE STRING.'.
A '  DATA: LV_T0 TYPE I, LV_T1 TYPE I, LV_TS TYPE STRING.'.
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
A '  GET RUN TIME FIELD LV_T0.'.
A '  PERFORM GET_DATA.'.
A '  GET RUN TIME FIELD LV_T1.'.
A '  LV_T1 = LV_T1 - LV_T0.'.
A '  LV_TS = LV_T1.'.
CLEAR LV_SB.
C '  CONCATENATE ''#T|GET_DATA_US|'' LV_TS IN'.
C 'TO LV_TS.'.
APPEND LV_SB TO LT_P.
A '  WRITE: / LV_TS.'.
CLEAR LV_SB.
C '* Nilai asli per MIC (QM_CMICMIT = sebel'.
C 'um override ZLOG_COA)'.
APPEND LV_SB TO LT_P.
A '  LOOP AT IT_DATA.'.
A '    CLEAR LV_S.'.
A '    DO 8 TIMES.'.
A '      CASE SY-INDEX.'.
A '        WHEN 1. ASSIGN IT_DATA-VBELN TO <V>.'.
A '        WHEN 2. ASSIGN IT_DATA-MATNR TO <V>.'.
A '        WHEN 3. ASSIGN IT_DATA-NUM TO <V>.'.
A '        WHEN 4. ASSIGN IT_DATA-MIC TO <V>.'.
A '        WHEN 5. ASSIGN IT_DATA-QM_CMICMIT TO <V>.'.
A '        WHEN 6. ASSIGN IT_DATA-CMICMIT TO <V>.'.
A '        WHEN 7. ASSIGN IT_DATA-MICMIN TO <V>.'.
A '        WHEN 8. ASSIGN IT_DATA-MICMAX TO <V>.'.
A '      ENDCASE.'.
A '      LV_N = <V>. CONDENSE LV_N.'.
CLEAR LV_SB.
C '      CONCATENATE LV_S LV_N INTO LV_S SE'.
C 'PARATED BY ''|''.'.
APPEND LV_SB TO LT_P.
A '    ENDDO.'.
CLEAR LV_SB.
C '    CONCATENATE ''#Q'' LV_S INTO LV_S.'.
APPEND LV_SB TO LT_P.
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
