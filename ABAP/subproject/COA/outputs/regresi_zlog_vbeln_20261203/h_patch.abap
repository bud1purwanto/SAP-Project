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
    APPEND LS_C TO LT_C. LV_LIN = LINES( LT_C ).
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
R 'ZQMI_COA_TOP' 1 192.
A 'DATA: TCERTI TYPE CXTAB_CONTROL,'.
A '      TDETAIL TYPE CXTAB_CONTROL.'.
R 'ZQMI_COA_TOP' 195 198.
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
R 'ZQMI_COA_TOP' 210 210.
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
R 'ZQMI_COA_TOP' 309 330.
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
R 'ZQMI_COA_TOP' 351 564.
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
R 'ZQMI_COA_F01' 30 93.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F01' 199 2602.
A '*'.
R 'ZQMI_COA_F01' 2604 7019.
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
R 'ZQMI_COA_F02' 345 406.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 410 412.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 416 418.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 427 740.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 752 754.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 758 760.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 764 769.
A '*'.
A '*'.
A '*'.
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
R 'ZQMI_COA_F02' 788 790.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 858 862.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 868 872.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 883 1189.
R 'ZQMI_COA_ALV' 1 140.
A '          VBELN LIKE ZLOG_COA-VBELN,'.
R 'ZQMI_COA_ALV' 141 144.
A '          VBELN LIKE ZLOG_COA-VBELN,'.
R 'ZQMI_COA_ALV' 145 189.
A '    LT_ZKEY-VBELN = IT_MIC1-VBELN.'.
R 'ZQMI_COA_ALV' 190 197.
A '    LT_ZKEY-VBELN = LT_FINAL-VBELN.'.
R 'ZQMI_COA_ALV' 198 203.
A '  SORT LT_ZKEY BY VBELN PRUEFLOS MIC.'.
R 'ZQMI_COA_ALV' 205 205.
A '    COMPARING VBELN PRUEFLOS MIC.'.
R 'ZQMI_COA_ALV' 207 221.
CLEAR LV_SB.
C '    " 03/12/2026: kunci lengkap ZLOG_COA'.
C ' (VBELN+PRUEFLOS+MIC+KUNNR)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    " sama dengan ZQM002, supaya New Val'.
C 'ue tidak bocor antar DO.'.
APPEND LV_SB TO LT_P.
A '    SELECT VBELN PRUEFLOS MIC KUNNR SEQ VALUE1 VALUE2'.
R 'ZQMI_COA_ALV' 223 225.
A '      WHERE VBELN = LT_ZKEY-VBELN'.
A '        AND PRUEFLOS = LT_ZKEY-PRUEFLOS'.
R 'ZQMI_COA_ALV' 227 228.
A '    SORT LT_ZLOG BY VBELN PRUEFLOS MIC KUNNR SEQ.'.
R 'ZQMI_COA_ALV' 230 343.
A '      READ TABLE LT_ZLOG WITH KEY VBELN = IT_MIC1-VBELN'.
A '                                 PRUEFLOS = LV_ZLOT'.
R 'ZQMI_COA_ALV' 345 618.
A 'FORM ZZ_MT_RUN USING PV TYPE LIPS-VBELN.'.
A '  DATA: LV_S TYPE STRING.'.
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
A '  PERFORM GET_DATA.'.
CLEAR LV_SB.
C '  LOOP AT IT_DATA WHERE CHK = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    CONCATENATE ''#D'' IT_DATA-COA_MAT IT_'.
C 'DATA-MIC IT_DATA-INSLOT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IT_DATA-QM_CMICMIT IT_DATA-CMICMIT'.
C ' INTO LV_S SEPARATED BY ''|''.'.
APPEND LV_SB TO LT_P.
A '    WRITE: / LV_S.'.
A '  ENDLOOP.'.
A '  PERFORM RPT_FILTER.'.
A '  PERFORM RPT_BUILD.'.
A '  LOOP AT IT_ALVR.'.
CLEAR LV_SB.
C '    CONCATENATE ''#A'' IT_ALVR-POSNR IT_AL'.
C 'VR-CHARG IT_ALVR-MATNR'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IT_ALVR-MIC IT_ALVR-INS IT_ALVR-CM'.
C 'ICMIT IT_ALVR-MICMIN'.
APPEND LV_SB TO LT_P.
A '      IT_ALVR-MICMAX IT_ALVR-NUM IT_ALVR-NEW_VALUE'.
CLEAR LV_SB.
C '      INTO LV_S SEPARATED BY ''|''.'.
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
