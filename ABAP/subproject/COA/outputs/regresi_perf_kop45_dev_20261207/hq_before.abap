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
R 'ZQMI_COA_F01' 119 121.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F01' 234 419.
R 'ZQMI_COA_F01' 422 1101.
R 'ZQMI_COA_F01' 1115 1120.
CLEAR LV_SB.
C '    CALL FUNCTION ''ZQM_GET_BATCH_JR_BY_S'.
C 'R'''.
APPEND LV_SB TO LT_P.
A '      EXPORTING'.
A '        CHARG_S = LV_SR0'.
A '      IMPORTING'.
A '        CHARG_J = LV_JRC.'.
R 'ZQMI_COA_F01' 1123 1123.
CLEAR LV_SB.
C '      CALL FUNCTION ''ZQM_GET_BATCH_SR_BY'.
C '_JR'''.
APPEND LV_SB TO LT_P.
A '        EXPORTING'.
A '          CHARGJR = LV_JRC'.
A '        TABLES'.
A '          T_SR    = LT_SRX.'.
R 'ZQMI_COA_F01' 1126 2688.
A '*'.
R 'ZQMI_COA_F01' 2690 3281.
CLEAR LV_SB.
C '    CALL FUNCTION ''ZQM_GET_BATCH_JR_BY_S'.
C 'R'''.
APPEND LV_SB TO LT_P.
A '      EXPORTING'.
A '        CHARG_S = LV_SEARCH_SR'.
A '      IMPORTING'.
A '        CHARG_J = L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3284 3294.
CLEAR LV_SB.
C '          CALL FUNCTION ''ZQM_GET_BATCH_J'.
C 'R_BY_SR'''.
APPEND LV_SB TO LT_P.
A '            EXPORTING'.
A '              CHARG_S = LV_SEARCH_SR'.
A '            IMPORTING'.
A '              CHARG_J = L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3297 3303.
CLEAR LV_SB.
C '      CALL FUNCTION ''ZQM_GET_BATCH_SR_BY'.
C '_JR'''.
APPEND LV_SB TO LT_P.
A '        EXPORTING'.
A '          CHARGJR = L_JR_CONV_BATCH'.
A '        TABLES'.
A '          T_SR    = LT_SR.'.
R 'ZQMI_COA_F01' 3306 3335.
CLEAR LV_SB.
C '    CALL FUNCTION ''ZQM_GET_BATCH_JR_BY_S'.
C 'R'''.
APPEND LV_SB TO LT_P.
A '      EXPORTING'.
A '        CHARG_S = LV_SEARCH_SR'.
A '      IMPORTING'.
A '        CHARG_J = L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3338 3348.
CLEAR LV_SB.
C '          CALL FUNCTION ''ZQM_GET_BATCH_J'.
C 'R_BY_SR'''.
APPEND LV_SB TO LT_P.
A '            EXPORTING'.
A '              CHARG_S = LV_SEARCH_SR'.
A '            IMPORTING'.
A '              CHARG_J = L_JR_CONV_BATCH.'.
R 'ZQMI_COA_F01' 3351 3414.
CLEAR LV_SB.
C '        CALL FUNCTION ''ZQM_GET_BATCH_JR_'.
C 'BY_SR'''.
APPEND LV_SB TO LT_P.
A '          EXPORTING'.
A '            CHARG_S = LV_SEARCH_SR'.
A '          IMPORTING'.
A '            CHARG_J = L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3417 3427.
CLEAR LV_SB.
C '              CALL FUNCTION ''ZQM_GET_BAT'.
C 'CH_JR_BY_SR'''.
APPEND LV_SB TO LT_P.
A '                EXPORTING'.
A '                  CHARG_S = LV_SEARCH_SR'.
A '                IMPORTING'.
A '                  CHARG_J = L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3430 3436.
CLEAR LV_SB.
C '          CALL FUNCTION ''ZQM_GET_BATCH_S'.
C 'R_BY_JR'''.
APPEND LV_SB TO LT_P.
A '            EXPORTING'.
A '              CHARGJR = L_JR_BASE_BATCH'.
A '            TABLES'.
A '              T_SR    = LT_SR.'.
R 'ZQMI_COA_F01' 3439 3450.
CLEAR LV_SB.
C '        CALL FUNCTION ''ZQM_GET_BATCH_JR_'.
C 'BY_SR'''.
APPEND LV_SB TO LT_P.
A '          EXPORTING'.
A '            CHARG_S = LV_SEARCH_SR'.
A '          IMPORTING'.
A '            CHARG_J = L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3453 3463.
CLEAR LV_SB.
C '              CALL FUNCTION ''ZQM_GET_BAT'.
C 'CH_JR_BY_SR'''.
APPEND LV_SB TO LT_P.
A '                EXPORTING'.
A '                  CHARG_S = LV_SEARCH_SR'.
A '                IMPORTING'.
A '                  CHARG_J = L_JR_BASE_BATCH.'.
R 'ZQMI_COA_F01' 3466 5969.
CLEAR LV_SB.
C '      CALL FUNCTION ''ZQM_GET_BATCH_JR_BY'.
C '_SR'''.
APPEND LV_SB TO LT_P.
A '        EXPORTING'.
A '          CHARG_S = LV_ORG'.
A '        IMPORTING'.
A '          CHARG_J = LV_JR.'.
R 'ZQMI_COA_F01' 5972 7144.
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
