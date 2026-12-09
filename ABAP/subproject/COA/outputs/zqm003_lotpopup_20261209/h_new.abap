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
R 'ZQMI_COA_F01' 30 81.
CLEAR LV_SB.
C '* 09/12/2026: lot penyusun rata-rata Val'.
C 'ue per DO + material COA + MIC'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '* (popup kolom Insp. Lot ZQM003). Diisi '.
C 'di blok rata-rata GET_DATA.'.
APPEND LV_SB TO LT_P.
A '  TYPES: BEGIN OF TY_AVGLOT,'.
A '           VBELN     TYPE LIPS-VBELN,'.
A '           COA_MAT   TYPE MARA-MATNR,'.
A '           MIC       TYPE QAMV-VERWMERKM,'.
A '           INSLOT    TYPE QALS-PRUEFLOS,'.
A '           MATNR     TYPE LIPS-MATNR,'.
A '           BATCH_MIC TYPE QAMV-VERWMERKM,'.
A '           CHARG     TYPE LIPS-CHARG,'.
A '           NROLL     TYPE I,'.
A '           CMICMIT   TYPE C LENGTH 20,'.
A '           USED      TYPE C LENGTH 1,'.
A '           KEYLOT    TYPE QALS-PRUEFLOS,'.
A '         END OF TY_AVGLOT.'.
A '  DATA: GT_AVGLOT TYPE STANDARD TABLE OF TY_AVGLOT,'.
A '        GS_AVGLOT TYPE TY_AVGLOT.'.
R 'ZQMI_COA_F01' 82 123.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
A '*'.
R 'ZQMI_COA_F01' 240 434.
A '  REFRESH GT_AVGLOT.'.
R 'ZQMI_COA_F01' 435 890.
CLEAR LV_SB.
C '    " 09/12/2026: catat lot penyusun (po'.
C 'pup Insp. Lot ZQM003)'.
APPEND LV_SB TO LT_P.
A '    CLEAR GS_AVGLOT.'.
A '    GS_AVGLOT-VBELN     = IT_DATA_UNIQUE-VBELN.'.
A '    GS_AVGLOT-COA_MAT   = IT_DATA_UNIQUE-COA_MAT.'.
A '    GS_AVGLOT-MIC       = IT_DATA_UNIQUE-MIC.'.
A '    GS_AVGLOT-INSLOT    = IT_DATA_UNIQUE-INSLOT.'.
A '    GS_AVGLOT-MATNR     = IT_DATA_UNIQUE-MATNR.'.
A '    GS_AVGLOT-BATCH_MIC = IT_DATA_UNIQUE-BATCH_MIC.'.
A '    GS_AVGLOT-CHARG     = IT_DATA_UNIQUE-CHARG.'.
A '    GS_AVGLOT-CMICMIT   = IT_DATA_UNIQUE-CMICMIT.'.
R 'ZQMI_COA_F01' 891 903.
CLEAR LV_SB.
C '        GS_AVGLOT-USED = ''X''.'.
APPEND LV_SB TO LT_P.
A '        GS_AVGLOT-KEYLOT = LV_AVG_KEY.'.
R 'ZQMI_COA_F01' 904 912.
A '        GS_AVGLOT-KEYLOT = LV_AVG_KEY.'.
R 'ZQMI_COA_F01' 913 913.
CLEAR LV_SB.
C '          GS_AVGLOT-USED = ''X''.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_F01' 914 947.
CLEAR LV_SB.
C '        GS_AVGLOT-USED = ''X''.'.
APPEND LV_SB TO LT_P.
A '        GS_AVGLOT-KEYLOT = LV_AVG_KEY.'.
R 'ZQMI_COA_F01' 948 949.
A '    APPEND GS_AVGLOT TO GT_AVGLOT.'.
R 'ZQMI_COA_F01' 950 964.
A ' '.
CLEAR LV_SB.
C '  " 09/12/2026: jumlah roll DO per lot p'.
C 'enyusun (IT_DATA masih per roll)'.
APPEND LV_SB TO LT_P.
A '  TYPES: BEGIN OF TY_ALCNT,'.
A '           VBELN   TYPE LIPS-VBELN,'.
A '           COA_MAT TYPE MARA-MATNR,'.
A '           MIC     TYPE QAMV-VERWMERKM,'.
A '           INSLOT  TYPE QALS-PRUEFLOS,'.
A '           CNT     TYPE I,'.
A '         END OF TY_ALCNT.'.
A '  DATA: LT_ALCNT TYPE HASHED TABLE OF TY_ALCNT'.
A '          WITH UNIQUE KEY VBELN COA_MAT MIC INSLOT,'.
A '        LS_ALCNT TYPE TY_ALCNT.'.
A '  FIELD-SYMBOLS <LS_AVGLOT> TYPE TY_AVGLOT.'.
A '  LOOP AT IT_DATA.'.
A '    CLEAR LS_ALCNT.'.
A '    LS_ALCNT-VBELN   = IT_DATA-VBELN.'.
A '    LS_ALCNT-COA_MAT = IT_DATA-COA_MAT.'.
A '    LS_ALCNT-MIC     = IT_DATA-MIC.'.
A '    LS_ALCNT-INSLOT  = IT_DATA-INSLOT.'.
A '    LS_ALCNT-CNT     = 1.'.
A '    COLLECT LS_ALCNT INTO LT_ALCNT.'.
A '  ENDLOOP.'.
A '  LOOP AT GT_AVGLOT ASSIGNING <LS_AVGLOT>.'.
A '    READ TABLE LT_ALCNT INTO LS_ALCNT'.
A '      WITH TABLE KEY VBELN   = <LS_AVGLOT>-VBELN'.
A '                     COA_MAT = <LS_AVGLOT>-COA_MAT'.
A '                     MIC     = <LS_AVGLOT>-MIC'.
A '                     INSLOT  = <LS_AVGLOT>-INSLOT.'.
A '    IF SY-SUBRC = 0.'.
A '      <LS_AVGLOT>-NROLL = LS_ALCNT-CNT.'.
A '    ENDIF.'.
A '  ENDLOOP.'.
R 'ZQMI_COA_F01' 965 2791.
A '*'.
R 'ZQMI_COA_F01' 2793 7918.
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
R 'ZQMI_COA_ALV' 1 24.
CLEAR LV_SB.
C '        COA_MAT LIKE MARA-MATNR,   " Kun'.
C 'ci popup Insp. Lot (hidden)'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_ALV' 25 331.
A '    IT_ALVR-COA_MAT = IT_MIC1-COA_MAT.'.
R 'ZQMI_COA_ALV' 332 523.
CLEAR LV_SB.
C '    WHERE FIELDNAME = ''PRT_LAST'' OR FIEL'.
C 'DNAME = ''INS''.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_ALV' 525 544.
CLEAR LV_SB.
C '*       Klik kolom Insp. Lot -> popup lo'.
C 't penyusun Value MIC'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_ALV' 545 548.
R 'ZQMI_COA_ALV' 550 551.
A '  CASE RS_SELFIELD-FIELDNAME.'.
CLEAR LV_SB.
C '    WHEN ''PRT_LAST''.'.
APPEND LV_SB TO LT_P.
A '      PERFORM RPT_SHOW_PRT_LOG USING IT_ALVR-VBELN.'.
CLEAR LV_SB.
C '    WHEN ''INS''.'.
APPEND LV_SB TO LT_P.
A '      PERFORM RPT_SHOW_LOT USING IT_ALVR.'.
A '  ENDCASE.'.
R 'ZQMI_COA_ALV' 553 553.
R 'ZQMI_COA_ALV' 555 555.
A '*&      Form  RPT_SHOW_LOT'.
R 'ZQMI_COA_ALV' 557 557.
CLEAR LV_SB.
C '*       09/12/2026: popup semua inspecti'.
C 'on lot penyusun Value MIC'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       (DO + material COA + MIC), ikut/'.
C 'tidak ikut rata-rata, beserta'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*       mapping tahap ZMAP_COA (customer'.
C ' dulu, tanpa itu umum)'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '*---------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM RPT_SHOW_LOT USING PS_ALVR TYPE TY_ALVR.'.
A '  TYPES: BEGIN OF TY_LOTP,'.
A '           INSLOT  TYPE QALS-PRUEFLOS,'.
A '           ART     TYPE QALS-ART,'.
A '           LMATNR  TYPE QALS-MATNR,'.
A '           LCHARG  TYPE QALS-CHARG,'.
A '           CHARG   TYPE LIPS-CHARG,'.
A '           NROLL   TYPE I,'.
A '           CMICMIT TYPE C LENGTH 20,'.
A '           USED    TYPE C LENGTH 5,'.
A '           REMARK  TYPE C LENGTH 50,'.
A '           MAPPING TYPE ZMAP_COA-MAPPING,'.
A '           MAPSRC  TYPE C LENGTH 20,'.
A '         END OF TY_LOTP.'.
A '  TYPES: BEGIN OF TY_QL,'.
A '           PRUEFLOS TYPE QALS-PRUEFLOS,'.
A '           ART      TYPE QALS-ART,'.
A '           MATNR    TYPE QALS-MATNR,'.
A '           CHARG    TYPE QALS-CHARG,'.
A '         END OF TY_QL.'.
A '  DATA: LT_OUT   TYPE TABLE OF TY_LOTP,'.
A '        LS_OUT   TYPE TY_LOTP,'.
A '        LS_LOT   TYPE TY_AVGLOT,'.
A '        LT_QL    TYPE TABLE OF TY_QL,'.
A '        LS_QL    TYPE TY_QL,'.
R 'ZQMI_COA_ALV' 573 576.
A '        LV_DO    TYPE C LENGTH 10,'.
A '        LV_KEY   TYPE C LENGTH 12,'.
A '        LV_KUNNR TYPE LIKP-KUNAG,'.
A '        LV_CUSON TYPE C,'.
A '        LV_MAP   TYPE ZMAP_COA-MAPPING.'.
R 'ZQMI_COA_ALV' 578 578.
CLEAR LV_SB.
C '  LOOP AT GT_AVGLOT INTO LS_LOT WHERE VB'.
C 'ELN   = PS_ALVR-VBELN'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                  AND CO'.
C 'A_MAT = PS_ALVR-COA_MAT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                  AND MI'.
C 'C     = PS_ALVR-MIC.'.
APPEND LV_SB TO LT_P.
A '    EXIT.'.
R 'ZQMI_COA_ALV' 592 592.
A '  IF SY-SUBRC <> 0.'.
CLEAR LV_SB.
C '    MESSAGE ''Tidak ada data lot penyusun'.
C ' untuk baris ini.'' TYPE ''S''.'.
APPEND LV_SB TO LT_P.
A '    RETURN.'.
A '  ENDIF.'.
R 'ZQMI_COA_ALV' 593 593.
A '  SELECT SINGLE KUNAG INTO LV_KUNNR FROM LIKP'.
A '    WHERE VBELN = PS_ALVR-VBELN.'.
CLEAR LV_SB.
C '  PERFORM CUS_MAP_ON USING LS_LOT-MATNR '.
C 'LV_KUNNR CHANGING LV_CUSON.'.
APPEND LV_SB TO LT_P.
R 'ZQMI_COA_ALV' 612 612.
CLEAR LV_SB.
C '  LOOP AT GT_AVGLOT INTO LS_LOT WHERE VB'.
C 'ELN   = PS_ALVR-VBELN'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                  AND CO'.
C 'A_MAT = PS_ALVR-COA_MAT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                  AND MI'.
C 'C     = PS_ALVR-MIC'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                  AND IN'.
C 'SLOT IS NOT INITIAL.'.
APPEND LV_SB TO LT_P.
A '    LS_QL-PRUEFLOS = LS_LOT-INSLOT.'.
A '    APPEND LS_QL TO LT_QL.'.
A '  ENDLOOP.'.
A '  IF LT_QL IS NOT INITIAL.'.
CLEAR LV_SB.
C '    SELECT PRUEFLOS ART MATNR CHARG INTO'.
C ' TABLE LT_QL FROM QALS'.
APPEND LV_SB TO LT_P.
A '      FOR ALL ENTRIES IN LT_QL'.
A '      WHERE PRUEFLOS = LT_QL-PRUEFLOS.'.
A '    SORT LT_QL BY PRUEFLOS.'.
A '  ENDIF.'.
R 'ZQMI_COA_ALV' 620 620.
CLEAR LV_SB.
C '  LOOP AT GT_AVGLOT INTO LS_LOT WHERE VB'.
C 'ELN   = PS_ALVR-VBELN'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                  AND CO'.
C 'A_MAT = PS_ALVR-COA_MAT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '                                  AND MI'.
C 'C     = PS_ALVR-MIC.'.
APPEND LV_SB TO LT_P.
A '    CLEAR LS_OUT.'.
A '    LS_OUT-INSLOT  = LS_LOT-INSLOT.'.
A '    LS_OUT-CHARG   = LS_LOT-CHARG.'.
A '    LS_OUT-NROLL   = LS_LOT-NROLL.'.
A '    LS_OUT-CMICMIT = LS_LOT-CMICMIT.'.
CLEAR LV_SB.
C '    READ TABLE LT_QL INTO LS_QL WITH KEY'.
C ' PRUEFLOS = LS_LOT-INSLOT'.
APPEND LV_SB TO LT_P.
A '      BINARY SEARCH.'.
A '    IF SY-SUBRC = 0.'.
A '      LS_OUT-ART    = LS_QL-ART.'.
A '      LS_OUT-LMATNR = LS_QL-MATNR.'.
A '      LS_OUT-LCHARG = LS_QL-CHARG.'.
A '    ENDIF.'.
CLEAR LV_SB.
C '    IF LS_LOT-USED = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      LS_OUT-USED = ''Ya''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IF LS_LOT-KEYLOT IS NOT INITIAL AN'.
C 'D LS_LOT-KEYLOT <> LS_LOT-INSLOT.'.
APPEND LV_SB TO LT_P.
A '        LV_KEY = LS_LOT-KEYLOT.'.
CLEAR LV_SB.
C '        SHIFT LV_KEY LEFT DELETING LEADI'.
C 'NG ''0''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        CONCATENATE ''Wakil grup JR, lot'''.
C ' LV_KEY INTO LS_OUT-REMARK'.
APPEND LV_SB TO LT_P.
A '          SEPARATED BY SPACE.'.
A '      ENDIF.'.
A '    ELSE.'.
CLEAR LV_SB.
C '      LS_OUT-USED = ''Tidak''.'.
APPEND LV_SB TO LT_P.
A '      IF LS_LOT-INSLOT IS INITIAL.'.
CLEAR LV_SB.
C '        LS_OUT-REMARK = ''MIC tidak ada d'.
C 'i lot tahap mapping''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      ELSEIF LS_LOT-CMICMIT = ''0''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        LS_OUT-REMARK = ''Belum ada hasil'.
C '''.'.
APPEND LV_SB TO LT_P.
A '      ELSE.'.
A '        LV_KEY = LS_LOT-KEYLOT.'.
CLEAR LV_SB.
C '        SHIFT LV_KEY LEFT DELETING LEADI'.
C 'NG ''0''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '        CONCATENATE ''Satu grup JR, sudah'.
C ' diwakili lot'' LV_KEY'.
APPEND LV_SB TO LT_P.
A '          INTO LS_OUT-REMARK SEPARATED BY SPACE.'.
A '      ENDIF.'.
A '    ENDIF.'.
A '    CLEAR LV_MAP.'.
A '    IF LV_KUNNR IS NOT INITIAL.'.
A '      SELECT SINGLE MAPPING INTO LV_MAP FROM ZMAP_COA'.
A '        WHERE MATNR    = LS_LOT-MATNR'.
A '          AND MIC      = LS_LOT-BATCH_MIC'.
A '          AND KUNNR    = LV_KUNNR'.
CLEAR LV_SB.
C '          AND DELETION NE ''X''.'.
APPEND LV_SB TO LT_P.
A '      IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '        LS_OUT-MAPSRC = ''Customer''.'.
APPEND LV_SB TO LT_P.
A '      ENDIF.'.
A '    ENDIF.'.
CLEAR LV_SB.
C '    IF LS_OUT-MAPSRC IS INITIAL AND LV_C'.
C 'USON IS INITIAL.'.
APPEND LV_SB TO LT_P.
A '      SELECT SINGLE MAPPING INTO LV_MAP FROM ZMAP_COA'.
A '        WHERE MATNR    = LS_LOT-MATNR'.
A '          AND MIC      = LS_LOT-BATCH_MIC'.
CLEAR LV_SB.
C '          AND KUNNR    = '' '''.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '          AND DELETION NE ''X''.'.
APPEND LV_SB TO LT_P.
A '      IF SY-SUBRC = 0.'.
CLEAR LV_SB.
C '        LS_OUT-MAPSRC = ''Umum''.'.
APPEND LV_SB TO LT_P.
A '      ENDIF.'.
A '    ENDIF.'.
A '    LS_OUT-MAPPING = LV_MAP.'.
A '    APPEND LS_OUT TO LT_OUT.'.
A '  ENDLOOP.'.
A '  SORT LT_OUT BY USED DESCENDING INSLOT ASCENDING.'.
A ' '.
A '  DEFINE ADD_LFCAT.'.
A '    CLEAR LS_FCAT.'.
A '    LS_FCAT-FIELDNAME = &1.'.
A '    LS_FCAT-SELTEXT_S = &2.'.
A '    LS_FCAT-SELTEXT_M = &2.'.
A '    LS_FCAT-SELTEXT_L = &2.'.
CLEAR LV_SB.
C '    LS_FCAT-DDICTXT   = ''L''.'.
APPEND LV_SB TO LT_P.
A '    APPEND LS_FCAT TO LT_FCAT.'.
A '  END-OF-DEFINITION.'.
CLEAR LV_SB.
C '  ADD_LFCAT ''INSLOT''  ''Insp. Lot''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''ART''     ''Insp. Type''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''LMATNR''  ''Material Lot''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''LCHARG''  ''Batch Lot''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''CHARG''   ''Batch DO''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''NROLL''   ''Jumlah Roll DO''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''CMICMIT'' ''Value''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''USED''    ''Ikut Rata-rata''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''REMARK''  ''Keterangan''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''MAPPING'' ''Mapping for Get I'.
C 'nsp.''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_LFCAT ''MAPSRC''  ''Sumber Mapping''.'.
APPEND LV_SB TO LT_P.
A ' '.
A '  LV_DO = PS_ALVR-VBELN.'.
CLEAR LV_SB.
C '  SHIFT LV_DO LEFT DELETING LEADING ''0''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  CONCATENATE ''Lot Value DO'' LV_DO ''-'' P'.
C 'S_ALVR-MIC ''='' PS_ALVR-CMICMIT'.
APPEND LV_SB TO LT_P.
A '    INTO LV_TITLE SEPARATED BY SPACE.'.
A '  CLEAR LS_LAY.'.
CLEAR LV_SB.
C '  LS_LAY-ZEBRA             = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  LS_LAY-COLWIDTH_OPTIMIZE = ''X''.'.
APPEND LV_SB TO LT_P.
A ' '.
R 'ZQMI_COA_ALV' 621 625.
A '      I_SCREEN_START_COLUMN = 5'.
R 'ZQMI_COA_ALV' 627 627.
A '      I_SCREEN_END_COLUMN   = 160'.
R 'ZQMI_COA_ALV' 629 634.
A 'ENDFORM.                    "RPT_SHOW_LOT'.
A ' '.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A '*&      Form  RPT_SHOW_PRT_LOG'.
CLEAR LV_SB.
C '*&--------------------------------------'.
C '-------------------------------*'.
APPEND LV_SB TO LT_P.
A 'FORM RPT_SHOW_PRT_LOG USING PV_VBELN TYPE LIPS-VBELN.'.
A '  TYPES: BEGIN OF TY_PLOG,'.
A '           PRT_SEQ  TYPE ZLOG_PRT_COA-PRT_SEQ,'.
A '           PERNR    TYPE ZLOG_PRT_COA-PERNR,'.
A '           ENAME    TYPE PA0001-ENAME,'.
A '           USNAM    TYPE ZLOG_PRT_COA-USNAM,'.
A '           TERMINAL TYPE ZLOG_PRT_COA-TERMINAL,'.
A '           CPUDT    TYPE ZLOG_PRT_COA-CPUDT,'.
A '           CPUTM    TYPE ZLOG_PRT_COA-CPUTM,'.
A '         END OF TY_PLOG.'.
A '  DATA: LT_LOG   TYPE TT_PRT_LOG,'.
A '        LS_LOG   TYPE ZLOG_PRT_COA,'.
A '        LT_PA    TYPE TT_PRT_PA,'.
A '        LT_OUT   TYPE TABLE OF TY_PLOG,'.
A '        LS_OUT   TYPE TY_PLOG,'.
A '        LT_FCAT  TYPE SLIS_T_FIELDCAT_ALV,'.
A '        LS_FCAT  TYPE SLIS_FIELDCAT_ALV,'.
A '        LS_LAY   TYPE SLIS_LAYOUT_ALV,'.
A '        LV_TITLE TYPE LVC_TITLE,'.
A '        LV_DO    TYPE C LENGTH 10.'.
A ' '.
A '  SELECT * INTO TABLE LT_LOG FROM ZLOG_PRT_COA'.
A '    WHERE VBELN = PV_VBELN.'.
A '  IF LT_LOG IS INITIAL.'.
CLEAR LV_SB.
C '    MESSAGE ''Belum ada log cetak COA unt'.
C 'uk DO ini.'' TYPE ''S''.'.
APPEND LV_SB TO LT_P.
A '    RETURN.'.
A '  ENDIF.'.
A '  SORT LT_LOG BY PRT_SEQ DESCENDING.'.
A '  PERFORM RPT_PRT_READ_PA USING LT_LOG CHANGING LT_PA.'.
A '  LOOP AT LT_LOG INTO LS_LOG.'.
A '    MOVE-CORRESPONDING LS_LOG TO LS_OUT.'.
CLEAR LV_SB.
C '    PERFORM RPT_PRT_ENAME USING LT_PA LS'.
C '_LOG-PERNR LS_LOG-CPUDT'.
APPEND LV_SB TO LT_P.
A '                          CHANGING LS_OUT-ENAME.'.
A '    APPEND LS_OUT TO LT_OUT.'.
A '  ENDLOOP.'.
A ' '.
A '  DEFINE ADD_FCAT.'.
A '    CLEAR LS_FCAT.'.
A '    LS_FCAT-FIELDNAME     = &1.'.
A '    LS_FCAT-REF_TABNAME   = &2.'.
A '    LS_FCAT-REF_FIELDNAME = &1.'.
A '    LS_FCAT-SELTEXT_S     = &3.'.
A '    LS_FCAT-SELTEXT_M     = &3.'.
A '    LS_FCAT-SELTEXT_L     = &3.'.
CLEAR LV_SB.
C '    LS_FCAT-DDICTXT       = ''M''.'.
APPEND LV_SB TO LT_P.
A '    APPEND LS_FCAT TO LT_FCAT.'.
A '  END-OF-DEFINITION.'.
CLEAR LV_SB.
C '  ADD_FCAT ''PRT_SEQ''  ''ZLOG_PRT_COA'' ''Pr'.
C 'int Seq''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_FCAT ''PERNR''    ''ZLOG_PRT_COA'' ''NI'.
C 'K''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_FCAT ''ENAME''    ''PA0001''       ''Na'.
C 'ma''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_FCAT ''USNAM''    ''ZLOG_PRT_COA'' ''Us'.
C 'er''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_FCAT ''TERMINAL'' ''ZLOG_PRT_COA'' ''Te'.
C 'rminal''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_FCAT ''CPUDT''    ''ZLOG_PRT_COA'' ''Ta'.
C 'nggal''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  ADD_FCAT ''CPUTM''    ''ZLOG_PRT_COA'' ''Ja'.
C 'm''.'.
APPEND LV_SB TO LT_P.
A ' '.
A '  LV_DO = PV_VBELN.'.
CLEAR LV_SB.
C '  SHIFT LV_DO LEFT DELETING LEADING ''0''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  CONCATENATE ''Log Print COA - DO'' LV_DO'.
C ' INTO LV_TITLE'.
APPEND LV_SB TO LT_P.
A '    SEPARATED BY SPACE.'.
A '  CLEAR LS_LAY.'.
CLEAR LV_SB.
C '  LS_LAY-ZEBRA             = ''X''.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '  LS_LAY-COLWIDTH_OPTIMIZE = ''X''.'.
APPEND LV_SB TO LT_P.
A ' '.
CLEAR LV_SB.
C '  CALL FUNCTION ''REUSE_ALV_GRID_DISPLAY'''.
APPEND LV_SB TO LT_P.
A '    EXPORTING'.
A '      I_GRID_TITLE          = LV_TITLE'.
A '      IS_LAYOUT             = LS_LAY'.
A '      IT_FIELDCAT           = LT_FCAT'.
A '      I_SCREEN_START_COLUMN = 10'.
A '      I_SCREEN_START_LINE   = 5'.
A '      I_SCREEN_END_COLUMN   = 130'.
A '      I_SCREEN_END_LINE     = 20'.
A '    TABLES'.
A '      T_OUTTAB              = LT_OUT'.
A '    EXCEPTIONS'.
A '      PROGRAM_ERROR         = 1'.
A '      OTHERS                = 2.'.
R 'ZQMI_COA_ALV' 635 635.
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
A '  DATA: LV_N TYPE C LENGTH 30, LV_R TYPE C LENGTH 6.'.
A '  PERFORM GET_DATA.'.
A '  LOOP AT IT_DATA.'.
CLEAR LV_SB.
C '    WRITE IT_DATA-MICMIT TO LV_N EXPONEN'.
C 'T 0 DECIMALS 6 LEFT-JUSTIFIED.'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '    CONCATENATE ''#M'' IT_DATA-COA_MAT IT_'.
C 'DATA-MIC IT_DATA-INSLOT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IT_DATA-CMICMIT LV_N INTO LV_S SEP'.
C 'ARATED BY ''|''.'.
APPEND LV_SB TO LT_P.
A '    WRITE: / LV_S.'.
A '  ENDLOOP.'.
A '  LOOP AT GT_AVGLOT INTO GS_AVGLOT.'.
A '    LV_R = GS_AVGLOT-NROLL.'.
CLEAR LV_SB.
C '    CONCATENATE ''#A'' GS_AVGLOT-COA_MAT G'.
C 'S_AVGLOT-MIC GS_AVGLOT-INSLOT'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      GS_AVGLOT-CMICMIT GS_AVGLOT-USED G'.
C 'S_AVGLOT-KEYLOT LV_R'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      GS_AVGLOT-MATNR GS_AVGLOT-BATCH_MI'.
C 'C GS_AVGLOT-CHARG'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      INTO LV_S SEPARATED BY ''|''.'.
APPEND LV_SB TO LT_P.
A '    WRITE: / LV_S.'.
A '  ENDLOOP.'.
A '  PERFORM RPT_FILTER.'.
A '  PERFORM RPT_BUILD.'.
A '  LOOP AT IT_ALVR.'.
CLEAR LV_SB.
C '    CONCATENATE ''#R'' IT_ALVR-POSNR IT_AL'.
C 'VR-CHARG IT_ALVR-MIC'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      IT_ALVR-INS IT_ALVR-CMICMIT IT_ALV'.
C 'R-NEW_VALUE INTO LV_S'.
APPEND LV_SB TO LT_P.
CLEAR LV_SB.
C '      SEPARATED BY ''|''.'.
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
