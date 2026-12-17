REPORT ZTMP_MT_POOLRUN.
PARAMETERS: PV TYPE LIPS-VBELN DEFAULT '0085461246'.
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
R 'ZQMI_COA_F01' 257 2861.
A '*'.
R 'ZQMI_COA_F01' 2863 6672.
A '        LV_LOG  TYPE STRING,'.
A '        LV_ZMIC TYPE ZMAP_COA-MIC,'.
A '        LV_AKUN TYPE LIKP-KUNAG.'.
CLEAR LV_SB.
C '  SELECT SINGLE KUNAG INTO LV_AKUN FROM '.
C 'LIKP WHERE VBELN = P_VBELN.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 6674 6694.
R 'ZQMI_COA_F01' 6717 6717.
CLEAR LV_SB.
C '      " 17/12/2026 MZOB-18: MIC alias ya'.
C 'ng juga ada di mapping COA'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      " material batch sendiri (umum/cus'.
C 'tomer), mis. MIC base film'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      " PW18*, dipakai apa adanya walau '.
C 'tidak ada di plan SR/JR.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 6718 6718.
A '        SELECT SINGLE MIC INTO LV_ZMIC FROM ZMAP_COA'.
A '          WHERE MATNR = LV_MAT'.
A '            AND MIC   = LV_AMIC'.
CLEAR LV_SB.
C '            AND ( KUNNR = LV_AKUN OR KUN'.
C 'NR = '' '' )'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '            AND DELETION NE ''X''.'.
APPEND LV_SB TO LT_P.
A '        IF SY-SUBRC = 0.'.
A '          LV_NEW = LV_AMIC.'.
CLEAR LV_SB.
C '          LV_HOW = ''MAP''.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 6735 6736.
A '      IF LV_NEW IS NOT INITIAL.'.
A '      ELSEIF STRLEN( LV_AMIC ) = 8.'.
CLEAR LV_SB.
C '        CONCATENATE LV_AMIC(1) LV_MAT+2('.
C '3) LV_AMIC+4(4) INTO LV_NEW.'.
APPEND LV_SB TO LT_P.
A '        READ TABLE GT_APLAN INTO LS_PL'.
A '          WITH TABLE KEY MATNR = LV_MAT MIC = LV_NEW.'.
A '        IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '          LV_HOW = ''RULE''.'.
APPEND LV_SB TO LT_P.
A '        ELSE.'.
A '          CLEAR LV_NEW.'.
CLEAR LV_SB.
C '          LOOP AT GT_APLAN INTO LS_PL WH'.
C 'ERE MATNR = LV_MAT.'.
APPEND LV_SB TO LT_P.
A '            IF STRLEN( LS_PL-MIC ) = 8 AND'.
A '               LS_PL-MIC(1) = LV_AMIC(1) AND'.
A '               LS_PL-MIC+4(4) = LV_AMIC+4(4).'.
A '              LV_HIT = LV_HIT + 1.'.
A '              LV_NEW = LS_PL-MIC.'.
A '            ENDIF.'.
A '          ENDLOOP.'.
A '          IF LV_HIT = 1.'.
CLEAR LV_SB.
C '            LV_HOW = ''SUFFIX''.'.
APPEND LV_SB TO LT_P.
A '          ELSE.'.
A '            CLEAR LV_NEW.'.
R 'ZQMI_COA_F01' 6767 6769.
A '      IF LV_NEW IS INITIAL.'.
CLEAR LV_SB.
C '        PERFORM ALIAS_NORM_DESC USING P_'.
C 'AMAT LV_AMIC CHANGING LV_ADSC.'.
APPEND LV_SB TO LT_P.
A '        CLEAR LV_HIT.'.
CLEAR LV_SB.
C '        LOOP AT GT_APLAN INTO LS_PL WHER'.
C 'E MATNR = LV_MAT.'.
APPEND LV_SB TO LT_P.
A '          CHECK LS_PL-MIC(1) = LV_AMIC(1).'.
A '          LV_BDSC = LS_PL-DESC.'.
A '          CONDENSE LV_BDSC NO-GAPS.'.
A '          TRANSLATE LV_BDSC TO UPPER CASE.'.
CLEAR LV_SB.
C '          IF LV_ADSC IS NOT INITIAL AND '.
C 'LV_ADSC = LV_BDSC.'.
APPEND LV_SB TO LT_P.
A '            LV_HIT = LV_HIT + 1.'.
A '            LV_NEW = LS_PL-MIC.'.
A '          ENDIF.'.
A '        ENDLOOP.'.
A '        IF LV_HIT = 1.'.
CLEAR LV_SB.
C '          LV_HOW = ''DESC''.'.
APPEND LV_SB TO LT_P.
A '        ELSE.'.
A '          CLEAR LV_NEW.'.
A '        ENDIF.'.
R 'ZQMI_COA_F01' 6847 6847.
R 'ZQMI_COA_F01' 6910 6910.
A '      GS_AMIC-VBELN = P_VBELN.'.
A '      GS_AMIC-AMAT  = P_AMAT.'.
A '      GS_AMIC-MATNR = LV_MAT.'.
A '      GS_AMIC-AMIC  = LV_AMIC.'.
A '      GS_AMIC-BMIC  = LV_NEW.'.
A '      GS_AMIC-HOW   = LV_HOW.'.
A '      IF LV_NEW IS INITIAL.'.
CLEAR LV_SB.
C '        GS_AMIC-HOW = ''NONE''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        P_STAT = ''NONE''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        CONCATENATE P_VBELN P_AMAT LV_MA'.
C 'T LV_AMIC ''NONE'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '          INTO LV_LOG SEPARATED BY ''|''.'.
APPEND LV_SB TO LT_P.
A '        APPEND LV_LOG TO GT_ALOG.'.
A '      ELSE.'.
CLEAR LV_SB.
C '        LOOP AT GT_AMIC INTO LS_DUP WHER'.
C 'E VBELN = P_VBELN'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                      AN'.
C 'D AMAT  = P_AMAT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                      AN'.
C 'D MATNR = LV_MAT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                      AN'.
C 'D BMIC  = LV_NEW.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '          P_STAT = ''NONE''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '          CONCATENATE P_VBELN P_AMAT LV_'.
C 'MAT LV_AMIC LV_NEW ''DUPLIKAT'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '            INTO LV_LOG SEPARATED BY ''|'''.
C '.'.
APPEND LV_SB TO LT_P.
A '          APPEND LV_LOG TO GT_ALOG.'.
A '          EXIT.'.
A '        ENDLOOP.'.
CLEAR LV_SB.
C '        IF LV_HOW = ''RULE'' OR LV_HOW = '''.
C 'SUFFIX''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '          PERFORM ALIAS_NORM_DESC USING '.
C 'P_AMAT LV_AMIC CHANGING LV_ADSC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '          PERFORM ALIAS_NORM_DESC USING '.
C 'LV_MAT LV_NEW CHANGING LV_BDSC.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '          IF LV_ADSC IS NOT INITIAL AND '.
C 'LV_BDSC IS NOT INITIAL'.
APPEND LV_SB TO LT_P.
A '             AND LV_ADSC <> LV_BDSC.'.
CLEAR LV_SB.
C '            GS_AMIC-CHK = ''X''.'.
APPEND LV_SB TO LT_P.
A '          ENDIF.'.
R 'ZQMI_COA_F01' 7300 7300.
R 'ZQMI_COA_F01' 7559 7559.
A '      INSERT GS_AMIC INTO TABLE GT_AMIC.'.
R 'ZQMI_COA_F01' 7811 7811.
R 'ZQMI_COA_F01' 7832 7832.
A 'ENDFORM.                    " ALIAS_TRANSLATE_GROUP'.
R 'ZQMI_COA_F01' 7884 7884.
A '*&      Form  ALIAS_FILL_ZMAP'.
R 'ZQMI_COA_F01' 7886 7886.
CLEAR LV_SB.
C '*       IT_ZMAP untuk roll jalur alias: '.
C 'baris mapping material alias'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       dengan MIC sudah diterjemahkan k'.
C 'e MIC batch, supaya'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       GET_TRACED_LOTS / GET_MIC membac'.
C 'a lot dengan MIC batch.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 7896 7896.
A 'FORM ALIAS_FILL_ZMAP USING P_VBELN TYPE LIPS-VBELN'.
A '                           P_AMAT  TYPE MARA-MATNR'.
A '                           P_MATNR TYPE MARA-MATNR.'.
A '  CLEAR IT_ZMAP.'.
A '  REFRESH IT_ZMAP.'.
A '  LOOP AT GT_AMIC INTO GS_AMIC WHERE VBELN = P_VBELN'.
A '                                 AND AMAT  = P_AMAT'.
A '                                 AND MATNR = P_MATNR.'.
A '    READ TABLE GT_AMAP WITH KEY VBELN = P_VBELN'.
A '                                MATNR = P_AMAT'.
A '                                MIC   = GS_AMIC-AMIC.'.
R 'ZQMI_COA_F01' 7937 7937.
A '    CLEAR IT_ZMAP.'.
A '    MOVE-CORRESPONDING GT_AMAP TO IT_ZMAP.'.
A '    IT_ZMAP-MATNR = P_MATNR.'.
A '    IT_ZMAP-MIC   = GS_AMIC-BMIC.'.
A '    APPEND IT_ZMAP.'.
R 'ZQMI_COA_F01' 7959 7959.
A '  SORT IT_ZMAP BY MIC ASCENDING.'.
A 'ENDFORM.                    " ALIAS_FILL_ZMAP'.
R 'ZQMI_COA_F01' 7965 7965.
A '*&      Form  ALIAS_APPLY_LIMIT'.
R 'ZQMI_COA_F01' 7967 7967.
CLEAR LV_SB.
C '*       Opsi D (keputusan QA 17.11.2026)'.
C ': upper/lower dari master'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       data material asli roll wakil, s'.
C 'ama dengan cetak as-is:'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       ZMAP_COA material asli (umum, di'.
C 'timpa customer bila diisi)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       untuk MIC asli batch; sisi koson'.
C 'g = spec lot (QAMV),'.
APPEND LV_SB TO LT_P.
A '*       tanpa lot = spec master MIC asli (QPMK).'.
CLEAR LV_SB.
C '*       Dalam 1 alias spec material asli'.
C ' pasti sama (info QA).'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 7973 7973.
A 'FORM ALIAS_APPLY_LIMIT CHANGING PS_DATA LIKE IT_DATA.'.
A '  DATA: LV_KUN  TYPE LIKP-KUNAG,'.
A '        LV_LOW  TYPE ZMAP_COA-LOWER_LIMIT,'.
A '        LV_UPP  TYPE ZMAP_COA-UPPER_LIMIT,'.
A '        LV_CLOW TYPE ZMAP_COA-LOWER_LIMIT,'.
A '        LV_CUPP TYPE ZMAP_COA-UPPER_LIMIT.'.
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
CLEAR LV_SB.
C '  CHECK PS_DATA-COA_PATH = ''ALIAS''.'.
APPEND LV_SB TO LT_P.
A '  CHECK PS_DATA-BATCH_MIC IS NOT INITIAL.'.
A '  CLEAR: LV_KUN, LV_LOW, LV_UPP, LV_CLOW, LV_CUPP.'.
CLEAR LV_SB.
C '  " Tanpa lot: spec dari plan (PLMK) lal'.
C 'u master QPMK terbaru'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 7978 7978.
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
R 'ZQMI_COA_F01' 8072 8072.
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
R 'ZQMI_COA_F01' 8081 8081.
R 'ZQMI_COA_F01' 8110 8110.
CLEAR LV_SB.
C '    IF LV_FND = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      PERFORM MICFMT USING PS_DATA-BATCH'.
C '_MIC PS_DATA-WERKS'.
APPEND LV_SB TO LT_P.
A '              CHANGING LV_DEC LV_UOM.'.
A '      WRITE LV_MIN TO PS_DATA-MICMIN EXPONENT 0'.
A '        DECIMALS LV_DEC LEFT-JUSTIFIED.'.
A '      WRITE LV_MAX TO PS_DATA-MICMAX EXPONENT 0'.
A '        DECIMALS LV_DEC LEFT-JUSTIFIED.'.
A '      PS_DATA-RAW_MICMIN = LV_MIN.'.
A '      PS_DATA-RAW_MICMAX = LV_MAX.'.
R 'ZQMI_COA_F01' 8162 8162.
R 'ZQMI_COA_F01' 8189 8189.
A '  SELECT SINGLE KUNAG INTO LV_KUN FROM LIKP'.
A '    WHERE VBELN = PS_DATA-VBELN.'.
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
R 'ZQMI_COA_F01' 8194 8194.
A '  IF LV_KUN IS NOT INITIAL.'.
CLEAR LV_SB.
C '    SELECT SINGLE LOWER_LIMIT UPPER_LIMI'.
C 'T INTO (LV_CLOW, LV_CUPP)'.
APPEND LV_SB TO LT_P.
A '      FROM ZMAP_COA'.
A '      WHERE MATNR    = PS_DATA-MATNR'.
A '        AND MIC      = PS_DATA-BATCH_MIC'.
A '        AND KUNNR    = LV_KUN'.
CLEAR LV_SB.
C '        AND DELETION NE ''X''.'.
APPEND LV_SB TO LT_P.
A '    IF SY-SUBRC = 0.'.
A '      IF LV_CLOW IS NOT INITIAL.'.
A '        LV_LOW = LV_CLOW.'.
A '      ENDIF.'.
A '      IF LV_CUPP IS NOT INITIAL.'.
A '        LV_UPP = LV_CUPP.'.
A '      ENDIF.'.
A '    ENDIF.'.
A '  ENDIF.'.
A '  IF LV_LOW IS NOT INITIAL.'.
A '    PS_DATA-MICMIN = LV_LOW.'.
A '    PERFORM PARSE_LIMIT_TO_RAW USING LV_LOW'.
A '      CHANGING PS_DATA-RAW_MICMIN.'.
A '  ENDIF.'.
A '  IF LV_UPP IS NOT INITIAL.'.
A '    PS_DATA-MICMAX = LV_UPP.'.
A '    PERFORM PARSE_LIMIT_TO_RAW USING LV_UPP'.
A '      CHANGING PS_DATA-RAW_MICMAX.'.
A '  ENDIF.'.
A 'ENDFORM.                    " ALIAS_APPLY_LIMIT'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  ALIAS_MESSAGE'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*       Info jalur alias setelah GET_DATA'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM ALIAS_MESSAGE.'.
A '  DATA: LV_MSG TYPE STRING,'.
A '        LV_TXT TYPE STRING,'.
A '        LV_NC  TYPE C LENGTH 10,'.
A '        LV_N   TYPE I.'.
A ' '.
A '  LOOP AT GT_AGRP INTO GS_AGRP.'.
A '    LV_N = LV_N + 1.'.
A '    CHECK LV_N = 1.'.
CLEAR LV_SB.
C '    IF GS_AGRP-STATUS = ''ALIAS''.'.
APPEND LV_SB TO LT_P.
A '      WRITE GS_AGRP-NMAT TO LV_NC LEFT-JUSTIFIED.'.
CLEAR LV_SB.
C '      CONCATENATE ''COA gabungan alias'' G'.
C 'S_AGRP-ALIAS'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                  GS_AGRP-AMAT LV_NC ''ti'.
C 'pe produksi'''.
APPEND LV_SB TO LT_P.
A '        INTO LV_MSG SEPARATED BY SPACE.'.
A '    ELSE.'.
CLEAR LV_SB.
C '      CONCATENATE ''Alias'' GS_AGRP-ALIAS '.
C '''dicetak per tipe produksi:'''.
APPEND LV_SB TO LT_P.
A '                  GS_AGRP-STATUS'.
A '        INTO LV_MSG SEPARATED BY SPACE.'.
A '    ENDIF.'.
A '  ENDLOOP.'.
A '  IF LV_N = 0.'.
CLEAR LV_SB.
C '    LOOP AT GT_AROLL INTO GS_AROLL WHERE'.
C ' PATH = ''NOCONV'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                     OR '.
C 'PATH = ''MIXED''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      CONCATENATE ''Alias'' GS_AROLL-ALIAS'.
C ' ''dicetak per tipe produksi:'''.
APPEND LV_SB TO LT_P.
A '                  GS_AROLL-PATH'.
A '        INTO LV_MSG SEPARATED BY SPACE.'.
A '      LV_N = 1.'.
A '      EXIT.'.
A '    ENDLOOP.'.
A '  ELSEIF LV_N > 1.'.
A '    LV_N = LV_N - 1.'.
A '    WRITE LV_N TO LV_NC LEFT-JUSTIFIED.'.
CLEAR LV_SB.
C '    CONCATENATE ''(+'' LV_NC ''kelompok ali'.
C 'as lain)'' INTO LV_TXT.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    CONCATENATE LV_MSG LV_TXT INTO LV_MS'.
C 'G SEPARATED BY SPACE.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A '  IF LV_MSG IS NOT INITIAL.'.
CLEAR LV_SB.
C '    MESSAGE LV_MSG TYPE ''S''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A 'ENDFORM.                    " ALIAS_MESSAGE'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  TTA_CHECK'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Roll outsource TTA: batch berawa'.
C 'lan 9 DAN Z3 (token pertama'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       ZZNOMORROLL atau ZZPRODLINE). Ke'.
C 'putusan QA 17.11.2026.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM TTA_CHECK USING    P_MATNR P_CHARG P_NOMSR'.
A '               CHANGING P_TTA.'.
A '  DATA: LV_T1  TYPE STRING,'.
A '        LV_T2  TYPE STRING,'.
A '        LV_NM  TYPE STRING,'.
A '        LV_OBJ TYPE INOB-OBJEK,'.
A '        LV_CU  TYPE INOB-CUOBJ,'.
A '        LV_OB2 TYPE AUSP-OBJEK,'.
A '        LV_PL  TYPE AUSP-ATWRT,'.
A '        LV_RL  TYPE AUSP-ATWRT.'.
A '  CLEAR P_TTA.'.
A '  CHECK P_CHARG IS NOT INITIAL.'.
CLEAR LV_SB.
C '  CHECK P_CHARG(1) = ''9''.'.
APPEND LV_SB TO LT_P.
A '  LV_NM = P_NOMSR.'.
A '  IF GV_ATINN_PLINE IS INITIAL.'.
CLEAR LV_SB.
C '    CALL FUNCTION ''CONVERSION_EXIT_ATINN'.
C '_INPUT'''.
APPEND LV_SB TO LT_P.
A '      EXPORTING'.
CLEAR LV_SB.
C '        INPUT  = ''ZZPRODLINE'''.
APPEND LV_SB TO LT_P.
A '      IMPORTING'.
A '        OUTPUT = GV_ATINN_PLINE.'.
A '  ENDIF.'.
A '  LV_OBJ = P_MATNR.'.
A '  LV_OBJ+18 = P_CHARG.'.
A '  SELECT SINGLE CUOBJ INTO LV_CU FROM INOB'.
CLEAR LV_SB.
C '    WHERE KLART = ''023'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      AND OBTAB = ''MCH1'''.
APPEND LV_SB TO LT_P.
A '      AND OBJEK = LV_OBJ.'.
A '  CHECK SY-SUBRC = 0.'.
A '  LV_OB2 = LV_CU.'.
A '  IF LV_NM IS INITIAL.'.
A '    SELECT SINGLE ATWRT INTO LV_RL FROM AUSP'.
A '      WHERE OBJEK = LV_OB2'.
A '        AND ATINN = ATINN_ROLL'.
CLEAR LV_SB.
C '        AND KLART = ''023''.'.
APPEND LV_SB TO LT_P.
A '    LV_NM = LV_RL.'.
A '  ENDIF.'.
A '  SPLIT LV_NM AT SPACE INTO LV_T1 LV_T2.'.
CLEAR LV_SB.
C '  IF LV_T1 = ''Z3''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    P_TTA = ''X''.'.
APPEND LV_SB TO LT_P.
A '    RETURN.'.
A '  ENDIF.'.
A '  SELECT SINGLE ATWRT INTO LV_PL FROM AUSP'.
A '    WHERE OBJEK = LV_OB2'.
A '      AND ATINN = GV_ATINN_PLINE'.
CLEAR LV_SB.
C '      AND KLART = ''023''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  IF LV_PL = ''Z3''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    P_TTA = ''X''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A 'ENDFORM.                    " TTA_CHECK'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  TTA_TRACE'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Sama dengan ZEQM015 (ZQMR_TRACEA'.
C 'BILITY_TR_TTE UPDATEDATA):'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       - GR 101 sah: pasangan batal dib'.
C 'uang, ambil yang paling awal'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       - order gabungan lewat AFPO-MILL'.
C '_OC_AUFNR_U, komponen AUFM 261'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       - batch SR: MCH1-LICHA -> MSEG 6'.
C '01 (antar plant)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       - GR tanpa order (SUBCONTRACT): '.
C 'MSEG 543 di dokumen GR itu'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Batch hasil = SR TTA (lot Z04 = '.
C 'SR Base Film, boleh kosong),'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       lalu naik ke JR material I (lot '.
C 'Z02/Z03 = JR Base Film).'.
APPEND LV_SB TO LT_P.
A '*       Tidak ketemu -> lot base film tidak diubah.'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM TTA_TRACE USING    P_MATNR P_CHARG'.
A '               CHANGING P_SRB P_SRLOT P_JRB P_JRLOT'.
A '                        P_SRMAT P_JRMAT.'.
A '  TYPES: BEGIN OF LTY_CMP,'.
A '           MATNR TYPE AUFM-MATNR,'.
A '           CHARG TYPE AUFM-CHARG,'.
A '         END OF LTY_CMP.'.
A '  DATA: LT_CMP TYPE STANDARD TABLE OF LTY_CMP,'.
A '        LS_CMP TYPE LTY_CMP,'.
A '        LV_AUF TYPE MSEG-AUFNR,'.
A '        LV_MBL TYPE MSEG-MBLNR,'.
A '        LV_DT  TYPE MKPF-CPUDT,'.
A '        LV_CMB TYPE AFPO-AUFNR,'.
A '        LV_TB  TYPE MSEG-CHARG,'.
A '        LV_TM  TYPE MSEG-MATNR,'.
A '        LV_B   TYPE MSEG-CHARG,'.
A '        LV_BM  TYPE MSEG-MATNR,'.
A '        LV_JM  TYPE MSEG-MATNR,'.
A '        LV_JC  TYPE MSEG-CHARG,'.
A '        LV_LOT TYPE QALS-PRUEFLOS,'.
A '        LV_L   TYPE I.'.
A '* Roll sendiri: vendor batch (601) / subcontract (543)'.
CLEAR LV_SB.
C '  PERFORM TTA_SRC USING P_MATNR P_CHARG '.
C 'CHANGING LV_TM LV_TB.'.
APPEND LV_SB TO LT_P.
A '  IF LV_TB IS INITIAL.'.
CLEAR LV_SB.
C '*   Roll -> order -> komponen 261 -> ven'.
C 'dor batch / subcontract'.
APPEND LV_SB TO LT_P.
A '    PERFORM TTA_GR101 USING P_MATNR P_CHARG'.
A '                      CHANGING LV_AUF LV_MBL LV_DT.'.
A '    CHECK LV_AUF IS NOT INITIAL.'.
A '    PERFORM TTA_COMBINE USING LV_AUF CHANGING LV_CMB.'.
A '    SELECT MATNR CHARG INTO TABLE LT_CMP FROM AUFM'.
A '      WHERE AUFNR = LV_CMB'.
CLEAR LV_SB.
C '        AND BWART = ''261''.'.
APPEND LV_SB TO LT_P.
A '    SORT LT_CMP BY MATNR CHARG.'.
CLEAR LV_SB.
C '    DELETE ADJACENT DUPLICATES FROM LT_C'.
C 'MP COMPARING MATNR CHARG.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    LOOP AT LT_CMP INTO LS_CMP WHERE CHA'.
C 'RG IS NOT INITIAL.'.
APPEND LV_SB TO LT_P.
A '      PERFORM TTA_SRC USING LS_CMP-MATNR LS_CMP-CHARG'.
A '                      CHANGING LV_TM LV_TB.'.
A '      IF LV_TB IS NOT INITIAL.'.
A '        EXIT.'.
A '      ENDIF.'.
A '    ENDLOOP.'.
A '  ENDIF.'.
A '  CHECK LV_TB IS NOT INITIAL.'.
A '* SR TTA = SR Base Film'.
A '  P_SRB   = LV_TB.'.
A '  P_SRMAT = LV_TM.'.
A '  CLEAR: P_SRLOT, P_JRB, P_JRLOT, P_JRMAT.'.
A '  SELECT SINGLE PRUEFLOS INTO LV_LOT FROM QALS'.
A '    WHERE CHARG = LV_TB'.
CLEAR LV_SB.
C '      AND ART   = ''Z04''.'.
APPEND LV_SB TO LT_P.
A '  P_SRLOT = LV_LOT.'.
A '* JR TTA material I = JR Base Film'.
A '  LV_B  = LV_TB.'.
A '  LV_BM = LV_TM.'.
A '  DO 5 TIMES.'.
A '    CLEAR: LV_AUF, LV_JM, LV_JC, LV_CMB.'.
A '    PERFORM TTA_GR101 USING LV_BM LV_B'.
A '                      CHANGING LV_AUF LV_MBL LV_DT.'.
A '    IF LV_AUF IS INITIAL.'.
A '*     SR hasil slitting: 531 di order JR'.
A '      SELECT SINGLE AUFNR INTO LV_AUF FROM MSEG'.
A '        WHERE MATNR = LV_BM'.
A '          AND CHARG = LV_B'.
CLEAR LV_SB.
C '          AND BWART = ''531'''.
APPEND LV_SB TO LT_P.
A '          AND AUFNR <> SPACE'.
A '          AND SMBLN = SPACE.'.
A '    ENDIF.'.
A '    IF LV_AUF IS INITIAL.'.
A '      EXIT.'.
A '    ENDIF.'.
A '    PERFORM TTA_COMBINE USING LV_AUF CHANGING LV_CMB.'.
A '    SELECT MATNR CHARG INTO (LV_JM, LV_JC) FROM AUFM'.
A '      UP TO 1 ROWS'.
A '      WHERE AUFNR = LV_CMB'.
CLEAR LV_SB.
C '        AND BWART = ''261'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        AND MATNR LIKE ''JR%''.'.
APPEND LV_SB TO LT_P.
A '    ENDSELECT.'.
A '    IF LV_JC IS INITIAL.'.
A '      EXIT.'.
A '    ENDIF.'.
A '    LV_L = STRLEN( LV_JM ) - 1.'.
CLEAR LV_SB.
C '    IF LV_L >= 0 AND LV_JM+LV_L(1) = ''I'''.
C '.'.
APPEND LV_SB TO LT_P.
A '      P_JRB   = LV_JC.'.
A '      P_JRMAT = LV_JM.'.
A '      EXIT.'.
A '    ENDIF.'.
A '    LV_B  = LV_JC.'.
A '    LV_BM = LV_JM.'.
A '  ENDDO.'.
A '  IF P_JRB IS NOT INITIAL.'.
A '    CLEAR LV_LOT.'.
A '    SELECT SINGLE PRUEFLOS INTO LV_LOT FROM QALS'.
A '      WHERE CHARG = P_JRB'.
CLEAR LV_SB.
C '        AND ( ART = ''Z02'' OR ART = ''Z03'''.
C ' ).'.
APPEND LV_SB TO LT_P.
A '    IF LV_LOT IS INITIAL.'.
A '      LV_TB = P_JRB.'.
CLEAR LV_SB.
C '      PERFORM GET_JR_PREV_LOT USING LV_T'.
C 'B CHANGING LV_LOT.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '    P_JRLOT = LV_LOT.'.
A '  ENDIF.'.
A 'ENDFORM.                    " TTA_TRACE'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  TTA_SRC'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Batch asal satu level di atas (Z'.
C 'EQM015 IT_PREBATCH):'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       1. material SR: MCH1-LICHA -> MS'.
C 'EG 601 dengan CHARG = LICHA'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       2. GR 101 tanpa order (SUBCONTRA'.
C 'CT): MSEG 543 di dokumen GR'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Ambil yang pertama ketemu (uruta'.
C 'n 601, lalu 543).'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM TTA_SRC USING    P_MATNR P_CHARG'.
A '             CHANGING P_TM P_TB.'.
A '  DATA: LV_LI  TYPE MCH1-LICHA,'.
A '        LV_MAT TYPE MARA-MATNR,'.
A '        LV_AUF TYPE MSEG-AUFNR,'.
A '        LV_MBL TYPE MSEG-MBLNR,'.
A '        LV_DT  TYPE MKPF-CPUDT.'.
A '  CLEAR: P_TM, P_TB.'.
A '  LV_MAT = P_MATNR.'.
CLEAR LV_SB.
C '  IF LV_MAT(2) = ''SR''.'.
APPEND LV_SB TO LT_P.
A '    SELECT SINGLE LICHA INTO LV_LI FROM MCH1'.
A '      WHERE MATNR = P_MATNR'.
A '        AND CHARG = P_CHARG.'.
A '    IF LV_LI IS NOT INITIAL.'.
CLEAR LV_SB.
C '      SELECT SINGLE MATNR CHARG INTO (P_'.
C 'TM, P_TB) FROM MSEG'.
APPEND LV_SB TO LT_P.
A '        WHERE CHARG = LV_LI'.
CLEAR LV_SB.
C '          AND BWART = ''601''.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '    IF P_TB IS NOT INITIAL.'.
A '      RETURN.'.
A '    ENDIF.'.
A '  ENDIF.'.
A '  PERFORM TTA_GR101 USING P_MATNR P_CHARG'.
A '                    CHANGING LV_AUF LV_MBL LV_DT.'.
A '  IF LV_AUF IS INITIAL AND LV_DT IS NOT INITIAL.'.
CLEAR LV_SB.
C '    SELECT SINGLE MATNR CHARG INTO (P_TM'.
C ', P_TB) FROM MSEG'.
APPEND LV_SB TO LT_P.
A '      WHERE MBLNR = LV_MBL'.
CLEAR LV_SB.
C '        AND BWART = ''543''.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A 'ENDFORM.                    " TTA_SRC'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  TTA_GR101'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       GR 101 sah seperti ZEQM015: 101/'.
C '102 batch, buang pasangan yang'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       dibatalkan, urut tanggal-jam ent'.
C 'ri, ambil yang pertama.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM TTA_GR101 USING    P_MATNR P_CHARG'.
A '               CHANGING P_AUF P_MBL P_DT.'.
A '  TYPES: BEGIN OF LTY_GR,'.
A '           AUFNR TYPE MSEG-AUFNR,'.
A '           MBLNR TYPE MSEG-MBLNR,'.
A '           MJAHR TYPE MSEG-MJAHR,'.
A '           ZEILE TYPE MSEG-ZEILE,'.
A '           CPUDT TYPE MSEG-CPUDT_MKPF,'.
A '           CPUTM TYPE MSEG-CPUTM_MKPF,'.
A '           SMBLN TYPE MSEG-SMBLN,'.
A '           SJAHR TYPE MSEG-SJAHR,'.
A '           SMBLP TYPE MSEG-SMBLP,'.
A '           BWART TYPE MSEG-BWART,'.
A '         END OF LTY_GR.'.
A '  DATA: LT_GR TYPE STANDARD TABLE OF LTY_GR,'.
A '        LT_RV TYPE STANDARD TABLE OF LTY_GR,'.
A '        LS_GR TYPE LTY_GR.'.
A '  CLEAR: P_AUF, P_MBL, P_DT.'.
A '  SELECT AUFNR MBLNR MJAHR ZEILE CPUDT_MKPF CPUTM_MKPF'.
A '         SMBLN SJAHR SMBLP BWART'.
A '    INTO TABLE LT_GR FROM MSEG'.
CLEAR LV_SB.
C '    WHERE BWART IN (''101'',''102'')'.
APPEND LV_SB TO LT_P.
A '      AND MATNR = P_MATNR'.
A '      AND CHARG = P_CHARG.'.
A '  LT_RV = LT_GR.'.
A '  DELETE LT_RV WHERE SMBLN IS INITIAL.'.
A '  LOOP AT LT_RV INTO LS_GR.'.
A '    DELETE LT_GR WHERE MBLNR = LS_GR-SMBLN'.
A '                   AND MJAHR = LS_GR-SJAHR'.
A '                   AND ZEILE = LS_GR-SMBLP.'.
A '  ENDLOOP.'.
CLEAR LV_SB.
C '  DELETE LT_GR WHERE SMBLN IS NOT INITIA'.
C 'L OR BWART = ''102''.'.
APPEND LV_SB TO LT_P.
A '  SORT LT_GR BY CPUDT CPUTM.'.
A '  READ TABLE LT_GR INTO LS_GR INDEX 1.'.
A '  CHECK SY-SUBRC = 0.'.
A '  P_AUF = LS_GR-AUFNR.'.
A '  P_MBL = LS_GR-MBLNR.'.
A '  SELECT SINGLE CPUDT INTO P_DT FROM MKPF'.
A '    WHERE MBLNR = P_MBL.'.
A 'ENDFORM.                    " TTA_GR101'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  TTA_COMBINE'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Order gabungan (MILL_OC), sepert'.
C 'i VCOMBINE di ZEQM015.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM TTA_COMBINE USING    P_AUF'.
A '                 CHANGING P_CMB.'.
A '  CLEAR P_CMB.'.
A '  SELECT SINGLE AUFNR INTO P_CMB FROM AFPO'.
A '    WHERE MILL_OC_AUFNR_U = P_AUF.'.
A '  IF P_CMB IS INITIAL.'.
A '    P_CMB = P_AUF.'.
A '  ENDIF.'.
A 'ENDFORM.                    " TTA_COMBINE'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  TTA_MAP_MIC'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       MIC mapping -> MIC lot TTA, urut'.
C 'an sama dengan alias:'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       EXACT -> RULE -> SUFFIX -> DESC '.
C '(level S/P/A sama). Kandidat ='.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       inspection plan material TTA + M'.
C 'IC lot. Hasil harus ada di lot;'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       tidak ketemu -> P_QMIC = MIC map'.
C 'ping (value 0 seperti sekarang).'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM TTA_MAP_MIC USING    P_MIC'.
A '                          P_MATNR'.
A '                          P_LOT'.
A '                 CHANGING P_QMIC.'.
A '  TYPES: BEGIN OF TY_CND,'.
A '           MIC  TYPE QPMK-MKMNR,'.
A '           DESC TYPE QPMT-KURZTEXT,'.
A '         END OF TY_CND.'.
A '  DATA: LT_CND TYPE STANDARD TABLE OF TY_CND,'.
A '        LS_CND TYPE TY_CND,'.
A '        LS_PL  TYPE TY_APLAN,'.
A '        LV_MAT TYPE MARA-MATNR,'.
A '        LV_MIC TYPE QPMK-MKMNR,'.
A '        LV_NEW TYPE QPMK-MKMNR,'.
A '        LV_HIT TYPE I,'.
A '        LV_MK    TYPE QAMV-MERKNR,'.
A '        LV_DSC   TYPE QPMT-KURZTEXT,'.
A '        LV_QTFND TYPE C LENGTH 1,'.
A '        LV_ADS   TYPE STRING,'.
A '        LV_BDS   TYPE STRING.'.
A '  P_QMIC = P_MIC.'.
A '  CHECK P_MATNR IS NOT INITIAL.'.
A '  CHECK P_LOT IS NOT INITIAL.'.
A '  LV_MIC = P_MIC.'.
A '  LV_MAT = P_MATNR.'.
A '  SELECT SINGLE MERKNR INTO LV_MK FROM QAMV'.
A '    WHERE PRUEFLOS  = P_LOT'.
A '      AND VERWMERKM = LV_MIC.'.
A '  CHECK SY-SUBRC <> 0.'.
A '  PERFORM ALIAS_LOAD_PLAN USING LV_MAT.'.
A '  LOOP AT GT_APLAN INTO LS_PL WHERE MATNR = LV_MAT.'.
A '    LS_CND-MIC  = LS_PL-MIC.'.
A '    LS_CND-DESC = LS_PL-DESC.'.
A '    APPEND LS_CND TO LT_CND.'.
A '  ENDLOOP.'.
A '  SELECT VERWMERKM KURZTEXT APPENDING TABLE LT_CND'.
A '    FROM QAMV'.
A '    WHERE PRUEFLOS = P_LOT.'.
A '  SORT LT_CND BY MIC.'.
A '  DELETE ADJACENT DUPLICATES FROM LT_CND COMPARING MIC.'.
A '  CLEAR LV_NEW.'.
A '* EXACT / RULE'.
A '  IF STRLEN( LV_MIC ) = 8.'.
CLEAR LV_SB.
C '    CONCATENATE LV_MIC(1) LV_MAT+2(3) LV'.
C '_MIC+4(4) INTO LV_NEW.'.
APPEND LV_SB TO LT_P.
A '    READ TABLE LT_CND TRANSPORTING NO FIELDS'.
A '      WITH KEY MIC = LV_NEW BINARY SEARCH.'.
A '    IF SY-SUBRC <> 0.'.
A '      CLEAR LV_NEW.'.
A '    ENDIF.'.
A '  ENDIF.'.
A '* SUFFIX'.
A '  IF LV_NEW IS INITIAL AND STRLEN( LV_MIC ) = 8.'.
A '    CLEAR LV_HIT.'.
A '    LOOP AT LT_CND INTO LS_CND.'.
A '      CHECK STRLEN( LS_CND-MIC ) = 8.'.
CLEAR LV_SB.
C '      IF LS_CND-MIC(1) = LV_MIC(1) AND L'.
C 'S_CND-MIC+4(4) = LV_MIC+4(4).'.
APPEND LV_SB TO LT_P.
A '        LV_HIT = LV_HIT + 1.'.
A '        LV_NEW = LS_CND-MIC.'.
A '      ENDIF.'.
A '    ENDLOOP.'.
A '    IF LV_HIT <> 1.'.
A '      CLEAR LV_NEW.'.
A '    ENDIF.'.
A '  ENDIF.'.
A '* DESC (level S/P/A sama)'.
A '  IF LV_NEW IS INITIAL.'.
A '    CLEAR LV_DSC.'.
CLEAR LV_SB.
C '    PERFORM GET_QPMT_LATEST USING LV_MIC'.
C ' '''''.
APPEND LV_SB TO LT_P.
A '                            CHANGING LV_DSC LV_QTFND.'.
A '    LV_ADS = LV_DSC.'.
A '    CONDENSE LV_ADS NO-GAPS.'.
A '    TRANSLATE LV_ADS TO UPPER CASE.'.
A '    CLEAR LV_HIT.'.
A '    IF LV_ADS IS NOT INITIAL.'.
A '      LOOP AT LT_CND INTO LS_CND.'.
A '        CHECK LS_CND-MIC(1) = LV_MIC(1).'.
A '        LV_BDS = LS_CND-DESC.'.
A '        CONDENSE LV_BDS NO-GAPS.'.
A '        TRANSLATE LV_BDS TO UPPER CASE.'.
A '        IF LV_BDS = LV_ADS.'.
A '          LV_HIT = LV_HIT + 1.'.
A '          LV_NEW = LS_CND-MIC.'.
A '        ENDIF.'.
A '      ENDLOOP.'.
A '    ENDIF.'.
A '    IF LV_HIT <> 1.'.
A '      CLEAR LV_NEW.'.
A '    ENDIF.'.
A '  ENDIF.'.
A '* hasil harus ada di lot'.
A '  IF LV_NEW IS NOT INITIAL.'.
A '    SELECT SINGLE MERKNR INTO LV_MK FROM QAMV'.
A '      WHERE PRUEFLOS  = P_LOT'.
A '        AND VERWMERKM = LV_NEW.'.
A '    IF SY-SUBRC = 0.'.
A '      P_QMIC = LV_NEW.'.
A '    ENDIF.'.
A '  ENDIF.'.
A 'ENDFORM.                    " TTA_MAP_MIC'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  SET_ITEM_SORT'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Kunci urutan tampil per item DO:'.
C ' untuk tiap VBELN + material'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       COA diambil nomor item induk (UE'.
C 'CHA) terkecil dari roll-nya.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM SET_ITEM_SORT.'.
A '  TYPES: BEGIN OF TY_ISORT,'.
A '           VBELN   TYPE LIPS-VBELN,'.
A '           COA_MAT TYPE MARA-MATNR,'.
A '           ITEM    TYPE LIPS-UECHA,'.
A '         END OF TY_ISORT.'.
A '  DATA: LT_ISORT TYPE SORTED TABLE OF TY_ISORT'.
A '                 WITH UNIQUE KEY VBELN COA_MAT,'.
A '        LT_SRC   LIKE TABLE OF IT_DATA,'.
A '        LS_SRC   LIKE IT_DATA,'.
A '        LS_ISORT TYPE TY_ISORT.'.
A '  FIELD-SYMBOLS <LS_IS> TYPE TY_ISORT.'.
A ' '.
A '  " Sumber: roll (IT_LOT) + baris MIC (IT_DATA)'.
A '  LT_SRC[] = IT_LOT[].'.
A '  APPEND LINES OF IT_DATA TO LT_SRC.'.
A ' '.
A '  LOOP AT LT_SRC INTO LS_SRC.'.
A '    CLEAR LS_ISORT.'.
A '    LS_ISORT-VBELN   = LS_SRC-VBELN.'.
A '    LS_ISORT-COA_MAT = LS_SRC-COA_MAT.'.
A '    LS_ISORT-ITEM    = LS_SRC-UECHA.'.
A '    IF LS_ISORT-ITEM IS INITIAL.'.
A '      LS_ISORT-ITEM = LS_SRC-POSNR.'.
A '    ENDIF.'.
A '    READ TABLE LT_ISORT ASSIGNING <LS_IS>'.
A '      WITH TABLE KEY VBELN   = LS_ISORT-VBELN'.
A '                     COA_MAT = LS_ISORT-COA_MAT.'.
A '    IF SY-SUBRC <> 0.'.
A '      INSERT LS_ISORT INTO TABLE LT_ISORT.'.
A '    ELSEIF LS_ISORT-ITEM < <LS_IS>-ITEM.'.
A '      <LS_IS>-ITEM = LS_ISORT-ITEM.'.
A '    ENDIF.'.
A '  ENDLOOP.'.
A ' '.
A '  LOOP AT IT_DATA.'.
A '    CLEAR LS_ISORT.'.
A '    READ TABLE LT_ISORT INTO LS_ISORT'.
A '      WITH TABLE KEY VBELN   = IT_DATA-VBELN'.
A '                     COA_MAT = IT_DATA-COA_MAT.'.
A '    IT_DATA-ITEM_SORT = LS_ISORT-ITEM.'.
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
A '    MODIFY IT_DATA.'.
A '  ENDLOOP.'.
A 'ENDFORM.                    " SET_ITEM_SORT'.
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
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  GET_DO_WIDTH'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       08/12/2026 (DO 85462141): Width '.
C 'header = semua ZZWIDTH unik'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       dari roll DO untuk material COA '.
C 'yang dicetak (baris dicentang),'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       urut angka. Teks ikut format kar'.
C 'akteristik batch (ATWTB),'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       VB_BATCH_GET_DETAIL hanya 1x per'.
C ' nilai lebar yang berbeda.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*      -->PV_VBELN  Nomor DO'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM GET_DO_WIDTH USING PV_VBELN.'.
A '  TYPES: BEGIN OF LTY_WID,'.
A '           ATFLV TYPE AUSP-ATFLV,'.
A '           MATNR TYPE MARA-MATNR,'.
A '           CHARG TYPE MCH1-CHARG,'.
A '           WERKS TYPE LIPS-WERKS,'.
A '         END OF LTY_WID.'.
A '  DATA: LT_WID   TYPE STANDARD TABLE OF LTY_WID,'.
A '        LS_WID   TYPE LTY_WID,'.
A '        LT_ROLL  LIKE TABLE OF IT_DATA,'.
A '        LS_ROLL  LIKE IT_DATA,'.
A '        LT_CMAT  TYPE STANDARD TABLE OF MARA-MATNR,'.
A '        LV_CMAT  TYPE MARA-MATNR,'.
A '        LV_VBELN TYPE LIPS-VBELN,'.
A '        LV_TOT   TYPE I,'.
A '        LV_IDX   TYPE I,'.
A '        LT_CHAR  TYPE STANDARD TABLE OF CLBATCH,'.
A '        LS_CHAR  TYPE CLBATCH.'.
A ' '.
A '  REFRESH IT_WIDTH.'.
A '  CLEAR IT_WIDTH.'.
A '  LV_VBELN = PV_VBELN.'.
CLEAR LV_SB.
C '* VBELN dari layar 0200 (Batch List) tan'.
C 'pa nol depan: samakan format'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  CALL FUNCTION ''CONVERSION_EXIT_ALPHA_I'.
C 'NPUT'''.
APPEND LV_SB TO LT_P.
A '    EXPORTING'.
A '      INPUT  = LV_VBELN'.
A '    IMPORTING'.
A '      OUTPUT = LV_VBELN.'.
CLEAR LV_SB.
C '* Material COA dari baris yang dicentang'.
C ' (as-is: COA_MAT = MATNR)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  LOOP AT IT_DATA WHERE CHK = ''X''.'.
APPEND LV_SB TO LT_P.
A '    LV_CMAT = IT_DATA-COA_MAT.'.
A '    IF LV_CMAT IS INITIAL.'.
A '      LV_CMAT = IT_DATA-MATNR.'.
A '    ENDIF.'.
A '    COLLECT LV_CMAT INTO LT_CMAT.'.
A '  ENDLOOP.'.
A '  IF IT_LOT[] IS NOT INITIAL.'.
A '    LT_ROLL[] = IT_LOT[].'.
A '  ELSE.'.
A '    LT_ROLL[] = IT_DATA[].'.
A '  ENDIF.'.
A '  LOOP AT LT_ROLL INTO LS_ROLL.'.
CLEAR LV_SB.
C '    IF LS_ROLL-VBELN <> LV_VBELN OR LS_R'.
C 'OLL-ZZWIDTH <= 0.'.
APPEND LV_SB TO LT_P.
A '      CONTINUE.'.
A '    ENDIF.'.
A '    LV_CMAT = LS_ROLL-COA_MAT.'.
A '    IF LV_CMAT IS INITIAL.'.
A '      LV_CMAT = LS_ROLL-MATNR.'.
A '    ENDIF.'.
A '    READ TABLE LT_CMAT WITH KEY TABLE_LINE = LV_CMAT'.
A '      TRANSPORTING NO FIELDS.'.
A '    IF SY-SUBRC <> 0 AND GV_WID_ALLMAT IS INITIAL.'.
A '      CONTINUE.'.
A '    ENDIF.'.
A '    LS_WID-ATFLV = LS_ROLL-ZZWIDTH.'.
A '    LS_WID-MATNR = LS_ROLL-MATNR.'.
A '    LS_WID-CHARG = LS_ROLL-CHARG.'.
A '    LS_WID-WERKS = LS_ROLL-WERKS.'.
A '    APPEND LS_WID TO LT_WID.'.
A '  ENDLOOP.'.
A '  SORT LT_WID BY ATFLV MATNR CHARG.'.
CLEAR LV_SB.
C '  DELETE ADJACENT DUPLICATES FROM LT_WID'.
C ' COMPARING ATFLV.'.
APPEND LV_SB TO LT_P.
A ' '.
A '  DESCRIBE TABLE LT_WID LINES LV_TOT.'.
A '  LOOP AT LT_WID INTO LS_WID.'.
A '    LV_IDX = SY-TABIX.'.
A '    PERFORM SET_INDICATOR USING LV_IDX LV_TOT 2 3'.
CLEAR LV_SB.
C '      ''Reading Batch Width...''.'.
APPEND LV_SB TO LT_P.
A '    CLEAR IT_WIDTH.'.
A '    REFRESH LT_CHAR.'.
CLEAR LV_SB.
C '    CALL FUNCTION ''VB_INIT'''.
APPEND LV_SB TO LT_P.
A '      EXPORTING'.
CLEAR LV_SB.
C '        INIT_RESET = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    CALL FUNCTION ''VB_BATCH_GET_DETAIL'''.
APPEND LV_SB TO LT_P.
A '      EXPORTING'.
A '        MATNR              = LS_WID-MATNR'.
A '        CHARG              = LS_WID-CHARG'.
A '        WERKS              = LS_WID-WERKS'.
CLEAR LV_SB.
C '        GET_CLASSIFICATION = ''X'''.
APPEND LV_SB TO LT_P.
A '      TABLES'.
A '        CHAR_OF_BATCH      = LT_CHAR'.
A '      EXCEPTIONS'.
A '        OTHERS             = 9.'.
A '    IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '      READ TABLE LT_CHAR INTO LS_CHAR WI'.
C 'TH KEY ATNAM = ''ZZWIDTH''.'.
APPEND LV_SB TO LT_P.
A '      IF SY-SUBRC = 0.'.
A '        IT_WIDTH-WIDTH = LS_CHAR-ATWTB.'.
A '      ENDIF.'.
A '    ENDIF.'.
A '    IF IT_WIDTH-WIDTH IS INITIAL.'.
CLEAR LV_SB.
C '      WRITE LS_WID-ATFLV TO IT_WIDTH-WID'.
C 'TH NO-GROUPING DECIMALS 0.'.
APPEND LV_SB TO LT_P.
A '    ENDIF.'.
A '    CONDENSE IT_WIDTH-WIDTH.'.
A '    IT_WIDTH-CLENG = STRLEN( IT_WIDTH-WIDTH ) + 1.'.
A '    APPEND IT_WIDTH.'.
A '  ENDLOOP.'.
A 'ENDFORM.                    "GET_DO_WIDTH'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  GET_BL_WIDTH'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       08/12/2026: Width header Batch L'.
C 'ist = semua ZZWIDTH unik dari'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       roll DO (semua material di list,'.
C ' tidak hanya yang dicentang).'.
APPEND LV_SB TO LT_P.
A '*       IT_WIDTH dikembalikan seperti semula.'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM GET_BL_WIDTH CHANGING PV_WIDTH TYPE CHAR255.'.
A '  DATA: LT_SAVE LIKE TABLE OF IT_WIDTH,'.
A '        LV_LEN  TYPE I.'.
A ' '.
A '  CLEAR PV_WIDTH.'.
A '  LT_SAVE[] = IT_WIDTH[].'.
CLEAR LV_SB.
C '  GV_WID_ALLMAT = ''X''.'.
APPEND LV_SB TO LT_P.
A '  PERFORM GET_DO_WIDTH USING VBELN.'.
A '  CLEAR GV_WID_ALLMAT.'.
A '  LOOP AT IT_WIDTH.'.
A '    LV_LEN = LV_LEN + IT_WIDTH-CLENG + 1.'.
A '    IF LV_LEN > 255.'.
A '      EXIT.'.
A '    ENDIF.'.
A '    IF PV_WIDTH IS INITIAL.'.
A '      PV_WIDTH = IT_WIDTH-WIDTH.'.
A '    ELSE.'.
CLEAR LV_SB.
C '      CONCATENATE PV_WIDTH '';'' INTO PV_W'.
C 'IDTH.'.
APPEND LV_SB TO LT_P.
A '      CONCATENATE PV_WIDTH IT_WIDTH-WIDTH INTO PV_WIDTH'.
A '        SEPARATED BY SPACE.'.
A '    ENDIF.'.
A '  ENDLOOP.'.
A '  IT_WIDTH[] = LT_SAVE[].'.
A '  CLEAR IT_WIDTH.'.
A 'ENDFORM.                    "GET_BL_WIDTH'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  ADD_HDR_TEXT'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Tambah 1 baris "label TAB nilai"'.
C ' ke teks header Smart Form'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM ADD_HDR_TEXT USING PV_LABEL PV_VALUE'.
A '                  CHANGING PV_TEXT TYPE STRING.'.
A '  DATA: LV_LBL  TYPE STRING,'.
A '        LV_VAL  TYPE STRING,'.
A '        LV_LINE TYPE STRING.'.
A '  LV_LBL = PV_LABEL.'.
A '  LV_VAL = PV_VALUE.'.
A '  CONDENSE: LV_LBL, LV_VAL.'.
A '  CONCATENATE LV_LBL LV_VAL INTO LV_LINE'.
CLEAR LV_SB.
C '    SEPARATED BY CL_ABAP_CHAR_UTILITIES='.
C '>HORIZONTAL_TAB.'.
APPEND LV_SB TO LT_P.
A '  IF PV_TEXT IS INITIAL.'.
A '    PV_TEXT = LV_LINE.'.
A '  ELSE.'.
CLEAR LV_SB.
C '    CONCATENATE PV_TEXT CL_ABAP_CHAR_UTI'.
C 'LITIES=>NEWLINE LV_LINE'.
APPEND LV_SB TO LT_P.
A '      INTO PV_TEXT.'.
A '  ENDIF.'.
A 'ENDFORM.                    "ADD_HDR_TEXT'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  BUILD_DOM_HDR_TEXT'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Header ZQMF_COA (domestik): isi '.
C 'sama dengan template lama'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM BUILD_DOM_HDR_TEXT USING PV_QTY TYPE CHAR12'.
A '                        CHANGING PV_TEXT TYPE STRING.'.
A '  DATA: LV_DO  TYPE CHAR20,'.
A '        LV_QTY TYPE CHAR30,'.
A '        LV_WID TYPE CHAR255.'.
A '  CLEAR PV_TEXT.'.
A '  WRITE VBELN TO LV_DO.'.
CLEAR LV_SB.
C '  CONCATENATE PV_QTY ''kg'' INTO LV_QTY SE'.
C 'PARATED BY SPACE.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  CONCATENATE WIDTH ''mm'' INTO LV_WID SEP'.
C 'ARATED BY SPACE.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  PERFORM ADD_HDR_TEXT USING ''Customer'' '.
C 'NAME1 CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  PERFORM ADD_HDR_TEXT USING ''Delivery N'.
C 'umber'' LV_DO'.
APPEND LV_SB TO LT_P.
A '    CHANGING PV_TEXT.'.
CLEAR LV_SB.
C '  PERFORM ADD_HDR_TEXT USING ''Product'' P'.
C 'RODUCT CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  PERFORM ADD_HDR_TEXT USING ''Quantity'' '.
C 'LV_QTY CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  PERFORM ADD_HDR_TEXT USING ''Width'' LV_'.
C 'WID CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
A 'ENDFORM.                    "BUILD_DOM_HDR_TEXT'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  BUILD_EXP_HDR_TEXT'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Header ZQMF_COA_EXPORT: 5 slot u'.
C 'tama (label terisi) lalu field'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       tambahan (PREPARE_EXPORT_HEADER,'.
C ' label TAB nilai per baris)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C 'FORM BUILD_EXP_HDR_TEXT USING PV_L1 PV_V'.
C '1 PV_L2 PV_V2 PV_L3 PV_V3'.
APPEND LV_SB TO LT_P.
A '                              PV_L4 PV_V4 PV_L5 PV_V5'.
A '                              PV_EXTRA TYPE STRING'.
A '                        CHANGING PV_TEXT TYPE STRING.'.
A '  CLEAR PV_TEXT.'.
A '  IF PV_L1 IS NOT INITIAL.'.
CLEAR LV_SB.
C '    PERFORM ADD_HDR_TEXT USING PV_L1 PV_'.
C 'V1 CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A '  IF PV_L2 IS NOT INITIAL.'.
CLEAR LV_SB.
C '    PERFORM ADD_HDR_TEXT USING PV_L2 PV_'.
C 'V2 CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A '  IF PV_L3 IS NOT INITIAL.'.
CLEAR LV_SB.
C '    PERFORM ADD_HDR_TEXT USING PV_L3 PV_'.
C 'V3 CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A '  IF PV_L4 IS NOT INITIAL.'.
CLEAR LV_SB.
C '    PERFORM ADD_HDR_TEXT USING PV_L4 PV_'.
C 'V4 CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A '  IF PV_L5 IS NOT INITIAL.'.
CLEAR LV_SB.
C '    PERFORM ADD_HDR_TEXT USING PV_L5 PV_'.
C 'V5 CHANGING PV_TEXT.'.
APPEND LV_SB TO LT_P.
A '  ENDIF.'.
A '  IF PV_EXTRA IS NOT INITIAL.'.
A '    IF PV_TEXT IS INITIAL.'.
A '      PV_TEXT = PV_EXTRA.'.
A '    ELSE.'.
CLEAR LV_SB.
C '      CONCATENATE PV_TEXT CL_ABAP_CHAR_U'.
C 'TILITIES=>NEWLINE PV_EXTRA'.
APPEND LV_SB TO LT_P.
A '        INTO PV_TEXT.'.
A '    ENDIF.'.
A '  ENDIF.'.
A 'ENDFORM.                    "BUILD_EXP_HDR_TEXT'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  BL_HDR_WRAP'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Header Batch List: bila nilai le'.
C 'bih panjang dari lebar kolom'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       gabungan, teks turun baris dan t'.
C 'inggi baris dinaikkan'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       (sel gabungan tidak ikut AutoFit'.
C '), agar tidak terpotong.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*      -->PO_SHEET  Sheet'.
A '*      -->PV_ROW    Baris header'.
A '*      -->PV_C1     Kolom awal nilai'.
A '*      -->PV_C2     Kolom akhir nilai'.
A '*      -->PV_VALUE  Teks nilai'.
A '*      -->PO_VAL    Range nilai'.
A '*      -->PO_LBL    Range label'.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM BL_HDR_WRAP USING PO_SHEET TYPE OLE2_OBJECT'.
A '                       PV_ROW TYPE I'.
A '                       PV_C1 TYPE I'.
A '                       PV_C2 TYPE I'.
A '                       PV_VALUE TYPE STRING'.
A '                       PO_VAL TYPE OLE2_OBJECT'.
A '                       PO_LBL TYPE OLE2_OBJECT.'.
A '  DATA: LO_COL  TYPE OLE2_OBJECT,'.
A '        LO_ROW  TYPE OLE2_OBJECT,'.
A '        LV_C    TYPE I,'.
A '        LV_W    TYPE F,'.
A '        LV_SUMW TYPE F,'.
A '        LV_LEN  TYPE I,'.
A '        LV_LINES TYPE I,'.
A '        LV_H    TYPE F.'.
A ' '.
A '  LV_LEN = STRLEN( PV_VALUE ).'.
A '  LV_C = PV_C1.'.
A '  WHILE LV_C <= PV_C2.'.
CLEAR LV_SB.
C '    CALL METHOD OF PO_SHEET ''Columns'' = '.
C 'LO_COL'.
APPEND LV_SB TO LT_P.
A '      EXPORTING #1 = LV_C.'.
CLEAR LV_SB.
C '    GET PROPERTY OF LO_COL ''ColumnWidth'''.
C ' = LV_W.'.
APPEND LV_SB TO LT_P.
A '    LV_SUMW = LV_SUMW + LV_W.'.
A '    LV_C = LV_C + 1.'.
A '  ENDWHILE.'.
CLEAR LV_SB.
C '* Satuan ColumnWidth = lebar 1 angka; si'.
C 'sakan 10% untuk spasi/margin.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  LV_SUMW = LV_SUMW * ''0.9''.'.
APPEND LV_SB TO LT_P.
A '  IF LV_SUMW < 1 OR LV_LEN <= LV_SUMW.'.
A '    RETURN.'.
A '  ENDIF.'.
A '  LV_LINES = CEIL( LV_LEN / LV_SUMW ).'.
CLEAR LV_SB.
C '  SET PROPERTY OF PO_VAL ''WrapText'' = -1'.
C '.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  SET PROPERTY OF PO_VAL ''VerticalAlignm'.
C 'ent'' = -4160.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  SET PROPERTY OF PO_LBL ''VerticalAlignm'.
C 'ent'' = -4160.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  CALL METHOD OF PO_SHEET ''Rows'' = LO_RO'.
C 'W'.
APPEND LV_SB TO LT_P.
A '    EXPORTING #1 = PV_ROW.'.
CLEAR LV_SB.
C '  GET PROPERTY OF LO_ROW ''RowHeight'' = L'.
C 'V_H.'.
APPEND LV_SB TO LT_P.
A '  IF LV_H < 15.'.
A '    LV_H = 15.'.
A '  ENDIF.'.
A '  LV_H = LV_H * LV_LINES.'.
A '  IF LV_H > 409.'.
A '    LV_H = 409.'.
A '  ENDIF.'.
CLEAR LV_SB.
C '  SET PROPERTY OF LO_ROW ''RowHeight'' = L'.
C 'V_H.'.
APPEND LV_SB TO LT_P.
A 'ENDFORM.                    "BL_HDR_WRAP'.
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
R 'ZQMI_COA_F01' 8195 8195.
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
R 'ZQMI_COA_F02' 862 1405.
R 'ZQMI_COA_ALV' 1 825.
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
A '  PERFORM GET_DATA.'.
A '  LOOP AT IT_DATA.'.
A '    CLEAR LV_S.'.
A '    DO 9 TIMES.'.
A '      CASE SY-INDEX.'.
A '        WHEN 1. ASSIGN IT_DATA-VBELN TO <V>.'.
A '        WHEN 2. ASSIGN IT_DATA-MATNR TO <V>.'.
A '        WHEN 3. ASSIGN IT_DATA-CHK TO <V>.'.
A '        WHEN 4. ASSIGN IT_DATA-NUM TO <V>.'.
A '        WHEN 5. ASSIGN IT_DATA-MIC TO <V>.'.
A '        WHEN 6. ASSIGN IT_DATA-CMICMIT TO <V>.'.
A '        WHEN 7. ASSIGN IT_DATA-INSLOT TO <V>.'.
A '        WHEN 8. ASSIGN IT_DATA-COA_MAT TO <V>.'.
A '        WHEN 9. ASSIGN IT_DATA-POSNR TO <V>.'.
A '      ENDCASE.'.
A '      LV_N = <V>. CONDENSE LV_N.'.
CLEAR LV_SB.
C '      CONCATENATE LV_S LV_N INTO LV_S SE'.
C 'PARATED BY ''|''.'.
APPEND LV_SB TO LT_P.
A '    ENDDO.'.
A '    WRITE: / LV_S.'.
A '  ENDLOOP.'.
A '  LOOP AT GT_ALOG INTO LV_S.'.
CLEAR LV_SB.
C '    WRITE: / ''ALOG'', LV_S(200).'.
APPEND LV_SB TO LT_P.
A '  ENDLOOP.'.
A '  LOOP AT GT_AMIC INTO GS_AMIC.'.
CLEAR LV_SB.
C '    WRITE: / ''AMIC'', GS_AMIC-MATNR, GS_A'.
C 'MIC-AMIC,'.
APPEND LV_SB TO LT_P.
A '      GS_AMIC-BMIC, GS_AMIC-HOW.'.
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
