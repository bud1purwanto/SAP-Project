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
R 'ZQMI_COA_TOP' 1 208.
A 'DATA: TCERTI TYPE CXTAB_CONTROL,'.
A '      TDETAIL TYPE CXTAB_CONTROL.'.
R 'ZQMI_COA_TOP' 211 214.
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
R 'ZQMI_COA_TOP' 226 226.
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
R 'ZQMI_COA_TOP' 325 349.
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
R 'ZQMI_COA_TOP' 370 585.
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
R 'ZQMI_COA_F01' 30 140.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F01' 257 1177.
A '         LV_PLFND  TYPE C LENGTH 1,'.
A '         LS_QPMK   TYPE QPMK,'.
A '         LV_QMFND  TYPE C LENGTH 1,'.
A '         LV_QTFND  TYPE C LENGTH 1.'.
R 'ZQMI_COA_F01' 1179 1458.
CLEAR LV_SB.
C '        PERFORM GET_QPMT_LATEST USING IT'.
C '_ZMAP-MIC IT_DATA-WERKS'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                CHANGING'.
C ' IT_MIC-MICDES LV_QTFND.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        IF LV_QTFND <> ''X''.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 1461 1463.
A '      CLEAR: LS_QPMK, LV_QMFND.'.
CLEAR LV_SB.
C '      IF LV_PLFND <> ''X'' AND'.
APPEND LV_SB TO LT_P.
A '         ( IT_ZMAP-UOM IS INITIAL OR'.
A '           IT_ZMAP-LOWER_LIMIT IS INITIAL OR'.
A '           IT_ZMAP-UPPER_LIMIT IS INITIAL ).'.
CLEAR LV_SB.
C '        PERFORM GET_QPMK_LATEST USING IT'.
C '_ZMAP-MIC IT_DATA-WERKS'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                CHANGING'.
C ' LS_QPMK LV_QMFND.'.
APPEND LV_SB TO LT_P.
A '      ENDIF.'.
R 'ZQMI_COA_F01' 1464 1467.
CLEAR LV_SB.
C '        ELSEIF LV_QMFND = ''X''.'.
APPEND LV_SB TO LT_P.
A '          IT_MIC-UOM = LS_QPMK-MASSEINHSW.'.
R 'ZQMI_COA_F01' 1470 1476.
CLEAR LV_SB.
C '        ELSEIF LV_QMFND = ''X''.'.
APPEND LV_SB TO LT_P.
A '          LV_MIN = LS_QPMK-TOLERANZUN.'.
A '          LV_MAX = LS_QPMK-TOLERANZOB.'.
R 'ZQMI_COA_F01' 1489 2858.
A '*'.
R 'ZQMI_COA_F01' 2860 4699.
A '  DATA: LS_QPMK  TYPE QPMK,'.
A '        LV_QMFND TYPE C LENGTH 1.'.
R 'ZQMI_COA_F01' 4700 4709.
A '    PERFORM GET_QPMK_LATEST USING P_MIC P_WRK'.
A '                            CHANGING LS_QPMK LV_QMFND.'.
CLEAR LV_SB.
C '    IF LV_QMFND = ''X''.'.
APPEND LV_SB TO LT_P.
A '      GS_MICFMT-STELLEN = LS_QPMK-STELLEN.'.
A '      GS_MICFMT-UOM     = LS_QPMK-MASSEINHSW.'.
R 'ZQMI_COA_F01' 4721 6540.
CLEAR LV_SB.
C '  DATA: LT_GEN   LIKE IT_ZMAP OCCURS 0 W'.
C 'ITH HEADER LINE,'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        LT_CUS   LIKE IT_ZMAP OCCURS 0 W'.
C 'ITH HEADER LINE,'.
APPEND LV_SB TO LT_P.
A '        LV_IX    TYPE SY-TABIX,'.
A '        LV_QTFND TYPE C LENGTH 1.'.
R 'ZQMI_COA_F01' 6544 6578.
CLEAR LV_SB.
C '      PERFORM GET_QPMT_LATEST USING GT_A'.
C 'MAP-MIC '''''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                              CHANGING G'.
C 'T_AMAP-MIC_DESC LV_QTFND.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 6581 6631.
A '  DATA: LS_PL    TYPE TY_APLAN,'.
A '        LV_TXT   TYPE QPMT-KURZTEXT,'.
A '        LV_QTFND TYPE C LENGTH 1.'.
R 'ZQMI_COA_F01' 6634 6641.
CLEAR LV_SB.
C '    PERFORM GET_QPMT_LATEST USING P_MIC '.
C ''''''.
APPEND LV_SB TO LT_P.
A '                            CHANGING LV_TXT LV_QTFND.'.
R 'ZQMI_COA_F01' 6644 6815.
A '  DATA: LV_MIN   TYPE QPMK-TOLERANZUN,'.
A '        LV_MAX   TYPE QPMK-TOLERANZOB,'.
A '        LV_DEC   TYPE I,'.
A '        LV_UOM   TYPE C LENGTH 30,'.
A '        LS_PLMK  TYPE PLMK,'.
A '        LV_PLFND TYPE C LENGTH 1,'.
A '        LS_QPMK  TYPE QPMK,'.
A '        LV_QMFND TYPE C LENGTH 1,'.
A '        LV_FND   TYPE C LENGTH 1,'.
A '        LV_NOINS TYPE QALS-PRUEFLOS.'.
R 'ZQMI_COA_F01' 6820 6822.
CLEAR LV_SB.
C '  " Tanpa lot: spec dari plan (PLMK) lal'.
C 'u master QPMK terbaru'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 6824 6824.
A '    CLEAR: LV_MIN, LV_MAX, LV_FND, LV_NOINS.'.
CLEAR LV_SB.
C '    PERFORM GET_PLAN_MIC USING LV_NOINS '.
C 'PS_DATA-BATCH_MIC '''''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                               PS_DATA-M'.
C 'ATNR PS_DATA-WERKS'.
APPEND LV_SB TO LT_P.
A '                         CHANGING LS_PLMK LV_PLFND.'.
CLEAR LV_SB.
C '    IF LV_PLFND = ''X''.'.
APPEND LV_SB TO LT_P.
A '      LV_MIN = LS_PLMK-TOLERANZUN.'.
A '      LV_MAX = LS_PLMK-TOLERANZOB.'.
CLEAR LV_SB.
C '      LV_FND = ''X''.'.
APPEND LV_SB TO LT_P.
A '    ELSE.'.
CLEAR LV_SB.
C '      PERFORM GET_QPMK_LATEST USING PS_D'.
C 'ATA-BATCH_MIC PS_DATA-WERKS'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                              CHANGING L'.
C 'S_QPMK LV_QMFND.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IF LV_QMFND = ''X''.'.
APPEND LV_SB TO LT_P.
A '        LV_MIN = LS_QPMK-TOLERANZUN.'.
A '        LV_MAX = LS_QPMK-TOLERANZOB.'.
CLEAR LV_SB.
C '        LV_FND = ''X''.'.
APPEND LV_SB TO LT_P.
A '      ENDIF.'.
R 'ZQMI_COA_F01' 6834 6834.
CLEAR LV_SB.
C '    IF LV_FND = ''X''.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 6836 7218.
A '        LV_MK    TYPE QAMV-MERKNR,'.
A '        LV_DSC   TYPE QPMT-KURZTEXT,'.
A '        LV_QTFND TYPE C LENGTH 1,'.
A '        LV_ADS   TYPE STRING,'.
A '        LV_BDS   TYPE STRING.'.
R 'ZQMI_COA_F01' 7223 7269.
CLEAR LV_SB.
C '    PERFORM GET_QPMT_LATEST USING LV_MIC'.
C ' '''''.
APPEND LV_SB TO LT_P.
A '                            CHANGING LV_DSC LV_QTFND.'.
R 'ZQMI_COA_F01' 7273 7985.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  GET_QPMK_LATEST'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* 09/12/2026: ambil master MIC (QPMK) ve'.
C 'rsi terbaru yg sudah berlaku'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* (GUELTIGAB <= SY-DATUM), prioritas pla'.
C 'nt sesuai (WERKS), status'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* aktif/released (LOEKZ = ''2'' prioritas,'.
C ' hindari LOEKZ = ''4'').'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM GET_QPMK_LATEST USING    P_MIC   TYPE QPMK-MKMNR'.
A '                              P_WERKS TYPE QPMK-WERKS'.
A '                     CHANGING PS_QPMK TYPE QPMK'.
A '                              P_FOUND TYPE C.'.
A '  TYPES: BEGIN OF LTY_QMC,'.
A '           MKMNR TYPE QPMK-MKMNR,'.
A '           WERKS TYPE QPMK-WERKS,'.
A '           FOUND TYPE C LENGTH 1,'.
A '           QPMK  TYPE QPMK,'.
A '         END OF LTY_QMC.'.
A '  STATICS: ST_QMC TYPE HASHED TABLE OF LTY_QMC'.
A '             WITH UNIQUE KEY MKMNR WERKS.'.
A '  DATA: LS_QMC  TYPE LTY_QMC,'.
A '        LT_QPMK TYPE STANDARD TABLE OF QPMK,'.
A '        LT_REL  TYPE STANDARD TABLE OF QPMK,'.
A '        LS_QPMK TYPE QPMK.'.
A ' '.
A '  CLEAR: PS_QPMK, P_FOUND.'.
A '  CHECK P_MIC IS NOT INITIAL.'.
A ' '.
A '  READ TABLE ST_QMC INTO LS_QMC'.
A '    WITH TABLE KEY MKMNR = P_MIC WERKS = P_WERKS.'.
A '  IF SY-SUBRC <> 0.'.
A '    CLEAR LS_QMC.'.
A '    LS_QMC-MKMNR = P_MIC.'.
A '    LS_QMC-WERKS = P_WERKS.'.
A ' '.
A '    IF P_WERKS IS NOT INITIAL.'.
CLEAR LV_SB.
C '      SELECT ZAEHLER MKMNR VERSION WERKS'.
C ' GUELTIGAB LOEKZ'.
APPEND LV_SB TO LT_P.
A '             STELLEN MASSEINHSW TOLERANZUN TOLERANZOB'.
A '        INTO CORRESPONDING FIELDS OF TABLE LT_QPMK'.
A '        FROM QPMK'.
A '        WHERE MKMNR     = P_MIC'.
A '          AND WERKS     = P_WERKS'.
A '          AND GUELTIGAB <= SY-DATUM.'.
A '    ENDIF.'.
A '    IF LT_QPMK[] IS INITIAL.'.
CLEAR LV_SB.
C '      SELECT ZAEHLER MKMNR VERSION WERKS'.
C ' GUELTIGAB LOEKZ'.
APPEND LV_SB TO LT_P.
A '             STELLEN MASSEINHSW TOLERANZUN TOLERANZOB'.
A '        INTO CORRESPONDING FIELDS OF TABLE LT_QPMK'.
A '        FROM QPMK'.
A '        WHERE MKMNR     = P_MIC'.
A '          AND GUELTIGAB <= SY-DATUM.'.
A '    ENDIF.'.
A ' '.
A '    IF LT_QPMK[] IS NOT INITIAL.'.
CLEAR LV_SB.
C '      LOOP AT LT_QPMK INTO LS_QPMK WHERE'.
C ' LOEKZ = ''2''.'.
APPEND LV_SB TO LT_P.
A '        APPEND LS_QPMK TO LT_REL.'.
A '      ENDLOOP.'.
A '      IF LT_REL[] IS NOT INITIAL.'.
A '        LT_QPMK[] = LT_REL[].'.
A '      ELSE.'.
A '        LT_REL[] = LT_QPMK[].'.
CLEAR LV_SB.
C '        DELETE LT_REL WHERE LOEKZ = ''4''.'.
APPEND LV_SB TO LT_P.
A '        IF LT_REL[] IS NOT INITIAL.'.
A '          LT_QPMK[] = LT_REL[].'.
A '        ENDIF.'.
A '      ENDIF.'.
CLEAR LV_SB.
C '      SORT LT_QPMK BY GUELTIGAB DESCENDI'.
C 'NG VERSION DESCENDING.'.
APPEND LV_SB TO LT_P.
A '      READ TABLE LT_QPMK INTO LS_QPMK INDEX 1.'.
A '      IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '        LS_QMC-FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '        LS_QMC-QPMK  = LS_QPMK.'.
A '      ENDIF.'.
A '    ELSE.'.
CLEAR LV_SB.
C '      " Cadangan bila hanya ada versi ma'.
C 'sa depan (GUELTIGAB > hari ini)'.
APPEND LV_SB TO LT_P.
A '      IF P_WERKS IS NOT INITIAL.'.
CLEAR LV_SB.
C '        SELECT ZAEHLER MKMNR VERSION WER'.
C 'KS GUELTIGAB LOEKZ'.
APPEND LV_SB TO LT_P.
A '               STELLEN MASSEINHSW TOLERANZUN TOLERANZOB'.
A '          INTO CORRESPONDING FIELDS OF TABLE LT_QPMK'.
A '          FROM QPMK'.
A '          WHERE MKMNR = P_MIC'.
A '            AND WERKS = P_WERKS.'.
A '      ENDIF.'.
A '      IF LT_QPMK[] IS INITIAL.'.
CLEAR LV_SB.
C '        SELECT ZAEHLER MKMNR VERSION WER'.
C 'KS GUELTIGAB LOEKZ'.
APPEND LV_SB TO LT_P.
A '               STELLEN MASSEINHSW TOLERANZUN TOLERANZOB'.
A '          INTO CORRESPONDING FIELDS OF TABLE LT_QPMK'.
A '          FROM QPMK'.
A '          WHERE MKMNR = P_MIC.'.
A '      ENDIF.'.
A '      IF LT_QPMK[] IS NOT INITIAL.'.
A '        REFRESH LT_REL.'.
CLEAR LV_SB.
C '        LOOP AT LT_QPMK INTO LS_QPMK WHE'.
C 'RE LOEKZ = ''2''.'.
APPEND LV_SB TO LT_P.
A '          APPEND LS_QPMK TO LT_REL.'.
A '        ENDLOOP.'.
A '        IF LT_REL[] IS NOT INITIAL.'.
A '          LT_QPMK[] = LT_REL[].'.
A '        ELSE.'.
A '          LT_REL[] = LT_QPMK[].'.
CLEAR LV_SB.
C '          DELETE LT_REL WHERE LOEKZ = ''4'.
C '''.'.
APPEND LV_SB TO LT_P.
A '          IF LT_REL[] IS NOT INITIAL.'.
A '            LT_QPMK[] = LT_REL[].'.
A '          ENDIF.'.
A '        ENDIF.'.
CLEAR LV_SB.
C '        SORT LT_QPMK BY GUELTIGAB ASCEND'.
C 'ING VERSION ASCENDING.'.
APPEND LV_SB TO LT_P.
A '        READ TABLE LT_QPMK INTO LS_QPMK INDEX 1.'.
A '        IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '          LS_QMC-FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '          LS_QMC-QPMK  = LS_QPMK.'.
A '        ENDIF.'.
A '      ENDIF.'.
A '    ENDIF.'.
A ' '.
A '    INSERT LS_QMC INTO TABLE ST_QMC.'.
A '  ENDIF.'.
A ' '.
CLEAR LV_SB.
C '  IF LS_QMC-FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '    PS_QPMK = LS_QMC-QPMK.'.
CLEAR LV_SB.
C '    P_FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A 'ENDFORM.                    " GET_QPMK_LATEST'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  GET_QPMT_LATEST'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* 09/12/2026: ambil teks pendek MIC (QPM'.
C 'T) versi terbaru yg berlaku'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* (GUELTIGAB <= SY-DATUM), bahasa E, tid'.
C 'ak terhapus (GELOESCHT = '' '').'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM GET_QPMT_LATEST USING    P_MIC   TYPE QPMT-MKMNR'.
A '                              P_WERKS TYPE QPMK-WERKS'.
CLEAR LV_SB.
C '                     CHANGING P_TEXT  TY'.
C 'PE QPMT-KURZTEXT'.
APPEND LV_SB TO LT_P.
A '                              P_FOUND TYPE C.'.
A '  TYPES: BEGIN OF LTY_QTC,'.
A '           MKMNR TYPE QPMT-MKMNR,'.
A '           WERKS TYPE QPMK-WERKS,'.
A '           FOUND TYPE C LENGTH 1,'.
A '           TEXT  TYPE QPMT-KURZTEXT,'.
A '         END OF LTY_QTC.'.
A '  STATICS: ST_QTC TYPE HASHED TABLE OF LTY_QTC'.
A '             WITH UNIQUE KEY MKMNR WERKS.'.
A '  DATA: LS_QTC  TYPE LTY_QTC,'.
A '        LT_QPMT TYPE STANDARD TABLE OF QPMT,'.
A '        LS_QPMT TYPE QPMT.'.
A ' '.
A '  CLEAR: P_TEXT, P_FOUND.'.
A '  CHECK P_MIC IS NOT INITIAL.'.
A ' '.
A '  READ TABLE ST_QTC INTO LS_QTC'.
A '    WITH TABLE KEY MKMNR = P_MIC WERKS = P_WERKS.'.
A '  IF SY-SUBRC <> 0.'.
A '    CLEAR LS_QTC.'.
A '    LS_QTC-MKMNR = P_MIC.'.
A '    LS_QTC-WERKS = P_WERKS.'.
A ' '.
A '    IF P_WERKS IS NOT INITIAL.'.
A '      SELECT ZAEHLER MKMNR VERSION GUELTIGAB KURZTEXT'.
A '        INTO CORRESPONDING FIELDS OF TABLE LT_QPMT'.
A '        FROM QPMT'.
A '        WHERE MKMNR     = P_MIC'.
A '          AND ZAEHLER   = P_WERKS'.
CLEAR LV_SB.
C '          AND SPRACHE   = ''E'''.
APPEND LV_SB TO LT_P.
A '          AND GUELTIGAB <= SY-DATUM'.
CLEAR LV_SB.
C '          AND GELOESCHT = '' ''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '    IF LT_QPMT[] IS INITIAL.'.
A '      SELECT ZAEHLER MKMNR VERSION GUELTIGAB KURZTEXT'.
A '        INTO CORRESPONDING FIELDS OF TABLE LT_QPMT'.
A '        FROM QPMT'.
A '        WHERE MKMNR     = P_MIC'.
CLEAR LV_SB.
C '          AND SPRACHE   = ''E'''.
APPEND LV_SB TO LT_P.
A '          AND GUELTIGAB <= SY-DATUM'.
CLEAR LV_SB.
C '          AND GELOESCHT = '' ''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '    IF LT_QPMT[] IS INITIAL.'.
A '      SELECT ZAEHLER MKMNR VERSION GUELTIGAB KURZTEXT'.
A '        INTO CORRESPONDING FIELDS OF TABLE LT_QPMT'.
A '        FROM QPMT'.
A '        WHERE MKMNR   = P_MIC'.
CLEAR LV_SB.
C '          AND SPRACHE = ''E''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '    IF LT_QPMT[] IS NOT INITIAL.'.
CLEAR LV_SB.
C '      SORT LT_QPMT BY GUELTIGAB DESCENDI'.
C 'NG VERSION DESCENDING.'.
APPEND LV_SB TO LT_P.
A '      READ TABLE LT_QPMT INTO LS_QPMT INDEX 1.'.
A '      IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '        LS_QTC-FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '        LS_QTC-TEXT  = LS_QPMT-KURZTEXT.'.
A '      ENDIF.'.
A '    ENDIF.'.
A ' '.
A '    INSERT LS_QTC INTO TABLE ST_QTC.'.
A '  ENDIF.'.
A ' '.
CLEAR LV_SB.
C '  IF LS_QTC-FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '    P_TEXT  = LS_QTC-TEXT.'.
CLEAR LV_SB.
C '    P_FOUND = ''X''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A 'ENDFORM.                    " GET_QPMT_LATEST'.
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
R 'ZQMI_COA_F02' 352 415.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 419 421.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 425 427.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 436 749.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 761 763.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 767 769.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 773 778.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 786 791.
A '*'.
A '*'.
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
A '*'.
A '*'.
R 'ZQMI_COA_F02' 837 841.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 847 851.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 862 1415.
R 'ZQMI_COA_ALV' 1 825.
A 'FORM ZZ_MT_RUN USING PV TYPE LIPS-VBELN.'.
A '  DATA: LT_MIC TYPE STANDARD TABLE OF QPMK-MKMNR,'.
A '        LV_MIC TYPE QPMK-MKMNR,'.
A '        LS_Q   TYPE QPMK,'.
A '        LV_F   TYPE C LENGTH 1,'.
A '        LV_T   TYPE QPMT-KURZTEXT,'.
A '        LV_OT  TYPE QPMT-KURZTEXT,'.
A '        LV_DEC TYPE I,'.
A '        LV_UOM TYPE C LENGTH 30,'.
A '        LV_OMN TYPE QPMK-TOLERANZUN,'.
A '        LV_OMX TYPE QPMK-TOLERANZOB,'.
A '        LV_OST TYPE QPMK-STELLEN,'.
A '        LV_OV  TYPE QPMK-VERSION,'.
A '        LV_MN  TYPE P DECIMALS 3,'.
A '        LV_MX  TYPE P DECIMALS 3.'.
CLEAR LV_SB.
C '  APPEND ''RESP30DT'' TO LT_MIC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  APPEND ''RESP30MR'' TO LT_MIC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  APPEND ''REEAG5MR'' TO LT_MIC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  APPEND ''XP6EGMLA'' TO LT_MIC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  APPEND ''XP6EGMLN'' TO LT_MIC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  APPEND ''XFBSFHAB'' TO LT_MIC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  APPEND ''PKKTBECD'' TO LT_MIC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  APPEND ''PCADELMD'' TO LT_MIC.'.
APPEND LV_SB TO LT_P.
A '  LOOP AT LT_MIC INTO LV_MIC.'.
A '    CLEAR: LV_OMN, LV_OMX, LV_OST, LV_OV, LV_OT.'.
A '    SELECT SINGLE TOLERANZUN TOLERANZOB STELLEN VERSION'.
A '      INTO (LV_OMN, LV_OMX, LV_OST, LV_OV)'.
CLEAR LV_SB.
C '      FROM QPMK WHERE MKMNR = LV_MIC AND'.
C ' WERKS = ''1000''.'.
APPEND LV_SB TO LT_P.
A '    SELECT SINGLE KURZTEXT INTO LV_OT FROM QPMT'.
CLEAR LV_SB.
C '      WHERE MKMNR = LV_MIC AND SPRACHE ='.
C ' ''E''.'.
APPEND LV_SB TO LT_P.
A '    LV_MN = LV_OMN. LV_MX = LV_OMX.'.
CLEAR LV_SB.
C '    WRITE: / ''OLD'', LV_MIC, LV_OV, LV_OS'.
C 'T, LV_MN, LV_MX,'.
APPEND LV_SB TO LT_P.
A '             LV_OT(30).'.
CLEAR LV_SB.
C '    PERFORM GET_QPMK_LATEST USING LV_MIC'.
C ' ''1000'''.
APPEND LV_SB TO LT_P.
A '                            CHANGING LS_Q LV_F.'.
CLEAR LV_SB.
C '    PERFORM GET_QPMT_LATEST USING LV_MIC'.
C ' ''1000'''.
APPEND LV_SB TO LT_P.
A '                            CHANGING LV_T LV_F.'.
CLEAR LV_SB.
C '    PERFORM MICFMT USING LV_MIC ''1000'' C'.
C 'HANGING LV_DEC LV_UOM.'.
APPEND LV_SB TO LT_P.
A '    LV_MN = LS_Q-TOLERANZUN. LV_MX = LS_Q-TOLERANZOB.'.
CLEAR LV_SB.
C '    WRITE: / ''NEW'', LV_MIC, LS_Q-VERSION'.
C ', LS_Q-STELLEN,'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '             LV_MN, LV_MX, LV_T(30), ''MI'.
C 'CFMT'', LV_DEC.'.
APPEND LV_SB TO LT_P.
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
