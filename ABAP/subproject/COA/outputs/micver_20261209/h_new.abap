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
R 'ZQMI_COA_TOP' 370 586.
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
R 'ZQMI_COA_F01' 240 1108.
CLEAR LV_SB.
C '  " 09/12/2026: versi MIC jalur cadangan'.
C ' dari inspection plan (PLMK)'.
APPEND LV_SB TO LT_P.
A '  DATA : LS_PLMIC  TYPE PLMK,'.
A '         LV_PLFND  TYPE C LENGTH 1.'.
R 'ZQMI_COA_F01' 1109 1371.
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
R 'ZQMI_COA_F01' 1372 1373.
CLEAR LV_SB.
C '      ELSEIF LV_PLFND = ''X'' AND LS_PLMIC'.
C '-KURZTEXT IS NOT INITIAL.'.
APPEND LV_SB TO LT_P.
A '        IT_MIC-MICDES = LS_PLMIC-KURZTEXT.'.
R 'ZQMI_COA_F01' 1374 1381.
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
R 'ZQMI_COA_F01' 1383 1385.
CLEAR LV_SB.
C '        IF LV_PLFND = ''X''.'.
APPEND LV_SB TO LT_P.
A '          LV_MIN = LS_PLMIC-TOLERANZUN.'.
A '          LV_MAX = LS_PLMIC-TOLERANZOB.'.
A '        ELSE.'.
R 'ZQMI_COA_F01' 1392 1394.
A '            WHERE MKMNR = IT_ZMAP-MIC'.
A '              AND WERKS = IT_DATA-WERKS.'.
A '          IF SY-SUBRC <> 0.'.
A '            SELECT SINGLE TOLERANZUN TOLERANZOB'.
A '              INTO (LV_MIN, LV_MAX)'.
A '              FROM QPMK'.
A '              WHERE MKMNR = IT_ZMAP-MIC.'.
A '          ENDIF.'.
R 'ZQMI_COA_F01' 1396 2765.
A '*'.
R 'ZQMI_COA_F01' 2767 7637.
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
R 'ZQMI_COA_F01' 7638 7755.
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
R 'ZQMI_COA_F02' 862 1416.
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
