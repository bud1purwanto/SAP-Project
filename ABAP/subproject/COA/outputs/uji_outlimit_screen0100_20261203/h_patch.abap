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
R 'ZQMI_COA_TOP' 1 50.
CLEAR LV_SB.
C '        " Urutan tampil: item DO terkeci'.
C 'l per material COA'.
APPEND LV_SB TO LT_P.
A '        ITEM_SORT LIKE LIPS-UECHA,'.
R 'ZQMI_COA_TOP' 51 192.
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
A '*'.
R 'ZQMI_COA_F01' 199 544.
CLEAR LV_SB.
C '    " Fix 03/12/2026: index roll disimpa'.
C 'n; GET_BAR_AVG me-LOOP IT_LOT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    " sehingga header (COA_MAT/MATNR/WER'.
C 'KS dst) harus dipulihkan.'.
APPEND LV_SB TO LT_P.
A '    DATA LV_LOT_IX TYPE SY-TABIX.'.
A '    LV_LOT_IX = SY-TABIX.'.
R 'ZQMI_COA_F01' 545 639.
A '              READ TABLE IT_LOT INDEX LV_LOT_IX.'.
R 'ZQMI_COA_F01' 640 1008.
CLEAR LV_SB.
C '  " Urut per item DO (item terkecil per '.
C 'material COA), lalu material'.
APPEND LV_SB TO LT_P.
A '  PERFORM SET_ITEM_SORT.'.
CLEAR LV_SB.
C '  SORT IT_DATA BY VBELN ITEM_SORT COA_MA'.
C 'T CHK DESCENDING NUMMIC NUM'.
APPEND LV_SB TO LT_P.
A '                  ASCENDING MIC ASCENDING.'.
R 'ZQMI_COA_F01' 1010 2079.
CLEAR LV_SB.
C '  SORT IT_DATA BY VBELN ITEM_SORT COA_MA'.
C 'T CHK DESCENDING NUMMIC NUM'.
APPEND LV_SB TO LT_P.
A '                  ASCENDING MIC ASCENDING.'.
R 'ZQMI_COA_F01' 2081 2602.
A '*'.
R 'ZQMI_COA_F01' 2604 7019.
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
A '    MODIFY IT_DATA.'.
A '  ENDLOOP.'.
A 'ENDFORM.                    " SET_ITEM_SORT'.
A ' '.
R 'ZQMI_COA_F02' 1 8.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F02' 14 18.
A 'FORM ZZ_UC0100.'.
R 'ZQMI_COA_F02' 20 42.
A '      EXIT.'.
R 'ZQMI_COA_F02' 44 335.
CLEAR LV_SB.
C '            " 03/12/2026 (QA manager): v'.
C 'alidasi sama dgn Print screen'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '            " 0200, data tidak valid tid'.
C 'ak boleh masuk screen 0200.'.
APPEND LV_SB TO LT_P.
A '            DATA: LV_EXEC_EMPTY TYPE C,'.
A '                  LV_EXEC_RANGE TYPE C.'.
A '            PERFORM CHECK_DETAIL_PRINT'.
A '              CHANGING LV_EXEC_EMPTY LV_EXEC_RANGE.'.
CLEAR LV_SB.
C '            IF LV_EXEC_EMPTY = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '              MESSAGE ''Ada hasil MIC yan'.
C 'g belum di-record, COA tidak bisa diceta'.
C 'k. Silakan hubungi Tim QA.'' TYPE ''I'' DIS'.
C 'PLAY LIKE ''E''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '            ELSEIF LV_EXEC_RANGE = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '              MESSAGE ''Ada value MIC di '.
C 'luar Lower/Upper Limit. Ubah value & Sav'.
C 'e sebelum Print, atau hubungi Tim QA.'' T'.
C 'YPE ''I'' DISPLAY LIKE ''E''.'.
APPEND LV_SB TO LT_P.
A '            ELSE.'.
A '            PERFORM ZZ_AFTER_EXEC.'.
A '            ENDIF.'.
R 'ZQMI_COA_F02' 337 343.
A 'ENDFORM.'.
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
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  CHECK_DETAIL_PRINT'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       Validasi cetak COA atas IT_DETAI'.
C 'L (baris dicentang):'.
APPEND LV_SB TO LT_P.
A '*       P_EMPTY = ada hasil MIC belum di-record,'.
A '*       P_RANGE = ada value di luar Lower/Upper Limit.'.
CLEAR LV_SB.
C '*       Dipakai tombol Print screen 0100'.
C ' (EXEC) dan screen 0200 (PRNT).'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM CHECK_DETAIL_PRINT CHANGING P_EMPTY TYPE C'.
A '                                 P_RANGE TYPE C.'.
A '  DATA: LV_CHK_STR TYPE C LENGTH 17.'.
A '  DATA: LV_CHK_VAL TYPE QAMR-MITTELWERT.'.
A '  CLEAR: P_EMPTY, P_RANGE.'.
A '  LOOP AT IT_DETAIL.'.
A '    PERFORM SET_COA_RANGE_FLAG'.
A '      USING IT_DETAIL-TYPE IT_DETAIL-MICMIN'.
A '            IT_DETAIL-MICMAX IT_DETAIL-RAW_MICMIN'.
A '            IT_DETAIL-RAW_MICMAX IT_DETAIL-CMICMIT'.
A '      CHANGING IT_DETAIL-RANGE_FLAG.'.
A '    MODIFY IT_DETAIL TRANSPORTING RANGE_FLAG.'.
A '  ENDLOOP.'.
CLEAR LV_SB.
C '  " Fix 19/11/2026: baris yang tidak dic'.
C 'entang (tidak dicetak) tidak ikut dicek'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  LOOP AT IT_DETAIL WHERE CHK EQ ''X'' AND'.
C ' ( CMICMIT EQ ''-'' OR CMICMIT IS INITIAL '.
C 'OR CMICMIT EQ ''00000000'''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                          OR CMICMIT EQ '.
C '''0'' OR CMICMIT EQ ''0.00'' OR CMICMIT EQ '''.
C '0.000'' ).'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    P_EMPTY = ''X''.'.
APPEND LV_SB TO LT_P.
A '    EXIT.'.
A '  ENDLOOP.'.
A ' '.
A '  IF P_EMPTY IS INITIAL.'.
CLEAR LV_SB.
C '    LOOP AT IT_DETAIL WHERE CHK EQ ''X'' A'.
C 'ND TYPE EQ ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IF IT_DETAIL-MICMIN IS INITIAL AND'.
C ' IT_DETAIL-MICMAX IS INITIAL.'.
APPEND LV_SB TO LT_P.
A '        CONTINUE.'.
A '      ENDIF.'.
A '      CLEAR: LV_CHK_STR, LV_CHK_VAL.'.
A '      LV_CHK_STR = IT_DETAIL-CMICMIT.'.
CLEAR LV_SB.
C '      REPLACE ALL OCCURRENCES OF '','' IN '.
C 'LV_CHK_STR WITH ''.''.'.
APPEND LV_SB TO LT_P.
A '      CONDENSE LV_CHK_STR NO-GAPS.'.
A '      TRY.'.
A '          LV_CHK_VAL = LV_CHK_STR.'.
A '        CATCH CX_ROOT.'.
A '          CONTINUE.'.
A '      ENDTRY.'.
CLEAR LV_SB.
C '      IF ( IT_DETAIL-MICMIN IS NOT INITI'.
C 'AL AND LV_CHK_VAL < IT_DETAIL-RAW_MICMIN'.
C ' ) OR'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '         ( IT_DETAIL-MICMAX IS NOT INITI'.
C 'AL AND LV_CHK_VAL > IT_DETAIL-RAW_MICMAX'.
C ' ).'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        P_RANGE = ''X''.'.
APPEND LV_SB TO LT_P.
A '        EXIT.'.
A '      ENDIF.'.
A '    ENDLOOP.'.
A '  ENDIF.'.
A 'ENDFORM.                    " CHECK_DETAIL_PRINT'.
A ' '.
R 'ZQMI_COA_ALV' 1 626.
A 'FORM ZZ_MT_RUN USING PV TYPE LIPS-VBELN.'.
A '  DATA: LV_MAT TYPE MARA-MATNR.'.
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
C '* Print hanya material COA pertama yang '.
C 'tercentang (hindari Tipe film)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  READ TABLE IT_DATA WITH KEY CHK = ''X''.'.
APPEND LV_SB TO LT_P.
A '  LV_MAT = IT_DATA-COA_MAT.'.
CLEAR LV_SB.
C '  LOOP AT IT_DATA WHERE CHK = ''X'' AND CO'.
C 'A_MAT <> LV_MAT.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    IT_DATA-CHK = ''''. MODIFY IT_DATA.'.
APPEND LV_SB TO LT_P.
A '  ENDLOOP.'.
CLEAR LV_SB.
C '  WRITE: / ''#EXEC'', LV_MAT.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  SY-UCOMM = ''EXEC''.'.
APPEND LV_SB TO LT_P.
A '  PERFORM ZZ_UC0100.'.
CLEAR LV_SB.
C '  WRITE: / ''#END''.'.
APPEND LV_SB TO LT_P.
A 'ENDFORM.'.
A 'FORM ZZ_AFTER_EXEC.'.
A '  DATA LV_S TYPE STRING.'.
CLEAR LV_SB.
C '  WRITE: / ''#MASUK0200''.'.
APPEND LV_SB TO LT_P.
A '  LOOP AT IT_DETAIL.'.
CLEAR LV_SB.
C '    CONCATENATE ''#D'' IT_DETAIL-MIC IT_DE'.
C 'TAIL-CHK IT_DETAIL-TYPE'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IT_DETAIL-CMICMIT IT_DETAIL-MICMIN'.
C ' IT_DETAIL-MICMAX'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IT_DETAIL-RANGE_FLAG INTO LV_S SEP'.
C 'ARATED BY ''|''.'.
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
