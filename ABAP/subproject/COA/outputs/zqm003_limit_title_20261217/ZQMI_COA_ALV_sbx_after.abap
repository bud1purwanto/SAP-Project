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
        COA_MAT LIKE MARA-MATNR,   " Kunci popup Insp. Lot (hidden)
      END OF TY_ALVR.

DATA: IT_ALVR TYPE STANDARD TABLE OF TY_ALVR WITH HEADER LINE.

* Log cetak COA: nama NIK dibaca dari PA0001 sesuai tanggal cetak
TYPES: TT_PRT_LOG TYPE STANDARD TABLE OF ZLOG_PRT_COA.
TYPES: BEGIN OF TY_PRT_PA,
         PERNR TYPE PA0001-PERNR,
         BEGDA TYPE PA0001-BEGDA,
         ENDDA TYPE PA0001-ENDDA,
         ENAME TYPE PA0001-ENAME,
       END OF TY_PRT_PA.
TYPES: TT_PRT_PA TYPE STANDARD TABLE OF TY_PRT_PA.
DATA: IT_FCATR TYPE SLIS_T_FIELDCAT_ALV.
DATA: WA_FCATR TYPE SLIS_FIELDCAT_ALV.
DATA: WA_LAYR TYPE SLIS_LAYOUT_ALV.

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
    RETURN.
  ENDIF.
  IF S_ERDAT[] IS INITIAL AND P_WERKS[] IS INITIAL.
    RETURN.
  ENDIF.
  IF S_ERDAT[] IS NOT INITIAL AND P_WERKS[] IS NOT INITIAL.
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
*&      Form  RPT_FILTER
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM RPT_FILTER.
  IF P_WERKS[] IS NOT INITIAL.
    DELETE IT_MIC1 WHERE NOT ( WERKS IN P_WERKS ).
  ENDIF.
ENDFORM.                    "RPT_FILTER

*&---------------------------------------------------------------------*
*&      Form  RPT_BUILD
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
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
        END OF LT_ZLOG.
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
    SELECT VBELN PRUEFLOS MIC KUNNR SEQ VALUE1 VALUE2
      INTO TABLE LT_ZLOG
      FROM ZLOG_COA
      FOR ALL ENTRIES IN LT_ZKEY
      WHERE VBELN = LT_ZKEY-VBELN
        AND PRUEFLOS = LT_ZKEY-PRUEFLOS
        AND MIC = LT_ZKEY-MIC
        AND DELETION NE 'X'.
    SORT LT_ZLOG BY VBELN PRUEFLOS MIC KUNNR SEQ.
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
    CLEAR: LT_KUNNR, LT_ZLOG.
    READ TABLE LT_KUNNR WITH KEY VBELN = IT_MIC1-VBELN
      BINARY SEARCH.
    IF SY-SUBRC = 0.
      READ TABLE LT_ZLOG WITH KEY VBELN = IT_MIC1-VBELN
                                 PRUEFLOS = LV_ZLOT
                                 MIC = IT_MIC1-COA_MIC
                                 KUNNR = LT_KUNNR-KUNNR
        BINARY SEARCH.
      IF SY-SUBRC = 0.
        IF LT_ZLOG-VALUE2 IS NOT INITIAL.
          IT_ALVR-NEW_VALUE = LT_ZLOG-VALUE2.
        ELSEIF LT_ZLOG-VALUE1 IS NOT INITIAL.
          WRITE LT_ZLOG-VALUE1 TO IT_ALVR-NEW_VALUE
            EXPONENT 0 DECIMALS LV_DEC LEFT-JUSTIFIED.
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
  SORT IT_ALVR BY VBELN POSNR NUM MIC.
  PERFORM RPT_PRT_LAST.
ENDFORM.                    "RPT_BUILD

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
  WA_FCATR-SELTEXT_M = P_T.
  WA_FCATR-SELTEXT_L = P_T.
  WA_FCATR-SELTEXT_S = P_T.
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
  WA_FCATR-HOTSPOT = 'X'.
  MODIFY IT_FCATR FROM WA_FCATR TRANSPORTING HOTSPOT
    WHERE FIELDNAME = 'PRT_LAST' OR FIELDNAME = 'INS'.
  CLEAR WA_LAYR.
  WA_LAYR-ZEBRA = 'X'.
  WA_LAYR-COLWIDTH_OPTIMIZE = 'X'.
  " 17/12/2026: judul layar ALV ZQM003 (bukan judul program ZQM002)
  SY-TITLE = 'Report Certificate of Analysis'.
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      I_CALLBACK_PROGRAM      = SY-REPID
      I_CALLBACK_USER_COMMAND = 'RPT_USER_COMMAND'
      IS_LAYOUT               = WA_LAYR
      IT_FIELDCAT             = IT_FCATR
    TABLES
      T_OUTTAB                = IT_ALVR
    EXCEPTIONS
      PROGRAM_ERROR           = 1
      OTHERS                  = 2.
ENDFORM.                    "RPT_DISPLAY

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
      PERFORM RPT_SHOW_LOT USING IT_ALVR.
  ENDCASE.
ENDFORM.                    "RPT_USER_COMMAND
*&---------------------------------------------------------------------*
*&      Form  RPT_SHOW_LOT
*&---------------------------------------------------------------------*
*       09/12/2026: popup semua inspection lot penyusun Value MIC
*       (DO + material COA + MIC), ikut/tidak ikut rata-rata, beserta
*       mapping tahap ZMAP_COA (customer dulu, tanpa itu umum)
*----------------------------------------------------------------------*
FORM RPT_SHOW_LOT USING PS_ALVR TYPE TY_ALVR.
  TYPES: BEGIN OF TY_LOTP,
           INSLOT  TYPE QALS-PRUEFLOS,
           ART     TYPE QALS-ART,
           LMATNR  TYPE QALS-MATNR,
           LCHARG  TYPE QALS-CHARG,
           CHARG   TYPE LIPS-CHARG,
           NROLL   TYPE I,
           CMICMIT TYPE C LENGTH 20,
           USED    TYPE C LENGTH 5,
           REMARK  TYPE C LENGTH 50,
           MAPPING TYPE ZMAP_COA-MAPPING,
           MAPSRC  TYPE C LENGTH 20,
         END OF TY_LOTP.
  TYPES: BEGIN OF TY_QL,
           PRUEFLOS TYPE QALS-PRUEFLOS,
           ART      TYPE QALS-ART,
           MATNR    TYPE QALS-MATNR,
           CHARG    TYPE QALS-CHARG,
         END OF TY_QL.
  DATA: LT_OUT   TYPE TABLE OF TY_LOTP,
        LS_OUT   TYPE TY_LOTP,
        LS_LOT   TYPE TY_AVGLOT,
        LS_GRP   TYPE TY_AVGLOT,
        LT_QL    TYPE TABLE OF TY_QL,
        LS_QL    TYPE TY_QL,
        LT_FCAT  TYPE SLIS_T_FIELDCAT_ALV,
        LS_FCAT  TYPE SLIS_FIELDCAT_ALV,
        LS_LAY   TYPE SLIS_LAYOUT_ALV,
        LV_TITLE TYPE LVC_TITLE,
        LV_DO    TYPE C LENGTH 10,
        LV_KEY   TYPE C LENGTH 12,
        LV_KUNNR TYPE LIKP-KUNAG,
        LV_CUSON TYPE C,
        LV_MAP   TYPE ZMAP_COA-MAPPING.

  LOOP AT GT_AVGLOT INTO LS_LOT WHERE VBELN   = PS_ALVR-VBELN
                                  AND COA_MAT = PS_ALVR-COA_MAT
                                  AND MIC     = PS_ALVR-MIC.
    EXIT.
  ENDLOOP.
  IF SY-SUBRC <> 0.
    MESSAGE 'Tidak ada data lot penyusun untuk baris ini.' TYPE 'S'.
    RETURN.
  ENDIF.

  SELECT SINGLE KUNAG INTO LV_KUNNR FROM LIKP
    WHERE VBELN = PS_ALVR-VBELN.
  PERFORM CUS_MAP_ON USING LS_LOT-MATNR LV_KUNNR CHANGING LV_CUSON.

  LOOP AT GT_AVGLOT INTO LS_LOT WHERE VBELN   = PS_ALVR-VBELN
                                  AND COA_MAT = PS_ALVR-COA_MAT
                                  AND MIC     = PS_ALVR-MIC
                                  AND INSLOT IS NOT INITIAL.
    LS_QL-PRUEFLOS = LS_LOT-INSLOT.
    APPEND LS_QL TO LT_QL.
  ENDLOOP.
  IF LT_QL IS NOT INITIAL.
    SELECT PRUEFLOS ART MATNR CHARG INTO TABLE LT_QL FROM QALS
      FOR ALL ENTRIES IN LT_QL
      WHERE PRUEFLOS = LT_QL-PRUEFLOS.
    SORT LT_QL BY PRUEFLOS.
  ENDIF.

  LOOP AT GT_AVGLOT INTO LS_LOT WHERE VBELN   = PS_ALVR-VBELN
                                  AND COA_MAT = PS_ALVR-COA_MAT
                                  AND MIC     = PS_ALVR-MIC.
    CLEAR LS_OUT.
    LS_OUT-INSLOT  = LS_LOT-INSLOT.
    LS_OUT-CHARG   = LS_LOT-CHARG.
    LS_OUT-NROLL   = LS_LOT-NROLL.
    LS_OUT-CMICMIT = LS_LOT-CMICMIT.
    READ TABLE LT_QL INTO LS_QL WITH KEY PRUEFLOS = LS_LOT-INSLOT
      BINARY SEARCH.
    IF SY-SUBRC = 0.
      LS_OUT-ART    = LS_QL-ART.
      LS_OUT-LMATNR = LS_QL-MATNR.
      LS_OUT-LCHARG = LS_QL-CHARG.
    ENDIF.
    IF LS_LOT-USED = 'X'.
      LS_OUT-USED = 'Ya'.
      IF LS_LOT-KEYLOT IS NOT INITIAL AND LS_LOT-KEYLOT <> LS_LOT-INSLOT.
        LS_OUT-REMARK = 'Nilai = rata-rata SR sibling satu JR'.
      ENDIF.
    ELSE.
      LS_OUT-USED = 'Tidak'.
      IF LS_LOT-INSLOT IS INITIAL.
        LS_OUT-REMARK = 'MIC tidak ada di lot tahap mapping'.
      ELSEIF LS_LOT-CMICMIT = '0'.
        LS_OUT-REMARK = 'Belum ada hasil'.
      ELSE.
        " lot yang benar-benar dihitung untuk grup JR yang sama
        LV_KEY = LS_LOT-KEYLOT.
        LOOP AT GT_AVGLOT INTO LS_GRP WHERE VBELN   = LS_LOT-VBELN
                                        AND COA_MAT = LS_LOT-COA_MAT
                                        AND MIC     = LS_LOT-MIC
                                        AND KEYLOT  = LS_LOT-KEYLOT
                                        AND USED    = 'X'.
          LV_KEY = LS_GRP-INSLOT.
          EXIT.
        ENDLOOP.
        SHIFT LV_KEY LEFT DELETING LEADING '0'.
        CONCATENATE 'Satu grup JR, sudah dihitung lewat lot' LV_KEY
          INTO LS_OUT-REMARK SEPARATED BY SPACE.
      ENDIF.
    ENDIF.
    CLEAR LV_MAP.
    IF LV_KUNNR IS NOT INITIAL.
      SELECT SINGLE MAPPING INTO LV_MAP FROM ZMAP_COA
        WHERE MATNR    = LS_LOT-MATNR
          AND MIC      = LS_LOT-BATCH_MIC
          AND KUNNR    = LV_KUNNR
          AND DELETION NE 'X'.
      IF SY-SUBRC = 0.
        LS_OUT-MAPSRC = 'Customer'.
      ENDIF.
    ENDIF.
    IF LS_OUT-MAPSRC IS INITIAL AND LV_CUSON IS INITIAL.
      SELECT SINGLE MAPPING INTO LV_MAP FROM ZMAP_COA
        WHERE MATNR    = LS_LOT-MATNR
          AND MIC      = LS_LOT-BATCH_MIC
          AND KUNNR    = ' '
          AND DELETION NE 'X'.
      IF SY-SUBRC = 0.
        LS_OUT-MAPSRC = 'Umum'.
      ENDIF.
    ENDIF.
    LS_OUT-MAPPING = LV_MAP.
    APPEND LS_OUT TO LT_OUT.
  ENDLOOP.
  SORT LT_OUT BY USED DESCENDING INSLOT ASCENDING.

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