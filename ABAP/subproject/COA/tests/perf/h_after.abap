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
R 'ZQMI_COA_F01' 30 90.
CLEAR LV_SB.
C '* Perf 07/12/2026 (DO PRD 85462027/28, S'.
C 'S multi-level): cache hasil'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* ZQM_GET_BATCH_JR_BY_SR / ZQM_GET_BATCH'.
C '_SR_BY_JR per batch, CABN untuk'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* T_CABN (dibaca sekali, diteruskan ke r'.
C 'ekursi FM), dan blok rata-rata'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* SR sibling GET_MIC per pasangan lot SR'.
C ' Conv. Di-reset tiap GET_DATA.'.
APPEND LV_SB TO LT_P.
A '  TYPES: BEGIN OF TY_JRBYSR,'.
A '           CHARG_S TYPE CHARG_D,'.
A '           CHARG_J TYPE CHARG_D,'.
A '         END OF TY_JRBYSR.'.
A '  DATA: GT_JRBYSR TYPE HASHED TABLE OF TY_JRBYSR'.
A '          WITH UNIQUE KEY CHARG_S,'.
A '        GS_JRBYSR TYPE TY_JRBYSR.'.
CLEAR LV_SB.
C '  TYPES: TY_SR_TAB TYPE STANDARD TABLE O'.
C 'F ZQM_GET_BATCH_SR'.
APPEND LV_SB TO LT_P.
A '           WITH DEFAULT KEY.'.
A '  TYPES: BEGIN OF TY_SRBYJR,'.
A '           CHARGJR TYPE CHARG_D,'.
A '           SR      TYPE TY_SR_TAB,'.
A '         END OF TY_SRBYJR.'.
A '  DATA: GT_SRBYJR TYPE HASHED TABLE OF TY_SRBYJR'.
A '          WITH UNIQUE KEY CHARGJR,'.
A '        GS_SRBYJR TYPE TY_SRBYJR.'.
A '  DATA: GT_SRJR_CABN TYPE STANDARD TABLE OF CABN.'.
A '  TYPES: BEGIN OF TY_SRAVG_DONE,'.
A '           LOT1 TYPE QALS-PRUEFLOS,'.
A '           LOT2 TYPE QALS-PRUEFLOS,'.
A '         END OF TY_SRAVG_DONE.'.
CLEAR LV_SB.
C '  DATA: GT_SRAVG_DONE TYPE HASHED TABLE '.
C 'OF TY_SRAVG_DONE'.
APPEND LV_SB TO LT_P.
A '          WITH UNIQUE KEY LOT1 LOT2,'.
A '        GS_SRAVG_DONE TYPE TY_SRAVG_DONE.'.
R 'ZQMI_COA_F01' 91 93.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F01' 200 385.
CLEAR LV_SB.
C '  " Perf 07/12/2026: cache trace JR/SR +'.
C ' rata-rata SR per run'.
APPEND LV_SB TO LT_P.
A '  REFRESH: GT_JRBYSR, GT_SRBYJR, GT_SRAVG_DONE.'.
R 'ZQMI_COA_F01' 386 1065.
CLEAR LV_SB.
C '    " Perf 07/12/2026: hasil blok ini ha'.
C 'nya bergantung pada'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    " LOT_SR_CONV + LOT_SR_CONV2; GT_LOT'.
C '_AVG dibaca per kunci (baris'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    " pertama), jadi pasangan yang sama '.
C 'cukup dihitung sekali.'.
APPEND LV_SB TO LT_P.
A '    DATA: LV_SRAVG_RUN TYPE C LENGTH 1.'.
A '    CLEAR LV_SRAVG_RUN.'.
A '    GS_SRAVG_DONE-LOT1 = LOT_SR_CONV.'.
A '    GS_SRAVG_DONE-LOT2 = LOT_SR_CONV2.'.
A '    INSERT GS_SRAVG_DONE INTO TABLE GT_SRAVG_DONE.'.
A '    IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '      LV_SRAVG_RUN = ''X''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '  ENDIF.'.
CLEAR LV_SB.
C '  IF LOT_SR_CONV IS NOT INITIAL AND LV_S'.
C 'RAVG_RUN = ''X''.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 1066 1071.
A '    PERFORM CACHED_JR_BY_SR USING LV_SR0'.
A '                             CHANGING LV_JRC.'.
R 'ZQMI_COA_F01' 1077 1077.
A '      PERFORM CACHED_SR_BY_JR TABLES LT_SRX'.
A '                             USING LV_JRC.'.
R 'ZQMI_COA_F01' 1083 2645.
A '*'.
R 'ZQMI_COA_F01' 2647 3238.
A '    PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR'.
A '                             CHANGING L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3244 3254.
A '          PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR'.
A '                             CHANGING L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3260 3266.
A '      PERFORM CACHED_SR_BY_JR TABLES LT_SR'.
A '                             USING L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3272 3301.
A '    PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR'.
A '                             CHANGING L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3307 3317.
A '          PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR'.
A '                             CHANGING L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3323 3386.
A '        PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR'.
A '                             CHANGING L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3392 3402.
CLEAR LV_SB.
C '              PERFORM CACHED_JR_BY_SR US'.
C 'ING LV_SEARCH_SR'.
APPEND LV_SB TO LT_P.
A '                             CHANGING L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3408 3414.
A '          PERFORM CACHED_SR_BY_JR TABLES LT_SR'.
A '                             USING L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3420 3431.
A '        PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR'.
A '                             CHANGING L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3437 3447.
CLEAR LV_SB.
C '              PERFORM CACHED_JR_BY_SR US'.
C 'ING LV_SEARCH_SR'.
APPEND LV_SB TO LT_P.
A '                             CHANGING L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3453 5956.
A '      PERFORM CACHED_JR_BY_SR USING LV_ORG'.
A '                             CHANGING LV_JR.'.
R 'ZQMI_COA_F01' 5962 7134.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*& Perf 07/12/2026: pembungkus cache FM '.
C 'trace JR/SR (LZBARRIER).'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*& Semua pemanggil mengosongkan target ('.
C 'CHARG_J / T_SR) sebelum panggil,'.
APPEND LV_SB TO LT_P.
A '*& sehingga hasil cache = hasil panggilan FM langsung.'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM CACHED_JR_BY_SR USING    P_CHARG_S TYPE CHARG_D'.
A '                     CHANGING P_CHARG_J TYPE CHARG_D.'.
A '  DATA: LV_J TYPE CHARG_D.'.
A '  READ TABLE GT_JRBYSR INTO GS_JRBYSR'.
A '    WITH TABLE KEY CHARG_S = P_CHARG_S.'.
A '  IF SY-SUBRC <> 0.'.
A '    CLEAR LV_J.'.
CLEAR LV_SB.
C '    CALL FUNCTION ''ZQM_GET_BATCH_JR_BY_S'.
C 'R'''.
APPEND LV_SB TO LT_P.
A '      EXPORTING'.
A '        CHARG_S = P_CHARG_S'.
A '      IMPORTING'.
A '        CHARG_J = LV_J.'.
A '    CLEAR GS_JRBYSR.'.
A '    GS_JRBYSR-CHARG_S = P_CHARG_S.'.
A '    GS_JRBYSR-CHARG_J = LV_J.'.
A '    INSERT GS_JRBYSR INTO TABLE GT_JRBYSR.'.
A '  ENDIF.'.
A '  P_CHARG_J = GS_JRBYSR-CHARG_J.'.
A 'ENDFORM.                    "CACHED_JR_BY_SR'.
A ' '.
CLEAR LV_SB.
C 'FORM CACHED_SR_BY_JR TABLES PT_SR STRUCT'.
C 'URE ZQM_GET_BATCH_SR'.
APPEND LV_SB TO LT_P.
A '                     USING  P_CHARGJR TYPE CHARG_D.'.
A '  DATA: LT_SR TYPE TABLE OF ZQM_GET_BATCH_SR.'.
A '  FIELD-SYMBOLS: <LS_C> TYPE TY_SRBYJR.'.
A '  READ TABLE GT_SRBYJR ASSIGNING <LS_C>'.
A '    WITH TABLE KEY CHARGJR = P_CHARGJR.'.
A '  IF SY-SUBRC <> 0.'.
CLEAR LV_SB.
C '    " T_CABN = GT_SRJR_CABN (diisi sekal'.
C 'i di INITIALIZATION); FM'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    " meneruskan T_CABN ke rekursi SS se'.
C 'hingga tidak SELECT CABN lagi.'.
APPEND LV_SB TO LT_P.
A '    REFRESH LT_SR.'.
CLEAR LV_SB.
C '    CALL FUNCTION ''ZQM_GET_BATCH_SR_BY_J'.
C 'R'''.
APPEND LV_SB TO LT_P.
A '      EXPORTING'.
A '        CHARGJR = P_CHARGJR'.
A '      TABLES'.
A '        T_SR    = LT_SR'.
A '        T_CABN  = GT_SRJR_CABN.'.
A '    CLEAR GS_SRBYJR.'.
A '    GS_SRBYJR-CHARGJR = P_CHARGJR.'.
A '    GS_SRBYJR-SR      = LT_SR.'.
CLEAR LV_SB.
C '    INSERT GS_SRBYJR INTO TABLE GT_SRBYJ'.
C 'R ASSIGNING <LS_C>.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A '  APPEND LINES OF <LS_C>-SR TO PT_SR.'.
A 'ENDFORM.                    "CACHED_SR_BY_JR'.
A ' '.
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
R 'ZQMI_COA_F02' 357 418.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 422 424.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 428 430.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 439 752.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 764 766.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 770 772.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 776 781.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 788 793.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 800 802.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 835 839.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 845 849.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 860 1223.
R 'ZQMI_COA_ALV' 1 626.
A 'FORM ZZ_MT_RUN USING PV TYPE LIPS-VBELN.'.
A '  DATA: LV_S TYPE STRING, LV_N TYPE STRING.'.
CLEAR LV_SB.
C '  DATA: LV_T0 TYPE I, LV_T1 TYPE I, LV_U'.
C 'S TYPE I, LV_ROWS TYPE I.'.
APPEND LV_SB TO LT_P.
A '  DATA: LV_BAT TYPE I.'.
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
A '  GET RUN TIME FIELD LV_T0.'.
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
A '  GET RUN TIME FIELD LV_T1.'.
A '  LV_US = LV_T1 - LV_T0.'.
A '  LV_ROWS = LINES( IT_DATA ).'.
A '  LV_BAT = LINES( IT_LOT ).'.
CLEAR LV_SB.
C '  WRITE: / ''PERF'', LV_US, LV_ROWS, LV_BA'.
C 'T.'.
APPEND LV_SB TO LT_P.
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
