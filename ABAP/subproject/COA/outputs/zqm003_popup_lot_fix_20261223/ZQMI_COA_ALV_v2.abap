*&--- ZQMI_COA_ALV: mode report ALV (ZQM003) ---
*&--- Value per DO-item dari IT_MIC1 ---
TYPE-POOLS SLIS.
TYPES: BEGIN OF TY_ALVR,
        VBELN LIKE LIPS-VBELN,
        KUNNR TYPE KNA1-KUNNR,
        NAME1 TYPE KNA1-NAME1,
        POSNR LIKE LIPS-POSNR,
        CHARG LIKE LIPS-CHARG,
        NOMSR(20),
        ZZTYPE(10),
        MATNR LIKE LIPS-MATNR,
        WERKS LIKE LIPS-WERKS,
        MIC LIKE QPMK-MKMNR,
        MICDES LIKE QPMT-KURZTEXT,
        UOM TYPE C LENGTH 30,
        METHOD(40),
        MICMIN TYPE C LENGTH 17,
        MICMAX TYPE C LENGTH 17,
        INS LIKE QALS-PRUEFLOS,
        CMICMIT(20),
        NEW_VALUE TYPE C LENGTH 25,
        NUM(5),                    " Urutan SEQ_NO ZMAP_COA (hidden)
        PRT_LAST TYPE C LENGTH 80, " Pencetak terakhir (ZLOG_PRT_COA)
        OUT_ICON TYPE C LENGTH 60,
        REMARKS TYPE C LENGTH 200,
        COA_MAT LIKE MARA-MATNR,   " Kunci popup Insp. Lot (hidden)
        ZLOT LIKE QALS-PRUEFLOS,   " Kunci lot ZLOG_COA (hidden)
        LOG_CNT TYPE I,            " Jumlah riwayat ZLOG_COA (hidden)
        CELLTAB TYPE LVC_T_STYL,   " Style hotspot per sel (hidden)
      END OF TY_ALVR.

DATA: IT_ALVR TYPE STANDARD TABLE OF TY_ALVR WITH HEADER LINE,
      GT_RPT_NOMAP TYPE STANDARD TABLE OF TY_ALVR.

* Log cetak COA: nama NIK dibaca dari PA0001 sesuai tanggal cetak
TYPES: TT_PRT_LOG TYPE STANDARD TABLE OF ZLOG_PRT_COA.
TYPES: BEGIN OF TY_PRT_PA,
         PERNR TYPE PA0001-PERNR,
         BEGDA TYPE PA0001-BEGDA,
         ENDDA TYPE PA0001-ENDDA,
         ENAME TYPE PA0001-ENAME,
       END OF TY_PRT_PA.
TYPES: TT_PRT_PA TYPE STANDARD TABLE OF TY_PRT_PA.
DATA: IT_FCATR TYPE LVC_T_FCAT.
DATA: WA_FCATR TYPE LVC_S_FCAT.
DATA: WA_LAYR TYPE LVC_S_LAYO.

*&---------------------------------------------------------------------*
*&      Form  RPT_PRESELECT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM RPT_PRESELECT.
  DATA: LT_VB TYPE TABLE OF LIPS-VBELN WITH HEADER LINE.
  PERFORM SET_INDICATOR USING 1 1 1 8 'Preselecting Delivery Data...'.
  IF P_VBELN[] IS INITIAL AND S_ERDAT[] IS INITIAL
     AND P_WERKS[] IS INITIAL AND P_CHARG[] IS INITIAL
     AND P_MATNR[] IS INITIAL AND P_ATWRT[] IS INITIAL.
    MESSAGE 'Isi minimal 1 filter.' TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.     " Kembali ke selection screen
  ENDIF.
  IF P_VBELN[] IS NOT INITIAL.
    IF S_ERDAT[] IS INITIAL.
      RETURN.
    ENDIF.
    " 21/12/2026: Nomor ODO + Delivery Date diisi -> keduanya dipakai
    " (AND). Akses LIKP lewat primary key VBELN, tanpa batas 1 bulan.
    SELECT VBELN INTO TABLE LT_VB
      FROM LIKP
      WHERE VBELN IN P_VBELN
        AND ERDAT IN S_ERDAT.
    REFRESH P_VBELN.
  ELSEIF S_ERDAT[] IS INITIAL AND P_WERKS[] IS INITIAL.
    RETURN.
  ELSEIF S_ERDAT[] IS NOT INITIAL AND P_WERKS[] IS NOT INITIAL.
    SELECT DISTINCT A~VBELN INTO TABLE LT_VB
      FROM LIPS AS A INNER JOIN LIKP AS B
        ON A~VBELN = B~VBELN
      WHERE B~ERDAT IN S_ERDAT
        AND A~WERKS IN P_WERKS.
  ELSEIF S_ERDAT[] IS NOT INITIAL.
    SELECT VBELN INTO TABLE LT_VB
      FROM LIKP WHERE ERDAT IN S_ERDAT.
  ELSE.
    SELECT DISTINCT VBELN INTO TABLE LT_VB
      FROM LIPS WHERE WERKS IN P_WERKS.
  ENDIF.
  SORT LT_VB.
  DELETE ADJACENT DUPLICATES FROM LT_VB.
  LOOP AT LT_VB.
    CLEAR P_VBELN.
    P_VBELN-SIGN = 'I'.
    P_VBELN-OPTION = 'EQ'.
    P_VBELN-LOW = LT_VB.
    APPEND P_VBELN.
  ENDLOOP.
  IF P_VBELN[] IS INITIAL.
    MESSAGE 'Tidak ada delivery utk filter.' TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.     " Kembali ke selection screen
  ENDIF.
ENDFORM.                    "RPT_PRESELECT

*&---------------------------------------------------------------------*
*&      Form  RPT_CHECK_DATE_RANGE
*&---------------------------------------------------------------------*
*       17/12/2026: ZQM003 tanpa Nomor ODO -> Delivery Date wajib,
*       1 tanggal atau 1 rentang, maksimal 1 bulan kalender.
*       Bila Nomor ODO diisi, rentang tanggal bebas.
*----------------------------------------------------------------------*
FORM RPT_CHECK_DATE_RANGE CHANGING P_OK TYPE C.
  DATA: LV_LINES TYPE I,
        LV_MONTHS TYPE I,
        LS_DT    LIKE LINE OF S_ERDAT.

  CLEAR P_OK.
  IF P_VBELN[] IS NOT INITIAL.
    P_OK = 'X'.
    RETURN.
  ENDIF.
  IF S_ERDAT[] IS INITIAL.
    MESSAGE 'Isi Nomor ODO atau Delivery Date!' TYPE 'S'
      DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.
  DESCRIBE TABLE S_ERDAT LINES LV_LINES.
  READ TABLE S_ERDAT INTO LS_DT INDEX 1.
  IF LV_LINES > 1 OR LS_DT-SIGN <> 'I'
     OR ( LS_DT-OPTION <> 'EQ' AND LS_DT-OPTION <> 'BT' ).
    MESSAGE 'Isi 1 tanggal atau 1 rentang, maksimal 1 bulan.'
      TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.
  IF LS_DT-LOW IS INITIAL OR
     ( LS_DT-OPTION = 'BT' AND LS_DT-HIGH < LS_DT-LOW ).
    MESSAGE 'Isi Delivery Date dari dan sampai dengan benar.'
      TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.
  IF LS_DT-OPTION = 'BT'.
    LV_MONTHS = ( LS_DT-HIGH(4) - LS_DT-LOW(4) ) * 12
                + LS_DT-HIGH+4(2) - LS_DT-LOW+4(2).
    " Batas inklusif: sehari sebelum tanggal sama di bulan berikut.
    IF LV_MONTHS > 1 OR
       ( LV_MONTHS = 1 AND LS_DT-HIGH+6(2) >= LS_DT-LOW+6(2) ).
      MESSAGE 'Tanpa Nomor ODO, Delivery Date maksimal 1 bulan.'
        TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
  ENDIF.
  P_OK = 'X'.
ENDFORM.                    "RPT_CHECK_DATE_RANGE

*&---------------------------------------------------------------------*
*&      Form  RPT_FILTER
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM RPT_FILTER.
  IF P_WERKS[] IS NOT INITIAL.
    DELETE IT_MIC1 WHERE NOT ( WERKS IN P_WERKS ).
    DELETE GT_RPT_NOMAP WHERE NOT ( WERKS IN P_WERKS ).
  ENDIF.
ENDFORM.                    "RPT_FILTER

*&---------------------------------------------------------------------*
*&      Form  RPT_BUILD
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM RPT_RESET_NOMAP.
  REFRESH GT_RPT_NOMAP.
ENDFORM.

FORM RPT_ADD_NOMAP USING PV_MSG TYPE CLIKE.
  DATA LS_ROW TYPE TY_ALVR.
  LS_ROW-VBELN = IT_DATA-VBELN.
  LS_ROW-POSNR = IT_DATA-POSNR.
  LS_ROW-CHARG = IT_DATA-CHARG.
  LS_ROW-NOMSR = IT_DATA-NOMSR.
  LS_ROW-ZZTYPE = IT_DATA-ZZTYPE.
  LS_ROW-MATNR = IT_DATA-MATNR.
  LS_ROW-WERKS = IT_DATA-WERKS.
  LS_ROW-OUT_ICON = ICON_MESSAGE_WARNING.
  LS_ROW-REMARKS = PV_MSG.
  APPEND LS_ROW TO GT_RPT_NOMAP.
ENDFORM.

FORM RPT_BUILD.
  DATA: LV_DEC TYPE I,
        LV_UOM TYPE C LENGTH 30.
  DATA: BEGIN OF LT_METHOD OCCURS 0,
          MATNR LIKE ZMAP_COA-MATNR,
          MIC LIKE ZMAP_COA-MIC,
          METHOD LIKE ZMAP_COA-METHOD,
        END OF LT_METHOD.
  DATA: BEGIN OF LT_RESULT OCCURS 0,
          INSLOT LIKE QALS-PRUEFLOS,
          MERKNR LIKE QAMV-MERKNR,
          MITTELWERT LIKE QAMR-MITTELWERT,
          ANZWERTG LIKE QAMR-ANZWERTG,
        END OF LT_RESULT.
  DATA: BEGIN OF LT_FINAL OCCURS 0,
          VBELN LIKE LIPS-VBELN,
          MATNR LIKE LIPS-MATNR,
          WERKS LIKE LIPS-WERKS,
          MIC LIKE QAMV-VERWMERKM,
          CMICMIT TYPE C LENGTH 17,
          INSLOT LIKE QALS-PRUEFLOS,  " lot wakil ZQM002 (kunci ZLOG_COA)
          MICMIN TYPE C LENGTH 17,    " 17/12/2026: limit final ZQM002
          MICMAX TYPE C LENGTH 17,
          METHOD TYPE C LENGTH 43,
          LOT_ST LIKE IT_DATA-LOT_ST,
          LOT_MAP LIKE IT_DATA-LOT_MAP,
          MANUAL LIKE IT_DATA-MANUAL,
          RANGE_FLAG LIKE IT_DATA-RANGE_FLAG,
        END OF LT_FINAL.
  DATA: LV_CUSON TYPE C.
  DATA: LV_ZLOT LIKE QALS-PRUEFLOS.

  DATA: BEGIN OF LT_VBELN OCCURS 0,
          VBELN LIKE LIKP-VBELN,
        END OF LT_VBELN.
  DATA: BEGIN OF LT_KUNNR OCCURS 0,
          VBELN LIKE LIKP-VBELN,
          KUNNR LIKE LIKP-KUNAG,
        END OF LT_KUNNR.
  DATA: BEGIN OF LT_CUSTOMERS OCCURS 0,
          KUNNR TYPE KNA1-KUNNR,
          NAME1 TYPE KNA1-NAME1,
        END OF LT_CUSTOMERS.
  DATA: BEGIN OF LT_ZKEY OCCURS 0,
          VBELN LIKE ZLOG_COA-VBELN,
          PRUEFLOS LIKE ZLOG_COA-PRUEFLOS,
          MIC LIKE ZLOG_COA-MIC,
        END OF LT_ZKEY.
  DATA: BEGIN OF LT_ZLOG OCCURS 0,
          VBELN LIKE ZLOG_COA-VBELN,
          PRUEFLOS LIKE ZLOG_COA-PRUEFLOS,
          MIC LIKE ZLOG_COA-MIC,
          KUNNR LIKE ZLOG_COA-KUNNR,
          SEQ LIKE ZLOG_COA-SEQ,
          VALUE1 LIKE ZLOG_COA-VALUE1,
          VALUE2 LIKE ZLOG_COA-VALUE2,
          DELETION LIKE ZLOG_COA-DELETION,
        END OF LT_ZLOG.
  DATA: LS_ZACT LIKE LT_ZLOG,
        LS_STYL TYPE LVC_S_STYL,
        LV_ZIDX TYPE SY-TABIX,
        LV_LCNT TYPE I.
  " Urutan MIC sesuai ZMAP_COA-SEQ_NO (hasil GET_DATA di IT_DATA-NUM)
  DATA: BEGIN OF LT_SEQ OCCURS 0,
          VBELN LIKE LIPS-VBELN,
          MATNR LIKE LIPS-MATNR,
          MIC LIKE QAMV-VERWMERKM,
          NUM(5),
        END OF LT_SEQ.

  REFRESH: IT_ALVR, LT_METHOD, LT_RESULT, LT_FINAL,
           LT_VBELN, LT_KUNNR, LT_CUSTOMERS, LT_ZKEY, LT_ZLOG.
  " Alias COA: baris tanpa label COA = as-is
  LOOP AT IT_MIC1 WHERE COA_MAT IS INITIAL OR COA_MIC IS INITIAL.
    IF IT_MIC1-COA_MAT IS INITIAL.
      IT_MIC1-COA_MAT = IT_MIC1-MATNR.
    ENDIF.
    IF IT_MIC1-COA_MIC IS INITIAL.
      IT_MIC1-COA_MIC = IT_MIC1-MIC.
    ENDIF.
    MODIFY IT_MIC1.
  ENDLOOP.
  " Nilai ZQM003 = nilai final ZQM002 (rata-rata per inspection lot
  " di GET_DATA), sebelum override ZLOG_COA. Override di NEW_VALUE.
  LOOP AT IT_DATA.
    CLEAR LT_FINAL.
    LT_FINAL-VBELN   = IT_DATA-VBELN.
    " Alias COA: kunci material COA (as-is: = MATNR)
    LT_FINAL-MATNR   = IT_DATA-COA_MAT.
    LT_FINAL-WERKS   = IT_DATA-WERKS.
    LT_FINAL-MIC     = IT_DATA-MIC.
    LT_FINAL-CMICMIT = IT_DATA-QM_CMICMIT.
    LT_FINAL-INSLOT  = IT_DATA-INSLOT.
    LT_FINAL-MICMIN  = IT_DATA-MICMIN.
    LT_FINAL-MICMAX  = IT_DATA-MICMAX.
    LT_FINAL-METHOD  = IT_DATA-METHOD.
    LT_FINAL-LOT_ST = IT_DATA-LOT_ST.
    LT_FINAL-LOT_MAP = IT_DATA-LOT_MAP.
    LT_FINAL-MANUAL = IT_DATA-MANUAL.
    LT_FINAL-RANGE_FLAG = IT_DATA-RANGE_FLAG.
    APPEND LT_FINAL.
  ENDLOOP.
  SORT LT_FINAL BY VBELN MATNR MIC.
  DELETE ADJACENT DUPLICATES FROM LT_FINAL COMPARING VBELN MATNR MIC.
  LOOP AT IT_MIC1.
    LT_VBELN-VBELN = IT_MIC1-VBELN.
    APPEND LT_VBELN.
    LT_ZKEY-VBELN = IT_MIC1-VBELN.
    LT_ZKEY-PRUEFLOS = IT_MIC1-INSLOT.
    LT_ZKEY-MIC = IT_MIC1-COA_MIC.
    APPEND LT_ZKEY.
  ENDLOOP.
  " 02/12/2026: ZQM002 menyimpan ZLOG_COA dengan lot wakil baris
  " ZQM002 (IT_DATA-INSLOT). Ikut dibaca supaya New Value tampil di
  " semua roll DO, termasuk roll dari lot/JR lain (L-QM13, alias).
  LOOP AT LT_FINAL WHERE INSLOT IS NOT INITIAL.
    LT_ZKEY-VBELN = LT_FINAL-VBELN.
    LT_ZKEY-PRUEFLOS = LT_FINAL-INSLOT.
    LT_ZKEY-MIC = LT_FINAL-MIC.
    APPEND LT_ZKEY.
  ENDLOOP.
  LOOP AT GT_RPT_NOMAP INTO IT_ALVR.
    LT_VBELN-VBELN = IT_ALVR-VBELN.
    APPEND LT_VBELN.
  ENDLOOP.
  SORT LT_VBELN BY VBELN.
  DELETE ADJACENT DUPLICATES FROM LT_VBELN COMPARING VBELN.
  SORT LT_ZKEY BY VBELN PRUEFLOS MIC.
  DELETE ADJACENT DUPLICATES FROM LT_ZKEY
    COMPARING VBELN PRUEFLOS MIC.
  IF LT_VBELN[] IS NOT INITIAL.
    SELECT VBELN KUNAG INTO TABLE LT_KUNNR
      FROM LIKP
      FOR ALL ENTRIES IN LT_VBELN
      WHERE VBELN = LT_VBELN-VBELN.
    SORT LT_KUNNR BY VBELN.
    IF LT_KUNNR[] IS NOT INITIAL.
      SELECT KUNNR NAME1 INTO TABLE LT_CUSTOMERS
        FROM KNA1
        FOR ALL ENTRIES IN LT_KUNNR
        WHERE KUNNR = LT_KUNNR-KUNNR.
      SORT LT_CUSTOMERS BY KUNNR.
    ENDIF.
  ENDIF.
  IF LT_ZKEY[] IS NOT INITIAL.
    " 03/12/2026: kunci lengkap ZLOG_COA (VBELN+PRUEFLOS+MIC+KUNNR)
    " sama dengan ZQM002, supaya New Value tidak bocor antar DO.
    " 17/12/2026: baca semua SEQ (termasuk DELETION='X') utk hitung
    " riwayat override (> 1 aktifkan hotspot popup log New Value).
    SELECT VBELN PRUEFLOS MIC KUNNR SEQ VALUE1 VALUE2 DELETION
      INTO TABLE LT_ZLOG
      FROM ZLOG_COA
      FOR ALL ENTRIES IN LT_ZKEY
      WHERE VBELN = LT_ZKEY-VBELN
        AND PRUEFLOS = LT_ZKEY-PRUEFLOS
        AND MIC = LT_ZKEY-MIC.
    SORT LT_ZLOG BY VBELN PRUEFLOS MIC KUNNR SEQ DESCENDING.
  ENDIF.
  REFRESH LT_SEQ.
  LOOP AT IT_DATA WHERE CHK = 'X'.
    CLEAR LT_SEQ.
    LT_SEQ-VBELN = IT_DATA-VBELN.
    LT_SEQ-MATNR = IT_DATA-COA_MAT.
    LT_SEQ-MIC   = IT_DATA-MIC.
    LT_SEQ-NUM   = IT_DATA-NUM.
    APPEND LT_SEQ.
  ENDLOOP.
  SORT LT_SEQ BY VBELN MATNR MIC.
  DELETE ADJACENT DUPLICATES FROM LT_SEQ COMPARING VBELN MATNR MIC.
  IF IT_MIC1[] IS NOT INITIAL.
    SELECT MATNR MIC METHOD INTO TABLE LT_METHOD
      FROM ZMAP_COA
      FOR ALL ENTRIES IN IT_MIC1
      WHERE MATNR = IT_MIC1-MATNR
        AND MIC = IT_MIC1-MIC
        AND KUNNR = ' '
        AND DELETION NE 'X'.
    SORT LT_METHOD BY MATNR MIC.
    DELETE ADJACENT DUPLICATES FROM LT_METHOD COMPARING MATNR MIC.

    SELECT PRUEFLOS MERKNR MITTELWERT ANZWERTG INTO TABLE LT_RESULT
      FROM QAMR
      FOR ALL ENTRIES IN IT_MIC1
      WHERE PRUEFLOS = IT_MIC1-INSLOT
        AND MERKNR = IT_MIC1-MERKNR
        AND ANZWERTG > 0.
    SORT LT_RESULT BY INSLOT MERKNR.
    DELETE ADJACENT DUPLICATES FROM LT_RESULT COMPARING INSLOT MERKNR.
  ENDIF.

  DATA: LV_RPT_TOT TYPE I,
        LV_RPT_IDX TYPE I.
  DESCRIBE TABLE IT_MIC1 LINES LV_RPT_TOT.
  IF LV_RPT_TOT = 0.
    PERFORM SET_INDICATOR USING 1 1 8 8 'Building COA Report Data...'.
  ENDIF.
  LOOP AT IT_MIC1.
    LV_RPT_IDX = SY-TABIX.
    PERFORM SET_INDICATOR USING LV_RPT_IDX LV_RPT_TOT 8 8 'Building COA Report Data...'.
    CLEAR: IT_ALVR, LV_DEC, LV_UOM.
    PERFORM MICFMT USING IT_MIC1-COA_MIC IT_MIC1-WERKS
            CHANGING LV_DEC LV_UOM.
    IT_ALVR-VBELN  = IT_MIC1-VBELN.
    READ TABLE LT_KUNNR WITH KEY VBELN = IT_MIC1-VBELN
      BINARY SEARCH.
    IF SY-SUBRC = 0.
      IT_ALVR-KUNNR = LT_KUNNR-KUNNR.
      READ TABLE LT_CUSTOMERS WITH KEY KUNNR = LT_KUNNR-KUNNR
        BINARY SEARCH.
      IF SY-SUBRC = 0.
        IT_ALVR-NAME1 = LT_CUSTOMERS-NAME1.
      ENDIF.
    ENDIF.
    IT_ALVR-POSNR  = IT_MIC1-POSNR.
    IT_ALVR-CHARG  = IT_MIC1-CHARG.
    IT_ALVR-NOMSR  = IT_MIC1-NOMSR.
    IT_ALVR-ZZTYPE = IT_MIC1-ZZTYPE.
    IT_ALVR-MATNR  = IT_MIC1-MATNR.
    IT_ALVR-WERKS  = IT_MIC1-WERKS.
    IT_ALVR-MIC    = IT_MIC1-COA_MIC.
    IT_ALVR-MICDES = IT_MIC1-MICDES.
    IT_ALVR-UOM    = IT_MIC1-UOM.
    IF IT_ALVR-UOM IS INITIAL.
      IT_ALVR-UOM = LV_UOM.
    ENDIF.
    IT_ALVR-METHOD = IT_MIC1-METHOD.
    IF IT_ALVR-METHOD IS INITIAL.
      " 17/12/2026: mapping customer berdiri sendiri (sama ZQM002)
      PERFORM CUS_MAP_ON USING IT_MIC1-MATNR IT_ALVR-KUNNR
                         CHANGING LV_CUSON.
      IF LV_CUSON IS INITIAL.
        READ TABLE LT_METHOD WITH KEY MATNR = IT_MIC1-MATNR
                                     MIC = IT_MIC1-MIC
                                     BINARY SEARCH.
        IF SY-SUBRC = 0.
          IT_ALVR-METHOD = LT_METHOD-METHOD.
        ENDIF.
      ENDIF.
    ENDIF.
    WRITE IT_MIC1-MICMIN TO IT_ALVR-MICMIN
      EXPONENT 0 DECIMALS LV_DEC LEFT-JUSTIFIED.
    WRITE IT_MIC1-MICMAX TO IT_ALVR-MICMAX
      EXPONENT 0 DECIMALS LV_DEC LEFT-JUSTIFIED.
    " Alias COA: deskripsi, unit, limit = baris COA gabungan (print)
    IF IT_MIC1-COA_PATH = 'ALIAS'.
      READ TABLE IT_DATA WITH KEY VBELN   = IT_MIC1-VBELN
                                  COA_MAT = IT_MIC1-COA_MAT
                                  MIC     = IT_MIC1-COA_MIC.
      IF SY-SUBRC = 0.
        IT_ALVR-MICDES = IT_DATA-MICDES.
        IT_ALVR-UOM    = IT_DATA-UOM.
        IT_ALVR-MICMIN = IT_DATA-MICMIN.
        IT_ALVR-MICMAX = IT_DATA-MICMAX.
      ENDIF.
    ENDIF.
    IT_ALVR-INS = IT_MIC1-INSLOT.
    IT_ALVR-COA_MAT = IT_MIC1-COA_MAT.
    CLEAR LT_FINAL.
    READ TABLE LT_FINAL WITH KEY VBELN = IT_MIC1-VBELN
                                 MATNR = IT_MIC1-COA_MAT
                                 MIC = IT_MIC1-COA_MIC
      BINARY SEARCH.
    " Kunci ZLOG_COA = lot wakil ZQM002; tanpa baris ZQM002 = lot roll
    LV_ZLOT = IT_MIC1-INSLOT.
    IF SY-SUBRC = 0.
      IF LT_FINAL-INSLOT IS NOT INITIAL.
        LV_ZLOT = LT_FINAL-INSLOT.
      ENDIF.
      IT_ALVR-CMICMIT = LT_FINAL-CMICMIT.
      " 17/12/2026: limit & method = hasil final ZQM002 (prioritas
      " ZMAP_COA customer/umum, fallback master SAP), semua jalur
      IT_ALVR-MICMIN = LT_FINAL-MICMIN.
      IT_ALVR-MICMAX = LT_FINAL-MICMAX.
      IT_ALVR-METHOD = LT_FINAL-METHOD.
    ELSE.
      IT_ALVR-CMICMIT = IT_MIC1-CMICMIT.
      IF IT_ALVR-CMICMIT IS INITIAL.
        READ TABLE LT_RESULT WITH KEY INSLOT = IT_MIC1-INSLOT
                                      MERKNR = IT_MIC1-MERKNR
                                      BINARY SEARCH.
        IF SY-SUBRC = 0 AND LT_RESULT-ANZWERTG > 0.
          WRITE LT_RESULT-MITTELWERT TO IT_ALVR-CMICMIT
            EXPONENT 0 DECIMALS LV_DEC LEFT-JUSTIFIED.
        ENDIF.
      ENDIF.
    ENDIF.
    CLEAR: LT_KUNNR, LT_ZLOG, LS_ZACT, LV_LCNT.
    PERFORM RPT_OUT_STATUS USING LT_FINAL-LOT_ST LT_FINAL-LOT_MAP
                         LT_FINAL-MANUAL LT_FINAL-RANGE_FLAG LV_ZLOT
                         CHANGING IT_ALVR.
    IT_ALVR-ZLOT = LV_ZLOT.
    READ TABLE LT_KUNNR WITH KEY VBELN = IT_MIC1-VBELN
      BINARY SEARCH.
    IF SY-SUBRC = 0.
      READ TABLE LT_ZLOG WITH KEY VBELN = IT_MIC1-VBELN
                                 PRUEFLOS = LV_ZLOT
                                 MIC = IT_MIC1-COA_MIC
                                 KUNNR = LT_KUNNR-KUNNR
        BINARY SEARCH.
      IF SY-SUBRC = 0.
        LV_ZIDX = SY-TABIX.
        LOOP AT LT_ZLOG FROM LV_ZIDX.
          IF LT_ZLOG-VBELN    <> IT_MIC1-VBELN
          OR LT_ZLOG-PRUEFLOS <> LV_ZLOT
          OR LT_ZLOG-MIC      <> IT_MIC1-COA_MIC
          OR LT_ZLOG-KUNNR    <> LT_KUNNR-KUNNR.
            EXIT.
          ENDIF.
          LV_LCNT = LV_LCNT + 1.
          IF LT_ZLOG-DELETION <> 'X' AND LS_ZACT IS INITIAL.
            LS_ZACT = LT_ZLOG.
          ENDIF.
        ENDLOOP.
        IT_ALVR-LOG_CNT = LV_LCNT.
        IF LS_ZACT IS NOT INITIAL.
          IF LS_ZACT-VALUE2 IS NOT INITIAL.
            IT_ALVR-NEW_VALUE = LS_ZACT-VALUE2.
          ELSEIF LS_ZACT-VALUE1 IS NOT INITIAL.
            WRITE LS_ZACT-VALUE1 TO IT_ALVR-NEW_VALUE
              EXPONENT 0 DECIMALS LV_DEC LEFT-JUSTIFIED.
          ENDIF.
        ENDIF.
        " 17/12/2026: hotspot New Value hanya bila log override > 1
        IF LV_LCNT > 1 AND IT_ALVR-NEW_VALUE IS NOT INITIAL.
          CLEAR LS_STYL.
          LS_STYL-FIELDNAME = 'NEW_VALUE'.
          LS_STYL-STYLE     = CL_GUI_ALV_GRID=>MC_STYLE_HOTSPOT.
          INSERT LS_STYL INTO TABLE IT_ALVR-CELLTAB.
        ENDIF.
      ENDIF.
    ENDIF.
    CLEAR LT_SEQ.
    READ TABLE LT_SEQ WITH KEY VBELN = IT_MIC1-VBELN
                               MATNR = IT_MIC1-COA_MAT
                               MIC   = IT_MIC1-COA_MIC
      BINARY SEARCH.
    IF SY-SUBRC = 0 AND LT_SEQ-NUM IS NOT INITIAL.
      IT_ALVR-NUM = LT_SEQ-NUM.
    ELSE.
      IT_ALVR-NUM = '99999'.       " MIC tanpa SEQ_NO di akhir
    ENDIF.
    APPEND IT_ALVR.
  ENDLOOP.
  SORT GT_RPT_NOMAP BY VBELN POSNR CHARG.
  DELETE ADJACENT DUPLICATES FROM GT_RPT_NOMAP
    COMPARING VBELN POSNR CHARG.
  LOOP AT GT_RPT_NOMAP INTO IT_ALVR.
    READ TABLE LT_KUNNR WITH KEY VBELN = IT_ALVR-VBELN BINARY SEARCH.
    IF SY-SUBRC = 0.
      IT_ALVR-KUNNR = LT_KUNNR-KUNNR.
      READ TABLE LT_CUSTOMERS WITH KEY KUNNR = LT_KUNNR-KUNNR
        BINARY SEARCH.
      IF SY-SUBRC = 0.
        IT_ALVR-NAME1 = LT_CUSTOMERS-NAME1.
      ENDIF.
    ENDIF.
    APPEND IT_ALVR.
  ENDLOOP.
  SORT IT_ALVR BY VBELN POSNR NUM MIC.
  PERFORM RPT_PRT_LAST.
ENDFORM.                    "RPT_BUILD

FORM RPT_OUT_STATUS USING PV_STATUS TYPE C
                          PV_MAP TYPE CLIKE
                          PV_MANUAL TYPE C
                          PV_RANGE TYPE C
                          PV_LOT TYPE QALS-PRUEFLOS
                 CHANGING PS_ROW TYPE TY_ALVR.
  DATA: LV_MSG TYPE STRING,
        LV_OFF TYPE I.
  PERFORM BUILD_OUT_ICON USING PV_STATUS PV_MANUAL PV_RANGE PV_MAP
                               PV_LOT PS_ROW-MICMIN PS_ROW-MICMAX
                         CHANGING PS_ROW-OUT_ICON.
  " 17/12/2026: Remarks = tooltip ikon Status (sama dengan ZQM002).
  " Format ICON_CREATE: @id\Qteks tooltip@
  FIND '\Q' IN PS_ROW-OUT_ICON MATCH OFFSET LV_OFF.
  IF SY-SUBRC = 0.
    LV_OFF = LV_OFF + 2.
    LV_MSG = PS_ROW-OUT_ICON+LV_OFF.
    REPLACE REGEX '@\s*$' IN LV_MSG WITH ''.
    PS_ROW-REMARKS = LV_MSG.
    RETURN.
  ENDIF.
  IF PV_STATUS IS NOT INITIAL AND PV_MANUAL IS INITIAL.
    IF PV_STATUS = 'R'.
      PS_ROW-REMARKS = 'Hasil belum di-record'.
    ELSE.
      PERFORM BUILD_LOT_MSG USING PV_STATUS PS_ROW-MIC PV_MAP
                            CHANGING LV_MSG.
      PS_ROW-REMARKS = LV_MSG.
    ENDIF.
  ELSEIF PV_RANGE = 'X'.
    PS_ROW-REMARKS = 'Di luar limit'.
  ENDIF.
ENDFORM.


*&---------------------------------------------------------------------*
*&      Form  RPT_PRT_LAST
*&---------------------------------------------------------------------*
*       Kolom Last Printed By: log cetak terakhir per DO (ZLOG_PRT_COA)
*       Format: NIK - Nama (dd.mm.yyyy hh:mm)
*----------------------------------------------------------------------*
FORM RPT_PRT_LAST.
  TYPES: BEGIN OF TY_DO,
           VBELN TYPE LIPS-VBELN,
         END OF TY_DO.
  DATA: LT_DO    TYPE TABLE OF TY_DO,
        LS_DO    TYPE TY_DO,
        LT_LOG   TYPE TT_PRT_LOG,
        LS_LOG   TYPE ZLOG_PRT_COA,
        LT_PA    TYPE TT_PRT_PA,
        LV_ENAME TYPE PA0001-ENAME,
        LV_DATE  TYPE C LENGTH 10,
        LV_TIME  TYPE C LENGTH 5.
  FIELD-SYMBOLS: <LS_ALVR> TYPE TY_ALVR.

  LOOP AT IT_ALVR.
    LS_DO-VBELN = IT_ALVR-VBELN.
    APPEND LS_DO TO LT_DO.
  ENDLOOP.
  SORT LT_DO BY VBELN.
  DELETE ADJACENT DUPLICATES FROM LT_DO COMPARING VBELN.
  CHECK LT_DO IS NOT INITIAL.

  SELECT * INTO TABLE LT_LOG FROM ZLOG_PRT_COA
    FOR ALL ENTRIES IN LT_DO
    WHERE VBELN = LT_DO-VBELN.
  SORT LT_LOG BY VBELN ASCENDING PRT_SEQ DESCENDING.
  DELETE ADJACENT DUPLICATES FROM LT_LOG COMPARING VBELN.
  PERFORM RPT_PRT_READ_PA USING LT_LOG CHANGING LT_PA.

  LOOP AT IT_ALVR ASSIGNING <LS_ALVR>.
    READ TABLE LT_LOG INTO LS_LOG WITH KEY VBELN = <LS_ALVR>-VBELN
      BINARY SEARCH.
    CHECK SY-SUBRC = 0.
    PERFORM RPT_PRT_ENAME USING LT_PA LS_LOG-PERNR LS_LOG-CPUDT
                          CHANGING LV_ENAME.
    CONCATENATE LS_LOG-CPUDT+6(2) '.' LS_LOG-CPUDT+4(2) '.'
                LS_LOG-CPUDT(4) INTO LV_DATE.
    CONCATENATE LS_LOG-CPUTM(2) ':' LS_LOG-CPUTM+2(2) INTO LV_TIME.
    CONCATENATE LS_LOG-PERNR '-' LV_ENAME
                INTO <LS_ALVR>-PRT_LAST SEPARATED BY SPACE.
    CONCATENATE <LS_ALVR>-PRT_LAST '(' INTO <LS_ALVR>-PRT_LAST
      SEPARATED BY SPACE.
    CONCATENATE <LS_ALVR>-PRT_LAST LV_DATE INTO <LS_ALVR>-PRT_LAST.
    CONCATENATE <LS_ALVR>-PRT_LAST LV_TIME INTO <LS_ALVR>-PRT_LAST
      SEPARATED BY SPACE.
    CONCATENATE <LS_ALVR>-PRT_LAST ')' INTO <LS_ALVR>-PRT_LAST.
  ENDLOOP.
ENDFORM.                    "RPT_PRT_LAST

*&---------------------------------------------------------------------*
*&      Form  RPT_PRT_READ_PA
*&---------------------------------------------------------------------*
*       Baca sekaligus periode nama PA0001 untuk semua NIK di log
*----------------------------------------------------------------------*
FORM RPT_PRT_READ_PA USING    PT_LOG TYPE TT_PRT_LOG
                     CHANGING PT_PA  TYPE TT_PRT_PA.
  REFRESH PT_PA.
  CHECK PT_LOG IS NOT INITIAL.
  SELECT PERNR BEGDA ENDDA ENAME INTO TABLE PT_PA FROM PA0001
    FOR ALL ENTRIES IN PT_LOG
    WHERE PERNR = PT_LOG-PERNR.
  SORT PT_PA BY PERNR BEGDA.
ENDFORM.                    "RPT_PRT_READ_PA

*&---------------------------------------------------------------------*
*&      Form  RPT_PRT_ENAME
*&---------------------------------------------------------------------*
*       Nama NIK yang berlaku pada tanggal cetak (kosong bila tidak ada)
*----------------------------------------------------------------------*
FORM RPT_PRT_ENAME USING    PT_PA    TYPE TT_PRT_PA
                            PV_PERNR TYPE PERSNO
                            PV_DATE  TYPE SY-DATUM
                   CHANGING CV_ENAME TYPE PA0001-ENAME.
  DATA: LS_PA TYPE TY_PRT_PA.
  CLEAR CV_ENAME.
  LOOP AT PT_PA INTO LS_PA WHERE PERNR =  PV_PERNR
                             AND BEGDA <= PV_DATE
                             AND ENDDA >= PV_DATE.
    CV_ENAME = LS_PA-ENAME.
    EXIT.
  ENDLOOP.
ENDFORM.                    "RPT_PRT_ENAME

*&---------------------------------------------------------------------*
*&      Form  RPT_FCAT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_F        text
*      -->P_T        text
*----------------------------------------------------------------------*
FORM RPT_FCAT USING P_F P_T.
  CLEAR WA_FCATR.
  WA_FCATR-FIELDNAME = P_F.
  WA_FCATR-COLTEXT   = P_T.
  WA_FCATR-SCRTEXT_S = P_T.
  WA_FCATR-SCRTEXT_M = P_T.
  WA_FCATR-SCRTEXT_L = P_T.
  APPEND WA_FCATR TO IT_FCATR.
ENDFORM.                    "RPT_FCAT

*&---------------------------------------------------------------------*
*&      Form  RPT_DISPLAY
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM RPT_DISPLAY.
  REFRESH IT_FCATR.
  PERFORM RPT_FCAT USING 'VBELN'   'Nomor ODO'.
  PERFORM RPT_FCAT USING 'KUNNR'   'Customer Number'.
  PERFORM RPT_FCAT USING 'NAME1'   'Customer Name'.
  PERFORM RPT_FCAT USING 'POSNR'   'Item'.
  PERFORM RPT_FCAT USING 'CHARG'   'Batch'.
  PERFORM RPT_FCAT USING 'NOMSR'   'No. Roll SR'.
  PERFORM RPT_FCAT USING 'ZZTYPE'  'Film Type'.
  PERFORM RPT_FCAT USING 'MATNR'   'Material'.
  " 17/12/2026: kolom ikon berisi status lot/limit/mapping -> 'Status'
  PERFORM RPT_FCAT USING 'OUT_ICON' 'Status'.
  WA_FCATR-ICON = 'X'.
  MODIFY IT_FCATR FROM WA_FCATR TRANSPORTING ICON
    WHERE FIELDNAME = 'OUT_ICON'.
  PERFORM RPT_FCAT USING 'WERKS'   'Plant'.
  PERFORM RPT_FCAT USING 'MIC'     'MIC'.
  PERFORM RPT_FCAT USING 'MICDES'  'MIC Description'.
  PERFORM RPT_FCAT USING 'UOM'     'Unit'.
  PERFORM RPT_FCAT USING 'METHOD'  'Method'.
  PERFORM RPT_FCAT USING 'MICMIN'  'Lower Limit'.
  PERFORM RPT_FCAT USING 'MICMAX'  'Upper Limit'.
  PERFORM RPT_FCAT USING 'INS'     'Insp. Lot'.
  PERFORM RPT_FCAT USING 'CMICMIT' 'Value'.
  PERFORM RPT_FCAT USING 'NEW_VALUE' 'New Value'.
  PERFORM RPT_FCAT USING 'PRT_LAST' 'Last Printed By'.
  PERFORM RPT_FCAT USING 'REMARKS'  'Remarks'.
  WA_FCATR-HOTSPOT = 'X'.
  MODIFY IT_FCATR FROM WA_FCATR TRANSPORTING HOTSPOT
    WHERE FIELDNAME = 'PRT_LAST' OR FIELDNAME = 'INS'.
  CLEAR WA_LAYR.
  WA_LAYR-ZEBRA      = 'X'.
  WA_LAYR-CWIDTH_OPT = 'X'.
  WA_LAYR-STYLEFNAME = 'CELLTAB'.
  " 17/12/2026: judul layar ALV diatur via callback RPT_SET_STATUS
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      I_CALLBACK_PROGRAM       = SY-REPID
      I_CALLBACK_PF_STATUS_SET = 'RPT_SET_STATUS'
      I_CALLBACK_USER_COMMAND  = 'RPT_USER_COMMAND'
      IS_LAYOUT_LVC            = WA_LAYR
      IT_FIELDCAT_LVC          = IT_FCATR
    TABLES
      T_OUTTAB                 = IT_ALVR[]
    EXCEPTIONS
      PROGRAM_ERROR            = 1
      OTHERS                   = 2.
ENDFORM.                    "RPT_DISPLAY

*&---------------------------------------------------------------------*
*&      Form  RPT_SET_STATUS
*&---------------------------------------------------------------------*
*       17/12/2026: status ALV standar + judul window ZQM003
*----------------------------------------------------------------------*
FORM RPT_SET_STATUS USING PT_EXTAB TYPE SLIS_T_EXTAB.
  SET PF-STATUS 'STANDARD_FULLSCREEN' EXCLUDING PT_EXTAB
                OF PROGRAM 'SAPLKKBL'.
  SET TITLEBAR '003' OF PROGRAM 'SAPLKKBL'
               WITH 'Report Certificate of Analysis'.
ENDFORM.                    "RPT_SET_STATUS

*&---------------------------------------------------------------------*
*&      Form  RPT_USER_COMMAND
*&---------------------------------------------------------------------*
*       Klik kolom Last Printed By -> popup semua log cetak DO
*       Klik kolom Insp. Lot -> popup lot penyusun Value MIC
*----------------------------------------------------------------------*
FORM RPT_USER_COMMAND USING R_UCOMM     LIKE SY-UCOMM
                            RS_SELFIELD TYPE SLIS_SELFIELD.
  CHECK R_UCOMM = '&IC1'.
  READ TABLE IT_ALVR INDEX RS_SELFIELD-TABINDEX.
  CHECK SY-SUBRC = 0.
  CASE RS_SELFIELD-FIELDNAME.
    WHEN 'PRT_LAST'.
      PERFORM RPT_SHOW_PRT_LOG USING IT_ALVR-VBELN.
    WHEN 'INS'.
      IF IT_ALVR-MIC IS NOT INITIAL.
        PERFORM RPT_SHOW_LOT USING IT_ALVR.
      ENDIF.
    WHEN 'NEW_VALUE'.
      IF IT_ALVR-LOG_CNT > 1 AND IT_ALVR-NEW_VALUE IS NOT INITIAL.
        PERFORM RPT_SHOW_NEWVAL_LOG USING IT_ALVR.
      ENDIF.
  ENDCASE.
ENDFORM.                    "RPT_USER_COMMAND
*&---------------------------------------------------------------------*
*&      Form  RPT_LOT_BUILD
*&---------------------------------------------------------------------*
*       Isi popup Insp. Lot: semua lot penyusun Value MIC (DO + material
*       COA + MIC) + mapping tahap ZMAP_COA.
*       23/12/2026: isi mengikuti sumber nilai sebenarnya
*       - Hasil Lot = hasil asli lot itu sendiri
*       - Barrier (MVTR/OTR): Value per lot = cycle terakhir, Ya hanya
*         utk lot yang punya hasil
*       - SR Converting: sibling di luar DO ikut ditampilkan
*       - JR tanpa hasil: sebut lot JR sebelumnya sumber nilainya
*----------------------------------------------------------------------*
TYPES: BEGIN OF TY_LOTP,
         INSLOT  TYPE QALS-PRUEFLOS,
         ART     TYPE QALS-ART,
         LMATNR  TYPE QALS-MATNR,
         LCHARG  TYPE QALS-CHARG,
         CHARG   TYPE LIPS-CHARG,
         NROLL   TYPE I,
         OWNVAL  TYPE C LENGTH 20,
         CMICMIT TYPE C LENGTH 20,
         USED    TYPE C LENGTH 10,
         REMARK  TYPE C LENGTH 120,
         MAPPING TYPE ZMAP_COA-MAPPING,
         MAPSRC  TYPE C LENGTH 20,
       END OF TY_LOTP,
       TT_LOTP TYPE STANDARD TABLE OF TY_LOTP WITH DEFAULT KEY.

FORM RPT_LOT_BUILD USING    PS_ALVR TYPE TY_ALVR
                   CHANGING PT_OUT  TYPE TT_LOTP.
  TYPES: BEGIN OF TY_QL,
           PRUEFLOS TYPE QALS-PRUEFLOS,
           ART      TYPE QALS-ART,
           MATNR    TYPE QALS-MATNR,
           CHARG    TYPE QALS-CHARG,
         END OF TY_QL.
  TYPES: BEGIN OF TY_ALSO,
           LOT TYPE QALS-PRUEFLOS,
           KEY TYPE C LENGTH 12,
         END OF TY_ALSO.
  DATA: LS_OUT   TYPE TY_LOTP,
        LS_SIB   TYPE TY_LOTP,
        LT_LOT   TYPE STANDARD TABLE OF TY_AVGLOT,
        LS_LOT   TYPE TY_AVGLOT,
        LS_GRP   TYPE TY_AVGLOT,
        LT_BMIC  TYPE STANDARD TABLE OF QAMV-VERWMERKM,
        LV_BMIC  TYPE QAMV-VERWMERKM,
        LS_JR    TYPE TY_JRAVG,
        LS_BAR   TYPE TY_BARLOT,
        LT_ALSO  TYPE STANDARD TABLE OF TY_ALSO,
        LS_ALSO  TYPE TY_ALSO,
        LS_DONE  TYPE TY_SRAVG_DONE,
        LT_SIB   LIKE STANDARD TABLE OF GS_SIBLOT WITH HEADER LINE,
        LT_QL    TYPE HASHED TABLE OF TY_QL WITH UNIQUE KEY PRUEFLOS,
        LS_QL    TYPE TY_QL,
        LV_KIND  TYPE C LENGTH 1,          " J / B / S
        LV_MK    TYPE QAMV-MERKNR,
        LV_OWN   TYPE C LENGTH 20,
        LV_CODE  TYPE C LENGTH 1,
        LV_KEY   TYPE C LENGTH 12,
        LV_KUNNR TYPE LIKP-KUNAG,
        LV_CUSON TYPE C,
        LV_IX    TYPE SY-TABIX,
        LV_NSIB  TYPE I.
  FIELD-SYMBOLS <LS_OUT> TYPE TY_LOTP.

  REFRESH PT_OUT.
  LOOP AT GT_AVGLOT INTO LS_LOT WHERE VBELN   = PS_ALVR-VBELN
                                  AND COA_MAT = PS_ALVR-COA_MAT
                                  AND MIC     = PS_ALVR-MIC.
    APPEND LS_LOT TO LT_LOT.
  ENDLOOP.
  CHECK LT_LOT IS NOT INITIAL.

  SELECT SINGLE KUNAG INTO LV_KUNNR FROM LIKP
    WHERE VBELN = PS_ALVR-VBELN.
  READ TABLE LT_LOT INTO LS_LOT INDEX 1.
  PERFORM CUS_MAP_ON USING LS_LOT-MATNR LV_KUNNR CHANGING LV_CUSON.

  LOOP AT LT_LOT INTO LS_LOT.
    CLEAR LS_OUT.
    LS_OUT-INSLOT  = LS_LOT-INSLOT.
    LS_OUT-CHARG   = LS_LOT-CHARG.
    LS_OUT-NROLL   = LS_LOT-NROLL.
    LS_OUT-CMICMIT = LS_LOT-CMICMIT.

    " Sumber nilai: J = lot JR, B = barrier per DO, S = lot SR/lain
    LV_KIND = 'S'.
    CLEAR LS_JR.
    READ TABLE GT_JRAVG INTO LS_JR WITH KEY INSLOT = LS_LOT-INSLOT
                                            MIC    = LS_LOT-BATCH_MIC.
    IF SY-SUBRC = 0 AND LS_JR-ISJR = 'X'.
      LV_KIND = 'J'.
    ELSE.
      READ TABLE GT_BARLOT TRANSPORTING NO FIELDS
        WITH KEY VBELN = LS_LOT-VBELN MIC = LS_LOT-BATCH_MIC.
      IF SY-SUBRC = 0.
        LV_KIND = 'B'.
      ENDIF.
    ENDIF.

    CLEAR: LV_MK, LV_OWN, LV_CODE.
    IF LS_LOT-INSLOT IS NOT INITIAL AND LV_KIND <> 'B'.
      SELECT SINGLE MERKNR INTO LV_MK FROM QAMV
        WHERE PRUEFLOS  = LS_LOT-INSLOT
          AND VERWMERKM = LS_LOT-BATCH_MIC.
      PERFORM RPT_LOT_OWN USING LS_LOT-INSLOT LV_MK
                          CHANGING LV_OWN LV_CODE.
      LS_OUT-OWNVAL = LV_OWN.
    ENDIF.

    IF LS_LOT-INSLOT IS INITIAL.
      CLEAR LS_OUT-CMICMIT.
      LS_OUT-USED = 'Tidak'.
      PERFORM RPT_LOT_NOMIC USING LS_LOT CHANGING LS_OUT-REMARK.
    ELSEIF LV_KIND = 'B'.
      READ TABLE GT_BARLOT INTO LS_BAR
        WITH KEY VBELN = LS_LOT-VBELN MIC = LS_LOT-BATCH_MIC
                 LOT   = LS_LOT-INSLOT.
      IF SY-SUBRC = 0.
        PERFORM RPT_FMT_OWN USING LS_BAR-VAL SPACE
                            CHANGING LS_OUT-OWNVAL.
        LS_OUT-CMICMIT = LS_OUT-OWNVAL.
        LS_OUT-USED    = 'Ya'.
        LS_OUT-REMARK  = 'Hasil cycle terakhir'.
      ELSE.
        CLEAR LS_OUT-CMICMIT.
        LS_OUT-USED   = 'Tidak'.
        LS_OUT-REMARK = 'Belum ada hasil barrier'.
      ENDIF.
    ELSEIF LS_LOT-USED = 'X'.
      LS_OUT-USED = 'Ya'.
      IF LS_JR-REFLOT IS NOT INITIAL.
        LV_KEY = LS_JR-REFLOT.
        SHIFT LV_KEY LEFT DELETING LEADING '0'.
        CONCATENATE 'Nilai dari lot JR sebelumnya' LV_KEY
          INTO LS_OUT-REMARK SEPARATED BY SPACE.
      ELSEIF LS_LOT-KEYLOT IS NOT INITIAL AND
             LS_LOT-KEYLOT <> LS_LOT-INSLOT.
        LS_OUT-REMARK = 'Nilai = rata-rata SR sibling satu JR'.
      ENDIF.
    ELSE.
      LS_OUT-USED = 'Tidak'.
      IF LS_LOT-CMICMIT = '0'.
        CLEAR LS_OUT-CMICMIT.
        LS_OUT-REMARK = 'Belum ada hasil'.
      ELSE.
        " lot yang benar-benar dihitung untuk grup JR yang sama
        LV_KEY = LS_LOT-KEYLOT.
        LOOP AT LT_LOT INTO LS_GRP WHERE KEYLOT = LS_LOT-KEYLOT
                                     AND USED   = 'X'.
          LV_KEY = LS_GRP-INSLOT.
          EXIT.
        ENDLOOP.
        SHIFT LV_KEY LEFT DELETING LEADING '0'.
        CONCATENATE 'Satu grup JR, sudah dihitung lewat lot' LV_KEY
          INTO LS_OUT-REMARK SEPARATED BY SPACE.
      ENDIF.
    ENDIF.

    " Roll alias: mapping yang dipakai = material COA + MIC COA
    IF LS_LOT-MATNR <> LS_LOT-COA_MAT.
      PERFORM RPT_LOT_MAP USING LS_LOT-COA_MAT LS_LOT-MIC LV_KUNNR
                                LV_CUSON
                          CHANGING LS_OUT-MAPPING LS_OUT-MAPSRC.
    ENDIF.
    IF LS_OUT-MAPPING IS INITIAL.
      PERFORM RPT_LOT_MAP USING LS_LOT-MATNR LS_LOT-BATCH_MIC LV_KUNNR
                                LV_CUSON
                          CHANGING LS_OUT-MAPPING LS_OUT-MAPSRC.
    ENDIF.
    " MIC lot tidak ada di mapping (TTA/lintas material) -> MIC COA
    IF LS_OUT-MAPPING IS INITIAL AND LS_LOT-MIC <> LS_LOT-BATCH_MIC.
      PERFORM RPT_LOT_MAP USING LS_LOT-MATNR LS_LOT-MIC LV_KUNNR
                                LV_CUSON
                          CHANGING LS_OUT-MAPPING LS_OUT-MAPSRC.
    ENDIF.
    APPEND LS_OUT TO PT_OUT.
    LV_IX = LINES( PT_OUT ).

    " Sibling satu JR di luar DO yang ikut membentuk rata-rata grup
    IF LV_KIND = 'S' AND LS_LOT-USED = 'X' AND LV_CODE IS INITIAL
       AND LV_MK IS NOT INITIAL.
      READ TABLE GT_LOT_AVG TRANSPORTING NO FIELDS
        WITH KEY INSLOT = LS_LOT-INSLOT MERKNR = LV_MK.
      IF SY-SUBRC = 0.
        CLEAR LS_DONE.
        LOOP AT GT_SRAVG_DONE INTO LS_DONE
          WHERE LOT1 = LS_LOT-INSLOT.
          EXIT.
        ENDLOOP.
        PERFORM SR_SIBLING_LOTS TABLES LT_SIB
                                USING LS_LOT-INSLOT LS_DONE-LOT2.
        LV_KEY = LS_LOT-INSLOT.
        SHIFT LV_KEY LEFT DELETING LEADING '0'.
        CLEAR LV_NSIB.
        LOOP AT LT_SIB.
          PERFORM RPT_LOT_OWN USING LT_SIB-LOT LV_MK
                              CHANGING LV_OWN LV_CODE.
          CHECK LV_OWN IS NOT INITIAL.
          LV_NSIB = LV_NSIB + 1.
          READ TABLE LT_LOT INTO LS_GRP
            WITH KEY INSLOT = LT_SIB-LOT.
          IF SY-SUBRC = 0.
            " Roll DO ini, dihitung juga di grup JR lain
            IF LS_GRP-KEYLOT <> LS_LOT-KEYLOT.
              LS_ALSO-LOT = LT_SIB-LOT.
              LS_ALSO-KEY = LV_KEY.
              APPEND LS_ALSO TO LT_ALSO.
            ENDIF.
            CONTINUE.
          ENDIF.
          " Sudah tampil sebagai sibling grup lain: tambah keterangan
          READ TABLE PT_OUT TRANSPORTING NO FIELDS
            WITH KEY INSLOT = LT_SIB-LOT.
          IF SY-SUBRC = 0.
            LS_ALSO-LOT = LT_SIB-LOT.
            LS_ALSO-KEY = LV_KEY.
            APPEND LS_ALSO TO LT_ALSO.
            CONTINUE.
          ENDIF.
          CLEAR LS_SIB.
          LS_SIB-INSLOT  = LT_SIB-LOT.
          LS_SIB-OWNVAL  = LV_OWN.
          LS_SIB-CMICMIT = LS_OUT-CMICMIT.
          LS_SIB-USED    = 'Sibling'.
          CONCATENATE 'Di luar DO, masuk rata-rata grup JR lot' LV_KEY
            INTO LS_SIB-REMARK SEPARATED BY SPACE.
          LS_SIB-MAPPING = LS_OUT-MAPPING.
          LS_SIB-MAPSRC  = LS_OUT-MAPSRC.
          APPEND LS_SIB TO PT_OUT.
        ENDLOOP.
        " Lot wakil = lot terkecil grup: tetap jelaskan nilai grup
        READ TABLE PT_OUT ASSIGNING <LS_OUT> INDEX LV_IX.
        IF LV_NSIB > 1 OR
           ( LV_NSIB = 1 AND <LS_OUT>-OWNVAL IS INITIAL ).
          <LS_OUT>-REMARK = 'Nilai = rata-rata SR sibling satu JR'.
        ENDIF.
      ENDIF.
    ENDIF.
    " MIC barrier yang dipakai baris ini
    IF LV_KIND = 'B'.
      LV_BMIC = LS_LOT-BATCH_MIC.
      COLLECT LV_BMIC INTO LT_BMIC.
    ENDIF.
  ENDLOOP.

  SORT LT_ALSO BY LOT KEY.
  DELETE ADJACENT DUPLICATES FROM LT_ALSO.
  LOOP AT LT_ALSO INTO LS_ALSO.
    READ TABLE PT_OUT ASSIGNING <LS_OUT>
      WITH KEY INSLOT = LS_ALSO-LOT.
    CHECK SY-SUBRC = 0.
    IF <LS_OUT>-REMARK IS NOT INITIAL.
      CONCATENATE <LS_OUT>-REMARK ',' INTO <LS_OUT>-REMARK.
    ENDIF.
    CONCATENATE <LS_OUT>-REMARK 'juga grup lot' LS_ALSO-KEY
      INTO <LS_OUT>-REMARK SEPARATED BY SPACE.
    SHIFT <LS_OUT>-REMARK LEFT DELETING LEADING SPACE.
  ENDLOOP.

  " Barrier dirata-rata per DO: lot sumber di luar baris material ini
  LOOP AT LT_BMIC INTO LV_BMIC.
    LOOP AT GT_BARLOT INTO LS_BAR WHERE VBELN = PS_ALVR-VBELN
                                    AND MIC   = LV_BMIC.
      READ TABLE PT_OUT TRANSPORTING NO FIELDS
        WITH KEY INSLOT = LS_BAR-LOT.
      CHECK SY-SUBRC <> 0.
      CLEAR LS_OUT.
      LS_OUT-INSLOT = LS_BAR-LOT.
      PERFORM RPT_FMT_OWN USING LS_BAR-VAL SPACE
                          CHANGING LS_OUT-OWNVAL.
      LS_OUT-CMICMIT = LS_OUT-OWNVAL.
      LS_OUT-USED    = 'Ya'.
      LS_OUT-REMARK  = 'Hasil cycle terakhir, roll lain di DO ini'.
      APPEND LS_OUT TO PT_OUT.
    ENDLOOP.
  ENDLOOP.

  " Data lot (tipe, material, batch)
  LOOP AT PT_OUT ASSIGNING <LS_OUT> WHERE INSLOT IS NOT INITIAL.
    READ TABLE LT_QL INTO LS_QL
      WITH TABLE KEY PRUEFLOS = <LS_OUT>-INSLOT.
    IF SY-SUBRC <> 0.
      CLEAR LS_QL.
      SELECT SINGLE PRUEFLOS ART MATNR CHARG INTO LS_QL FROM QALS
        WHERE PRUEFLOS = <LS_OUT>-INSLOT.
      LS_QL-PRUEFLOS = <LS_OUT>-INSLOT.
      INSERT LS_QL INTO TABLE LT_QL.
    ENDIF.
    <LS_OUT>-ART    = LS_QL-ART.
    <LS_OUT>-LMATNR = LS_QL-MATNR.
    <LS_OUT>-LCHARG = LS_QL-CHARG.
  ENDLOOP.
  SORT PT_OUT BY USED DESCENDING INSLOT ASCENDING.
ENDFORM.                    "RPT_LOT_BUILD

*&---------------------------------------------------------------------*
*&      Form  RPT_LOT_NOMIC
*&---------------------------------------------------------------------*
*       Baris tanpa Insp. Lot: lot tahap mapping tidak ditemukan, atau
*       lotnya ada tetapi MIC-nya tidak ada (sebut lotnya)
*----------------------------------------------------------------------*
FORM RPT_LOT_NOMIC USING    PS_LOT   TYPE TY_AVGLOT
                   CHANGING P_REMARK TYPE C.
  DATA: LS_NM    TYPE TY_NOMIC,
        LV_N     TYPE I,
        LV_BLANK TYPE C LENGTH 1,
        LV_LOT   TYPE C LENGTH 12,
        LV_CNT   TYPE C LENGTH 5.
  LOOP AT GT_NOMIC INTO LS_NM WHERE VBELN = PS_LOT-VBELN
                                AND MATNR = PS_LOT-MATNR
                                AND MIC   = PS_LOT-BATCH_MIC.
    IF LS_NM-LOT IS INITIAL.
      LV_BLANK = 'X'.
    ELSE.
      LV_N = LV_N + 1.
      IF LV_N = 1.
        LV_LOT = LS_NM-LOT.
        SHIFT LV_LOT LEFT DELETING LEADING '0'.
      ENDIF.
    ENDIF.
  ENDLOOP.
  IF LV_N = 0.
    IF LV_BLANK = 'X'.
      P_REMARK = 'Lot tahap mapping tidak ditemukan'.
    ELSE.
      P_REMARK = 'MIC tidak ada di lot tahap mapping'.
    ENDIF.
    RETURN.
  ENDIF.
  CONCATENATE 'MIC tidak ada di lot' LV_LOT INTO P_REMARK
    SEPARATED BY SPACE.
  IF LV_N > 1.
    LV_N = LV_N - 1.
    WRITE LV_N TO LV_CNT LEFT-JUSTIFIED NO-GROUPING.
    CONCATENATE P_REMARK 'dan' LV_CNT 'lot lain' INTO P_REMARK
      SEPARATED BY SPACE.
  ENDIF.
  IF LV_BLANK = 'X'.
    CONCATENATE P_REMARK ', sebagian roll tanpa lot' INTO P_REMARK.
  ENDIF.
ENDFORM.                    "RPT_LOT_NOMIC

*&---------------------------------------------------------------------*
*&      Form  RPT_LOT_MAP
*&---------------------------------------------------------------------*
*       Mapping tahap 1 MIC: customer dulu, tanpa itu umum
*----------------------------------------------------------------------*
FORM RPT_LOT_MAP USING    P_MATNR TYPE LIPS-MATNR
                          P_MIC   TYPE QAMV-VERWMERKM
                          P_KUNNR TYPE LIKP-KUNAG
                          P_CUSON TYPE C
                 CHANGING P_MAP   TYPE ZMAP_COA-MAPPING
                          P_SRC   TYPE C.
  CLEAR: P_MAP, P_SRC.
  IF P_KUNNR IS NOT INITIAL.
    SELECT SINGLE MAPPING INTO P_MAP FROM ZMAP_COA
      WHERE MATNR    = P_MATNR
        AND MIC      = P_MIC
        AND KUNNR    = P_KUNNR
        AND DELETION NE 'X'.
    IF SY-SUBRC = 0.
      P_SRC = 'Customer'.
      RETURN.
    ENDIF.
  ENDIF.
  IF P_CUSON IS INITIAL.
    SELECT SINGLE MAPPING INTO P_MAP FROM ZMAP_COA
      WHERE MATNR    = P_MATNR
        AND MIC      = P_MIC
        AND KUNNR    = ' '
        AND DELETION NE 'X'.
    IF SY-SUBRC = 0.
      P_SRC = 'Umum'.
    ENDIF.
  ENDIF.
ENDFORM.                    "RPT_LOT_MAP

*&---------------------------------------------------------------------*
*&      Form  RPT_LOT_OWN
*&---------------------------------------------------------------------*
*       Hasil asli 1 lot + MIC dari QAMR; kosong bila belum ada hasil
*----------------------------------------------------------------------*
FORM RPT_LOT_OWN USING    P_LOT  TYPE QALS-PRUEFLOS
                          P_MK   TYPE QAMV-MERKNR
                 CHANGING P_OWN  TYPE C
                          P_CODE TYPE C.
  DATA: LV_CODE1 TYPE QAMR-CODE1,
        LV_MW    TYPE QAMR-MITTELWERT,
        LV_AZ    TYPE QAMR-ANZWERTG.
  CLEAR: P_OWN, P_CODE.
  CHECK P_LOT IS NOT INITIAL AND P_MK IS NOT INITIAL.
  SELECT SINGLE CODE1 MITTELWERT ANZWERTG
    INTO (LV_CODE1, LV_MW, LV_AZ) FROM QAMR
    WHERE PRUEFLOS = P_LOT AND MERKNR = P_MK.
  CHECK SY-SUBRC = 0.
  IF LV_CODE1 IS NOT INITIAL.
    P_OWN  = LV_CODE1.
    P_CODE = 'X'.
  ELSEIF LV_AZ > 0.
    PERFORM RPT_FMT_OWN USING LV_MW 'X' CHANGING P_OWN.
  ENDIF.
ENDFORM.                    "RPT_LOT_OWN

*&---------------------------------------------------------------------*
*&      Form  RPT_FMT_OWN
*&---------------------------------------------------------------------*
*       Tulis hasil 3 desimal; P_TRIM = 'X': nol di belakang dibuang
*----------------------------------------------------------------------*
FORM RPT_FMT_OWN USING    P_VAL  TYPE QAMR-MITTELWERT
                          P_TRIM TYPE C
                 CHANGING P_OUT  TYPE C.
  WRITE P_VAL TO P_OUT EXPONENT 0 DECIMALS 3 LEFT-JUSTIFIED.
  IF P_TRIM = 'X'.
    SHIFT P_OUT RIGHT DELETING TRAILING ' 0'.
    SHIFT P_OUT RIGHT DELETING TRAILING ' .,'.
    SHIFT P_OUT LEFT DELETING LEADING ' '.
  ENDIF.
ENDFORM.                    "RPT_FMT_OWN

*&---------------------------------------------------------------------*
*&      Form  RPT_SHOW_LOT
*&---------------------------------------------------------------------*
*       09/12/2026: popup semua inspection lot penyusun Value MIC
*       (isi dari RPT_LOT_BUILD)
*----------------------------------------------------------------------*
FORM RPT_SHOW_LOT USING PS_ALVR TYPE TY_ALVR.
  DATA: LT_OUT   TYPE TT_LOTP,
        LT_FCAT  TYPE SLIS_T_FIELDCAT_ALV,
        LS_FCAT  TYPE SLIS_FIELDCAT_ALV,
        LS_LAY   TYPE SLIS_LAYOUT_ALV,
        LV_TITLE TYPE LVC_TITLE,
        LV_DO    TYPE C LENGTH 10.

  PERFORM RPT_LOT_BUILD USING PS_ALVR CHANGING LT_OUT.
  IF LT_OUT IS INITIAL.
    MESSAGE 'Tidak ada data lot penyusun untuk baris ini.' TYPE 'S'.
    RETURN.
  ENDIF.

  DEFINE ADD_LFCAT.
    CLEAR LS_FCAT.
    LS_FCAT-FIELDNAME = &1.
    LS_FCAT-SELTEXT_S = &2.
    LS_FCAT-SELTEXT_M = &2.
    LS_FCAT-SELTEXT_L = &2.
    LS_FCAT-DDICTXT   = 'L'.
    APPEND LS_FCAT TO LT_FCAT.
  END-OF-DEFINITION.
  ADD_LFCAT 'INSLOT'  'Insp. Lot'.
  ADD_LFCAT 'ART'     'Insp. Type'.
  ADD_LFCAT 'LMATNR'  'Material Lot'.
  ADD_LFCAT 'LCHARG'  'Batch Lot'.
  ADD_LFCAT 'CHARG'   'Batch DO'.
  ADD_LFCAT 'NROLL'   'Jumlah Roll DO'.
  ADD_LFCAT 'OWNVAL'  'Hasil Lot'.
  ADD_LFCAT 'CMICMIT' 'Value'.
  ADD_LFCAT 'USED'    'Ikut Rata-rata'.
  ADD_LFCAT 'REMARK'  'Keterangan'.
  ADD_LFCAT 'MAPPING' 'Mapping for Get Insp.'.
  ADD_LFCAT 'MAPSRC'  'Sumber Mapping'.

  LV_DO = PS_ALVR-VBELN.
  SHIFT LV_DO LEFT DELETING LEADING '0'.
  CONCATENATE 'Lot Value DO' LV_DO '-' PS_ALVR-MIC '=' PS_ALVR-CMICMIT
    INTO LV_TITLE SEPARATED BY SPACE.
  CLEAR LS_LAY.
  LS_LAY-ZEBRA             = 'X'.
  LS_LAY-COLWIDTH_OPTIMIZE = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      I_GRID_TITLE          = LV_TITLE
      IS_LAYOUT             = LS_LAY
      IT_FIELDCAT           = LT_FCAT
      I_SCREEN_START_COLUMN = 5
      I_SCREEN_START_LINE   = 5
      I_SCREEN_END_COLUMN   = 160
      I_SCREEN_END_LINE     = 20
    TABLES
      T_OUTTAB              = LT_OUT
    EXCEPTIONS
      PROGRAM_ERROR         = 1
      OTHERS                = 2.
ENDFORM.                    "RPT_SHOW_LOT

*&---------------------------------------------------------------------*
*&      Form  RPT_SHOW_PRT_LOG
*&---------------------------------------------------------------------*
FORM RPT_SHOW_PRT_LOG USING PV_VBELN TYPE LIPS-VBELN.
  TYPES: BEGIN OF TY_PLOG,
           PRT_SEQ  TYPE ZLOG_PRT_COA-PRT_SEQ,
           PERNR    TYPE ZLOG_PRT_COA-PERNR,
           ENAME    TYPE PA0001-ENAME,
           USNAM    TYPE ZLOG_PRT_COA-USNAM,
           TERMINAL TYPE ZLOG_PRT_COA-TERMINAL,
           CPUDT    TYPE ZLOG_PRT_COA-CPUDT,
           CPUTM    TYPE ZLOG_PRT_COA-CPUTM,
         END OF TY_PLOG.
  DATA: LT_LOG   TYPE TT_PRT_LOG,
        LS_LOG   TYPE ZLOG_PRT_COA,
        LT_PA    TYPE TT_PRT_PA,
        LT_OUT   TYPE TABLE OF TY_PLOG,
        LS_OUT   TYPE TY_PLOG,
        LT_FCAT  TYPE SLIS_T_FIELDCAT_ALV,
        LS_FCAT  TYPE SLIS_FIELDCAT_ALV,
        LS_LAY   TYPE SLIS_LAYOUT_ALV,
        LV_TITLE TYPE LVC_TITLE,
        LV_DO    TYPE C LENGTH 10.

  SELECT * INTO TABLE LT_LOG FROM ZLOG_PRT_COA
    WHERE VBELN = PV_VBELN.
  IF LT_LOG IS INITIAL.
    MESSAGE 'Belum ada log cetak COA untuk DO ini.' TYPE 'S'.
    RETURN.
  ENDIF.
  SORT LT_LOG BY PRT_SEQ DESCENDING.
  PERFORM RPT_PRT_READ_PA USING LT_LOG CHANGING LT_PA.
  LOOP AT LT_LOG INTO LS_LOG.
    MOVE-CORRESPONDING LS_LOG TO LS_OUT.
    PERFORM RPT_PRT_ENAME USING LT_PA LS_LOG-PERNR LS_LOG-CPUDT
                          CHANGING LS_OUT-ENAME.
    APPEND LS_OUT TO LT_OUT.
  ENDLOOP.

  DEFINE ADD_FCAT.
    CLEAR LS_FCAT.
    LS_FCAT-FIELDNAME     = &1.
    LS_FCAT-REF_TABNAME   = &2.
    LS_FCAT-REF_FIELDNAME = &1.
    LS_FCAT-SELTEXT_S     = &3.
    LS_FCAT-SELTEXT_M     = &3.
    LS_FCAT-SELTEXT_L     = &3.
    LS_FCAT-DDICTXT       = 'M'.
    APPEND LS_FCAT TO LT_FCAT.
  END-OF-DEFINITION.
  ADD_FCAT 'PRT_SEQ'  'ZLOG_PRT_COA' 'Print Seq'.
  ADD_FCAT 'PERNR'    'ZLOG_PRT_COA' 'NIK'.
  ADD_FCAT 'ENAME'    'PA0001'       'Nama'.
  ADD_FCAT 'USNAM'    'ZLOG_PRT_COA' 'User'.
  ADD_FCAT 'TERMINAL' 'ZLOG_PRT_COA' 'Terminal'.
  ADD_FCAT 'CPUDT'    'ZLOG_PRT_COA' 'Tanggal'.
  ADD_FCAT 'CPUTM'    'ZLOG_PRT_COA' 'Jam'.

  LV_DO = PV_VBELN.
  SHIFT LV_DO LEFT DELETING LEADING '0'.
  CONCATENATE 'Log Print COA - DO' LV_DO INTO LV_TITLE
    SEPARATED BY SPACE.
  CLEAR LS_LAY.
  LS_LAY-ZEBRA             = 'X'.
  LS_LAY-COLWIDTH_OPTIMIZE = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      I_GRID_TITLE          = LV_TITLE
      IS_LAYOUT             = LS_LAY
      IT_FIELDCAT           = LT_FCAT
      I_SCREEN_START_COLUMN = 10
      I_SCREEN_START_LINE   = 5
      I_SCREEN_END_COLUMN   = 130
      I_SCREEN_END_LINE     = 20
    TABLES
      T_OUTTAB              = LT_OUT
    EXCEPTIONS
      PROGRAM_ERROR         = 1
      OTHERS                = 2.
ENDFORM.                    "RPT_SHOW_PRT_LOG

*&---------------------------------------------------------------------*
*&      Form  RPT_SHOW_NEWVAL_LOG
*&---------------------------------------------------------------------*
*       17/12/2026: popup riwayat override New Value dari ZLOG_COA
*----------------------------------------------------------------------*
FORM RPT_SHOW_NEWVAL_LOG USING PS_ALVR TYPE TY_ALVR.
  TYPES: BEGIN OF TY_ZLOGD,
           SEQ      TYPE ZLOG_COA-SEQ,
           VALUE1   TYPE ZLOG_COA-VALUE1,
           VALUE2   TYPE ZLOG_COA-VALUE2,
           CPUDT    TYPE ZLOG_COA-CPUDT,
           CPUTM    TYPE ZLOG_COA-CPUTM,
           USNAM    TYPE ZLOG_COA-USNAM,
           TERM1    TYPE ZLOG_COA-TERM1,
           AEDAT    TYPE ZLOG_COA-AEDAT,
           PSOTM    TYPE ZLOG_COA-PSOTM,
           AENAM    TYPE ZLOG_COA-AENAM,
           TERM2    TYPE ZLOG_COA-TERM2,
           DELETION TYPE ZLOG_COA-DELETION,
         END OF TY_ZLOGD.
  TYPES: BEGIN OF TY_UKEY,
           BNAME TYPE USER_ADDR-BNAME,
         END OF TY_UKEY.
  TYPES: BEGIN OF TY_USR,
           BNAME      TYPE USER_ADDR-BNAME,
           NAME_TEXTC TYPE USER_ADDR-NAME_TEXTC,
         END OF TY_USR.
  TYPES: BEGIN OF TY_NVLOG,
           SEQ     TYPE ZLOG_COA-SEQ,
           STATUS  TYPE C LENGTH 10,
           NEW_VAL TYPE C LENGTH 25,
           USNAM   TYPE ZLOG_COA-USNAM,
           UNAME   TYPE USER_ADDR-NAME_TEXTC,
           CPUDT   TYPE ZLOG_COA-CPUDT,
           CPUTM   TYPE ZLOG_COA-CPUTM,
           TERM1   TYPE ZLOG_COA-TERM1,
           AENAM   TYPE ZLOG_COA-AENAM,
           ANAME   TYPE USER_ADDR-NAME_TEXTC,
           AEDAT   TYPE ZLOG_COA-AEDAT,
           PSOTM   TYPE ZLOG_COA-PSOTM,
           TERM2   TYPE ZLOG_COA-TERM2,
         END OF TY_NVLOG.
  DATA: LT_LOG   TYPE STANDARD TABLE OF TY_ZLOGD,
        LS_LOG   TYPE TY_ZLOGD,
        LT_UKEY  TYPE STANDARD TABLE OF TY_UKEY,
        LS_UKEY  TYPE TY_UKEY,
        LT_USR   TYPE STANDARD TABLE OF TY_USR,
        LS_USR   TYPE TY_USR,
        LT_OUT   TYPE STANDARD TABLE OF TY_NVLOG,
        LS_OUT   TYPE TY_NVLOG,
        LT_FCAT  TYPE SLIS_T_FIELDCAT_ALV,
        LS_FCAT  TYPE SLIS_FIELDCAT_ALV,
        LS_LAY   TYPE SLIS_LAYOUT_ALV,
        LV_TITLE TYPE LVC_TITLE,
        LV_DO    TYPE C LENGTH 10,
        LV_DEC   TYPE I,
        LV_UOM   TYPE C LENGTH 30.

  SELECT SEQ VALUE1 VALUE2 CPUDT CPUTM USNAM TERM1
         AEDAT PSOTM AENAM TERM2 DELETION
    INTO TABLE LT_LOG
    FROM ZLOG_COA
    WHERE VBELN    = PS_ALVR-VBELN
      AND PRUEFLOS = PS_ALVR-ZLOT
      AND MIC      = PS_ALVR-MIC
      AND KUNNR    = PS_ALVR-KUNNR.
  IF LT_LOG IS INITIAL.
    MESSAGE 'Belum ada log override New Value untuk baris ini.'
      TYPE 'S'.
    RETURN.
  ENDIF.
  SORT LT_LOG BY SEQ DESCENDING.

  LOOP AT LT_LOG INTO LS_LOG.
    IF LS_LOG-USNAM IS NOT INITIAL.
      LS_UKEY-BNAME = LS_LOG-USNAM.
      APPEND LS_UKEY TO LT_UKEY.
    ENDIF.
    IF LS_LOG-AENAM IS NOT INITIAL.
      LS_UKEY-BNAME = LS_LOG-AENAM.
      APPEND LS_UKEY TO LT_UKEY.
    ENDIF.
  ENDLOOP.
  SORT LT_UKEY BY BNAME.
  DELETE ADJACENT DUPLICATES FROM LT_UKEY COMPARING BNAME.
  IF LT_UKEY IS NOT INITIAL.
    SELECT BNAME NAME_TEXTC INTO TABLE LT_USR
      FROM USER_ADDR
      FOR ALL ENTRIES IN LT_UKEY
      WHERE BNAME = LT_UKEY-BNAME.
    SORT LT_USR BY BNAME.
  ENDIF.

  PERFORM MICFMT USING PS_ALVR-MIC PS_ALVR-WERKS
          CHANGING LV_DEC LV_UOM.

  LOOP AT LT_LOG INTO LS_LOG.
    CLEAR LS_OUT.
    LS_OUT-SEQ   = LS_LOG-SEQ.
    IF LS_LOG-DELETION = 'X'.
      LS_OUT-STATUS = 'Diganti'.
    ELSE.
      LS_OUT-STATUS = 'Aktif'.
    ENDIF.
    IF LS_LOG-VALUE2 IS NOT INITIAL.
      LS_OUT-NEW_VAL = LS_LOG-VALUE2.
    ELSEIF LS_LOG-VALUE1 IS NOT INITIAL.
      WRITE LS_LOG-VALUE1 TO LS_OUT-NEW_VAL
        EXPONENT 0 DECIMALS LV_DEC LEFT-JUSTIFIED.
    ENDIF.
    LS_OUT-USNAM = LS_LOG-USNAM.
    IF LS_LOG-USNAM IS NOT INITIAL.
      READ TABLE LT_USR INTO LS_USR WITH KEY BNAME = LS_LOG-USNAM
        BINARY SEARCH.
      IF SY-SUBRC = 0.
        LS_OUT-UNAME = LS_USR-NAME_TEXTC.
      ENDIF.
    ENDIF.
    LS_OUT-CPUDT = LS_LOG-CPUDT.
    LS_OUT-CPUTM = LS_LOG-CPUTM.
    LS_OUT-TERM1 = LS_LOG-TERM1.
    LS_OUT-AENAM = LS_LOG-AENAM.
    IF LS_LOG-AENAM IS NOT INITIAL.
      READ TABLE LT_USR INTO LS_USR WITH KEY BNAME = LS_LOG-AENAM
        BINARY SEARCH.
      IF SY-SUBRC = 0.
        LS_OUT-ANAME = LS_USR-NAME_TEXTC.
      ENDIF.
    ENDIF.
    LS_OUT-AEDAT = LS_LOG-AEDAT.
    LS_OUT-PSOTM = LS_LOG-PSOTM.
    LS_OUT-TERM2 = LS_LOG-TERM2.
    APPEND LS_OUT TO LT_OUT.
  ENDLOOP.

  DEFINE ADD_NVFCAT.
    CLEAR LS_FCAT.
    LS_FCAT-FIELDNAME     = &1.
    LS_FCAT-REF_TABNAME   = &2.
    LS_FCAT-REF_FIELDNAME = &3.
    LS_FCAT-SELTEXT_S     = &4.
    LS_FCAT-SELTEXT_M     = &4.
    LS_FCAT-SELTEXT_L     = &4.
    LS_FCAT-DDICTXT       = 'M'.
    APPEND LS_FCAT TO LT_FCAT.
  END-OF-DEFINITION.
  ADD_NVFCAT 'SEQ'     'ZLOG_COA'  'SEQ'        'Seq'.
  ADD_NVFCAT 'STATUS'  ' '         ' '          'Status'.
  ADD_NVFCAT 'NEW_VAL' ' '         ' '          'New Value'.
  ADD_NVFCAT 'USNAM'   'ZLOG_COA'  'USNAM'      'Override By'.
  ADD_NVFCAT 'UNAME'   'USER_ADDR' 'NAME_TEXTC' 'Nama User'.
  ADD_NVFCAT 'CPUDT'   'ZLOG_COA'  'CPUDT'      'Tanggal'.
  ADD_NVFCAT 'CPUTM'   'ZLOG_COA'  'CPUTM'      'Jam'.
  ADD_NVFCAT 'TERM1'   'ZLOG_COA'  'TERM1'      'Terminal'.
  ADD_NVFCAT 'AENAM'   'ZLOG_COA'  'AENAM'      'Diganti Oleh'.
  ADD_NVFCAT 'ANAME'   'USER_ADDR' 'NAME_TEXTC' 'Nama Pengganti'.
  ADD_NVFCAT 'AEDAT'   'ZLOG_COA'  'AEDAT'      'Tgl Diganti'.
  ADD_NVFCAT 'PSOTM'   'ZLOG_COA'  'PSOTM'      'Jam Diganti'.
  ADD_NVFCAT 'TERM2'   'ZLOG_COA'  'TERM2'      'Term. Ganti'.

  LV_DO = PS_ALVR-VBELN.
  SHIFT LV_DO LEFT DELETING LEADING '0'.
  CONCATENATE 'Log Override New Value - DO' LV_DO '/' PS_ALVR-MIC
    INTO LV_TITLE SEPARATED BY SPACE.
  CLEAR LS_LAY.
  LS_LAY-ZEBRA             = 'X'.
  LS_LAY-COLWIDTH_OPTIMIZE = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      I_GRID_TITLE          = LV_TITLE
      IS_LAYOUT             = LS_LAY
      IT_FIELDCAT           = LT_FCAT
      I_SCREEN_START_COLUMN = 5
      I_SCREEN_START_LINE   = 5
      I_SCREEN_END_COLUMN   = 155
      I_SCREEN_END_LINE     = 20
    TABLES
      T_OUTTAB              = LT_OUT
    EXCEPTIONS
      PROGRAM_ERROR         = 1
      OTHERS                = 2.
ENDFORM.                    "RPT_SHOW_NEWVAL_LOG
