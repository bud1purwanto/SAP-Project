*&---------------------------------------------------------------------*
*&  Include           ZQMI_COA_F01
*&---------------------------------------------------------------------*
INITIALIZATION.
  MOVE 'Program Information' TO INFO.
  GV_POPT = 'Export COA Header'.
  GV_LCUS = 'Customer Name'.
  GV_LPO = 'PO Number'.
  GV_LPI = 'PI Number'.
  GV_LPRD = 'Product'.
  GV_LQTY = 'Quantity'.
  GV_LCONT = 'Container Number'.
  GV_LDDAT = 'Delivery Date'.
  GV_LTHK = 'Thickness'.
  GV_LGRM = 'Grammage'.
  GV_LRAW = 'Raw Material Code'.
  GV_LLC = 'LC Number'.
  GV_LWID = 'Width'.
  GV_LSHP = 'Date Goods Shipped'.
  GV_LPRT = '#Part'.
  GV_LMFR = 'Manufacturer'.
  GV_LLIF = 'Shelf Life'.
  GV_BLT = 'Batch List'.
  GV_BLQ = 'Pilih proses Batch List Excel:'.
  GV_BLO = 'Open'.
  GV_BLS = 'Save As'.
  GV_BLB = 'Open And Save'.
  GV_BLH = 'Tampilkan Header'.

* Cache format MIC dari master QPMK: decimal places (STELLEN) + unit, per MIC
* dan per plant. Dibaca sekali per kombinasi lalu dilayani dari memori.
* Dinamis penuh - MIC baru otomatis ikut tanpa perlu ubah kode.
  TYPES: BEGIN OF TY_MICFMT,
           MKMNR   TYPE QPMK-MKMNR,
           WERKS   TYPE QPMK-WERKS,
           STELLEN TYPE QPMK-STELLEN,
           UOM     TYPE QPMK-MASSEINHSW,
         END OF TY_MICFMT.
  DATA: GT_MICFMT TYPE TABLE OF TY_MICFMT,
        GS_MICFMT TYPE TY_MICFMT.
  DATA: GV_DEC TYPE I,
        GV_UOM TYPE QPMK-MASSEINHSW.

* Cache hasil rata-rata JR per mother roll (enhancement 18/07/2026).
  TYPES: BEGIN OF TY_JRAVG,
           INSLOT TYPE QALS-PRUEFLOS,
           MIC    TYPE QAMV-VERWMERKM,
           ISJR   TYPE C,
           VAL    TYPE QAMR-MITTELWERT,
           CNT    TYPE I,
           REFLOT TYPE QALS-PRUEFLOS,  " lot JR sebelumnya (popup)
         END OF TY_JRAVG.
  DATA: GT_JRAVG TYPE TABLE OF TY_JRAVG,
        GS_JRAVG TYPE TY_JRAVG.
  TYPES: BEGIN OF TY_BARAVG,
           VBELN TYPE LIPS-VBELN,
           MIC   TYPE QAMV-VERWMERKM,
           VAL   TYPE QAMR-MITTELWERT,
           CNT   TYPE I,
         END OF TY_BARAVG.
* 23/12/2026: lot sumber nilai barrier per DO (popup Insp. Lot ZQM003)
  TYPES: BEGIN OF TY_BARLOT,
           VBELN TYPE LIPS-VBELN,
           MIC   TYPE QAMV-VERWMERKM,
           LOT   TYPE QALS-PRUEFLOS,
           VAL   TYPE QAMR-MITTELWERT,
         END OF TY_BARLOT.
  DATA: GT_BARLOT TYPE STANDARD TABLE OF TY_BARLOT,
        GS_BARLOT TYPE TY_BARLOT.
* 23/12/2026: MIC mapping yang tidak ada di lot tahapnya + lot tahap itu
* (kosong = lot tidak ditemukan). Hanya keterangan popup Insp. Lot ZQM003
  TYPES: BEGIN OF TY_NOMIC,
           VBELN TYPE LIPS-VBELN,
           MATNR TYPE LIPS-MATNR,
           MIC   TYPE QAMV-VERWMERKM,
           LOT   TYPE QALS-PRUEFLOS,
         END OF TY_NOMIC.
  DATA: GT_NOMIC TYPE SORTED TABLE OF TY_NOMIC
          WITH UNIQUE KEY VBELN MATNR MIC LOT,
        GS_NOMIC TYPE TY_NOMIC.
  DATA: GT_BARAVG TYPE TABLE OF TY_BARAVG,
        GS_BARAVG TYPE TY_BARAVG.
* Cache hasil rata-rata SR Convert (enhancement 28/07/2026).
  TYPES: BEGIN OF TY_LOT_AVG,
             INSLOT     TYPE QALS-PRUEFLOS,
             MERKNR     TYPE QAMR-MERKNR,
             MITTELWERT TYPE QAMR-MITTELWERT,
             ANZWERTG   TYPE QAMR-ANZWERTG,
             REPLOT     TYPE QALS-PRUEFLOS,  " lot perwakilan grup JR
           END OF TY_LOT_AVG.
  DATA: GT_LOT_AVG TYPE TABLE OF TY_LOT_AVG,
        GS_LOT_AVG TYPE TY_LOT_AVG.
* Fix 19/10/2026 (QM04): kunci rata-rata per DO utk roll yg nilainya
* dari rata-rata sibling SR (1 grup JR = 1 kunci). INSLOT tidak diubah.
  TYPES: BEGIN OF TY_AVGKEY,
           VBELN  TYPE LIPS-VBELN,
           CHARG  TYPE LIPS-CHARG,
           MIC    TYPE QAMV-VERWMERKM,
           KEYLOT TYPE QALS-PRUEFLOS,
         END OF TY_AVGKEY.
  DATA: GT_AVGKEY TYPE STANDARD TABLE OF TY_AVGKEY,
        GS_AVGKEY TYPE TY_AVGKEY.
* 09/12/2026: lot penyusun rata-rata Value per DO + material COA + MIC
* (popup kolom Insp. Lot ZQM003). Diisi di blok rata-rata GET_DATA.
  TYPES: BEGIN OF TY_AVGLOT,
           VBELN     TYPE LIPS-VBELN,
           COA_MAT   TYPE MARA-MATNR,
           MIC       TYPE QAMV-VERWMERKM,
           INSLOT    TYPE QALS-PRUEFLOS,
           MATNR     TYPE LIPS-MATNR,
           BATCH_MIC TYPE QAMV-VERWMERKM,
           CHARG     TYPE LIPS-CHARG,
           NROLL     TYPE I,
           CMICMIT   TYPE C LENGTH 20,
           USED      TYPE C LENGTH 1,
           KEYLOT    TYPE QALS-PRUEFLOS,
         END OF TY_AVGLOT.
  DATA: GT_AVGLOT TYPE STANDARD TABLE OF TY_AVGLOT,
        GS_AVGLOT TYPE TY_AVGLOT.
  DATA: LOT_SR_CONV2 TYPE QALS-PRUEFLOS.
  DATA: BEGIN OF GS_SIBLOT,
          LOT TYPE QALS-PRUEFLOS,
        END OF GS_SIBLOT.
* Multi-level converting (16/10/2026): lot silsilah penuh per roll DO
* bila JR Base hasil trace 2 tingkat ternyata JR Converting juga.
  TYPES: BEGIN OF TY_MT_LOT,
           STAGE TYPE C LENGTH 2,          " 'SR' / 'JR'
           LOT   TYPE QALS-PRUEFLOS,
         END OF TY_MT_LOT.
  DATA: GT_MT_LOT TYPE STANDARD TABLE OF TY_MT_LOT,
        GS_MT_LOT TYPE TY_MT_LOT.
* Perf 07/12/2026 (DO PRD 85462027/28, SS multi-level): cache hasil
* ZQM_GET_BATCH_JR_BY_SR / ZQM_GET_BATCH_SR_BY_JR per batch, CABN untuk
* T_CABN (dibaca sekali, diteruskan ke rekursi FM), dan blok rata-rata
* SR sibling GET_MIC per pasangan lot SR Conv. Di-reset tiap GET_DATA.
  TYPES: BEGIN OF TY_JRBYSR,
           CHARG_S TYPE CHARG_D,
           CHARG_J TYPE CHARG_D,
         END OF TY_JRBYSR.
  DATA: GT_JRBYSR TYPE HASHED TABLE OF TY_JRBYSR
          WITH UNIQUE KEY CHARG_S,
        GS_JRBYSR TYPE TY_JRBYSR.
  TYPES: TY_SR_TAB TYPE STANDARD TABLE OF ZQM_GET_BATCH_SR
           WITH DEFAULT KEY.
  TYPES: BEGIN OF TY_SRBYJR,
           CHARGJR TYPE CHARG_D,
           SR      TYPE TY_SR_TAB,
         END OF TY_SRBYJR.
  DATA: GT_SRBYJR TYPE HASHED TABLE OF TY_SRBYJR
          WITH UNIQUE KEY CHARGJR,
        GS_SRBYJR TYPE TY_SRBYJR.
  DATA: GT_SRJR_CABN TYPE STANDARD TABLE OF CABN.
  TYPES: BEGIN OF TY_SRAVG_DONE,
           LOT1 TYPE QALS-PRUEFLOS,
           LOT2 TYPE QALS-PRUEFLOS,
         END OF TY_SRAVG_DONE.
  DATA: GT_SRAVG_DONE TYPE HASHED TABLE OF TY_SRAVG_DONE
          WITH UNIQUE KEY LOT1 LOT2,
        GS_SRAVG_DONE TYPE TY_SRAVG_DONE.
  DATA: GT_MT_SNGL TYPE SORTED TABLE OF CHARG_D
          WITH UNIQUE KEY TABLE_LINE.     " JR Base non multi-level
  DATA: GV_IND_OFF TYPE I,
        GV_IND_TOT TYPE I.

AT SELECTION-SCREEN.
  IF SY-UCOMM = 'INFO'.
    PERFORM F_PROG_INFO USING V_PROG.
  ENDIF.

INITIALIZATION.
  " Perf 07/12/2026: CABN untuk T_CABN ZQM_GET_BATCH_SR_BY_JR, sekali
  " per transaksi (contoh ZQMI_BARRIER_PASS_FAIL).
  SELECT * FROM CABN INTO TABLE GT_SRJR_CABN
    WHERE ATNAM IN ('ZZDERIVATIVEMS', 'ZZPOSITIONMS',
                    'ZZDERIVATIVESS', 'ZZPOSITIONSS',
                    'ZZCRITERIA', 'ZZWIDTH').
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING
      INPUT  = 'ZZNOMORROLL'
    IMPORTING
      OUTPUT = ATINN_ROLL.
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING
      INPUT  = 'ZZCODE'
    IMPORTING
      OUTPUT = ATINN_CODE.

  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING
      INPUT  = 'ZZWIDTH'
    IMPORTING
      OUTPUT = ATINN_WIDTH.

  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING
      INPUT  = 'ZZLENGTH'
    IMPORTING
      OUTPUT = ATINN_LENGTH.

AT SELECTION-SCREEN OUTPUT.
  " 01/12/2026: judul layar seleksi sesuai tcode (program dipakai 2 tcode)
  IF SY-DYNNR = '1000'.
    IF SY-TCODE = 'ZQM003'.
      " 17/12/2026: SY-TITLE tidak dipakai layar seleksi -> GUI title
      SET TITLEBAR 'T0003'.        " Report Certificate of Analysis
    ELSE.
      SY-TITLE = 'Print Certificate of Analysis & Batch List'.
    ENDIF.
  ENDIF.

  IF SY-DYNNR = '9000' OR SY-DYNNR = '9001'.
    DATA: LT_EXCL_9000 TYPE TABLE OF SY-UCOMM,
          LV_EXCL_UCOMM TYPE SY-UCOMM.
    CLEAR LT_EXCL_9000.
    LV_EXCL_UCOMM = 'NONE'. APPEND LV_EXCL_UCOMM TO LT_EXCL_9000. " Tombol Check
    LV_EXCL_UCOMM = 'SPOS'. APPEND LV_EXCL_UCOMM TO LT_EXCL_9000. " Tombol Save Variant (Disket)
    LV_EXCL_UCOMM = 'GET '. APPEND LV_EXCL_UCOMM TO LT_EXCL_9000. " Tombol Get Variant
    LV_EXCL_UCOMM = 'PRIN'. APPEND LV_EXCL_UCOMM TO LT_EXCL_9000. " Tombol Print
    LV_EXCL_UCOMM = 'SJOB'. APPEND LV_EXCL_UCOMM TO LT_EXCL_9000. " Tombol Background Job (Jam centang)
    LV_EXCL_UCOMM = 'VDEL'. APPEND LV_EXCL_UCOMM TO LT_EXCL_9000. " Tombol Delete Variant
    LV_EXCL_UCOMM = 'VSHO'. APPEND LV_EXCL_UCOMM TO LT_EXCL_9000. " Tombol Show Variant
    CALL FUNCTION 'RS_SET_SELSCREEN_STATUS'
      EXPORTING
        P_STATUS  = '%_CSP'
      TABLES
        P_EXCLUDE = LT_EXCL_9000.
  ENDIF.

  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'R03'.
      IF SY-TCODE = 'ZQM003' OR SY-TCODE = 'SE38'.
        SCREEN-ACTIVE = 1.
      ELSE.
        SCREEN-ACTIVE = 0.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.
    IF SY-TCODE = 'ZQM003'.
      " ZQM003: DO atau Delivery Date wajib salah satu (cek di START-OF-SELECTION)
    ELSE.
      IF SCREEN-NAME = 'P_VBELN-LOW'.
        SCREEN-REQUIRED = '1'.
        MODIFY SCREEN.
      ENDIF.
    ENDIF.
  ENDLOOP.

START-OF-SELECTION.
  IF SY-TCODE = 'ZQM003'.
    " 17/12/2026: tanpa DO, Delivery Date wajib & maks. 7 hari
    DATA LV_RNG_OK TYPE C.
    PERFORM RPT_CHECK_DATE_RANGE CHANGING LV_RNG_OK.
    IF LV_RNG_OK IS INITIAL.
      EXIT.
    ENDIF.
    GV_IND_OFF = 1.
    GV_IND_TOT = 8.
    PERFORM RPT_PRESELECT.
    PERFORM GET_DATA.
    PERFORM RPT_FILTER.
    PERFORM RPT_BUILD.
    PERFORM RPT_DISPLAY.
  ELSEIF P_VBELN IS INITIAL.
    MESSAGE 'Nomor ODO (Delivery) WAJIB diisi! Meski ingin filter by Batch/Roll, ODO tetap wajib diisi agar SAP tidak Time-Out.' TYPE 'I'.
  ELSE.
    GV_IND_OFF = 0.
    GV_IND_TOT = 6.
    CLEAR IT_DATA. REFRESH IT_DATA.
    PERFORM GET_DATA.
    IF IT_DATA[] IS INITIAL.
      MESSAGE 'DO tidak ditemukan atau tidak ada item sesuai filter.' TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    SORT IT_DATA BY VBELN ITEM_SORT COA_MAT NUMMIC NUM ASCENDING
                    MIC ASCENDING CHK DESCENDING.
    CALL SCREEN 0100.
  ENDIF.

*&---------------------------------------------------------------------*
*&      Form  get_data
*&----------------------------------------------------AAA-----------------*
*       text
*----------------------------------------------------------------------*
FORM GET_DATA.
  DATA: LV_IND_TOT TYPE I,
        LV_IND_IDX TYPE I,
        LV_IND_PRC TYPE I.
  PERFORM RPT_RESET_NOMAP.
  IF GV_IND_TOT <= 0.
    GV_IND_OFF = 0.
    GV_IND_TOT = 6.
  ENDIF.
  LV_IND_PRC = GV_IND_OFF + 1.
  PERFORM SET_INDICATOR USING 1 1 LV_IND_PRC GV_IND_TOT 'Getting Delivery and Batch Data...'.
  DATA : TEXT1 TYPE C LENGTH 25,
         TEXT2 TYPE C LENGTH 30,
         INSPOPER TYPE BAPI2045L2-INSPOPER,
         ROLL TYPE C LENGTH 10,
         LV_KUNNR LIKE ZMAP_COA-KUNNR.

  TYPES: BEGIN OF TY_COA_MAP,
           VBELN       TYPE LIPS-VBELN,
           MATNR       TYPE ZMAP_COA-MATNR,
           MIC         TYPE ZMAP_COA-MIC,
           LOWER_LIMIT TYPE ZMAP_COA-LOWER_LIMIT,
           UPPER_LIMIT TYPE ZMAP_COA-UPPER_LIMIT,
           SEQ_NO      TYPE ZMAP_COA-SEQ_NO,
         END OF TY_COA_MAP.
  DATA: LT_COA_MAP TYPE STANDARD TABLE OF TY_COA_MAP,
        LS_COA_MAP TYPE TY_COA_MAP.


  DATA : R_PSTYV TYPE RANGE OF LIPS-PSTYV,
         WA_PSTYV LIKE LINE OF R_PSTYV,
         IT_ZMAP_DELIV TYPE STANDARD TABLE OF ZMAP_TYPE WITH HEADER LINE.

  CLEAR : TEXT1, TEXT2,ROLL, R_PSTYV, IT_ZMAP_DELIV.
  REFRESH : R_PSTYV, IT_ZMAP_DELIV.

  SELECT PROG TYPE VALUE INTO CORRESPONDING FIELDS OF TABLE IT_ZMAP_DELIV FROM ZMAP_TYPE
    WHERE PROG = SY-CPROG AND TYPE = 'ITEM CATEGORY'.
  LOOP AT IT_ZMAP_DELIV.
    WA_PSTYV-SIGN = 'I'.
    WA_PSTYV-OPTION = 'EQ'.
    WA_PSTYV-LOW = IT_ZMAP_DELIV-VALUE.
    APPEND WA_PSTYV TO R_PSTYV.
  ENDLOOP.
  IF R_PSTYV[] IS INITIAL.
    WA_PSTYV-SIGN = 'I'. WA_PSTYV-OPTION = 'EQ'. WA_PSTYV-LOW = 'ZB'. APPEND WA_PSTYV TO R_PSTYV.
  ENDIF.

  IF P_CHARG IS INITIAL AND P_ATWRT IS NOT INITIAL.


    SELECT OBJEK INTO WA_OBJEK-OBJEK
      FROM  AUSP
      WHERE AUSP~ATINN = ATINN_ROLL
      AND AUSP~ATWRT IN P_ATWRT"-LOW "= '4 PEE 5 010103'
      %_HINTS ORACLE 'INDEX("AUSP~N1")'.
      APPEND WA_OBJEK TO IT_OBJEK.
    ENDSELECT.

    IF IT_OBJEK[] IS NOT INITIAL.
      " Extract unique CHARG to fetch LIPS
      DATA: IT_CHARG_TMP LIKE TABLE OF WA_OBJEK WITH HEADER LINE.
      IT_CHARG_TMP[] = IT_OBJEK[].
      LOOP AT IT_OBJEK INTO WA_OBJEK.
        SELECT SINGLE INOB~OBJEK INTO WA_OBJEK-IOBJEK
        FROM  INOB
        WHERE CUOBJ = WA_OBJEK-OBJEK.
        SPLIT WA_OBJEK-IOBJEK AT SPACE INTO TEXT1 TEXT2.
        CONDENSE: TEXT1,TEXT2.
        WA_OBJEK-OBJ = TEXT1.
        WA_OBJEK-CHARG = TEXT2.
        MODIFY IT_OBJEK FROM WA_OBJEK.
      ENDLOOP.

      IF IT_OBJEK[] IS NOT INITIAL.
        SELECT VBELN POSNR CHARG MATNR WERKS UECHA
          INTO CORRESPONDING FIELDS OF TABLE IT_DATA
          FROM LIPS
          FOR ALL ENTRIES IN IT_OBJEK
          WHERE VBELN IN P_VBELN
            AND POSNR IN P_POSNR
            AND MATNR IN P_MATNR
            AND CHARG = IT_OBJEK-CHARG
            AND PSTYV IN R_PSTYV
            AND WERKS IN P_WERKS.

        IF P_POSNR-LOW IS NOT INITIAL.
          SELECT VBELN POSNR CHARG MATNR WERKS UECHA
            APPENDING CORRESPONDING FIELDS OF TABLE IT_DATA
            FROM LIPS
            FOR ALL ENTRIES IN IT_OBJEK
            WHERE VBELN IN P_VBELN
              AND UECHA IN P_POSNR
              AND MATNR IN P_MATNR
              AND CHARG = IT_OBJEK-CHARG
              AND PSTYV IN R_PSTYV
              AND WERKS IN P_WERKS.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
    SELECT VBELN POSNR CHARG MATNR WERKS UECHA
      INTO CORRESPONDING FIELDS OF TABLE IT_DATA
      FROM LIPS
      WHERE VBELN IN P_VBELN
        AND POSNR IN P_POSNR
        AND MATNR IN P_MATNR
        AND CHARG IN P_CHARG
        AND PSTYV IN R_PSTYV
        AND WERKS IN P_WERKS.

    IF P_POSNR-LOW IS NOT INITIAL.
      SELECT VBELN POSNR CHARG MATNR WERKS UECHA
        APPENDING CORRESPONDING FIELDS OF TABLE IT_DATA
        FROM LIPS
        WHERE VBELN IN P_VBELN
          AND UECHA IN P_POSNR
          AND MATNR IN P_MATNR
          AND CHARG IN P_CHARG
          AND PSTYV IN R_PSTYV
          AND WERKS IN P_WERKS.
    ENDIF.
  ENDIF.
  DELETE IT_DATA WHERE CHARG IS INITIAL.

  " Enhancement: Group by Material (Representative Batch)
  " SORT IT_DATA BY VBELN MATNR CHARG.
  " DELETE ADJACENT DUPLICATES FROM IT_DATA COMPARING VBELN MATNR.

  " ----------------------------------------------------------------------
  " PHASE 1 & 2: BULK CHARACTERISTIC EXTRACTION
  " ----------------------------------------------------------------------
  CLEAR IT_BATCH_COLLECT. REFRESH IT_BATCH_COLLECT.



  LOOP AT IT_DATA.
    IT_BATCH_COLLECT-MATNR = IT_DATA-MATNR.
    IT_BATCH_COLLECT-CHARG = IT_DATA-CHARG.
    APPEND IT_BATCH_COLLECT.
  ENDLOOP.

  SORT IT_BATCH_COLLECT BY MATNR CHARG.
  DELETE ADJACENT DUPLICATES FROM IT_BATCH_COLLECT COMPARING MATNR CHARG.

  CLEAR IT_INOB. REFRESH IT_INOB.
  CLEAR IT_AUSP. REFRESH IT_AUSP.
  CLEAR IT_TEMP_OBJEK. REFRESH IT_TEMP_OBJEK.

  IF IT_BATCH_COLLECT[] IS NOT INITIAL.
    LOOP AT IT_BATCH_COLLECT.
      IT_TEMP_OBJEK-OBJEK = IT_BATCH_COLLECT-MATNR.
      IT_TEMP_OBJEK-OBJEK+18(10) = IT_BATCH_COLLECT-CHARG.
      APPEND IT_TEMP_OBJEK.
    ENDLOOP.

    SELECT CUOBJ OBJEK INTO TABLE IT_INOB_RAW
      FROM INOB
      FOR ALL ENTRIES IN IT_TEMP_OBJEK
      WHERE OBJEK = IT_TEMP_OBJEK-OBJEK
        AND OBTAB = 'MCH1'.

    LOOP AT IT_INOB_RAW.
      IT_INOB-CUOBJ = IT_INOB_RAW-CUOBJ.
      IT_INOB-OBJEK = IT_INOB_RAW-CUOBJ.
      IT_INOB-MATNR = IT_INOB_RAW-OBJEK(18).
      IT_INOB-CHARG = IT_INOB_RAW-OBJEK+18(10).
      APPEND IT_INOB.
    ENDLOOP.
    SORT IT_INOB BY MATNR CHARG.
  ENDIF.

  IF GV_ATINN_ALIAS IS INITIAL.
    CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
      EXPORTING
        INPUT  = 'ZZALIAS'
      IMPORTING
        OUTPUT = GV_ATINN_ALIAS.
  ENDIF.
  IF IT_INOB[] IS NOT INITIAL.
    SELECT OBJEK ATINN ATWRT ATFLV INTO TABLE IT_AUSP
      FROM AUSP
      FOR ALL ENTRIES IN IT_INOB
      WHERE OBJEK = IT_INOB-OBJEK
        AND ( ATINN = ATINN_ROLL OR ATINN = ATINN_CODE OR
              ATINN = ATINN_WIDTH OR ATINN = ATINN_LENGTH OR
              ATINN = GV_ATINN_ALIAS )
        AND KLART = '023'.
    SORT IT_AUSP BY OBJEK ATINN.
  ENDIF.

  " ----------------------------------------------------------------------
  " PHASE 3: ALV POPULATION
  " ----------------------------------------------------------------------
  REFRESH GT_LOT_AVG.
  REFRESH GT_AVGKEY.
  REFRESH: GT_AVGLOT, GT_NOMIC.
  " Perf 07/12/2026: cache trace JR/SR + rata-rata SR per run
  REFRESH: GT_JRBYSR, GT_SRBYJR, GT_SRAVG_DONE.
  " Alias COA: tentukan jalur per roll (ALIAS / as-is / fallback)
  REFRESH GT_TTAMIC.
  LV_IND_PRC = GV_IND_OFF + 2.
  PERFORM SET_INDICATOR USING 1 1 LV_IND_PRC GV_IND_TOT 'Resolving Alias and Mapping COA...'.
  PERFORM ALIAS_RESOLVE.
  LV_IND_PRC = GV_IND_OFF + 3.
  DESCRIBE TABLE IT_DATA LINES LV_IND_TOT.
  LOOP AT IT_DATA.
    LV_IND_IDX = SY-TABIX.
    PERFORM SET_INDICATOR USING LV_IND_IDX LV_IND_TOT LV_IND_PRC GV_IND_TOT 'Tracing Inspection Lot and MIC...'.
    CLEAR: IT_DATA-NOMSR, IT_DATA-ZZTYPE, IT_DATA-ZZWIDTH,
           IT_DATA-ZZLENGTH.
    DATA: L_SUBRC TYPE SY-SUBRC.
    READ TABLE IT_INOB WITH KEY MATNR = IT_DATA-MATNR CHARG = IT_DATA-CHARG BINARY SEARCH.
    IF SY-SUBRC EQ 0.
      READ TABLE IT_AUSP WITH KEY OBJEK = IT_INOB-OBJEK ATINN = ATINN_ROLL BINARY SEARCH.
      IF SY-SUBRC EQ 0.
        IT_DATA-NOMSR = IT_AUSP-ATWRT.
      ENDIF.
      READ TABLE IT_AUSP WITH KEY OBJEK = IT_INOB-OBJEK ATINN = ATINN_CODE BINARY SEARCH.
      L_SUBRC = SY-SUBRC.
      IF SY-SUBRC EQ 0.
        IT_DATA-ZZTYPE = IT_AUSP-ATWRT.
      ENDIF.

      READ TABLE IT_AUSP WITH KEY OBJEK = IT_INOB-OBJEK
                                  ATINN = ATINN_WIDTH BINARY SEARCH.
      IF SY-SUBRC EQ 0.
        IT_DATA-ZZWIDTH = IT_AUSP-ATFLV.
      ENDIF.

      READ TABLE IT_AUSP WITH KEY OBJEK = IT_INOB-OBJEK
                                  ATINN = ATINN_LENGTH BINARY SEARCH.
      IF SY-SUBRC EQ 0.
        IT_DATA-ZZLENGTH = IT_AUSP-ATFLV.
      ENDIF.
    ELSE.
      L_SUBRC = 4.
    ENDIF.

    " Alias COA: label COA per roll (as-is: COA_MAT = MATNR)
    CLEAR GS_AROLL.
    READ TABLE GT_AROLL INTO GS_AROLL
      WITH TABLE KEY VBELN = IT_DATA-VBELN
                     POSNR = IT_DATA-POSNR
                     CHARG = IT_DATA-CHARG.
    IT_DATA-ALIAS = GS_AROLL-ALIAS.
    IF GS_AROLL-PATH = 'ALIAS'.
      IT_DATA-COA_MAT  = GS_AROLL-AMAT.
      IT_DATA-COA_PATH = 'ALIAS'.
    ELSE.
      IT_DATA-COA_MAT  = IT_DATA-MATNR.
      IT_DATA-COA_PATH = GS_AROLL-PATH.
      IF IT_DATA-COA_PATH IS INITIAL.
        IT_DATA-COA_PATH = 'ASIS'.
      ENDIF.
    ENDIF.

    IF IT_DATA-COA_PATH = 'ALIAS'.
      CLEAR LV_KUNNR.
      SELECT SINGLE KUNAG INTO LV_KUNNR
        FROM LIKP
        WHERE VBELN = IT_DATA-VBELN.
      PERFORM ALIAS_FILL_ZMAP USING IT_DATA-VBELN IT_DATA-COA_MAT
                                    IT_DATA-MATNR.
    ELSEIF L_SUBRC EQ 0 OR SY-TCODE = 'ZQM003'.
      " Edited by J. Budi (Antigravity) on 28.06.2026
      DATA: IT_ZMAP_GEN LIKE TABLE OF IT_ZMAP WITH HEADER LINE,
            IT_ZMAP_CUS LIKE TABLE OF IT_ZMAP WITH HEADER LINE.
      CLEAR : IT_ZMAP, LV_KUNNR, IT_ZMAP_GEN, IT_ZMAP_CUS.
      REFRESH: IT_ZMAP, IT_ZMAP_GEN, IT_ZMAP_CUS.
      SELECT SINGLE KUNAG INTO LV_KUNNR
        FROM LIKP
        WHERE VBELN = IT_DATA-VBELN.

      " Edited by J. Budi (Antigravity) on 28.06.2026
      SELECT MATNR MIC KUNNR METHOD MAPPING UOM MIC_DESC LOWER_LIMIT UPPER_LIMIT SEQ_NO
        INTO CORRESPONDING FIELDS OF TABLE IT_ZMAP_GEN
        FROM ZMAP_COA
        WHERE MATNR    = IT_DATA-MATNR
          AND KUNNR    = ' '
          AND DELETION NE 'X'.

      IF LV_KUNNR IS NOT INITIAL.
        SELECT MATNR MIC KUNNR METHOD MAPPING UOM MIC_DESC LOWER_LIMIT UPPER_LIMIT SEQ_NO
          INTO CORRESPONDING FIELDS OF TABLE IT_ZMAP_CUS
          FROM ZMAP_COA
          WHERE MATNR    = IT_DATA-MATNR
            AND KUNNR    = LV_KUNNR
            AND DELETION NE 'X'.
      ENDIF.

      " 08/12/2026: mapping customer berdiri sendiri. Bila customer DO
      " punya mapping material ini, hanya baris customer yang dipakai
      " (tidak digabung dgn mapping umum). Tanpa itu: mapping umum.
      IF IT_ZMAP_CUS[] IS NOT INITIAL.
        IT_ZMAP[] = IT_ZMAP_CUS[].
      ELSE.
        IT_ZMAP[] = IT_ZMAP_GEN[].
      ENDIF.

      SORT IT_ZMAP BY MIC ASCENDING.
      DELETE ADJACENT DUPLICATES FROM IT_ZMAP COMPARING MIC.

      IF IT_ZMAP[] IS INITIAL.
        " 30/11/2026: sebut tcode ZQM001 (bukan nama tabel) + nomor material
        DATA: LV_NOMAP_MAT TYPE C LENGTH 40,
              LV_NOMAP_MSG TYPE C LENGTH 200.
        WRITE IT_DATA-MATNR TO LV_NOMAP_MAT.
        CONDENSE LV_NOMAP_MAT.
        CONCATENATE 'Material' LV_NOMAP_MAT
                    'belum ada di Mapping COA (ZQM001A).'
                    'Silakan hubungi Tim QA.'
          INTO LV_NOMAP_MSG SEPARATED BY SPACE.
        IF SY-TCODE = 'ZQM003'.
          PERFORM RPT_ADD_NOMAP USING LV_NOMAP_MSG.
          CONTINUE.
        ENDIF.
        MESSAGE LV_NOMAP_MSG TYPE 'S' DISPLAY LIKE 'E'.
        STOP.
      ENDIF.
    ENDIF.
    " Edited by J. Budi (Antigravity) on 28.06.2026
    PERFORM GET_TRACED_LOTS.
    PERFORM GET_MIC.
    IF IT_DATA-COA_PATH = 'ALIAS'.
      " Mapping material alias: MIC alias, limit & SEQ alias
      LOOP AT GT_AMAP WHERE VBELN = IT_DATA-VBELN
                        AND MATNR = IT_DATA-COA_MAT.
        CLEAR LS_COA_MAP.
        MOVE-CORRESPONDING GT_AMAP TO LS_COA_MAP.
        APPEND LS_COA_MAP TO LT_COA_MAP.
      ENDLOOP.
    ELSE.
      LOOP AT IT_ZMAP.
        CLEAR LS_COA_MAP.
        LS_COA_MAP-VBELN = IT_DATA-VBELN.
        MOVE-CORRESPONDING IT_ZMAP TO LS_COA_MAP.
        APPEND LS_COA_MAP TO LT_COA_MAP.
      ENDLOOP.
    ENDIF.

    IF IT_DATA-UECHA IS INITIAL.
      IT_DATA-UECHA = IT_DATA-POSNR.
    ENDIF.
    MODIFY IT_DATA.
  ENDLOOP.
  SORT LT_COA_MAP BY VBELN MATNR MIC.
  DELETE ADJACENT DUPLICATES FROM LT_COA_MAP
    COMPARING VBELN MATNR MIC.
  IT_LOT[] = IT_DATA[].
  CLEAR IT_DATA. REFRESH IT_DATA.
  SORT IT_MIC1 BY VBELN POSNR CHARG.
  LV_IND_PRC = GV_IND_OFF + 4.
  DESCRIBE TABLE IT_LOT LINES LV_IND_TOT.
  LOOP AT IT_LOT.
    " Fix 03/12/2026: index roll disimpan; GET_BAR_AVG me-LOOP IT_LOT
    " sehingga header (COA_MAT/MATNR/WERKS dst) harus dipulihkan.
    DATA LV_LOT_IX TYPE SY-TABIX.
    LV_LOT_IX = SY-TABIX.
    PERFORM SET_INDICATOR USING LV_LOT_IX LV_IND_TOT LV_IND_PRC GV_IND_TOT 'Collecting Inspection Results...'.
    READ TABLE IT_MIC1 WITH KEY VBELN = IT_LOT-VBELN POSNR = IT_LOT-POSNR CHARG = IT_LOT-CHARG BINARY SEARCH.
    IF SY-SUBRC EQ 0.
      " Perf 30/11/2026: mulai dari index binary search, berhenti saat
      " roll berganti (dulu LOOP WHERE scan seluruh IT_MIC1 per roll).
      " Kunci roll disimpan dulu: GET_BAR_AVG me-LOOP IT_LOT sehingga
      " header IT_LOT bisa berubah di tengah loop (sama dgn LOOP WHERE).
      DATA: LV_MIC1_IX TYPE SY-TABIX,
            LV_K_VBELN LIKE IT_LOT-VBELN,
            LV_K_POSNR LIKE IT_LOT-POSNR,
            LV_K_CHARG LIKE IT_LOT-CHARG.
      LV_MIC1_IX = SY-TABIX.
      LV_K_VBELN = IT_LOT-VBELN.
      LV_K_POSNR = IT_LOT-POSNR.
      LV_K_CHARG = IT_LOT-CHARG.
      LOOP AT IT_MIC1 FROM LV_MIC1_IX.
        IF IT_MIC1-VBELN <> LV_K_VBELN OR IT_MIC1-POSNR <> LV_K_POSNR
           OR IT_MIC1-CHARG <> LV_K_CHARG.
          EXIT.
        ENDIF.
        " Enhancement (user 18/07/2026): untuk MIC mapping JR (Conv/Base),
        " nilai = rata-rata sibling roll 1 mother roll (lihat GET_JR_AVG).
        DATA: LV_ISJR TYPE C, LV_JRVAL TYPE QAMR-MITTELWERT.
        DATA: LV_JRCNT TYPE I.
        CLEAR: LV_ISJR, LV_JRVAL, LV_JRCNT.
        PERFORM GET_JR_AVG USING IT_MIC1-VBELN
                IT_MIC1-INSLOT IT_MIC1-MIC
                        CHANGING LV_ISJR LV_JRVAL LV_JRCNT.
        IF LV_ISJR = 'X'.
          CLEAR: IT_MIC1-CMICMIT, IT_MIC1-MICMIT.
          IF LV_JRCNT > 0.
            PERFORM MICFMT USING IT_MIC1-MIC IT_LOT-WERKS
                    CHANGING GV_DEC GV_UOM.
            WRITE LV_JRVAL TO IT_MIC1-CMICMIT
                  EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
            IT_MIC1-MICMIT = LV_JRVAL.
          ELSE.
            IT_MIC1-CMICMIT = '0'.
            IT_MIC1-MICMIT = 0.
          ENDIF.
        ELSE.
          " Perf 30/11/2026: QAMR dibaca sekali per lot+MIC (cache lokal),
          " dulu 3x SELECT SINGLE per roll x MIC.
          TYPES: BEGIN OF TY_QRC,
                   PRUEFLOS   TYPE QAMR-PRUEFLOS,
                   MERKNR     TYPE QAMR-MERKNR,
                   FOUND      TYPE C LENGTH 1,
                   CODE1      TYPE QAMR-CODE1,
                   VORGLFNR   TYPE QAMR-VORGLFNR,
                   MITTELWERT TYPE QAMR-MITTELWERT,
                   ANZWERTG   TYPE QAMR-ANZWERTG,
                 END OF TY_QRC.
          DATA: LT_QRC TYPE HASHED TABLE OF TY_QRC
                  WITH UNIQUE KEY PRUEFLOS MERKNR,
                LS_QRC TYPE TY_QRC,
                LV_QR_RC TYPE SY-SUBRC.
          READ TABLE LT_QRC INTO LS_QRC
            WITH TABLE KEY PRUEFLOS = IT_MIC1-INSLOT
                           MERKNR   = IT_MIC1-MERKNR.
          IF SY-SUBRC <> 0.
            CLEAR LS_QRC.
            LS_QRC-PRUEFLOS = IT_MIC1-INSLOT.
            LS_QRC-MERKNR   = IT_MIC1-MERKNR.
            SELECT SINGLE CODE1 VORGLFNR MITTELWERT ANZWERTG
              INTO (LS_QRC-CODE1, LS_QRC-VORGLFNR,
                    LS_QRC-MITTELWERT, LS_QRC-ANZWERTG)
              FROM QAMR
              WHERE QAMR~PRUEFLOS = IT_MIC1-INSLOT
              AND QAMR~MERKNR = IT_MIC1-MERKNR.
            IF SY-SUBRC = 0.
              LS_QRC-FOUND = 'X'.
            ENDIF.
            INSERT LS_QRC INTO TABLE LT_QRC.
          ENDIF.
          IF LS_QRC-FOUND = 'X'.
            IT_MIC1-CMICMIT  = LS_QRC-CODE1.
            IT_MIC1-VORGLFNR = LS_QRC-VORGLFNR.
          ENDIF.

          IF IT_MIC1-CMICMIT IS INITIAL.
            " Ambil nilai single result (cycle) terakhir dari QASE untuk MVTR/OTR
            IF IT_MIC1-MIC CS 'MVTR' OR
               IT_MIC1-MIC CS 'WVTR' OR
               IT_MIC1-MIC CS 'OTR' OR
               IT_MIC1-MIC CS 'O2TR'.
              " Enhancement (Baginda, 22/07/2026): rata-rata
              " last-cycle (DETAILERG) barrier value lintas
              " SEMUA inspection lot SR-Converting di DO ini
              " (per JR batch), bukan 1 lot & 1 cycle acak
              " (bug lama: sort by PROBENR).
              DATA: LV_BARVAL TYPE QAMR-MITTELWERT.
              DATA: LV_BARCNT TYPE I.
              CLEAR: LV_BARVAL, LV_BARCNT.
              PERFORM GET_BAR_AVG USING IT_MIC1-VBELN
                      IT_MIC1-MIC
                      CHANGING LV_BARVAL LV_BARCNT.
              READ TABLE IT_LOT INDEX LV_LOT_IX.
              IF LV_BARCNT > 0.
                PERFORM MICFMT USING IT_MIC1-MIC IT_LOT-WERKS
                        CHANGING GV_DEC GV_UOM.
                WRITE LV_BARVAL TO IT_MIC1-CMICMIT
                      EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
                IT_MIC1-MICMIT = LV_BARVAL.
                IT_MIC1-MESSWERT = LV_BARVAL.
              ENDIF.
            ENDIF.

            " Fallback ke rata-rata (MITTELWERT) jika bukan MVTR/OTR atau nilai kosong
            IF IT_MIC1-CMICMIT IS INITIAL.

              DATA: LV_MITTEL TYPE QAMR-MITTELWERT.
              CLEAR LV_MITTEL.

              DATA: V_LINE_L  TYPE C LENGTH 20,
                    V_CODE_L  TYPE C LENGTH 20,
                    V_MOYE_L  TYPE C LENGTH 20,
                    V_SEQ_L   TYPE C LENGTH 20,
                    V_DUMMY_L TYPE C LENGTH 50,
                    L_MROLL_L TYPE C LENGTH 50.
              SPLIT IT_LOT-NOMSR AT SPACE INTO V_LINE_L V_CODE_L V_MOYE_L V_SEQ_L V_DUMMY_L.
              CONCATENATE V_LINE_L V_CODE_L V_MOYE_L V_SEQ_L INTO L_MROLL_L SEPARATED BY SPACE.

              " Cek cache rata-rata SR
              READ TABLE GT_LOT_AVG INTO GS_LOT_AVG
                   WITH KEY INSLOT = IT_MIC1-INSLOT
                            MERKNR = IT_MIC1-MERKNR.
              IF SY-SUBRC = 0.
                LV_MITTEL = GS_LOT_AVG-MITTELWERT.
                IT_MIC1-VORGLFNR = '0001'. " dummy
              ELSE.
                IF LS_QRC-FOUND = 'X'.
                  LV_MITTEL        = LS_QRC-MITTELWERT.
                  IT_MIC1-VORGLFNR = LS_QRC-VORGLFNR.
                ENDIF.
              ENDIF.

              IF LV_MITTEL IS NOT INITIAL.
                PERFORM MICFMT USING IT_MIC1-MIC IT_LOT-WERKS
                        CHANGING GV_DEC GV_UOM.
                WRITE LV_MITTEL TO IT_MIC1-CMICMIT EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
                IT_MIC1-MICMIT = LV_MITTEL.
              ENDIF.
            ENDIF.

            IF IT_MIC1-CMICMIT IS INITIAL.
              DATA: LV_ANZWERTG TYPE QAMR-ANZWERTG.
              CLEAR LV_ANZWERTG.
              READ TABLE GT_LOT_AVG INTO GS_LOT_AVG WITH KEY INSLOT = IT_MIC1-INSLOT MERKNR = IT_MIC1-MERKNR.
              IF SY-SUBRC = 0.
                IT_MIC1-MICMIT = GS_LOT_AVG-MITTELWERT.
                LV_ANZWERTG = GS_LOT_AVG-ANZWERTG.
                LV_QR_RC = 0.
              ELSE.
                LV_QR_RC = 4.
                IF LS_QRC-FOUND = 'X'.
                  IT_MIC1-MICMIT = LS_QRC-MITTELWERT.
                  LV_ANZWERTG    = LS_QRC-ANZWERTG.
                  LV_QR_RC = 0.
                ENDIF.
              ENDIF.

              IF LV_QR_RC = 0 AND LV_ANZWERTG > 0.
                PERFORM MICFMT USING IT_MIC1-MIC IT_LOT-WERKS
                        CHANGING GV_DEC GV_UOM.
                WRITE IT_MIC1-MICMIT TO IT_MIC1-CMICMIT EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
              ELSE.
                IT_MIC1-CMICMIT = '0'.
                IT_MIC1-MICMIT = 0.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
        CLEAR IT_MIC1-METHOD.
        " Alias COA: label COA (as-is: COA_MIC = MIC)
        IT_MIC1-COA_MAT  = IT_LOT-COA_MAT.
        IT_MIC1-COA_PATH = IT_LOT-COA_PATH.
        IT_MIC1-COA_MIC  = IT_MIC1-MIC.
        " Outsource TTA: tampil dengan MIC mapping, baca dengan MIC lot
        READ TABLE GT_TTAMIC INTO GS_TTAMIC
          WITH KEY VBELN = IT_LOT-VBELN CHARG = IT_LOT-CHARG
                   LMIC  = IT_MIC1-MIC.
        IF SY-SUBRC = 0.
          IT_MIC1-COA_MIC = GS_TTAMIC-MMIC.
        ENDIF.
        IF IT_LOT-COA_PATH = 'ALIAS'.
          READ TABLE GT_AMIC_B INTO GS_AMIC
            WITH KEY VBELN = IT_LOT-VBELN
                     MATNR = IT_LOT-MATNR
                     BMIC  = IT_MIC1-COA_MIC.
          IF SY-SUBRC = 0.
            IT_MIC1-COA_MIC = GS_AMIC-AMIC.
          ENDIF.
          READ TABLE GT_AMAP WITH KEY VBELN = IT_LOT-VBELN
                                      MATNR = IT_LOT-COA_MAT
                                      MIC   = IT_MIC1-COA_MIC.
          IF SY-SUBRC = 0.
            IT_MIC1-METHOD = GT_AMAP-METHOD.
          ENDIF.
        ELSE.
        " Perf 30/11/2026: METHOD ZMAP_COA di-cache per material+MIC+customer
        TYPES: BEGIN OF TY_ZMC,
                 MATNR  TYPE ZMAP_COA-MATNR,
                 MIC    TYPE ZMAP_COA-MIC,
                 KUNNR  TYPE ZMAP_COA-KUNNR,
                 METHOD TYPE ZMAP_COA-METHOD,
               END OF TY_ZMC.
        DATA: LT_ZMC TYPE HASHED TABLE OF TY_ZMC
                WITH UNIQUE KEY MATNR MIC KUNNR,
              LS_ZMC TYPE TY_ZMC.
        READ TABLE LT_ZMC INTO LS_ZMC
          WITH TABLE KEY MATNR = IT_LOT-MATNR
                         MIC   = IT_MIC1-COA_MIC
                         KUNNR = LV_KUNNR.
        IF SY-SUBRC <> 0.
          CLEAR LS_ZMC.
          LS_ZMC-MATNR = IT_LOT-MATNR.
          LS_ZMC-MIC   = IT_MIC1-COA_MIC.
          LS_ZMC-KUNNR = LV_KUNNR.
        IF LV_KUNNR IS NOT INITIAL.
          SELECT SINGLE METHOD
            INTO LS_ZMC-METHOD
            FROM ZMAP_COA
            WHERE MATNR = IT_LOT-MATNR
              AND MIC   = IT_MIC1-COA_MIC
              AND KUNNR = LV_KUNNR
              AND DELETION NE 'X'.
        ENDIF.
        " 08/12/2026: mapping customer berdiri sendiri (tanpa fallback umum)
        DATA LV_CUSON TYPE C.
        PERFORM CUS_MAP_ON USING IT_LOT-MATNR LV_KUNNR
                           CHANGING LV_CUSON.
        IF LS_ZMC-METHOD IS INITIAL AND LV_CUSON IS INITIAL.
          SELECT SINGLE METHOD
            INTO LS_ZMC-METHOD
            FROM ZMAP_COA
            WHERE MATNR = IT_LOT-MATNR
              AND MIC   = IT_MIC1-COA_MIC
              AND KUNNR = ' '
              AND DELETION NE 'X'.
        ENDIF.
          INSERT LS_ZMC INTO TABLE LT_ZMC.
        ENDIF.
        IT_MIC1-METHOD = LS_ZMC-METHOD.
        ENDIF.
        PERFORM MICFMT USING IT_MIC1-MIC IT_LOT-WERKS
                CHANGING GV_DEC GV_UOM.
        IF IT_MIC1-UOM IS INITIAL.
          IT_MIC1-UOM = GV_UOM.
        ENDIF.
        " Simpan hasil final agar ZQM003 memakai nilai yg sama dgn ZQM002.
        MODIFY IT_MIC1.
        MOVE-CORRESPONDING IT_MIC1 TO WA_DATA.
        " Alias COA: baca dengan MIC batch, tampilkan dengan MIC alias
        WA_DATA-BATCH_MIC = IT_MIC1-MIC.
        WA_DATA-MIC       = IT_MIC1-COA_MIC.
        WA_DATA-ALIAS     = IT_LOT-ALIAS.
        " Format FLTP tolerance directly without packed decimals to avoid ,. issue
        WRITE IT_MIC1-MICMIN TO WA_DATA-MICMIN EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
        WRITE IT_MIC1-MICMAX TO WA_DATA-MICMAX EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
        WA_DATA-RAW_MICMIN = IT_MIC1-MICMIN.
        WA_DATA-RAW_MICMAX = IT_MIC1-MICMAX.
        APPEND WA_DATA TO IT_DATA.
      ENDLOOP.
    ELSE.
      APPEND IT_LOT TO IT_DATA.
    ENDIF.
  ENDLOOP.

  IT_LOOP[] = IT_DATA[].
  DELETE ADJACENT DUPLICATES FROM IT_LOOP COMPARING CHARG.
  LOOP AT IT_LOOP.
    IT_LOOP-CMICMIT = '0'.
    MODIFY IT_LOOP.
  ENDLOOP.

  DELETE IT_DATA WHERE MIC IS INITIAL.

  " Enhancement: Aggregate/Average MIC results for identical Material
  " Fix: Deduplicate by INSLOT to ensure we average unique sample inspection lots, not duplicate SR batches
  DATA: IT_DATA_UNIQUE LIKE IT_DATA OCCURS 0 WITH HEADER LINE.
  IT_DATA_UNIQUE[] = IT_DATA[].
  SORT IT_DATA_UNIQUE BY VBELN COA_MAT MIC INSLOT DESCENDING CHARG ASCENDING.
  DELETE ADJACENT DUPLICATES FROM IT_DATA_UNIQUE COMPARING VBELN COA_MAT MIC INSLOT.

  DATA: IT_DATA_AVG LIKE IT_DATA OCCURS 0 WITH HEADER LINE,
        LV_SUM TYPE QAMR-MITTELWERT,
        LV_COUNT TYPE I.
  " Fix 19/10/2026 (QM04): 1 grup JR SR dihitung 1x (lihat GT_AVGKEY)
  DATA: LT_AVG_SEEN TYPE SORTED TABLE OF QALS-PRUEFLOS
          WITH UNIQUE KEY TABLE_LINE,
        LV_AVG_KEY TYPE QALS-PRUEFLOS.

  SORT IT_DATA_UNIQUE BY VBELN COA_MAT MIC INSLOT DESCENDING CHARG ASCENDING.
  LV_IND_PRC = GV_IND_OFF + 5.
  DESCRIBE TABLE IT_DATA_UNIQUE LINES LV_IND_TOT.
  LOOP AT IT_DATA_UNIQUE.
    LV_IND_IDX = SY-TABIX.
    PERFORM SET_INDICATOR USING LV_IND_IDX LV_IND_TOT LV_IND_PRC GV_IND_TOT 'Calculating Average Values...'.
    " 09/12/2026: catat lot penyusun (popup Insp. Lot ZQM003)
    CLEAR GS_AVGLOT.
    GS_AVGLOT-VBELN     = IT_DATA_UNIQUE-VBELN.
    GS_AVGLOT-COA_MAT   = IT_DATA_UNIQUE-COA_MAT.
    GS_AVGLOT-MIC       = IT_DATA_UNIQUE-MIC.
    GS_AVGLOT-INSLOT    = IT_DATA_UNIQUE-INSLOT.
    GS_AVGLOT-MATNR     = IT_DATA_UNIQUE-MATNR.
    GS_AVGLOT-BATCH_MIC = IT_DATA_UNIQUE-BATCH_MIC.
    GS_AVGLOT-CHARG     = IT_DATA_UNIQUE-CHARG.
    GS_AVGLOT-CMICMIT   = IT_DATA_UNIQUE-CMICMIT.
    IF IT_DATA_AVG IS INITIAL.
      IT_DATA_AVG = IT_DATA_UNIQUE.
      REFRESH LT_AVG_SEEN.
      IF IT_DATA_UNIQUE-CMICMIT = '0'.
        LV_SUM = 0.
        LV_COUNT = 0.
      ELSE.
        LV_SUM = IT_DATA_UNIQUE-MICMIT.
        LV_COUNT = 1.
        PERFORM GET_AVG_KEY USING IT_DATA_UNIQUE-VBELN
                IT_DATA_UNIQUE-CHARG IT_DATA_UNIQUE-BATCH_MIC
                IT_DATA_UNIQUE-INSLOT CHANGING LV_AVG_KEY.
        INSERT LV_AVG_KEY INTO TABLE LT_AVG_SEEN.
        GS_AVGLOT-USED = 'X'.
        GS_AVGLOT-KEYLOT = LV_AVG_KEY.
      ENDIF.
    ELSEIF IT_DATA_AVG-VBELN = IT_DATA_UNIQUE-VBELN AND
           IT_DATA_AVG-COA_MAT = IT_DATA_UNIQUE-COA_MAT AND
           IT_DATA_AVG-MIC   = IT_DATA_UNIQUE-MIC.
      IF IT_DATA_UNIQUE-CMICMIT <> '0'.
        PERFORM GET_AVG_KEY USING IT_DATA_UNIQUE-VBELN
                IT_DATA_UNIQUE-CHARG IT_DATA_UNIQUE-BATCH_MIC
                IT_DATA_UNIQUE-INSLOT CHANGING LV_AVG_KEY.
        INSERT LV_AVG_KEY INTO TABLE LT_AVG_SEEN.
        GS_AVGLOT-KEYLOT = LV_AVG_KEY.
        IF SY-SUBRC = 0.
          GS_AVGLOT-USED = 'X'.
          LV_SUM = LV_SUM + IT_DATA_UNIQUE-MICMIT.
          LV_COUNT = LV_COUNT + 1.
          IF IT_DATA_AVG-CMICMIT = '0'.
            IT_DATA_AVG-CMICMIT = IT_DATA_UNIQUE-CMICMIT.
          ENDIF.
        ENDIF.
      ENDIF.
    ELSE.
      IF LV_COUNT > 0.
        IT_DATA_AVG-MICMIT = LV_SUM / LV_COUNT.
        " Jika data bersifat kuantitatif (ada sum), ubah format text CMICMIT ke hasil rata-rata
        IF LV_COUNT > 1 AND LV_SUM <> 0.
          PERFORM MICFMT USING IT_DATA_AVG-MIC IT_DATA_AVG-WERKS
                  CHANGING GV_DEC GV_UOM.
          WRITE IT_DATA_AVG-MICMIT TO IT_DATA_AVG-CMICMIT EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
        ENDIF.
      ELSE.
        IT_DATA_AVG-CMICMIT = '0'.
        IT_DATA_AVG-MICMIT = 0.
      ENDIF.
      APPEND IT_DATA_AVG.

      IT_DATA_AVG = IT_DATA_UNIQUE.
      REFRESH LT_AVG_SEEN.
      IF IT_DATA_UNIQUE-CMICMIT = '0'.
        LV_SUM = 0.
        LV_COUNT = 0.
      ELSE.
        LV_SUM = IT_DATA_UNIQUE-MICMIT.
        LV_COUNT = 1.
        PERFORM GET_AVG_KEY USING IT_DATA_UNIQUE-VBELN
                IT_DATA_UNIQUE-CHARG IT_DATA_UNIQUE-BATCH_MIC
                IT_DATA_UNIQUE-INSLOT CHANGING LV_AVG_KEY.
        INSERT LV_AVG_KEY INTO TABLE LT_AVG_SEEN.
        GS_AVGLOT-USED = 'X'.
        GS_AVGLOT-KEYLOT = LV_AVG_KEY.
      ENDIF.
    ENDIF.
    APPEND GS_AVGLOT TO GT_AVGLOT.
  ENDLOOP.
  IF IT_DATA_AVG IS NOT INITIAL.
    IF LV_COUNT > 0.
      IT_DATA_AVG-MICMIT = LV_SUM / LV_COUNT.
      IF LV_COUNT > 1 AND LV_SUM <> 0.
        PERFORM MICFMT USING IT_DATA_AVG-MIC IT_DATA_AVG-WERKS
                CHANGING GV_DEC GV_UOM.
        WRITE IT_DATA_AVG-MICMIT TO IT_DATA_AVG-CMICMIT EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
      ENDIF.
    ELSE.
      IT_DATA_AVG-CMICMIT = '0'.
      IT_DATA_AVG-MICMIT = 0.
    ENDIF.
    APPEND IT_DATA_AVG.
  ENDIF.

  " 09/12/2026: jumlah roll DO per lot penyusun (IT_DATA masih per roll)
  TYPES: BEGIN OF TY_ALCNT,
           VBELN   TYPE LIPS-VBELN,
           COA_MAT TYPE MARA-MATNR,
           MIC     TYPE QAMV-VERWMERKM,
           INSLOT  TYPE QALS-PRUEFLOS,
           CNT     TYPE I,
         END OF TY_ALCNT.
  DATA: LT_ALCNT TYPE HASHED TABLE OF TY_ALCNT
          WITH UNIQUE KEY VBELN COA_MAT MIC INSLOT,
        LS_ALCNT TYPE TY_ALCNT.
  FIELD-SYMBOLS <LS_AVGLOT> TYPE TY_AVGLOT.
  LOOP AT IT_DATA.
    CLEAR LS_ALCNT.
    LS_ALCNT-VBELN   = IT_DATA-VBELN.
    LS_ALCNT-COA_MAT = IT_DATA-COA_MAT.
    LS_ALCNT-MIC     = IT_DATA-MIC.
    LS_ALCNT-INSLOT  = IT_DATA-INSLOT.
    LS_ALCNT-CNT     = 1.
    COLLECT LS_ALCNT INTO LT_ALCNT.
  ENDLOOP.
  LOOP AT GT_AVGLOT ASSIGNING <LS_AVGLOT>.
    READ TABLE LT_ALCNT INTO LS_ALCNT
      WITH TABLE KEY VBELN   = <LS_AVGLOT>-VBELN
                     COA_MAT = <LS_AVGLOT>-COA_MAT
                     MIC     = <LS_AVGLOT>-MIC
                     INSLOT  = <LS_AVGLOT>-INSLOT.
    IF SY-SUBRC = 0.
      <LS_AVGLOT>-NROLL = LS_ALCNT-CNT.
    ENDIF.
  ENDLOOP.

  IT_DATA[] = IT_DATA_AVG[].

  LV_IND_PRC = GV_IND_OFF + 6.
  DESCRIBE TABLE IT_DATA LINES LV_IND_TOT.
  LOOP AT IT_DATA.
    LV_IND_IDX = SY-TABIX.
    PERFORM SET_INDICATOR USING LV_IND_IDX LV_IND_TOT LV_IND_PRC GV_IND_TOT 'Applying Limits, Logs and Sorting...'.
    " 09/12/2026 (no.15): baris tanpa hasil lot diberi status, bukan
    " dianggap nilai 0 (dulu 0 pengganti bisa lolos cetak)
*NO15_OFF    PERFORM SET_LOT_STATUS CHANGING IT_DATA.
    IF IT_DATA-CMICMIT IS INITIAL OR IT_DATA-CMICMIT EQ '-' OR IT_DATA-CMICMIT EQ ' '.
      IT_DATA-CMICMIT = '0'.
    ENDIF.

    " Format penanda 0 sesuai decimal MIC untuk tampilan ZQM002.
    IF IT_DATA-CMICMIT = '0'.
      PERFORM MICFMT USING IT_DATA-MIC IT_DATA-WERKS
              CHANGING GV_DEC GV_UOM.
      WRITE IT_DATA-MICMIT TO IT_DATA-CMICMIT
        EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
    ENDIF.

    IT_DATA-CHK = ''.
    IT_DATA-NUMMIC = 2.
    CLEAR LS_COA_MAP.
    READ TABLE LT_COA_MAP INTO LS_COA_MAP
      WITH KEY VBELN = IT_DATA-VBELN
               MATNR = IT_DATA-COA_MAT
               MIC   = IT_DATA-MIC BINARY SEARCH.
    IF SY-SUBRC EQ 0.
      IT_DATA-CHK = 'X'.
      IT_DATA-NUMMIC = 1.
      IF LS_COA_MAP-SEQ_NO IS NOT INITIAL.
        IT_DATA-NUM = LS_COA_MAP-SEQ_NO.
      ELSE.
        IT_DATA-NUM = '999'.
      ENDIF.

      " Alias COA (Opsi D): limit dari master data material asli
      " (ALIAS_APPLY_LIMIT), limit mapping material alias tidak dipakai
      IF IT_DATA-COA_PATH <> 'ALIAS'.
      " Replace lower limit if custom mapping exists in ZMAP_COA
      IF LS_COA_MAP-LOWER_LIMIT IS NOT INITIAL.
        IT_DATA-MICMIN = LS_COA_MAP-LOWER_LIMIT.
        PERFORM PARSE_LIMIT_TO_RAW USING LS_COA_MAP-LOWER_LIMIT
          CHANGING IT_DATA-RAW_MICMIN.
      ENDIF.

      " Replace upper limit if custom mapping exists in ZMAP_COA
      IF LS_COA_MAP-UPPER_LIMIT IS NOT INITIAL.
        IT_DATA-MICMAX = LS_COA_MAP-UPPER_LIMIT.
        PERFORM PARSE_LIMIT_TO_RAW USING LS_COA_MAP-UPPER_LIMIT
          CHANGING IT_DATA-RAW_MICMAX.
      ENDIF.
      ENDIF.
    ENDIF.

    " Alias COA: limit dari master data material asli (Opsi D)
    IF IT_DATA-COA_PATH = 'ALIAS'.
      PERFORM ALIAS_APPLY_LIMIT CHANGING IT_DATA.
    ENDIF.

    " Nilai final sebelum override ZLOG_COA, dipakai ZQM003
    IT_DATA-QM_CMICMIT = IT_DATA-CMICMIT.
    CONDENSE IT_DATA-QM_CMICMIT.

    " --- BEGIN ZLOG_COA CHECK ---
    DATA: WA_ZLOG TYPE ZLOG_COA,
          LV_KUNNR_LOG TYPE KUNNR.

    CLEAR LV_KUNNR_LOG.
    SELECT SINGLE KUNAG INTO LV_KUNNR_LOG FROM LIKP WHERE VBELN = IT_DATA-VBELN.

    CLEAR WA_ZLOG.
    SELECT SINGLE VALUE1 VALUE2 INTO (WA_ZLOG-VALUE1, WA_ZLOG-VALUE2) FROM ZLOG_COA
      WHERE VBELN    = IT_DATA-VBELN
        AND PRUEFLOS = IT_DATA-INSLOT
        AND MIC      = IT_DATA-MIC
        AND KUNNR    = LV_KUNNR_LOG
        AND DELETION <> 'X'.

    IF SY-SUBRC = 0.
      " 09/12/2026 (no.15): value sudah di-Save manual
      IT_DATA-MANUAL = 'X'.
      " If there is data in ZLOG_COA, override CMICMIT (Preview)
      IF WA_ZLOG-VALUE2 IS NOT INITIAL.
        IT_DATA-CMICMIT = WA_ZLOG-VALUE2.
      ELSEIF WA_ZLOG-VALUE1 IS NOT INITIAL.
        PERFORM MICFMT USING IT_DATA-MIC IT_DATA-WERKS
                CHANGING GV_DEC GV_UOM.
        WRITE WA_ZLOG-VALUE1 TO IT_DATA-CMICMIT EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
        IT_DATA-MICMIT = WA_ZLOG-VALUE1.
      ENDIF.
    ENDIF.
    " --- END ZLOG_COA CHECK ---

    " Backup original aggregated QM value
    CONDENSE: IT_DATA-MICMIN, IT_DATA-MICMAX, IT_DATA-CMICMIT.
    IT_DATA-ORIG_CMICMIT = IT_DATA-CMICMIT.

    " Menyimpan status tersimpan saat ini untuk keperluan validasi sebelum EXEC
    IT_DATA-SAVED_CMICMIT = IT_DATA-CMICMIT.
    PERFORM SET_COA_RANGE_FLAG
      USING IT_DATA-TYPE IT_DATA-MICMIN IT_DATA-MICMAX
            IT_DATA-RAW_MICMIN IT_DATA-RAW_MICMAX
            IT_DATA-CMICMIT
      CHANGING IT_DATA-RANGE_FLAG.

    MODIFY IT_DATA.
  ENDLOOP.
  " Urut per item DO (item terkecil per material COA), lalu material
  PERFORM SET_ITEM_SORT.
  SORT IT_DATA BY VBELN ITEM_SORT COA_MAT CHK DESCENDING NUMMIC NUM
                  ASCENDING MIC ASCENDING.
  PERFORM ALIAS_MESSAGE.
ENDFORM.                    "get_data
*&---------------------------------------------------------------------*
*&      Form  GET_MIC
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GET_MIC .
  DATA : INS    LIKE QALS-PRUEFLOS,
         CTR    TYPE I,
         LV_MIN TYPE QPMK-TOLERANZUN,
         LV_MAX TYPE QPMK-TOLERANZOB.
  DATA : LV_MT_STG TYPE C LENGTH 2,
         LV_MT_MK  TYPE QAMV-MERKNR.
  DATA : LV_QMIC   TYPE QPMK-MKMNR,
         LV_TTABF  TYPE C LENGTH 1.
  " 22/12/2026: fallback JR 20 sequence per MIC
  DATA : LV_PVMOD TYPE C LENGTH 1,
         LV_PVLOT TYPE QALS-PRUEFLOS,
         LV_PVMIC TYPE QPMK-MKMNR,
         LV_PVVAL TYPE QAMR-MITTELWERT,
         LV_PVCNT TYPE I.
  " 09/12/2026 (no.15): lot tahap mapping per MIC, untuk status
  " baris yang MIC-nya tidak ketemu di lot (SEQ 99)
  TYPES: BEGIN OF LTY_MICINS,
           MIC  TYPE QPMK-MKMNR,
           INS  TYPE QALS-PRUEFLOS,
           QMIC TYPE QPMK-MKMNR,
         END OF LTY_MICINS.
  DATA : LT_MICINS TYPE HASHED TABLE OF LTY_MICINS
           WITH UNIQUE KEY MIC,
         LS_MICINS TYPE LTY_MICINS.
  " 09/12/2026: versi MIC jalur cadangan dari inspection plan (PLMK)
  DATA : LS_PLMIC  TYPE PLMK,
         LV_PLFND  TYPE C LENGTH 1,
         LS_QPMK   TYPE QPMK,
         LV_QMFND  TYPE C LENGTH 1,
         LV_QTFND  TYPE C LENGTH 1.

  CLEAR IT_MIC. REFRESH IT_MIC.
  CLEAR IT_MIC2. REFRESH IT_MIC2.

  " Multi-level converting: isi GT_MT_LOT (kosong bila bukan multi-level)
  PERFORM GET_MT_LOTS.

  " Rata-rata SR Conv lintas SEMUA sibling
  " se-JR (fix): kumpulkan semua lot,
  " skip ANZWERTG=0, bagi jumlah non-empty.
  IF LOT_SR_CONV IS NOT INITIAL.
    DATA: BEGIN OF LT_SRLOTS OCCURS 0,
            LOT TYPE QALS-PRUEFLOS,
          END OF LT_SRLOTS.
    DATA: LT_QALL TYPE TABLE OF QAMR
            WITH HEADER LINE.
    DATA: LT_QU TYPE TABLE OF QAMR
            WITH HEADER LINE.
    DATA: L_ASUM TYPE QAMR-MITTELWERT.
    DATA: L_ACNT TYPE I.
    REFRESH: LT_SRLOTS, LT_QALL, LT_QU.
    " Perf 07/12/2026: hasil blok ini hanya bergantung pada
    " LOT_SR_CONV + LOT_SR_CONV2; GT_LOT_AVG dibaca per kunci (baris
    " pertama), jadi pasangan yang sama cukup dihitung sekali.
    DATA: LV_SRAVG_RUN TYPE C LENGTH 1.
    CLEAR LV_SRAVG_RUN.
    GS_SRAVG_DONE-LOT1 = LOT_SR_CONV.
    GS_SRAVG_DONE-LOT2 = LOT_SR_CONV2.
    INSERT GS_SRAVG_DONE INTO TABLE GT_SRAVG_DONE.
    IF SY-SUBRC = 0.
      LV_SRAVG_RUN = 'X'.
    ENDIF.
  ENDIF.
  IF LOT_SR_CONV IS NOT INITIAL AND LV_SRAVG_RUN = 'X'.
    PERFORM SR_SIBLING_LOTS TABLES LT_SRLOTS
                            USING LOT_SR_CONV LOT_SR_CONV2.
    LOOP AT LT_SRLOTS.
      SELECT * APPENDING TABLE LT_QALL FROM QAMR
        WHERE PRUEFLOS = LT_SRLOTS-LOT.
    ENDLOOP.
    LT_QU[] = LT_QALL[].
    SORT LT_QU BY MERKNR.
    DELETE ADJACENT DUPLICATES FROM LT_QU
      COMPARING MERKNR.
    DATA: L_REPLOT TYPE QALS-PRUEFLOS.
    LOOP AT LT_QU.
      CLEAR: L_ASUM, L_ACNT, L_REPLOT.
      LOOP AT LT_QALL WHERE MERKNR = LT_QU-MERKNR
        AND ANZWERTG > 0.
        L_ASUM = L_ASUM + LT_QALL-MITTELWERT.
        L_ACNT = L_ACNT + 1.
        " Lot perwakilan grup = lot terkecil yang punya hasil
        IF L_REPLOT IS INITIAL OR LT_QALL-PRUEFLOS < L_REPLOT.
          L_REPLOT = LT_QALL-PRUEFLOS.
        ENDIF.
      ENDLOOP.
      IF L_ACNT > 0.
        CLEAR GS_LOT_AVG.
        GS_LOT_AVG-INSLOT = LOT_SR_CONV.
        GS_LOT_AVG-MERKNR = LT_QU-MERKNR.
        GS_LOT_AVG-MITTELWERT = L_ASUM / L_ACNT.
        GS_LOT_AVG-ANZWERTG = 1.
        GS_LOT_AVG-REPLOT = L_REPLOT.
        APPEND GS_LOT_AVG TO GT_LOT_AVG.
      ENDIF.
    ENDLOOP.
  ENDIF.

  LOOP AT IT_ZMAP.
    CLEAR INS.
    " Tentukan sumber Inspection Lot berdasarkan MAPPING
    IF IT_ZMAP-MAPPING CS 'SR Base Film'.
      INS = LOT_SR_BASE.
    ELSEIF IT_ZMAP-MAPPING CS 'JR Base Film'.
      INS = LOT_JR_BASE.
    ELSEIF IT_ZMAP-MAPPING CS 'SR Converting'.
      INS = LOT_SR_CONV.
    ELSEIF IT_ZMAP-MAPPING CS 'JR Converting'.
      INS = LOT_JR_CONV.
    ELSE.
      " Default fallback jika kosong, mungkin ambil dari SR Convert/Base
      INS = LOT_SR_CONV.
    ENDIF.

    " Outsource TTA: MIC mapping -> MIC lot TTA (base film saja)
    LV_QMIC = IT_ZMAP-MIC.
    CLEAR LV_TTABF.
    IF GV_TTA = 'X'.
      IF IT_ZMAP-MAPPING CS 'SR Base Film'.
        LV_TTABF = 'X'.
        PERFORM TTA_MAP_MIC USING IT_ZMAP-MIC GV_TTA_SRMAT INS
                            CHANGING LV_QMIC.
      ELSEIF IT_ZMAP-MAPPING CS 'JR Base Film'.
        LV_TTABF = 'X'.
        PERFORM TTA_MAP_MIC USING IT_ZMAP-MIC GV_TTA_JRMAT INS
                            CHANGING LV_QMIC.
      ENDIF.
    ENDIF.

    " Multi-level converting (16/10/2026): MIC tidak ada di lot hasil
    " trace 2 tingkat -> cari lot silsilah lebih dalam, stage sama.
    IF GT_MT_LOT[] IS NOT INITIAL AND LV_TTABF IS INITIAL.
      CLEAR LV_MT_MK.
      IF INS IS NOT INITIAL.
        SELECT SINGLE MERKNR INTO LV_MT_MK FROM QAMV
          WHERE PRUEFLOS  = INS
            AND VERWMERKM = IT_ZMAP-MIC.
      ENDIF.
      IF INS IS INITIAL OR SY-SUBRC <> 0.
        IF IT_ZMAP-MAPPING CS 'JR'.
          LV_MT_STG = 'JR'.
        ELSE.
          LV_MT_STG = 'SR'.
        ENDIF.
        LOOP AT GT_MT_LOT INTO GS_MT_LOT WHERE STAGE = LV_MT_STG.
          SELECT SINGLE MERKNR INTO LV_MT_MK FROM QAMV
            WHERE PRUEFLOS  = GS_MT_LOT-LOT
              AND VERWMERKM = IT_ZMAP-MIC.
          IF SY-SUBRC = 0.
            INS = GS_MT_LOT-LOT.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.

    " 21/12/2026 (no.26): MIC Base Film/Converting lintas material
    " (non-TTA), mis. SRAPHI dari JR JRATBI: PAPH* -> PATB* di lot.
    IF GV_TTA <> 'X' AND INS IS NOT INITIAL AND
       LV_QMIC = IT_ZMAP-MIC AND
       ( IT_ZMAP-MAPPING CS 'SR Base Film'  OR
         IT_ZMAP-MAPPING CS 'JR Base Film'  OR
         IT_ZMAP-MAPPING CS 'SR Converting' OR
         IT_ZMAP-MAPPING CS 'JR Converting' ).
      PERFORM XMAT_MAP_MIC USING IT_ZMAP-MIC INS
                           CHANGING LV_QMIC.
    ENDIF.
    " 09/12/2026 (no.15): simpan lot tahap mapping (setelah TTA/multi-level)
    CLEAR LS_MICINS.
    LS_MICINS-MIC  = IT_ZMAP-MIC.
    LS_MICINS-INS  = INS.
    LS_MICINS-QMIC = LV_QMIC.
    INSERT LS_MICINS INTO TABLE LT_MICINS.

    IF INS IS NOT INITIAL.
      SELECT SINGLE VERWMERKM KURZTEXT TOLERANZUN TOLERANZOB MERKNR STELLEN
        INTO (IT_MIC-MIC,IT_MIC-MICDES,IT_MIC-MICMIN,IT_MIC-MICMAX,IT_MIC-MERKNR,IT_MIC-STELLEN)
        FROM QAMV
        WHERE PRUEFLOS = INS
          AND VERWMERKM = LV_QMIC.

      IF SY-SUBRC EQ 0.
        PERFORM COPY.
        " Outsource TTA: catat MIC lot -> MIC mapping (relabel GET_DATA)
        IF LV_QMIC <> IT_ZMAP-MIC.
          CLEAR GS_TTAMIC.
          GS_TTAMIC-VBELN = IT_DATA-VBELN.
          GS_TTAMIC-CHARG = IT_DATA-CHARG.
          GS_TTAMIC-LMIC  = LV_QMIC.
          GS_TTAMIC-MMIC  = IT_ZMAP-MIC.
          APPEND GS_TTAMIC TO GT_TTAMIC.
        ENDIF.
        IF IT_ZMAP-MIC_DESC IS NOT INITIAL.
          IT_MIC-MICDES = IT_ZMAP-MIC_DESC.
        ENDIF.
        IT_MIC-UOM = IT_ZMAP-UOM.
        IT_MIC-SEQ = 1.
        IT_MIC-INSLOT = INS.
        APPEND IT_MIC TO IT_MIC2.
        " Fix 19/10/2026 (QM04): roll yg nilainya rata-rata sibling SR
        " -> kunci rata-rata per DO = lot perwakilan grup JR.
        IF INS = LOT_SR_CONV.
          READ TABLE GT_LOT_AVG INTO GS_LOT_AVG
               WITH KEY INSLOT = INS MERKNR = IT_MIC-MERKNR.
          IF SY-SUBRC = 0 AND GS_LOT_AVG-REPLOT IS NOT INITIAL.
            CLEAR GS_AVGKEY.
            GS_AVGKEY-VBELN  = IT_MIC-VBELN.
            GS_AVGKEY-CHARG  = IT_MIC-CHARG.
            GS_AVGKEY-MIC    = IT_MIC-MIC.
            GS_AVGKEY-KEYLOT = GS_LOT_AVG-REPLOT.
            APPEND GS_AVGKEY TO GT_AVGKEY.
          ENDIF.
        ENDIF.
      ELSE.
        " Pengecualian untuk MVTR/OTR Barrier yang MIC-nya bisa berbeda (seperti WVTR/O2TR)
        IF IT_ZMAP-MIC CS 'MVTR' OR IT_ZMAP-MIC CS 'OTR'.
          SELECT VERWMERKM KURZTEXT TOLERANZUN TOLERANZOB MERKNR STELLEN
            INTO (IT_MIC-MIC,IT_MIC-MICDES,IT_MIC-MICMIN,IT_MIC-MICMAX,IT_MIC-MERKNR,IT_MIC-STELLEN)
            FROM QAMV
            WHERE PRUEFLOS = INS.
            IF IT_MIC-MIC CS 'MVTR' OR IT_MIC-MIC CS 'WVTR' OR
               IT_MIC-MIC CS 'OTR'  OR IT_MIC-MIC CS 'O2TR'.
              IF IT_MIC-MIC CS IT_ZMAP-MIC OR IT_ZMAP-MIC CS IT_MIC-MIC OR
                 ( IT_ZMAP-MIC CS 'MVTR' AND IT_MIC-MIC CS 'WVTR' ) OR
                 ( IT_ZMAP-MIC CS 'OTR' AND IT_MIC-MIC CS 'O2TR' ).
                PERFORM COPY.
                IF IT_ZMAP-MIC_DESC IS NOT INITIAL.
                  IT_MIC-MICDES = IT_ZMAP-MIC_DESC.
                ENDIF.
                IT_MIC-UOM = IT_ZMAP-UOM.
                IT_MIC-SEQ = 5.
                IT_MIC-INSLOT = INS.
                IF IT_MIC-MIC CS 'MVTR' OR
                   IT_MIC-MIC CS 'WVTR'.
                  IT_MIC-BARRIER_TYPE = 'MVTR'.
                ELSEIF IT_MIC-MIC CS 'OTR' OR
                       IT_MIC-MIC CS 'O2TR'.
                  IT_MIC-BARRIER_TYPE = 'OTR'.
                ELSE.
                  IT_MIC-BARRIER_TYPE = 'X'.
                ENDIF.
                IT_MIC-MIC = IT_ZMAP-MIC. " Timpa agar sesuai dengan Mapping
                APPEND IT_MIC TO IT_MIC2.
              ENDIF.
            ENDIF.
          ENDSELECT.
        ENDIF.
        " 22/12/2026: MIC mapping JR tidak ada di lot JR -> 20 sequence
        " sebelumnya. INSLOT tetap lot JR sendiri; nilai diisi
        " GET_JR_AVG. Tidak ketemu = as-is (SEQ 99 di bawah).
        READ TABLE IT_MIC2 TRANSPORTING NO FIELDS
          WITH KEY MIC = IT_ZMAP-MIC.
        IF SY-SUBRC <> 0 AND
           ( IT_ZMAP-MAPPING CS 'JR Base Film' OR
             IT_ZMAP-MAPPING CS 'JR Converting' ).
          CLEAR LV_PVMOD.
          IF LV_TTABF = 'X'.
            LV_PVMOD = 'T'.
          ELSEIF GV_TTA <> 'X'.
            LV_PVMOD = 'N'.
          ENDIF.
          PERFORM JR_PREV_MIC USING INS IT_ZMAP-MIC LV_PVMOD
                              CHANGING LV_PVLOT LV_PVMIC
                                       LV_PVVAL LV_PVCNT.
          IF LV_PVCNT > 0.
            CLEAR IT_MIC.
            SELECT SINGLE VERWMERKM KURZTEXT TOLERANZUN TOLERANZOB
                          STELLEN
              INTO (IT_MIC-MIC, IT_MIC-MICDES, IT_MIC-MICMIN,
                    IT_MIC-MICMAX, IT_MIC-STELLEN)
              FROM QAMV
              WHERE PRUEFLOS  = LV_PVLOT
                AND VERWMERKM = LV_PVMIC.
            PERFORM COPY.
            IF LV_PVMIC <> IT_ZMAP-MIC.
              CLEAR GS_TTAMIC.
              GS_TTAMIC-VBELN = IT_DATA-VBELN.
              GS_TTAMIC-CHARG = IT_DATA-CHARG.
              GS_TTAMIC-LMIC  = LV_PVMIC.
              GS_TTAMIC-MMIC  = IT_ZMAP-MIC.
              APPEND GS_TTAMIC TO GT_TTAMIC.
            ENDIF.
            IF IT_ZMAP-MIC_DESC IS NOT INITIAL.
              IT_MIC-MICDES = IT_ZMAP-MIC_DESC.
            ENDIF.
            IT_MIC-UOM = IT_ZMAP-UOM.
            IT_MIC-SEQ = 1.
            IT_MIC-INSLOT = INS.
            APPEND IT_MIC TO IT_MIC2.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDLOOP.

  " Pastikan semua MIC dari ZMAP_COA tetap masuk ke list meskipun tidak ada di Inspection Lot
  SORT IT_MIC2 BY MIC.
  LOOP AT IT_ZMAP.
    " Outsource TTA: MIC mapping yang terbaca lewat MIC lot dianggap ada
    LV_QMIC = IT_ZMAP-MIC.
    READ TABLE GT_TTAMIC INTO GS_TTAMIC
      WITH KEY VBELN = IT_DATA-VBELN CHARG = IT_DATA-CHARG
               MMIC  = IT_ZMAP-MIC.
    IF SY-SUBRC = 0.
      LV_QMIC = GS_TTAMIC-LMIC.
    ENDIF.
    " Tanpa BINARY SEARCH: APPEND di loop ini merusak urutan IT_MIC2
    READ TABLE IT_MIC2 WITH KEY MIC = LV_QMIC.
    IF SY-SUBRC <> 0.
      CLEAR IT_MIC.
      PERFORM COPY. " Fix: isi VBELN/POSNR/CHARG/MATNR dst agar match balik di GET_DATA
      IT_MIC-MIC = IT_ZMAP-MIC.
      IT_MIC-METHOD = IT_ZMAP-METHOD.
      " 09/12/2026: MIC versi inspection plan (lot tahap / material DO);
      " tidak ada di plan -> master QPMK/QPMT seperti sebelumnya
      CLEAR LS_MICINS.
      READ TABLE LT_MICINS INTO LS_MICINS
        WITH TABLE KEY MIC = IT_ZMAP-MIC.
      IF LS_MICINS-QMIC IS INITIAL.
        LS_MICINS-QMIC = IT_ZMAP-MIC.
      ENDIF.
      PERFORM GET_PLAN_MIC USING LS_MICINS-INS LS_MICINS-QMIC
                                 IT_ZMAP-MAPPING
                                 IT_DATA-MATNR IT_DATA-WERKS
                           CHANGING LS_PLMIC LV_PLFND.
      IF IT_ZMAP-MIC_DESC IS NOT INITIAL.
        IT_MIC-MICDES = IT_ZMAP-MIC_DESC.
      ELSEIF LV_PLFND = 'X' AND LS_PLMIC-KURZTEXT IS NOT INITIAL.
        IT_MIC-MICDES = LS_PLMIC-KURZTEXT.
      ELSE.
        PERFORM GET_QPMT_LATEST USING IT_ZMAP-MIC IT_DATA-WERKS
                                CHANGING IT_MIC-MICDES LV_QTFND.
        IF LV_QTFND <> 'X'.
          IT_MIC-MICDES = IT_ZMAP-MIC.
        ENDIF.
      ENDIF.
      CLEAR: LS_QPMK, LV_QMFND.
      IF LV_PLFND <> 'X' AND
         ( IT_ZMAP-UOM IS INITIAL OR
           IT_ZMAP-LOWER_LIMIT IS INITIAL OR
           IT_ZMAP-UPPER_LIMIT IS INITIAL ).
        PERFORM GET_QPMK_LATEST USING IT_ZMAP-MIC IT_DATA-WERKS
                                CHANGING LS_QPMK LV_QMFND.
      ENDIF.
      IT_MIC-UOM = IT_ZMAP-UOM.
      IF IT_MIC-UOM IS INITIAL.
        IF LV_PLFND = 'X'.
          IT_MIC-UOM = LS_PLMIC-MASSEINHSW.
        ELSEIF LV_QMFND = 'X'.
          IT_MIC-UOM = LS_QPMK-MASSEINHSW.
        ENDIF.
      ENDIF.
      IF IT_ZMAP-LOWER_LIMIT IS INITIAL OR IT_ZMAP-UPPER_LIMIT IS INITIAL.
        CLEAR: LV_MIN, LV_MAX.
        IF LV_PLFND = 'X'.
          LV_MIN = LS_PLMIC-TOLERANZUN.
          LV_MAX = LS_PLMIC-TOLERANZOB.
        ELSEIF LV_QMFND = 'X'.
          LV_MIN = LS_QPMK-TOLERANZUN.
          LV_MAX = LS_QPMK-TOLERANZOB.
        ENDIF.
        IF IT_ZMAP-LOWER_LIMIT IS INITIAL.
          IT_MIC-MICMIN = LV_MIN.
        ENDIF.
        IF IT_ZMAP-UPPER_LIMIT IS INITIAL.
          IT_MIC-MICMAX = LV_MAX.
        ENDIF.
      ENDIF.
      IT_MIC-SEQ = 99. " Penanda tidak ada di Inspection Lot
      IT_MIC-INSLOT = ''.
      " 09/12/2026 (no.15): L/T/M sesuai lot & inspection plan tahap
      CLEAR LS_MICINS.
      READ TABLE LT_MICINS INTO LS_MICINS
        WITH TABLE KEY MIC = IT_ZMAP-MIC.
      IF LS_MICINS-QMIC IS INITIAL.
        LS_MICINS-QMIC = IT_ZMAP-MIC.
      ENDIF.
      CLEAR GS_NOMIC.
      GS_NOMIC-VBELN = IT_DATA-VBELN.
      GS_NOMIC-MATNR = IT_DATA-MATNR.
      GS_NOMIC-MIC   = IT_ZMAP-MIC.
      GS_NOMIC-LOT   = LS_MICINS-INS.
      INSERT GS_NOMIC INTO TABLE GT_NOMIC.
*NO15_OFF      PERFORM NOLOT_STATUS USING LS_MICINS-INS LS_MICINS-QMIC
*NO15_OFF                                 IT_ZMAP-MAPPING
*NO15_OFF                           CHANGING IT_MIC-LOT_ST.
*NO15_OFF      IT_MIC-LOT_MAP = IT_ZMAP-MAPPING.
      APPEND IT_MIC TO IT_MIC2.
    ENDIF.
  ENDLOOP.

  SORT IT_MIC2 BY MIC ASCENDING.
  DELETE ADJACENT DUPLICATES FROM IT_MIC2 COMPARING MIC.

  CLEAR CTR.
  CTR = LINES( IT_MIC2 ).
  IF CTR NE 0.
    APPEND LINES OF IT_MIC2 FROM 1 TO CTR TO IT_MIC1.
  ENDIF.
  CLEAR IT_MIC2. REFRESH IT_MIC2.
ENDFORM.                    " GET_MIC
*&---------------------------------------------------------------------*
*&      Form  COPY
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM COPY .
  IT_MIC-VBELN = IT_DATA-VBELN.
  IT_MIC-POSNR = IT_DATA-POSNR.
  IT_MIC-CHARG = IT_DATA-CHARG.
  IT_MIC-NOMSR = IT_DATA-NOMSR.
  IT_MIC-ZZTYPE = IT_DATA-ZZTYPE.
  IT_MIC-MATNR = IT_DATA-MATNR.
  IT_MIC-UECHA = IT_DATA-UECHA.
  IT_MIC-WERKS = IT_DATA-WERKS.
ENDFORM.                    " COPY
*&---------------------------------------------------------------------*
*&      Form  DOWNLOAD
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DOWNLOAD .
  TABLES RLGRAP.

  DATA:  DEF_PATH LIKE RLGRAP-FILENAME.
  DATA: TMP_FILENAME LIKE RLGRAP-FILENAME.
  DATA V_FILENAME TYPE STRING.
  DATA : BEGIN OF IT_FIELDNAMES OCCURS 0,
           FIELD(30),
         END OF IT_FIELDNAMES.

  REFRESH IT_FIELDNAMES.
  CLEAR IT_FIELDNAMES.
  IT_FIELDNAMES-FIELD = 'Delivery'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Item'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Material'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'MIC'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'MIC Description'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Unit Of Measure'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Testing Method '.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Lower Limit'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Upper Limit'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Value'.
  APPEND IT_FIELDNAMES.

  CLEAR: IT_EXPORT.
  REFRESH:IT_EXPORT.
  LOOP AT IT_DATA WHERE CHK EQ 'X'.
    CLEAR IT_EXPORT.
    IT_EXPORT-VBELN = IT_DATA-VBELN.
    IT_EXPORT-UECHA = IT_DATA-UECHA.
    IT_EXPORT-MATNR = IT_DATA-MATNR.
    IT_EXPORT-MIC = IT_DATA-MIC.
    IT_EXPORT-MICDES = IT_DATA-MICDES.
    IT_EXPORT-UOM = IT_DATA-UOM.
    IT_EXPORT-METHOD = IT_DATA-METHOD.
    IT_EXPORT-MICMIN = IT_DATA-MICMIN.
    IT_EXPORT-MICMAX = IT_DATA-MICMAX.
    IT_EXPORT-CMICMIT = IT_DATA-CMICMIT.
*    IT_EXPORT-CHK = IT_DATA-CHK.
    APPEND IT_EXPORT.
  ENDLOOP.

  CALL FUNCTION 'WS_FILENAME_GET'
    EXPORTING
      DEF_FILENAME     = RLGRAP-FILENAME
      DEF_PATH         = DEF_PATH
      MASK             = ',*.xls.'
      MODE             = 'S'
      TITLE            = TEXT-011
    IMPORTING
      FILENAME         = TMP_FILENAME
    EXCEPTIONS
      INV_WINSYS       = 01
      NO_BATCH         = 02
      SELECTION_CANCEL = 03
      SELECTION_ERROR  = 04.

  IF SY-SUBRC = 0.
    RLGRAP-FILENAME = TMP_FILENAME.
  ELSE.
    EXIT.
  ENDIF.
  CONCATENATE RLGRAP-FILENAME '.XLS' INTO V_FILENAME.
*  V_FILENAME = RLGRAP-FILENAME.
  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      FILENAME              = V_FILENAME
      FILETYPE              = 'ASC'
      WRITE_FIELD_SEPARATOR = 'X'
      CONFIRM_OVERWRITE     = 'X'
      SHOW_TRANSFER_STATUS  = 'X'
    TABLES
      DATA_TAB              = IT_EXPORT
      FIELDNAMES            = IT_FIELDNAMES.

  IF SY-SUBRC <> 0.
    MESSAGE I000(0K) WITH 'Download error'.
    STOP.
  ENDIF.

ENDFORM.                    " DOWNLOAD
*&---------------------------------------------------------------------*
*&      Form  SELALL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM SELALL .
  LOOP AT IT_DATA WHERE CHK NE 'X'.
    IT_DATA-CHK = 'X'.
    MODIFY IT_DATA.
  ENDLOOP.
ENDFORM.                    " SELALL
*&---------------------------------------------------------------------*
*&      Form  DESALL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DESALL .
  LOOP AT IT_DATA WHERE CHK EQ 'X'.
    IT_DATA-CHK = ''.
    MODIFY IT_DATA.
  ENDLOOP.
ENDFORM.                    " DESALL
*&---------------------------------------------------------------------*
*&      Form  DOWNLOAD_DETAIL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DOWNLOAD_DETAIL .
*  TABLES RLGRAP.

  DATA:  DEF_PATH LIKE RLGRAP-FILENAME.
  DATA: TMP_FILENAME LIKE RLGRAP-FILENAME.
  DATA V_FILENAME TYPE STRING.
  DATA : BEGIN OF IT_FIELDNAMES OCCURS 0,
           FIELD(30),
         END OF IT_FIELDNAMES.

  REFRESH IT_FIELDNAMES.
  CLEAR IT_FIELDNAMES.
  IT_FIELDNAMES-FIELD = 'Properties'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Unit of Measure'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Testing Method'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Lower Limit'.
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Upper Limit'.
  APPEND IT_FIELDNAMES.
  IT_FIELDNAMES-FIELD = 'Value'.
  APPEND IT_FIELDNAMES.
  REFRESH IT_DETAILD.
  LOOP AT IT_DETAIL WHERE CHK = 'X'.
    MOVE-CORRESPONDING IT_DETAIL TO IT_DETAILD.
    APPEND IT_DETAILD.
  ENDLOOP.

  CALL FUNCTION 'WS_FILENAME_GET'
    EXPORTING
      DEF_FILENAME     = RLGRAP-FILENAME
      DEF_PATH         = DEF_PATH
      MASK             = ',*.xls.'
      MODE             = 'S'
      TITLE            = TEXT-011
    IMPORTING
      FILENAME         = TMP_FILENAME
    EXCEPTIONS
      INV_WINSYS       = 01
      NO_BATCH         = 02
      SELECTION_CANCEL = 03
      SELECTION_ERROR  = 04.

  IF SY-SUBRC = 0.
    RLGRAP-FILENAME = TMP_FILENAME.
  ELSE.
    EXIT.
  ENDIF.
  CONCATENATE RLGRAP-FILENAME '.XLS' INTO V_FILENAME.
  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      FILENAME              = V_FILENAME
      FILETYPE              = 'ASC'
      WRITE_FIELD_SEPARATOR = 'X'
      CONFIRM_OVERWRITE     = 'X'
      SHOW_TRANSFER_STATUS  = 'X'
    TABLES
      DATA_TAB              = IT_DETAILD
      FIELDNAMES            = IT_FIELDNAMES.

  IF SY-SUBRC <> 0.
    MESSAGE I000(0K) WITH 'Download error'.
    STOP.
  ENDIF.

ENDFORM.                    " DOWNLOAD_DETAIL
*&---------------------------------------------------------------------*
*&      Form  DOWNLOAD_BATCH_LIST_XLSX
*&---------------------------------------------------------------------*
FORM DOWNLOAD_BATCH_LIST_XLSX.
  DATA: LT_CFG TYPE TABLE OF ZMAP_COA_GRP_COL WITH HEADER LINE,
        LV_VALUE TYPE STRING,
        LV_FIELD_NAME TYPE STRING,
        LV_DEFAULT_FILENAME TYPE STRING,
        LV_FILENAME TYPE STRING,
        LV_FILENAME_OLE TYPE C LENGTH 255,
        LV_PATH TYPE STRING,
        LV_PATH_MEMORY TYPE C LENGTH 255,
        LV_VBELN_PAD TYPE LIKP-VBELN,
        LV_COL_COUNT TYPE I,
        LV_COL_WIDTH TYPE P LENGTH 8 DECIMALS 2,
        LV_TOTAL_WIDTH TYPE I,
        LV_COLUMN TYPE I,
        LV_ROW TYPE I,
        LV_OFFSET TYPE I,
        LV_LAST_COLUMN TYPE C,
        LV_ROW_TEXT TYPE C LENGTH 10,
        LV_PRINT_AREA TYPE C LENGTH 30,
        LV_INDEX_TEXT TYPE NUMC2,
        LV_USER_ACTION TYPE I,
        LV_ACTION TYPE C,
        LV_ORIENTATION TYPE I,
        LV_FILE_EXISTS TYPE ABAP_BOOL,
        LO_EXCEL TYPE OLE2_OBJECT,
        LO_WORKBOOKS TYPE OLE2_OBJECT,
        LO_WORKBOOK TYPE OLE2_OBJECT,
        LO_SHEET TYPE OLE2_OBJECT,
        LO_CELL TYPE OLE2_OBJECT,
        LO_TITLE_START TYPE OLE2_OBJECT,
        LO_TITLE_END TYPE OLE2_OBJECT,
        LO_TITLE_RANGE TYPE OLE2_OBJECT,
        LO_BORDERS TYPE OLE2_OBJECT,
        LO_FONT TYPE OLE2_OBJECT,
        LO_COLUMNS TYPE OLE2_OBJECT,
        LO_HEADER_ROW TYPE OLE2_OBJECT,
        LO_PAGE_SETUP TYPE OLE2_OBJECT,
        LO_HDR_START TYPE OLE2_OBJECT,
        LO_HDR_END TYPE OLE2_OBJECT,
        LO_HDR_RANGE TYPE OLE2_OBJECT,
        LV_LFART TYPE LIKP-LFART,
        LV_EXP_KUNNR TYPE LIKP-KUNAG,
        LV_EXP_QTY TYPE CHAR12,
        LV_EXP_PROD TYPE CHAR80,
        LT_HDR TYPE TT_EXP_HDR_LINE,
        LS_HDR TYPE TY_EXP_HDR_LINE,
        LV_TBL_ROW TYPE I,
        LV_LBL_LEN TYPE I,
        LV_CUR_WIDTH TYPE P LENGTH 8 DECIMALS 2,
        LV_POP_X1 TYPE I,
        LV_POP_Y1 TYPE I,
        LV_POP_X2 TYPE I,
        LV_POP_Y2 TYPE I,
* AutoFit lebar kolom Batch List (lebar ikut isi data).
        LO_RNG TYPE OLE2_OBJECT,
        LO_RNG_COLS TYPE OLE2_OBJECT,
        LO_C1 TYPE OLE2_OBJECT,
        LO_C2 TYPE OLE2_OBJECT,
        LV_HROW TYPE I,
        LV_K TYPE I,
        LV_K1 TYPE I,
        LV_R1 TYPE I,
        LV_NEED TYPE P LENGTH 8 DECIMALS 2,
        LV_LW TYPE I,
        LV_W TYPE P LENGTH 8 DECIMALS 2,
        LV_SUMW TYPE P LENGTH 8 DECIMALS 2,
        LV_PT TYPE P LENGTH 8 DECIMALS 2,
        LV_SUM_PT TYPE P LENGTH 8 DECIMALS 2,
        LV_WORD TYPE STRING,
        LT_WORDS TYPE STANDARD TABLE OF STRING,
        LT_HWORD TYPE STANDARD TABLE OF I.
  FIELD-SYMBOLS: <FS_VALUE> TYPE ANY.

  PERFORM PREPARE_DYNAMIC_ROLL_COLUMNS USING VBELN.
  IF GT_DYN_ROLL[] IS INITIAL.
    MESSAGE 'Batch List tidak memiliki data' TYPE 'I'.
    RETURN.
  ENDIF.

  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = VBELN
    IMPORTING
      OUTPUT = LV_VBELN_PAD.
  " Kolom Batch List: customer -> group (ZMAP_COA_GRP_CST) -> kolom
  PERFORM GET_BATCH_COL_CFG USING LV_VBELN_PAD CHANGING LT_CFG[].

  DESCRIBE TABLE LT_CFG LINES LV_COL_COUNT.
  IF LV_COL_COUNT = 0.
    MESSAGE 'Kolom Batch List untuk customer ini belum diatur. Silakan hubungi Tim QA.' TYPE 'I'.
    RETURN.
  ENDIF.

* Popup Batch List: Open / Save As / Open And Save + opsi header.
  SELECT SINGLE LFART INTO LV_LFART
    FROM LIKP WHERE VBELN = LV_VBELN_PAD.
  IF LV_LFART = 'ZELF'.
    GV_BL_EXPORT = ABAP_TRUE.
  ELSE.
    GV_BL_EXPORT = ABAP_FALSE.
  ENDIF.
  P_BLHDR = 'X'.
* Popup di tengah jendela SAP (lebar 50, tinggi 8).
  LV_POP_X1 = ( SY-SCOLS - 50 ) / 2.
  IF LV_POP_X1 < 1.
    LV_POP_X1 = 1.
  ENDIF.
  LV_POP_Y1 = ( SY-SROWS - 8 ) / 2.
  IF LV_POP_Y1 < 1.
    LV_POP_Y1 = 1.
  ENDIF.
  LV_POP_X2 = LV_POP_X1 + 50.
  LV_POP_Y2 = LV_POP_Y1 + 8.
  CALL SELECTION-SCREEN 9001 STARTING AT LV_POP_X1 LV_POP_Y1
                             ENDING AT LV_POP_X2 LV_POP_Y2.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  IF P_BLOPN = 'X'.
    LV_ACTION = '1'.
  ELSEIF P_BLSAV = 'X'.
    LV_ACTION = '2'.
  ELSE.
    LV_ACTION = '3'.
  ENDIF.

* Header Batch List (opsi Tampilkan Header):
* - DO export: ikut centangan tersimpan customer; nilai manual
*   diambil dari isian popup Export COA Header untuk DO yang sama.
* - DO domestik: header tetap seperti COA domestik (ZQMF_COA).
  IF P_BLHDR = 'X'.
    IF GV_BL_EXPORT = ABAP_TRUE.
      WRITE NTGEW TO LV_EXP_QTY DECIMALS 2.
      CONDENSE LV_EXP_QTY.
      LV_EXP_PROD = PRODUCT.
      PERFORM FILL_EXP_HDR_VALUES
        USING LV_VBELN_PAD LV_EXP_QTY LV_EXP_PROD
        CHANGING LV_EXP_KUNNR.
      PERFORM GET_BL_WIDTH CHANGING GV_BL_WIDTH.
      PERFORM GET_EXP_HDR_LINES CHANGING LT_HDR.
    ELSE.
      PERFORM GET_BL_WIDTH CHANGING GV_BL_WIDTH.
      PERFORM GET_DOM_HDR_LINES CHANGING LT_HDR.
    ENDIF.
    CLEAR GV_BL_WIDTH.
  ENDIF.

  IF LV_ACTION <> '1'.
    CONCATENATE 'COA_BATCH_LIST_' VBELN '_'
                SY-DATUM '_' SY-UZEIT '.XLSX'
           INTO LV_DEFAULT_FILENAME.
    GET PARAMETER ID 'ZCOA_DIR' FIELD LV_PATH_MEMORY.
    LV_PATH = LV_PATH_MEMORY.
    CALL METHOD CL_GUI_FRONTEND_SERVICES=>FILE_SAVE_DIALOG
      EXPORTING
        WINDOW_TITLE         = 'Save COA Batch List'
        DEFAULT_EXTENSION    = 'XLSX'
        DEFAULT_FILE_NAME    = LV_DEFAULT_FILENAME
        FILE_FILTER          = 'Excel Workbook (*.xlsx)|*.xlsx|'
        INITIAL_DIRECTORY    = LV_PATH
      CHANGING
        FILENAME             = LV_DEFAULT_FILENAME
        PATH                 = LV_PATH
        FULLPATH             = LV_FILENAME
        USER_ACTION          = LV_USER_ACTION
      EXCEPTIONS
        OTHERS               = 1.
    IF SY-SUBRC <> 0 OR
       LV_USER_ACTION = CL_GUI_FRONTEND_SERVICES=>ACTION_CANCEL.
      RETURN.
    ENDIF.
    LV_PATH_MEMORY = LV_PATH.
    SET PARAMETER ID 'ZCOA_DIR' FIELD LV_PATH_MEMORY.
  ENDIF.

  CREATE OBJECT LO_EXCEL 'EXCEL.APPLICATION'.
  IF SY-SUBRC <> 0.
    MESSAGE 'Microsoft Excel tidak dapat dijalankan' TYPE 'I'.
    RETURN.
  ENDIF.
  SET PROPERTY OF LO_EXCEL 'DisplayAlerts' = 0.
  GET PROPERTY OF LO_EXCEL 'Workbooks' = LO_WORKBOOKS.
  CALL METHOD OF LO_WORKBOOKS 'Add' = LO_WORKBOOK.
  GET PROPERTY OF LO_EXCEL 'ActiveSheet' = LO_SHEET.
  SET PROPERTY OF LO_SHEET 'Name' = 'Batch List'.

  CALL METHOD OF LO_SHEET 'Cells' = LO_TITLE_START
    EXPORTING #1 = 1 #2 = 1.
  CALL METHOD OF LO_SHEET 'Cells' = LO_TITLE_END
    EXPORTING #1 = 1 #2 = LV_COL_COUNT.
  CALL METHOD OF LO_SHEET 'Range' = LO_TITLE_RANGE
    EXPORTING #1 = LO_TITLE_START #2 = LO_TITLE_END.
  CALL METHOD OF LO_TITLE_RANGE 'Merge'.
  SET PROPERTY OF LO_TITLE_RANGE 'Value' = 'Batch List'.
  SET PROPERTY OF LO_TITLE_RANGE 'HorizontalAlignment' = -4108.
  SET PROPERTY OF LO_TITLE_RANGE 'VerticalAlignment' = -4108.
  GET PROPERTY OF LO_TITLE_RANGE 'Font' = LO_FONT.
  SET PROPERTY OF LO_FONT 'Bold' = 1.
  SET PROPERTY OF LO_FONT 'Size' = 16.

* Header export di bawah judul; tabel bergeser ke bawah.
* Isi header ditulis setelah lebar kolom data di-AutoFit.
  LV_TBL_ROW = 3.
  IF LT_HDR IS NOT INITIAL.
    DESCRIBE TABLE LT_HDR LINES LV_TBL_ROW.
    LV_TBL_ROW = LV_TBL_ROW + 4.
  ENDIF.

  LOOP AT LT_CFG.
    LV_COLUMN = SY-TABIX.
    LV_INDEX_TEXT = LV_COLUMN.
    CONCATENATE 'GS_DYN_HDR-HDR' LV_INDEX_TEXT INTO LV_FIELD_NAME.
    UNASSIGN <FS_VALUE>.
    ASSIGN (LV_FIELD_NAME) TO <FS_VALUE>.
    CLEAR LV_VALUE.
    IF <FS_VALUE> IS ASSIGNED.
      LV_VALUE = <FS_VALUE>.
    ENDIF.
    CALL METHOD OF LO_SHEET 'Cells' = LO_CELL
      EXPORTING #1 = LV_TBL_ROW #2 = LV_COLUMN.
    SET PROPERTY OF LO_CELL 'Value' = LV_VALUE.
    SET PROPERTY OF LO_CELL 'HorizontalAlignment' = -4108.
    SET PROPERTY OF LO_CELL 'VerticalAlignment' = -4108.
    SET PROPERTY OF LO_CELL 'WrapText' = -1.
    GET PROPERTY OF LO_CELL 'Borders' = LO_BORDERS.
    SET PROPERTY OF LO_BORDERS 'LineStyle' = 1.
    SET PROPERTY OF LO_BORDERS 'Weight' = 2.
    GET PROPERTY OF LO_CELL 'Font' = LO_FONT.
    SET PROPERTY OF LO_FONT 'Bold' = 1.

* Kata terpanjang label kolom: batas minimal lebar (label boleh 2 baris).
    CLEAR: LV_LW, LT_WORDS.
    SPLIT LV_VALUE AT SPACE INTO TABLE LT_WORDS.
    LOOP AT LT_WORDS INTO LV_WORD.
      IF STRLEN( LV_WORD ) > LV_LW.
        LV_LW = STRLEN( LV_WORD ).
      ENDIF.
    ENDLOOP.
    APPEND LV_LW TO LT_HWORD.
    CALL METHOD OF LO_SHEET 'Columns' = LO_COLUMNS
      EXPORTING #1 = LV_COLUMN.
    IF LT_CFG-FIELD_NAME = 'BATCH_NUMBER' OR
       LT_CFG-FIELD_NAME = 'ROLL_NUMBER'   OR
       LT_CFG-FIELD_NAME = 'DO_NUMBER'     OR
       LT_CFG-FIELD_NAME = 'PO_NUMBER'     OR
       LT_CFG-FIELD_NAME = 'HU_NUMBER'     OR
       LT_CFG-FIELD_NAME = 'NO_PALET'      OR
       LT_CFG-FIELD_NAME = 'GG_PART_NUMBER'.
      SET PROPERTY OF LO_COLUMNS 'NumberFormat' = '@'.
    ENDIF.
  ENDLOOP.
* 04/12/2026: Batch List DO besar (2.300 roll) lambat. Dulu tiap sel
* 7-8 perintah OLE (format, value, rata, border), dikirim satu per
* satu ke GUI. Sekarang per sel hanya Value (+ format teks bila perlu),
* diantre NO FLUSH dan dikirim per 200 baris. Format teks kolom sudah
* dipasang di loop header; rata tengah + border dipasang sekali untuk
* seluruh area data (hasil sama).
  DATA: LT_TXTCOL TYPE STANDARD TABLE OF CHAR1 WITH DEFAULT KEY,
        LV_TXTCOL TYPE CHAR1,
        LV_NROW   TYPE I.
* Handle sel untuk antrean NO FLUSH tidak boleh variabel lokal.
  STATICS SO_CELL TYPE OLE2_OBJECT.
  LOOP AT LT_CFG.
    IF LT_CFG-FIELD_NAME = 'BATCH_NUMBER' OR
       LT_CFG-FIELD_NAME = 'ROLL_NUMBER'   OR
       LT_CFG-FIELD_NAME = 'DO_NUMBER'     OR
       LT_CFG-FIELD_NAME = 'PO_NUMBER'     OR
       LT_CFG-FIELD_NAME = 'HU_NUMBER'     OR
       LT_CFG-FIELD_NAME = 'NO_PALET'      OR
       LT_CFG-FIELD_NAME = 'GG_PART_NUMBER'.
      APPEND 'X' TO LT_TXTCOL.
    ELSE.
      APPEND ' ' TO LT_TXTCOL.
    ENDIF.
  ENDLOOP.
  LV_ROW = LV_TBL_ROW.
  LOOP AT GT_DYN_ROLL.
    LV_ROW = LV_ROW + 1.
    DO LV_COL_COUNT TIMES.
      LV_COLUMN = SY-INDEX.
      LV_INDEX_TEXT = LV_COLUMN.
      CONCATENATE 'GT_DYN_ROLL-COL' LV_INDEX_TEXT INTO LV_FIELD_NAME.
      UNASSIGN <FS_VALUE>.
      ASSIGN (LV_FIELD_NAME) TO <FS_VALUE>.
      CLEAR LV_VALUE.
      IF <FS_VALUE> IS ASSIGNED.
        LV_VALUE = <FS_VALUE>.
      ENDIF.
      CALL METHOD OF LO_SHEET 'Cells' = SO_CELL NO FLUSH
        EXPORTING #1 = LV_ROW #2 = LV_COLUMN.
      CLEAR LV_TXTCOL.
      READ TABLE LT_TXTCOL INTO LV_TXTCOL INDEX LV_COLUMN.
      IF LV_TXTCOL IS INITIAL AND LV_VALUE IS NOT INITIAL AND
         LV_VALUE(1) = '0' AND LV_VALUE CO '0123456789 '.
        SET PROPERTY OF SO_CELL 'NumberFormat' = '@' NO FLUSH.
      ENDIF.
      SET PROPERTY OF SO_CELL 'Value' = LV_VALUE NO FLUSH.
    ENDDO.
    LV_NROW = LV_NROW + 1.
    IF LV_NROW >= 200.
      CALL METHOD CL_GUI_CFW=>FLUSH
        EXCEPTIONS
          OTHERS = 1.
      CLEAR LV_NROW.
    ENDIF.
  ENDLOOP.
  IF LV_ROW > LV_TBL_ROW.
    LV_R1 = LV_TBL_ROW + 1.
    CALL METHOD OF LO_SHEET 'Cells' = LO_C1
      EXPORTING #1 = LV_R1 #2 = 1.
    CALL METHOD OF LO_SHEET 'Cells' = LO_C2
      EXPORTING #1 = LV_ROW #2 = LV_COL_COUNT.
    CALL METHOD OF LO_SHEET 'Range' = LO_RNG
      EXPORTING #1 = LO_C1 #2 = LO_C2.
    SET PROPERTY OF LO_RNG 'HorizontalAlignment' = -4108.
    SET PROPERTY OF LO_RNG 'VerticalAlignment' = -4108.
    GET PROPERTY OF LO_RNG 'Borders' = LO_BORDERS.
    SET PROPERTY OF LO_BORDERS 'LineStyle' = 1.
    SET PROPERTY OF LO_BORDERS 'Weight' = 2.
  ENDIF.
* Lebar kolom = AutoFit isi data + ruang 2, maksimal sesuai Size
* mapping (S = 12, M = 18, L = 24). Bila isi lebih panjang dari batas,
* sel data kolom itu dibuat Wrap Text (turun baris, tidak terpotong).
* Minimal: kata terpanjang label kolom + 3, dan minimal 6.
  LV_R1 = LV_TBL_ROW + 1.
  DO LV_COL_COUNT TIMES.
    LV_COLUMN = SY-INDEX.
    CALL METHOD OF LO_SHEET 'Columns' = LO_COLUMNS
      EXPORTING #1 = LV_COLUMN.
    IF LV_ROW > LV_TBL_ROW.
      CALL METHOD OF LO_SHEET 'Cells' = LO_C1
        EXPORTING #1 = LV_R1 #2 = LV_COLUMN.
      CALL METHOD OF LO_SHEET 'Cells' = LO_C2
        EXPORTING #1 = LV_ROW #2 = LV_COLUMN.
      CALL METHOD OF LO_SHEET 'Range' = LO_RNG
        EXPORTING #1 = LO_C1 #2 = LO_C2.
      GET PROPERTY OF LO_RNG 'Columns' = LO_RNG_COLS.
      CALL METHOD OF LO_RNG_COLS 'AutoFit'.
    ENDIF.
    GET PROPERTY OF LO_COLUMNS 'ColumnWidth' = LV_W.
    READ TABLE LT_CFG INDEX LV_COLUMN.
    CASE LT_CFG-COL_SIZE.
      WHEN 'L'.
        LV_NEED = 24.
      WHEN 'M'.
        LV_NEED = 18.
      WHEN OTHERS.
        LV_NEED = 12.
    ENDCASE.
    IF LV_W > LV_NEED AND LV_ROW > LV_TBL_ROW.
      SET PROPERTY OF LO_RNG 'WrapText' = -1.
    ENDIF.
    LV_W = LV_W + 2.
    IF LV_W > LV_NEED.
      LV_W = LV_NEED.
    ENDIF.
    CLEAR LV_LW.
    READ TABLE LT_HWORD INTO LV_LW INDEX LV_COLUMN.
    LV_NEED = LV_LW + 3.
    IF LV_W < LV_NEED.
      LV_W = LV_NEED.
    ENDIF.
    IF LV_W < 6.
      LV_W = 6.
    ENDIF.
    SET PROPERTY OF LO_COLUMNS 'ColumnWidth' = LV_W.
  ENDDO.
* Tinggi baris data menyesuaikan isi yang turun baris.
  IF LV_ROW > LV_TBL_ROW.
    CALL METHOD OF LO_SHEET 'Cells' = LO_C1
      EXPORTING #1 = LV_R1 #2 = 1.
    CALL METHOD OF LO_SHEET 'Cells' = LO_C2
      EXPORTING #1 = LV_ROW #2 = LV_COL_COUNT.
    CALL METHOD OF LO_SHEET 'Range' = LO_RNG
      EXPORTING #1 = LO_C1 #2 = LO_C2.
    GET PROPERTY OF LO_RNG 'Rows' = LO_RNG_COLS.
    CALL METHOD OF LO_RNG_COLS 'AutoFit'.
  ENDIF.

* Header export: label digabung di kolom A..K (K = kolom terkecil yang
* cukup untuk label terpanjang), nilai digabung di kolom K+1..terakhir.
  IF LT_HDR IS NOT INITIAL.
    CLEAR LV_LBL_LEN.
    LOOP AT LT_HDR INTO LS_HDR.
      LV_VALUE = LS_HDR-LABEL.
      IF STRLEN( LV_VALUE ) > LV_LBL_LEN.
        LV_LBL_LEN = STRLEN( LV_VALUE ).
      ENDIF.
    ENDLOOP.
    CLEAR: LV_K, LV_SUMW.
    LV_NEED = LV_LBL_LEN + 2.
    LV_K1 = LV_COL_COUNT - 1.
    WHILE LV_K < LV_K1 AND LV_SUMW < LV_NEED.
      LV_K = LV_K + 1.
      CALL METHOD OF LO_SHEET 'Columns' = LO_COLUMNS
        EXPORTING #1 = LV_K.
      GET PROPERTY OF LO_COLUMNS 'ColumnWidth' = LV_W.
      LV_SUMW = LV_SUMW + LV_W.
    ENDWHILE.
    IF LV_K > 0 AND LV_SUMW < LV_NEED.
* Kolom data terlalu sedikit/sempit: lebarkan kolom label terakhir.
      CALL METHOD OF LO_SHEET 'Columns' = LO_COLUMNS
        EXPORTING #1 = LV_K.
      GET PROPERTY OF LO_COLUMNS 'ColumnWidth' = LV_W.
      LV_W = LV_W + LV_NEED - LV_SUMW.
      SET PROPERTY OF LO_COLUMNS 'ColumnWidth' = LV_W.
    ENDIF.
    LV_HROW = 2.
    LOOP AT LT_HDR INTO LS_HDR.
      LV_HROW = LV_HROW + 1.
      IF LV_COL_COUNT > 1.
        CALL METHOD OF LO_SHEET 'Cells' = LO_C1
          EXPORTING #1 = LV_HROW #2 = 1.
        CALL METHOD OF LO_SHEET 'Cells' = LO_C2
          EXPORTING #1 = LV_HROW #2 = LV_K.
        CALL METHOD OF LO_SHEET 'Range' = LO_RNG
          EXPORTING #1 = LO_C1 #2 = LO_C2.
        IF LV_K > 1.
          CALL METHOD OF LO_RNG 'Merge'.
        ENDIF.
        SET PROPERTY OF LO_RNG 'NumberFormat' = '@'.
        SET PROPERTY OF LO_RNG 'Value' = LS_HDR-LABEL.
        SET PROPERTY OF LO_RNG 'HorizontalAlignment' = -4131.
        GET PROPERTY OF LO_RNG 'Font' = LO_FONT.
        SET PROPERTY OF LO_FONT 'Bold' = 1.
        LV_K1 = LV_K + 1.
        CALL METHOD OF LO_SHEET 'Cells' = LO_HDR_START
          EXPORTING #1 = LV_HROW #2 = LV_K1.
        CALL METHOD OF LO_SHEET 'Cells' = LO_HDR_END
          EXPORTING #1 = LV_HROW #2 = LV_COL_COUNT.
        CALL METHOD OF LO_SHEET 'Range' = LO_HDR_RANGE
          EXPORTING #1 = LO_HDR_START #2 = LO_HDR_END.
        IF LV_K1 < LV_COL_COUNT.
          CALL METHOD OF LO_HDR_RANGE 'Merge'.
        ENDIF.
        SET PROPERTY OF LO_HDR_RANGE 'NumberFormat' = '@'.
        CONCATENATE ':' LS_HDR-VALUE INTO LV_VALUE
          SEPARATED BY SPACE.
        SET PROPERTY OF LO_HDR_RANGE 'Value' = LV_VALUE.
        SET PROPERTY OF LO_HDR_RANGE 'HorizontalAlignment' = -4131.
* 08/12/2026: nilai panjang (mis. Width) turun baris di sel gabungan;
* Excel tidak AutoFit sel gabungan, tinggi baris dihitung sendiri.
        PERFORM BL_HDR_WRAP USING LO_SHEET LV_HROW LV_K1 LV_COL_COUNT
                                  LV_VALUE LO_HDR_RANGE LO_RNG.
      ELSE.
        CALL METHOD OF LO_SHEET 'Cells' = LO_CELL
          EXPORTING #1 = LV_HROW #2 = 1.
        SET PROPERTY OF LO_CELL 'NumberFormat' = '@'.
        CONCATENATE LS_HDR-LABEL ':' LS_HDR-VALUE INTO LV_VALUE
          SEPARATED BY SPACE.
        SET PROPERTY OF LO_CELL 'Value' = LV_VALUE.
        PERFORM BL_HDR_WRAP USING LO_SHEET LV_HROW 1 1
                                  LV_VALUE LO_CELL LO_CELL.
      ENDIF.
    ENDLOOP.
  ENDIF.

  CALL METHOD OF LO_SHEET 'Rows' = LO_HEADER_ROW
    EXPORTING #1 = LV_TBL_ROW.
  CALL METHOD OF LO_HEADER_ROW 'AutoFit'.

* Orientasi: total lebar kolom (point) dibanding lebar cetak A4 portrait
* (595 pt - margin kiri/kanan 18 pt = 559 pt).
  CLEAR LV_SUM_PT.
  DO LV_COL_COUNT TIMES.
    LV_COLUMN = SY-INDEX.
    CALL METHOD OF LO_SHEET 'Columns' = LO_COLUMNS
      EXPORTING #1 = LV_COLUMN.
    GET PROPERTY OF LO_COLUMNS 'Width' = LV_PT.
    LV_SUM_PT = LV_SUM_PT + LV_PT.
  ENDDO.

  GET PROPERTY OF LO_SHEET 'PageSetup' = LO_PAGE_SETUP.
  IF LV_SUM_PT > 559.
    LV_ORIENTATION = 2.
  ELSE.
    LV_ORIENTATION = 1.
  ENDIF.
  LV_OFFSET = LV_COL_COUNT - 1.
  LV_LAST_COLUMN = SY-ABCDE+LV_OFFSET(1).
  WRITE LV_ROW TO LV_ROW_TEXT LEFT-JUSTIFIED.
  CONCATENATE '$A$1:$' LV_LAST_COLUMN '$' LV_ROW_TEXT
         INTO LV_PRINT_AREA.
  SET PROPERTY OF LO_PAGE_SETUP 'Orientation' = LV_ORIENTATION.
  SET PROPERTY OF LO_PAGE_SETUP 'PaperSize' = 9.
  SET PROPERTY OF LO_PAGE_SETUP 'Zoom' = 0.
  SET PROPERTY OF LO_PAGE_SETUP 'FitToPagesWide' = 1.
  SET PROPERTY OF LO_PAGE_SETUP 'FitToPagesTall' = 0.
  SET PROPERTY OF LO_PAGE_SETUP 'LeftMargin' = 18.
  SET PROPERTY OF LO_PAGE_SETUP 'RightMargin' = 18.
  SET PROPERTY OF LO_PAGE_SETUP 'TopMargin' = 36.
  SET PROPERTY OF LO_PAGE_SETUP 'BottomMargin' = 36.
  SET PROPERTY OF LO_PAGE_SETUP 'HeaderMargin' = 18.
  SET PROPERTY OF LO_PAGE_SETUP 'FooterMargin' = 18.
  SET PROPERTY OF LO_PAGE_SETUP 'CenterHorizontally' = -1.
  SET PROPERTY OF LO_PAGE_SETUP 'PrintArea' = LV_PRINT_AREA.

  IF LV_ACTION = '1'.
    SET PROPERTY OF LO_EXCEL 'DisplayAlerts' = 1.
    SET PROPERTY OF LO_EXCEL 'Visible' = 1.
  ELSE.
    LV_FILENAME_OLE = LV_FILENAME.
    SET PROPERTY OF LO_WORKBOOK 'CheckCompatibility' = 0.
    CALL METHOD OF LO_WORKBOOK 'SaveAs'
      EXPORTING #1 = LV_FILENAME_OLE #2 = 51.
    CALL METHOD CL_GUI_FRONTEND_SERVICES=>FILE_EXIST
      EXPORTING
        FILE                 = LV_FILENAME
      RECEIVING
        RESULT               = LV_FILE_EXISTS
      EXCEPTIONS
        CNTL_ERROR           = 1
        ERROR_NO_GUI         = 2
        WRONG_PARAMETER      = 3
        NOT_SUPPORTED_BY_GUI = 4
        OTHERS               = 5.

    SET PROPERTY OF LO_EXCEL 'DisplayAlerts' = 1.
    IF LV_FILE_EXISTS IS INITIAL.
      SET PROPERTY OF LO_EXCEL 'Visible' = 1.
      MESSAGE 'XLSX gagal disimpan; workbook tetap dibuka' TYPE 'I'.
    ELSEIF LV_ACTION = '2'.
      CALL METHOD OF LO_WORKBOOK 'Close'
        EXPORTING #1 = 0.
      CALL METHOD OF LO_EXCEL 'Quit'.
      MESSAGE 'Batch List XLSX berhasil disimpan' TYPE 'S'.
    ELSE.
      SET PROPERTY OF LO_EXCEL 'Visible' = 1.
    ENDIF.
  ENDIF.
  FREE OBJECT: LO_PAGE_SETUP, LO_HEADER_ROW, LO_COLUMNS, LO_FONT,
               LO_HDR_RANGE, LO_HDR_END, LO_HDR_START,
               LO_BORDERS, LO_CELL,
               LO_TITLE_RANGE, LO_TITLE_END, LO_TITLE_START,
               LO_SHEET, LO_WORKBOOK, LO_WORKBOOKS, LO_EXCEL.
ENDFORM.                    " DOWNLOAD_BATCH_LIST_XLSX

*&---------------------------------------------------------------------*
*&      Form  SELMAPPING
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM SELMAPPING .
  LOOP AT IT_DATA.
    IT_DATA-CHK = ''.
    IF IT_DATA-COA_PATH = 'ALIAS'.
      READ TABLE GT_AMAP WITH KEY VBELN = IT_DATA-VBELN
                                  MATNR = IT_DATA-COA_MAT
                                  MIC   = IT_DATA-MIC.
    ELSE.
      READ TABLE IT_ZMAP WITH KEY MIC = IT_DATA-MIC BINARY SEARCH.
    ENDIF.
    IF SY-SUBRC EQ 0.
      IT_DATA-CHK = 'X'.
    ENDIF.
    MODIFY IT_DATA.
  ENDLOOP.
  SORT IT_DATA BY VBELN ITEM_SORT COA_MAT CHK DESCENDING NUMMIC NUM
                  ASCENDING MIC ASCENDING.
ENDFORM.                    " SELMAPPING
*&---------------------------------------------------------------------*
*&      Form  F_PRINT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_PRINT .
  DATA: I_NAST        LIKE NAST,
        I_SSFCOMPOP   TYPE SSFCOMPOP,
        I_SSFCTRLOP   TYPE SSFCTRLOP,
        I_RECIPIENT   TYPE SWOTOBJID,
        I_SENDER      TYPE SWOTOBJID,
        I_ADDR_KEY    LIKE ADDR_KEY,
        IT_QAMV       TYPE QAMV OCCURS 0 WITH HEADER LINE,
        LV_VALUE10(10) TYPE C,
        QUANTITY      TYPE CHAR12,
        LV_LFART      TYPE LIKP-LFART,
        LV_FORM_NAME  TYPE TDSFNAME,
        LV_CANCEL     TYPE C,
        LV_EXP_CUST   TYPE CHAR80,
        LV_EXP_PO     TYPE CHAR80,
        LV_EXP_PI     TYPE CHAR80,
        LV_EXP_PROD   TYPE CHAR80,
        LV_EXP_QTY    TYPE CHAR80,
        LV_EXP_EXTRA  TYPE STRING,
        LV_EXTRA1     TYPE CHAR100,
        LV_EXTRA2     TYPE CHAR100,
        LV_EXTRA3     TYPE CHAR100,
        LV_EXTRA4     TYPE CHAR100,
        LV_EXTRA5     TYPE CHAR100,
        LV_EXTRA6     TYPE CHAR100,
        LV_EXTRA7     TYPE CHAR100,
        LV_EXTRA8     TYPE CHAR100,
        LV_EXTRA9     TYPE CHAR100,
        LV_EXTRA10    TYPE CHAR100,
        LV_EXTRA11    TYPE CHAR100,
        LV_LABEL1     TYPE CHAR30,
        LV_LABEL2     TYPE CHAR30,
        LV_LABEL3     TYPE CHAR30,
        LV_LABEL4     TYPE CHAR30,
        LV_LABEL5     TYPE CHAR30,
        LV_LABEL6     TYPE CHAR30,
        LV_LABEL7     TYPE CHAR30,
        LV_LABEL8     TYPE CHAR30,
        LV_LABEL9     TYPE CHAR30,
        LV_LABEL10    TYPE CHAR30,
        LV_LABEL11    TYPE CHAR30,
        LV_XVALUE1    TYPE CHAR80,
        LV_XVALUE2    TYPE CHAR80,
        LV_XVALUE3    TYPE CHAR80,
        LV_XVALUE4    TYPE CHAR80,
        LV_XVALUE5    TYPE CHAR80,
        LV_XVALUE6    TYPE CHAR80,
        LV_XVALUE7    TYPE CHAR80,
        LV_XVALUE8    TYPE CHAR80,
        LV_XVALUE9    TYPE CHAR80,
        LV_XVALUE10   TYPE CHAR80,
        LV_XVALUE11   TYPE CHAR80,
        LV_H1         TYPE CHAR30,
        LV_H2         TYPE CHAR30,
        LV_H3         TYPE CHAR30,
        LV_H4         TYPE CHAR30,
        LV_H5         TYPE CHAR30,
        LV_HEADER_PRODUCT TYPE CHAR80,
        LV_BATCH_PRODUCT TYPE CHAR80,
        LV_PRT_PERNR  TYPE PERSNO,
        LV_HDR_TEXT   TYPE STRING,
        LV_WIDTH40    TYPE CHAR40.

  PERFORM GET_COMPANY_NAME.

  WRITE NTGEW TO QUANTITY DECIMALS 2.
  CONDENSE QUANTITY.
  SORT IT_DETAIL BY NUMMIC NUM ASCENDING MIC ASCENDING.
  LOOP AT IT_DETAIL WHERE CHK EQ 'X'.
    CONDENSE: IT_DETAIL-MICMIN, IT_DETAIL-MICMAX, IT_DETAIL-CMICMIT.
    IT_QAMV-KURZTEXT   = IT_DETAIL-MICDES.
    IT_QAMV-STEUERKZ   = IT_DETAIL-UOM.
    IT_QAMV-DUMMY40    = IT_DETAIL-METHOD.
    IT_QAMV-FORMEL1    = IT_DETAIL-MICMIN.
    IT_QAMV-FORMEL2    = IT_DETAIL-MICMAX.
    IT_QAMV-TOLERANZOB = IT_DETAIL-MICMIN.
    IT_QAMV-TOLERANZUN = IT_DETAIL-MICMAX.
    CLEAR LV_VALUE10.
    WRITE IT_DETAIL-CMICMIT TO LV_VALUE10 CENTERED.
    IT_QAMV-DUMMY20 = LV_VALUE10.
    APPEND IT_QAMV.
  ENDLOOP.

  DATA: LT_ROLL_LOT LIKE IT_LOT OCCURS 0 WITH HEADER LINE.

  LT_ROLL_LOT[] = IT_LOT[].
  SORT LT_ROLL_LOT BY VBELN POSNR CHARG.
  DELETE ADJACENT DUPLICATES FROM LT_ROLL_LOT
    COMPARING VBELN POSNR CHARG.

  DATA: LV_VBELN_PAD TYPE LIPS-VBELN.
  IF VBELN IS NOT INITIAL.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        INPUT  = VBELN
      IMPORTING
        OUTPUT = LV_VBELN_PAD.
    SELECT SINGLE LFART INTO LV_LFART FROM LIKP
      WHERE VBELN = LV_VBELN_PAD.
  ENDIF.

  " 01/12/2026: Log cetak COA - NIK wajib (resource QA-Z02 plant DO)
  PERFORM ASK_PRT_NIK USING LV_VBELN_PAD
                      CHANGING LV_PRT_PERNR LV_CANCEL.
  IF LV_CANCEL = 'X'.
    MESSAGE 'Pencetakan dibatalkan (NIK tidak diisi).' TYPE 'S'.
    EXIT.
  ENDIF.

  " Prepare dynamic roll columns and orientation based on ZMAP_COA_GRP_COL
  PERFORM PREPARE_DYNAMIC_ROLL_COLUMNS USING VBELN.

* PRODUCT from EXEC prioritizes ZZALIAS over ZZCODE-ATWTB.
  LV_HEADER_PRODUCT = PRODUCT.
  IF LV_HEADER_PRODUCT IS INITIAL.
    LOOP AT LT_ROLL_LOT.
      CLEAR LV_BATCH_PRODUCT.
      PERFORM GET_COA_COL_VALUE
        USING 'TYPE' LT_ROLL_LOT SY-TABIX
        CHANGING LV_BATCH_PRODUCT.
      IF LV_BATCH_PRODUCT IS NOT INITIAL.
        LV_HEADER_PRODUCT = LV_BATCH_PRODUCT.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDIF.
  PRODUCT = LV_HEADER_PRODUCT.

  CLEAR I_SSFCTRLOP.
  CLEAR I_SSFCOMPOP.
  I_SSFCOMPOP-TDDEST    = 'LOCL'.
  I_SSFCOMPOP-TDIMMED   = 'X'.
  I_SSFCOMPOP-TDNEWID   = 'X'.

  LV_FORM_NAME = 'ZQMF_COA'.
  IF LV_LFART = 'ZELF'.
    PERFORM PREPARE_EXPORT_HEADER
      USING LV_VBELN_PAD QUANTITY LV_HEADER_PRODUCT
      CHANGING LV_CANCEL LV_EXP_CUST LV_EXP_PO LV_EXP_PI
               LV_EXP_PROD LV_EXP_QTY LV_EXP_EXTRA
               LV_H1 LV_H2 LV_H3 LV_H4 LV_H5.
    IF LV_CANCEL = 'X'.
      MESSAGE 'Pencetakan Export dibatalkan.' TYPE 'S'.
      EXIT.
    ENDIF.
    LV_FORM_NAME = 'ZQMF_COA_EXPORT'.
    SPLIT LV_EXP_EXTRA AT CL_ABAP_CHAR_UTILITIES=>NEWLINE
      INTO LV_EXTRA1 LV_EXTRA2 LV_EXTRA3 LV_EXTRA4 LV_EXTRA5
           LV_EXTRA6 LV_EXTRA7 LV_EXTRA8 LV_EXTRA9 LV_EXTRA10
           LV_EXTRA11.
    SPLIT LV_EXTRA1 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL1 LV_XVALUE1.
    SPLIT LV_EXTRA2 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL2 LV_XVALUE2.
    SPLIT LV_EXTRA3 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL3 LV_XVALUE3.
    SPLIT LV_EXTRA4 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL4 LV_XVALUE4.
    SPLIT LV_EXTRA5 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL5 LV_XVALUE5.
    SPLIT LV_EXTRA6 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL6 LV_XVALUE6.
    SPLIT LV_EXTRA7 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL7 LV_XVALUE7.
    SPLIT LV_EXTRA8 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL8 LV_XVALUE8.
    SPLIT LV_EXTRA9 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL9 LV_XVALUE9.
    SPLIT LV_EXTRA10 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL10 LV_XVALUE10.
    SPLIT LV_EXTRA11 AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO LV_LABEL11 LV_XVALUE11.
  ENDIF.

  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
    EXPORTING
      FORMNAME           = LV_FORM_NAME
    IMPORTING
      FM_NAME            = LF_FM_NAME
    EXCEPTIONS
      NO_FORM            = 1
      NO_FUNCTION_MODULE = 2
      OTHERS             = 3.
  IF SY-SUBRC <> 0 OR LF_FM_NAME IS INITIAL.
    MESSAGE 'Smartform ZQMF_COA belum aktif' TYPE 'E'.
    EXIT.
  ENDIF.

  " 25/11/2026: Batch List hanya lewat Excel (tombol Batch List); lampiran smartform ZQMF_COA_BATCH tidak dicetak.

  CONDENSE NAME1.
  CONDENSE VBELN.
  CONDENSE PRODUCT.
  CONDENSE QUANTITY.
  CONDENSE WIDTH.
  " 08/12/2026: header lengkap (label TAB nilai, per baris) untuk tabel
  " header Smart Form; parameter lama tetap diisi (CHAR40/CHAR80).
  LV_WIDTH40 = WIDTH.
  IF LV_LFART = 'ZELF'.
    PERFORM BUILD_EXP_HDR_TEXT
      USING LV_H1 LV_EXP_CUST LV_H2 LV_EXP_PO LV_H3 LV_EXP_PI
            LV_H4 LV_EXP_PROD LV_H5 LV_EXP_QTY LV_EXP_EXTRA
      CHANGING LV_HDR_TEXT.
  ELSE.
    PERFORM BUILD_DOM_HDR_TEXT USING QUANTITY CHANGING LV_HDR_TEXT.
  ENDIF.

  CALL FUNCTION 'SSF_OPEN'
    EXPORTING
      CONTROL_PARAMETERS = I_SSFCTRLOP
      OUTPUT_OPTIONS     = I_SSFCOMPOP
      USER_SETTINGS      = ' '
    EXCEPTIONS
      FORMATTING_ERROR   = 1
      INTERNAL_ERROR     = 2
      SEND_ERROR         = 3
      USER_CANCELED      = 4
      OTHERS             = 5.
  IF SY-SUBRC = 4.
    MESSAGE 'Pencetakan dibatalkan.' TYPE 'S'.
    EXIT.
  ELSEIF SY-SUBRC <> 0.
    MESSAGE 'Gagal membuka Smart Forms print job' TYPE 'E'.
    EXIT.
  ENDIF.

  I_SSFCTRLOP-NO_OPEN   = 'X'.
  I_SSFCTRLOP-NO_CLOSE  = 'X'.
  I_SSFCTRLOP-NO_DIALOG = 'X'.

  " 1. Cetak sertifikat: form Domestic tetap, form Export terpisah.
  IF LV_LFART = 'ZELF'.
    CALL FUNCTION LF_FM_NAME
      EXPORTING
        CONTROL_PARAMETERS = I_SSFCTRLOP
        OUTPUT_OPTIONS      = I_SSFCOMPOP
        USER_SETTINGS       = ' '
        CUSTOMER            = LV_EXP_CUST
        DELIVERY            = LV_EXP_PO
        PRODUCT             = LV_EXP_PI
        QUANTITY            = LV_EXP_PROD
        WIDTH               = LV_EXP_QTY
        COMPANYTXT          = COMPANYTXT
        HDR_TEXT            = LV_HDR_TEXT
        H_LABEL1            = LV_H1
        H_LABEL2            = LV_H2
        H_LABEL3            = LV_H3
        H_LABEL4            = LV_H4
        H_LABEL5            = LV_H5
        EXTRA_LABEL1        = LV_LABEL1
        EXTRA_LABEL2        = LV_LABEL2
        EXTRA_LABEL3        = LV_LABEL3
        EXTRA_LABEL4        = LV_LABEL4
        EXTRA_LABEL5        = LV_LABEL5
        EXTRA_LABEL6        = LV_LABEL6
        EXTRA_LABEL7        = LV_LABEL7
        EXTRA_LABEL8        = LV_LABEL8
        EXTRA_LABEL9        = LV_LABEL9
        EXTRA_LABEL10       = LV_LABEL10
        EXTRA_LABEL11       = LV_LABEL11
        EXTRA_VALUE1        = LV_XVALUE1
        EXTRA_VALUE2        = LV_XVALUE2
        EXTRA_VALUE3        = LV_XVALUE3
        EXTRA_VALUE4        = LV_XVALUE4
        EXTRA_VALUE5        = LV_XVALUE5
        EXTRA_VALUE6        = LV_XVALUE6
        EXTRA_VALUE7        = LV_XVALUE7
        EXTRA_VALUE8        = LV_XVALUE8
        EXTRA_VALUE9        = LV_XVALUE9
        EXTRA_VALUE10       = LV_XVALUE10
        EXTRA_VALUE11       = LV_XVALUE11
      TABLES
        IT_QAMV             = IT_QAMV
      EXCEPTIONS
        FORMATTING_ERROR    = 1
        INTERNAL_ERROR      = 2
        SEND_ERROR          = 3
        USER_CANCELED       = 4
        OTHERS              = 5.
  ELSE.
    CALL FUNCTION LF_FM_NAME
      EXPORTING
        CONTROL_PARAMETERS = I_SSFCTRLOP
        OUTPUT_OPTIONS      = I_SSFCOMPOP
        USER_SETTINGS       = ' '
        CUSTOMER            = NAME1
        DELIVERY            = VBELN
        PRODUCT             = PRODUCT
        QUANTITY            = QUANTITY
        WIDTH               = LV_WIDTH40
        COMPANYTXT          = COMPANYTXT
        HDR_TEXT            = LV_HDR_TEXT
      TABLES
        IT_QAMV             = IT_QAMV
      EXCEPTIONS
        FORMATTING_ERROR    = 1
        INTERNAL_ERROR      = 2
        SEND_ERROR          = 3
        USER_CANCELED       = 4
        OTHERS              = 5.
  ENDIF.
  IF SY-SUBRC <> 0.
    CALL FUNCTION 'SSF_CLOSE'.
    MESSAGE 'Gagal mencetak halaman utama COA' TYPE 'E'.
    EXIT.
  ENDIF.


  CALL FUNCTION 'SSF_CLOSE'
    EXCEPTIONS
      FORMATTING_ERROR = 1
      INTERNAL_ERROR   = 2
      SEND_ERROR       = 3
      OTHERS           = 4.
  IF SY-SUBRC <> 0.
    MESSAGE 'Gagal menutup Smart Forms print job' TYPE 'E'.
  ELSE.
    " Cetak & Print Preview sama-sama dicatat (preview bisa cetak)
    PERFORM SAVE_PRT_LOG USING LV_VBELN_PAD LV_PRT_PERNR.
  ENDIF.
ENDFORM.                    " F_PRINT

*&---------------------------------------------------------------------*
*&      Form  ASK_PRT_NIK
*&---------------------------------------------------------------------*
*       Popup NIK sebelum cetak COA. NIK harus terdaftar di resource
*       QA-Z02 pada salah satu plant item DO (pola ZEQM039).
*----------------------------------------------------------------------*
FORM ASK_PRT_NIK USING    PV_VBELN  TYPE LIPS-VBELN
                 CHANGING CV_PERNR  TYPE PERSNO
                          CV_CANCEL TYPE C.
  DATA: LT_WERKS  TYPE TABLE OF LIPS-WERKS,
        LV_WERKS  TYPE LIPS-WERKS,
        LT_PERS   TYPE TABLE OF OBJECT_PERSON_ASSIGNMENT,
        LT_PERS1  TYPE TABLE OF OBJECT_PERSON_ASSIGNMENT,
        LS_PERS   TYPE OBJECT_PERSON_ASSIGNMENT,
        LT_SVAL   TYPE TABLE OF SVAL,
        LS_SVAL   TYPE SVAL,
        LV_RC     TYPE C,
        LV_PERNR  TYPE PERSNO,
        LV_COL    TYPE I,
        LV_ROW    TYPE I.

  CLEAR: CV_PERNR, CV_CANCEL.

  SELECT DISTINCT WERKS INTO TABLE LT_WERKS FROM LIPS
    WHERE VBELN = PV_VBELN.

  LOOP AT LT_WERKS INTO LV_WERKS.
    REFRESH LT_PERS1.
    CALL FUNCTION 'CR_PERSONS_OF_WORKCENTER'
      EXPORTING
        ARBPL                       = 'QA-Z02'
        WERKS                       = LV_WERKS
        DATE                        = SY-DATUM
      TABLES
        OUT_PERSONS                 = LT_PERS1
      EXCEPTIONS
        INVALID_HR_PLANNING_VARIANT = 1
        INVALID_OBJECT              = 2
        OTHER_ERROR                 = 3
        OTHERS                      = 4.
    IF SY-SUBRC = 0.
      APPEND LINES OF LT_PERS1 TO LT_PERS.
    ENDIF.
  ENDLOOP.
  SORT LT_PERS BY PERNR.

  CLEAR LS_SVAL.
  LS_SVAL-TABNAME   = 'PA0001'.
  LS_SVAL-FIELDNAME = 'PERNR'.
  LS_SVAL-FIELDTEXT = 'NIK'.
  APPEND LS_SVAL TO LT_SVAL.

* Popup di tengah jendela SAP (perkiraan lebar 36, tinggi 6).
  LV_COL = ( SY-SCOLS - 36 ) / 2.
  IF LV_COL < 1.
    LV_COL = 1.
  ENDIF.
  LV_ROW = ( SY-SROWS - 6 ) / 2.
  IF LV_ROW < 1.
    LV_ROW = 1.
  ENDIF.

  DO.
    CALL FUNCTION 'POPUP_GET_VALUES'
      EXPORTING
        NO_VALUE_CHECK  = 'X'
        POPUP_TITLE     = 'Enter Employee Number (NIK)'
        START_COLUMN    = LV_COL
        START_ROW       = LV_ROW
      IMPORTING
        RETURNCODE      = LV_RC
      TABLES
        FIELDS          = LT_SVAL
      EXCEPTIONS
        ERROR_IN_FIELDS = 1
        OTHERS          = 2.
    IF SY-SUBRC <> 0 OR LV_RC = 'A'.
      CV_CANCEL = 'X'.
      RETURN.
    ENDIF.

    READ TABLE LT_SVAL INTO LS_SVAL INDEX 1.
    CLEAR LV_PERNR.
    IF LS_SVAL-VALUE CO ' 0123456789'.
      LV_PERNR = LS_SVAL-VALUE.
    ENDIF.
    IF LV_PERNR IS INITIAL.
      MESSAGE 'NIK wajib diisi.' TYPE 'I' DISPLAY LIKE 'E'.
      CONTINUE.
    ENDIF.

    READ TABLE LT_PERS INTO LS_PERS WITH KEY PERNR = LV_PERNR
      BINARY SEARCH.
    IF SY-SUBRC <> 0.
      MESSAGE 'NIK tidak terdaftar di resource QA-Z02.'
        TYPE 'I' DISPLAY LIKE 'E'.
      CONTINUE.
    ENDIF.

    CV_PERNR = LV_PERNR.
    EXIT.
  ENDDO.
ENDFORM.                    " ASK_PRT_NIK

*&---------------------------------------------------------------------*
*&      Form  SAVE_PRT_LOG
*&---------------------------------------------------------------------*
*       Simpan log cetak COA ke ZLOG_PRT_COA, sequence baru per DO.
*       Nama tidak disimpan; report baca PA0001 sesuai tanggal cetak.
*----------------------------------------------------------------------*
FORM SAVE_PRT_LOG USING PV_VBELN TYPE LIPS-VBELN
                        PV_PERNR TYPE PERSNO.
  DATA: LS_LOG    TYPE ZLOG_PRT_COA,
        LV_VARKEY TYPE RSTABLE-VARKEY,
        LV_OK     TYPE C,
        LV_SEQ    TYPE C LENGTH 4,
        LV_MSG    TYPE STRING.

  CHECK PV_VBELN IS NOT INITIAL.

  CONCATENATE SY-MANDT PV_VBELN INTO LV_VARKEY.
  CALL FUNCTION 'ENQUEUE_E_TABLE'
    EXPORTING
      TABNAME        = 'ZLOG_PRT_COA'
      VARKEY         = LV_VARKEY
      _WAIT          = 'X'
    EXCEPTIONS
      FOREIGN_LOCK   = 1
      SYSTEM_FAILURE = 2
      OTHERS         = 3.

  CLEAR LS_LOG.
  LS_LOG-MANDT = SY-MANDT.
  LS_LOG-VBELN = PV_VBELN.
  LS_LOG-PERNR = PV_PERNR.
  LS_LOG-USNAM = SY-UNAME.
  LS_LOG-CPUDT = SY-DATUM.
  LS_LOG-CPUTM = SY-UZEIT.
  CALL FUNCTION 'TERMINAL_ID_GET'
    EXPORTING
      USERNAME             = SY-UNAME
    IMPORTING
      TERMINAL             = LS_LOG-TERMINAL
    EXCEPTIONS
      MULTIPLE_TERMINAL_ID = 1
      NO_TERMINAL_FOUND    = 2
      OTHERS               = 3.

  " Bila lock gagal dan seq bentrok, ulangi dengan seq berikutnya
  DO 5 TIMES.
    CLEAR LS_LOG-PRT_SEQ.
    SELECT MAX( PRT_SEQ ) INTO LS_LOG-PRT_SEQ FROM ZLOG_PRT_COA
      WHERE VBELN = PV_VBELN.
    LS_LOG-PRT_SEQ = LS_LOG-PRT_SEQ + 1.
    INSERT ZLOG_PRT_COA FROM LS_LOG.
    IF SY-SUBRC = 0.
      LV_OK = 'X'.
      EXIT.
    ENDIF.
  ENDDO.

  IF LV_OK = 'X'.
    COMMIT WORK.
    LV_SEQ = LS_LOG-PRT_SEQ.
    SHIFT LV_SEQ LEFT DELETING LEADING '0'.
    CONCATENATE 'Log cetak COA tersimpan, sequence' LV_SEQ
      INTO LV_MSG SEPARATED BY SPACE.
    MESSAGE LV_MSG TYPE 'S'.
  ELSE.
    ROLLBACK WORK.
    MESSAGE 'Log cetak COA gagal disimpan.' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.

  CALL FUNCTION 'DEQUEUE_E_TABLE'
    EXPORTING
      TABNAME = 'ZLOG_PRT_COA'
      VARKEY  = LV_VARKEY.
ENDFORM.                    " SAVE_PRT_LOG

FORM PREPARE_EXPORT_HEADER
  USING P_DELIVERY TYPE LIKP-VBELN
        P_QUANTITY TYPE CHAR12
        P_DEFAULT_PRODUCT TYPE CHAR80
  CHANGING P_CANCEL TYPE C
           P_CUST TYPE CHAR80
           P_PO TYPE CHAR80
           P_PI TYPE CHAR80
           P_PROD TYPE CHAR80
           P_QTY TYPE CHAR80
           P_EXTRA TYPE STRING
           P_L1 TYPE CHAR30
           P_L2 TYPE CHAR30
           P_L3 TYPE CHAR30
           P_L4 TYPE CHAR30
           P_L5 TYPE CHAR30.
  DATA: LV_EXP_KUNNR TYPE LIKP-KUNAG,
        LS_FLD       TYPE TY_EXP_FLD,
        LV_FLAG      TYPE CHAR1,
        LV_VALUE     TYPE CHAR255.

  CLEAR: P_CANCEL, P_CUST, P_PO, P_PI, P_PROD, P_QTY,
         P_EXTRA, P_L1, P_L2, P_L3, P_L4, P_L5.
  PERFORM FILL_EXP_HDR_VALUES
    USING P_DELIVERY P_QUANTITY P_DEFAULT_PRODUCT
    CHANGING LV_EXP_KUNNR.

  CALL SELECTION-SCREEN 9000 STARTING AT 5 2 ENDING AT 105 22.
  IF SY-SUBRC <> 0.
    P_CANCEL = 'X'.
    RETURN.
  ENDIF.

* 5 field utama punya slot tetap di Smart Form; label dari mapping.
  PERFORM GET_EXP_MAIN USING 'CUS' CHANGING P_L1 P_CUST.
  PERFORM GET_EXP_MAIN USING 'PO'  CHANGING P_L2 P_PO.
  PERFORM GET_EXP_MAIN USING 'PI'  CHANGING P_L3 P_PI.
  PERFORM GET_EXP_MAIN USING 'PRD' CHANGING P_L4 P_PROD.
  PERFORM GET_EXP_MAIN USING 'QTY' CHANGING P_L5 P_QTY.

* Field tambahan: urutan sesuai mapping (SEQ_NO).
  LOOP AT GT_EXP_FLD INTO LS_FLD WHERE MAIN IS INITIAL.
    PERFORM GET_EXP_FLAG_VALUE USING LS_FLD-SUFFIX
      CHANGING LV_FLAG LV_VALUE.
    PERFORM APPEND_EXPORT_INFO USING LV_FLAG LS_FLD-LABEL LV_VALUE
      CHANGING P_EXTRA.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  LOAD_EXP_HDR_MAP
*&---------------------------------------------------------------------*
*       Field header COA Export per customer dari mapping ZQM001:
*       ZMAP_COA_HDR_CST (customer -> group), ZMAP_COA_HDR_COL
*       (field per group). Customer tanpa group = EXP-G.
*       Isi centangan popup 9000, label, dan urutan field tambahan.
*----------------------------------------------------------------------*
*      -->PV_KUNNR   Customer (Sold-To, fallback Ship-To)
*----------------------------------------------------------------------*
FORM LOAD_EXP_HDR_MAP USING PV_KUNNR TYPE KUNNR.
  TYPES: BEGIN OF LTY_MAP,
           FIELD_NAME  TYPE ZMAP_COA_HDR_COL-FIELD_NAME,
           FIELD_LABEL TYPE ZMAP_COA_HDR_COL-FIELD_LABEL,
           SEQ_NO      TYPE ZMAP_COA_HDR_COL-SEQ_NO,
         END OF LTY_MAP.
  DATA: LT_MAP  TYPE STANDARD TABLE OF LTY_MAP,
        LS_MAP  TYPE LTY_MAP,
        LV_IDX  TYPE I,
        LV_NAME TYPE CHAR30.
  FIELD-SYMBOLS: <F> TYPE TY_EXP_FLD,
                 <X> TYPE ANY,
                 <L> TYPE ANY.

  PERFORM INIT_EXP_FLD.

  CLEAR GV_EXP_GRP.
  IF PV_KUNNR IS NOT INITIAL.
    SELECT SINGLE COA_GRP INTO GV_EXP_GRP
      FROM ZMAP_COA_HDR_CST WHERE KUNNR = PV_KUNNR.
  ENDIF.
  IF GV_EXP_GRP IS NOT INITIAL.
    SELECT FIELD_NAME FIELD_LABEL SEQ_NO INTO TABLE LT_MAP
      FROM ZMAP_COA_HDR_COL
      WHERE COA_GRP = GV_EXP_GRP AND ACTIVE = 'X'.
  ENDIF.
  IF LT_MAP IS INITIAL.
    GV_EXP_GRP = 'EXP-G'.
    SELECT FIELD_NAME FIELD_LABEL SEQ_NO INTO TABLE LT_MAP
      FROM ZMAP_COA_HDR_COL
      WHERE COA_GRP = GV_EXP_GRP AND ACTIVE = 'X'.
  ENDIF.

  IF LT_MAP IS INITIAL.
* Mapping belum diisi: 5 field utama tercentang.
    CLEAR GV_EXP_GRP.
    LOOP AT GT_EXP_FLD ASSIGNING <F>.
      CONCATENATE 'P_X' <F>-SUFFIX INTO LV_NAME.
      ASSIGN (LV_NAME) TO <X>.
      IF SY-SUBRC = 0.
        IF <F>-MAIN = 'X'.
          <X> = 'X'.
        ELSE.
          CLEAR <X>.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ELSE.
    LOOP AT GT_EXP_FLD ASSIGNING <F>.
      LV_IDX = SY-TABIX.
      CONCATENATE 'P_X' <F>-SUFFIX INTO LV_NAME.
      ASSIGN (LV_NAME) TO <X>.
      CHECK SY-SUBRC = 0.
      READ TABLE LT_MAP INTO LS_MAP
        WITH KEY FIELD_NAME = <F>-FIELD_NAME.
      IF SY-SUBRC = 0.
        <X> = 'X'.
        IF LS_MAP-FIELD_LABEL IS NOT INITIAL.
          <F>-LABEL = LS_MAP-FIELD_LABEL.
        ENDIF.
        IF <F>-MAIN IS INITIAL.
          <F>-SORTK = 100 + LS_MAP-SEQ_NO.
        ENDIF.
      ELSE.
        CLEAR <X>.
        IF <F>-MAIN IS INITIAL.
          <F>-SORTK = 300 + LV_IDX.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.
  SORT GT_EXP_FLD BY SORTK.

* Label popup 9000 ikut mapping.
  LOOP AT GT_EXP_FLD ASSIGNING <F>.
    CONCATENATE 'GV_L' <F>-SUFFIX INTO LV_NAME.
    ASSIGN (LV_NAME) TO <L>.
    IF SY-SUBRC = 0.
      <L> = <F>-LABEL.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "LOAD_EXP_HDR_MAP

*&---------------------------------------------------------------------*
*&      Form  INIT_EXP_FLD
*&---------------------------------------------------------------------*
*       Katalog 16 field header COA Export (FIELD_NAME = isi
*       ZMAP_COA_HDR_COL-FIELD_NAME), label default, 5 field utama
*----------------------------------------------------------------------*
FORM INIT_EXP_FLD.
  DATA LS_F TYPE TY_EXP_FLD.
  REFRESH GT_EXP_FLD.
  DEFINE _EXP_FLD.
    CLEAR LS_F.
    LS_F-SORTK      = &1.
    LS_F-FIELD_NAME = &2.
    LS_F-SUFFIX     = &3.
    LS_F-LABEL      = &4.
    LS_F-MAIN       = &5.
    APPEND LS_F TO GT_EXP_FLD.
  END-OF-DEFINITION.
  _EXP_FLD   1 'CUSTOMER_NAME'     'CUS'  'Customer Name'      'X'.
  _EXP_FLD   2 'PO_NUMBER'         'PO'   'PO Number'          'X'.
  _EXP_FLD   3 'PI_NUMBER'         'PI'   'PI Number'          'X'.
  _EXP_FLD   4 'PRODUCT'           'PRD'  'Product'            'X'.
  _EXP_FLD   5 'QUANTITY'          'QTY'  'Quantity'           'X'.
  _EXP_FLD 301 'CONTAINER_NUMBER'  'CONT' 'Container Number'   ' '.
  _EXP_FLD 302 'DELIVERY_DATE'     'DDAT' 'Delivery Date'      ' '.
  _EXP_FLD 303 'THICKNESS'         'THK'  'Thickness'          ' '.
  _EXP_FLD 304 'GRAMMAGE'          'GRM'  'Grammage'           ' '.
  _EXP_FLD 305 'RAW_MATERIAL_CODE' 'RAW'  'Raw Material Code'  ' '.
  _EXP_FLD 306 'LC_NUMBER'         'LC'   'LC Number'          ' '.
  _EXP_FLD 307 'WIDTH'             'WID'  'Width'              ' '.
  _EXP_FLD 308 'DATE_SHIPPED'      'SHP'  'Date Goods Shipped' ' '.
  _EXP_FLD 309 'PART_NUMBER'       'PRT'  '#Part'              ' '.
  _EXP_FLD 310 'MANUFACTURER'      'MFR'  'Manufacturer'       ' '.
  _EXP_FLD 311 'SHELF_LIFE'        'LIF'  'Shelf Life'         ' '.
ENDFORM.                    "INIT_EXP_FLD

*&---------------------------------------------------------------------*
*&      Form  GET_EXP_FLAG_VALUE
*&---------------------------------------------------------------------*
*       Baca centang (P_X...) dan isian (P_V...) popup 9000
*----------------------------------------------------------------------*
FORM GET_EXP_FLAG_VALUE USING PV_SUFFIX TYPE CHAR4
                        CHANGING PV_FLAG TYPE CHAR1
                                 PV_VALUE TYPE CHAR255.
  DATA LV_NAME TYPE CHAR30.
  FIELD-SYMBOLS <A> TYPE ANY.
  CLEAR: PV_FLAG, PV_VALUE.
  CONCATENATE 'P_X' PV_SUFFIX INTO LV_NAME.
  ASSIGN (LV_NAME) TO <A>.
  IF SY-SUBRC = 0.
    PV_FLAG = <A>.
  ENDIF.
  CONCATENATE 'P_V' PV_SUFFIX INTO LV_NAME.
  ASSIGN (LV_NAME) TO <A>.
  IF SY-SUBRC = 0.
    PV_VALUE = <A>.
  ENDIF.
* 08/12/2026: header Batch List = semua lebar roll di list, selama
* isian Width popup masih nilai bawaan: kosong, atau semua lebar di
* isian ada di roll DO (mis. sisa 840 dari produk lain). Isian manual
* berisi nilai di luar lebar roll tetap dipakai.
  IF PV_SUFFIX = 'WID' AND GV_BL_WIDTH IS NOT INITIAL.
    PERFORM IS_BL_WIDTH_DEFAULT USING PV_VALUE CHANGING LV_NAME.
    IF LV_NAME = 'X'.
      PV_VALUE = GV_BL_WIDTH.
    ENDIF.
  ENDIF.
ENDFORM.                    "GET_EXP_FLAG_VALUE

*&---------------------------------------------------------------------*
*&      Form  IS_BL_WIDTH_DEFAULT
*&---------------------------------------------------------------------*
*       'X' bila isian Width kosong atau setiap lebarnya (pemisah ';')
*       termasuk lebar roll Batch List (GV_BL_WIDTH).
*----------------------------------------------------------------------*
FORM IS_BL_WIDTH_DEFAULT USING PV_VALUE TYPE CHAR255
                         CHANGING PV_DEF TYPE CHAR30.
  DATA: LT_ALL TYPE STANDARD TABLE OF CHAR255,
        LT_VAL TYPE STANDARD TABLE OF CHAR255,
        LV_TOK TYPE CHAR255.

  PV_DEF = 'X'.
  CHECK PV_VALUE IS NOT INITIAL.
  SPLIT GV_BL_WIDTH AT ';' INTO TABLE LT_ALL.
  LOOP AT LT_ALL INTO LV_TOK.
    CONDENSE LV_TOK.
    MODIFY LT_ALL FROM LV_TOK.
  ENDLOOP.
  SPLIT PV_VALUE AT ';' INTO TABLE LT_VAL.
  LOOP AT LT_VAL INTO LV_TOK.
    CONDENSE LV_TOK.
    CHECK LV_TOK IS NOT INITIAL.
    READ TABLE LT_ALL WITH KEY TABLE_LINE = LV_TOK
      TRANSPORTING NO FIELDS.
    IF SY-SUBRC <> 0.
      CLEAR PV_DEF.
      EXIT.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "IS_BL_WIDTH_DEFAULT

*&---------------------------------------------------------------------*
*&      Form  GET_EXP_MAIN
*&---------------------------------------------------------------------*
*       Label + nilai field utama bila dicentang
*----------------------------------------------------------------------*
FORM GET_EXP_MAIN USING PV_SUFFIX TYPE CHAR4
                  CHANGING PV_LABEL TYPE CHAR30
                           PV_VALUE TYPE CHAR80.
  DATA: LS_F    TYPE TY_EXP_FLD,
        LV_FLAG TYPE CHAR1,
        LV_VAL  TYPE CHAR255.
  CLEAR: PV_LABEL, PV_VALUE.
  PERFORM GET_EXP_FLAG_VALUE USING PV_SUFFIX CHANGING LV_FLAG LV_VAL.
  CHECK LV_FLAG = 'X'.
  READ TABLE GT_EXP_FLD INTO LS_F WITH KEY SUFFIX = PV_SUFFIX.
  PV_LABEL = LS_F-LABEL.
  PV_VALUE = LV_VAL.
ENDFORM.                    "GET_EXP_MAIN

FORM APPEND_EXPORT_INFO
  USING P_FLAG P_LABEL P_VALUE
  CHANGING P_INFO TYPE STRING.
  DATA LV_LINE TYPE STRING.
  CHECK P_FLAG = 'X'.
  CONCATENATE P_LABEL P_VALUE INTO LV_LINE
    SEPARATED BY CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB.
  IF P_INFO IS INITIAL.
    P_INFO = LV_LINE.
  ELSE.
    CONCATENATE P_INFO CL_ABAP_CHAR_UTILITIES=>NEWLINE LV_LINE
      INTO P_INFO.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  FILL_EXP_HDR_VALUES
*&---------------------------------------------------------------------*
*       Isi nilai header export (P_V...) dan mapping customer
*       Dipakai popup Export COA Header dan header Batch List
*----------------------------------------------------------------------*
*      -->P_DELIVERY         Nomor DO
*      -->P_QUANTITY         Quantity terformat
*      -->P_DEFAULT_PRODUCT  Product default
*      <--PV_KUNNR           Customer (Sold-To, fallback Ship-To)
*----------------------------------------------------------------------*
FORM FILL_EXP_HDR_VALUES
  USING P_DELIVERY TYPE LIKP-VBELN
        P_QUANTITY TYPE CHAR12
        P_DEFAULT_PRODUCT TYPE CHAR80
  CHANGING PV_KUNNR TYPE LIKP-KUNAG.
  DATA: LV_SO TYPE VBAK-VBELN,
        LV_POS TYPE VBAP-POSNR,
        LV_TDNAME TYPE THEAD-TDNAME,
        LV_BSTNK TYPE VBAK-BSTNK,
        LV_LFDAT TYPE LIKP-LFDAT,
        LT_TEXT TYPE STANDARD TABLE OF TLINE,
        LS_TEXT TYPE TLINE,
        LV_THICK TYPE AUSP-ATFLV,
        LV_GRAMMAGE TYPE AUSP-ATFLV,
        LV_THICK_MIX TYPE C,
        LV_GRAMMAGE_MIX TYPE C,
        LV_THICK_NUM TYPE P DECIMALS 1,
        LV_THICK_TEXT TYPE STRING,
        LV_GRAMMAGE_NUM TYPE P DECIMALS 2.

* Ganti DO: kosongkan isian teks agar nilai DO lama tidak terbawa.
  IF GV_LAST_EXP_DO <> P_DELIVERY.
    CLEAR: P_VCUS, P_VPO, P_VPI, P_VPRD, P_VQTY, P_VCONT,
           P_VDDAT, P_VTHK, P_VGRM, P_VRAW, P_VLC, P_VWID,
           P_VSHP, P_VPRT, P_VMFR, P_VLIF.
    GV_LAST_EXP_DO = P_DELIVERY.
  ENDIF.
* Mapping header per customer: Sold-To, fallback Ship-To.
  SELECT SINGLE KUNAG INTO PV_KUNNR
    FROM LIKP WHERE VBELN = P_DELIVERY.
  IF PV_KUNNR IS INITIAL.
    SELECT SINGLE KUNNR INTO PV_KUNNR
      FROM LIKP WHERE VBELN = P_DELIVERY.
  ENDIF.
  PERFORM LOAD_EXP_HDR_MAP USING PV_KUNNR.
* Preserve selection variant; fill fields only when still empty.
  IF P_VCUS IS INITIAL. P_VCUS = NAME1. ENDIF.
  IF P_VPRD IS INITIAL. P_VPRD = P_DEFAULT_PRODUCT. ENDIF.
  IF P_VQTY IS INITIAL. P_VQTY = P_QUANTITY. ENDIF.
  IF P_VWID IS INITIAL. P_VWID = WIDTH. ENDIF.

* Use batch characteristics only when every populated batch agrees.
  LOOP AT GT_CHAR_CACHE INTO GS_CHAR_CACHE.
    IF GS_CHAR_CACHE-ATFLV <= 0.
      CONTINUE.
    ENDIF.
    CASE GS_CHAR_CACHE-ATINN.
      WHEN GV_ATINN_THICK.
        IF LV_THICK IS INITIAL.
          LV_THICK = GS_CHAR_CACHE-ATFLV.
        ELSEIF LV_THICK <> GS_CHAR_CACHE-ATFLV.
          LV_THICK_MIX = 'X'.
        ENDIF.
      WHEN GV_ATINN_GRAMMAGE.
        IF LV_GRAMMAGE IS INITIAL.
          LV_GRAMMAGE = GS_CHAR_CACHE-ATFLV.
        ELSEIF LV_GRAMMAGE <> GS_CHAR_CACHE-ATFLV.
          LV_GRAMMAGE_MIX = 'X'.
        ENDIF.
    ENDCASE.
  ENDLOOP.
  IF P_VTHK IS INITIAL AND LV_THICK > 0 AND LV_THICK_MIX IS INITIAL.
    LV_THICK_NUM = LV_THICK.
    WRITE LV_THICK_NUM TO P_VTHK NO-GROUPING.
    CONDENSE P_VTHK.
    LV_THICK_TEXT = P_VTHK.
    REPLACE REGEX '[.,]0$' IN LV_THICK_TEXT WITH ''.
    P_VTHK = LV_THICK_TEXT.
  ENDIF.
  IF P_VGRM IS INITIAL AND LV_GRAMMAGE > 0
     AND LV_GRAMMAGE_MIX IS INITIAL.
    LV_GRAMMAGE_NUM = LV_GRAMMAGE.
    WRITE LV_GRAMMAGE_NUM TO P_VGRM NO-GROUPING.
    CONDENSE P_VGRM.
  ENDIF.
* Use the first batch Expired Date from the Batch List cache.
* 03/12/2026 (Tim QA): Shelf Life = ZZEXPIREDLIVE terkecil, mis. 180 Days
  IF P_VLIF IS INITIAL.
    DATA: LV_LIVE_MIN TYPE I,
          LV_LIVE_HDR TYPE CHAR20.
    CLEAR LV_LIVE_MIN.
    LOOP AT GT_DATE_CACHE INTO GS_DATE_CACHE
      WHERE LIVE_DAYS > 0.
      IF LV_LIVE_MIN = 0 OR GS_DATE_CACHE-LIVE_DAYS < LV_LIVE_MIN.
        LV_LIVE_MIN = GS_DATE_CACHE-LIVE_DAYS.
      ENDIF.
    ENDLOOP.
    IF LV_LIVE_MIN > 0.
      PERFORM FMT_LIVE_DAYS USING LV_LIVE_MIN CHANGING LV_LIVE_HDR.
      P_VLIF = LV_LIVE_HDR.
    ENDIF.
  ENDIF.
  IF P_VMFR IS INITIAL.
    P_VMFR = 'PT. Trias Sentosa Tbk'.
  ENDIF.

* Resolve Sales Order from delivery; verify in VBAK before reading SO text.
  SELECT SINGLE VGBEL VGPOS INTO (LV_SO, LV_POS)
    FROM LIPS WHERE VBELN = P_DELIVERY.
  IF LV_SO IS NOT INITIAL.
    SELECT SINGLE BSTNK INTO LV_BSTNK FROM VBAK WHERE VBELN = LV_SO.
    IF SY-SUBRC <> 0.
      CLEAR: LV_SO, LV_POS.
    ELSEIF P_VPO IS INITIAL.
      P_VPO = LV_BSTNK.
    ENDIF.
  ENDIF.
  IF LV_SO IS INITIAL.
    SELECT SINGLE VBELV INTO LV_SO FROM VBFA
      WHERE VBELN = P_DELIVERY AND VBTYP_V = 'C'.
    IF SY-SUBRC = 0.
      SELECT SINGLE BSTNK INTO LV_BSTNK FROM VBAK WHERE VBELN = LV_SO.
      IF SY-SUBRC = 0 AND P_VPO IS INITIAL.
        P_VPO = LV_BSTNK.
      ENDIF.
    ENDIF.
  ENDIF.
  IF LV_SO IS NOT INITIAL.
    IF P_VPO IS INITIAL AND LV_POS IS NOT INITIAL.
      SELECT SINGLE BSTKD INTO P_VPO FROM VBKD
        WHERE VBELN = LV_SO AND POSNR = LV_POS.
    ENDIF.
    IF P_VPO IS INITIAL.
      SELECT SINGLE BSTKD INTO P_VPO FROM VBKD
        WHERE VBELN = LV_SO AND POSNR = '000000'.
    ENDIF.

* ZSD028 source: PI is the first line of SO header text Z101/VBBK.
    IF P_VPI IS INITIAL.
      LV_TDNAME = LV_SO.
      REFRESH LT_TEXT.
      CALL FUNCTION 'READ_TEXT'
        EXPORTING
          ID       = 'Z101'
          LANGUAGE = SY-LANGU
          NAME     = LV_TDNAME
          OBJECT   = 'VBBK'
        TABLES
          LINES    = LT_TEXT
        EXCEPTIONS
          OTHERS   = 8.
      IF SY-SUBRC = 0.
        READ TABLE LT_TEXT INDEX 1 INTO LS_TEXT.
        IF SY-SUBRC = 0.
          P_VPI = LS_TEXT-TDLINE.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

  SELECT SINGLE LFDAT INTO LV_LFDAT
    FROM LIKP WHERE VBELN = P_DELIVERY.
  IF SY-SUBRC = 0.
    IF LV_LFDAT IS NOT INITIAL AND P_VDDAT IS INITIAL.
      WRITE LV_LFDAT TO P_VDDAT DD/MM/YYYY.
    ENDIF.
  ENDIF.
ENDFORM.                    "FILL_EXP_HDR_VALUES

*&---------------------------------------------------------------------*
*&      Form  GET_EXP_HDR_LINES
*&---------------------------------------------------------------------*
*       Susun baris header (label, nilai) dari field yang dicentang
*       Urutan: 5 field utama, lalu field tambahan sesuai mapping
*----------------------------------------------------------------------*
*      <--PT_LINES   Baris header
*----------------------------------------------------------------------*
FORM GET_EXP_HDR_LINES CHANGING PT_LINES TYPE TT_EXP_HDR_LINE.
  DATA: LS_FLD   TYPE TY_EXP_FLD,
        LV_FLAG  TYPE CHAR1,
        LV_VALUE TYPE CHAR255.
  CLEAR PT_LINES.
  LOOP AT GT_EXP_FLD INTO LS_FLD.
    PERFORM GET_EXP_FLAG_VALUE USING LS_FLD-SUFFIX
      CHANGING LV_FLAG LV_VALUE.
    PERFORM ADD_EXP_HDR_LINE USING LV_FLAG LS_FLD-LABEL LV_VALUE
      CHANGING PT_LINES.
  ENDLOOP.
ENDFORM.                    "GET_EXP_HDR_LINES

*&---------------------------------------------------------------------*
*&      Form  ADD_EXP_HDR_LINE
*&---------------------------------------------------------------------*
*       Tambah satu baris header bila field dicentang
*----------------------------------------------------------------------*
*      -->P_FLAG    Centang
*      -->P_LABEL   Label
*      -->P_VALUE   Nilai
*      <--PT_LINES  Baris header
*----------------------------------------------------------------------*
FORM ADD_EXP_HDR_LINE
  USING P_FLAG P_LABEL P_VALUE
  CHANGING PT_LINES TYPE TT_EXP_HDR_LINE.
  DATA LS_LINE TYPE TY_EXP_HDR_LINE.

  CHECK P_FLAG = 'X'.
  LS_LINE-LABEL = P_LABEL.
  LS_LINE-VALUE = P_VALUE.
  APPEND LS_LINE TO PT_LINES.
ENDFORM.                    "ADD_EXP_HDR_LINE

*&---------------------------------------------------------------------*
*&      Form  GET_DOM_HDR_LINES
*&---------------------------------------------------------------------*
*       Header tetap DO domestik, sama dengan header ZQMF_COA
*       (Customer, Delivery Number, Product, Quantity, Width)
*----------------------------------------------------------------------*
*      <--PT_LINES   Baris header
*----------------------------------------------------------------------*
FORM GET_DOM_HDR_LINES CHANGING PT_LINES TYPE TT_EXP_HDR_LINE.
  DATA: LV_QTY   TYPE CHAR30,
        LV_WIDTH TYPE CHAR255.

  CLEAR PT_LINES.
  WRITE NTGEW TO LV_QTY DECIMALS 2.
  CONDENSE LV_QTY.
  CONCATENATE LV_QTY 'kg' INTO LV_QTY SEPARATED BY SPACE.
  LV_WIDTH = WIDTH.
  IF GV_BL_WIDTH IS NOT INITIAL.
    LV_WIDTH = GV_BL_WIDTH.
  ENDIF.
  CONDENSE LV_WIDTH.
  IF LV_WIDTH IS NOT INITIAL.
    CONCATENATE LV_WIDTH 'mm' INTO LV_WIDTH SEPARATED BY SPACE.
  ENDIF.
  PERFORM ADD_EXP_HDR_LINE USING 'X' 'Customer' NAME1
    CHANGING PT_LINES.
  PERFORM ADD_EXP_HDR_LINE USING 'X' 'Delivery Number' VBELN
    CHANGING PT_LINES.
  PERFORM ADD_EXP_HDR_LINE USING 'X' 'Product' PRODUCT
    CHANGING PT_LINES.
  PERFORM ADD_EXP_HDR_LINE USING 'X' 'Quantity' LV_QTY
    CHANGING PT_LINES.
  PERFORM ADD_EXP_HDR_LINE USING 'X' 'Width' LV_WIDTH
    CHANGING PT_LINES.
ENDFORM.                    "GET_DOM_HDR_LINES

*&---------------------------------------------------------------------*
*&      Form  GET_COMPANY_NAME
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_COMPANY_NAME. "ADD NEW COMPANY 19/09/2018

  DATA:ZWERKS LIKE LIPS-WERKS,
       ZVBELN LIKE LIPS-VBELN.

  IF VBELN IS NOT INITIAL.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        INPUT  = VBELN
      IMPORTING
        OUTPUT = ZVBELN.
    SELECT SINGLE WERKS FROM LIPS INTO ZWERKS WHERE VBELN EQ ZVBELN.
  ELSE.
    MESSAGE 'Nomor ODO tidak ada!' TYPE 'I'.
    STOP.
  ENDIF.

  SELECT SINGLE T001~BUTXT FROM T001
    JOIN T001K ON T001~BUKRS EQ T001K~BUKRS INTO COMPANYTXT
    WHERE T001K~BWKEY EQ ZWERKS.

ENDFORM.                    "GET_COMPANY_NAME
*&---------------------------------------------------------------------*
*&      Form  GET_TRACED_LOTS


*&---------------------------------------------------------------------*
TYPES: BEGIN OF TY_TRACE_DATA,
         MOTHER_ROLL         TYPE C LENGTH 50,
         LOT_JR_CONV         TYPE QALS-PRUEFLOS,
         LOT_SR_BASE         TYPE QALS-PRUEFLOS,
         LOT_JR_BASE         TYPE QALS-PRUEFLOS,
         L_JR_CONV_BATCH     TYPE MCH1-CHARG,
         L_SR_BASE_BATCH     TYPE MCH1-CHARG,
         L_JR_BASE_BATCH     TYPE MCH1-CHARG,
         LOT_SR_CONV_SIBLING TYPE QALS-PRUEFLOS,
         LOT_SR_CONV_SIBLING2 TYPE QALS-PRUEFLOS,
         TTA_SRMAT           TYPE MARA-MATNR,
         TTA_JRMAT           TYPE MARA-MATNR,
       END OF TY_TRACE_DATA.
DATA: GT_TRACE_DATA TYPE TABLE OF TY_TRACE_DATA,
      GS_TRACE_DATA TYPE TY_TRACE_DATA.

*&---------------------------------------------------------------------*
*&      Form  GET_TRACED_LOTS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_TRACED_LOTS.
  DATA: L_AUFNR LIKE AFPO-AUFNR,
        L_MBLNR LIKE MSEG-MBLNR,
        L_MATNR LIKE MSEG-MATNR,
        L_CHARG LIKE MSEG-CHARG,
        L_LICHA LIKE MCH1-LICHA,
        L_LEN TYPE I,
        L_TEMP TYPE I.
  DATA: L_JR_CONV_BATCH LIKE MCH1-CHARG,
        L_SR_BASE_BATCH LIKE MCH1-CHARG,
        L_JR_BASE_BATCH LIKE MCH1-CHARG,
        LT_SR TYPE TABLE OF ZQM_GET_BATCH_SR WITH HEADER LINE.

  DATA: V_LINE  TYPE C LENGTH 20,
        V_CODE  TYPE C LENGTH 20,
        V_MOYE  TYPE C LENGTH 20,
        V_SEQ   TYPE C LENGTH 20,
        V_DUMMY TYPE C LENGTH 50,
        L_MOTHER_ROLL TYPE C LENGTH 50.

  DATA: LV_SEARCH_SR TYPE CHARG_D,
        LV_LATEST_SR TYPE CHARG_D.

  DATA: LV_FALLBACK_AUFNR_1 LIKE MSEG-AUFNR,
        LV_FALLBACK_PARENT_1 LIKE MSEG-CHARG,
        LV_FALLBACK_AUFNR_2 LIKE MSEG-AUFNR,
        LV_FALLBACK_PARENT_2 LIKE MSEG-CHARG.

  CLEAR: LOT_SR_CONV, LOT_SR_CONV2, LOT_JR_CONV, LOT_SR_BASE, LOT_JR_BASE,
         L_JR_CONV_BATCH, L_SR_BASE_BATCH, L_JR_BASE_BATCH,
         GS_TRACE_DATA.

  " Edited by J. Budi (Antigravity) on 29.06.2026 - Inspection Lot Tracing via Sibling SR
  SPLIT IT_DATA-NOMSR AT SPACE INTO V_LINE V_CODE V_MOYE V_SEQ V_DUMMY.
  CONCATENATE V_LINE V_CODE V_MOYE V_SEQ INTO L_MOTHER_ROLL SEPARATED BY SPACE.
  " Outsource TTA: batch 9* + Z3 -> base film dari lot TTA
  DATA: LV_TTAMAT TYPE MARA-MATNR,
        LV_TTABAT TYPE MCH1-CHARG.
  CLEAR: GV_TTA, GV_TTA_SRMAT, GV_TTA_JRMAT.
  PERFORM TTA_CHECK USING IT_DATA-MATNR IT_DATA-CHARG IT_DATA-NOMSR
                    CHANGING GV_TTA.

  " 1. SR Converting Lot
  SELECT SINGLE PRUEFLOS INTO LOT_SR_CONV FROM QALS WHERE CHARG = IT_DATA-CHARG AND ART = 'Z04'.

  " Fallback jika terkena Change Grade ZQM0016
  IF LOT_SR_CONV IS INITIAL.
    PERFORM GET_ORIGINAL_BATCH USING IT_DATA-CHARG CHANGING LV_SEARCH_SR.
    IF LV_SEARCH_SR NE IT_DATA-CHARG.
      SELECT SINGLE PRUEFLOS INTO LOT_SR_CONV FROM QALS WHERE CHARG = LV_SEARCH_SR AND ART = 'Z04'.
    ENDIF.
  ENDIF.


  SORT GT_TRACE_DATA BY MOTHER_ROLL.
  READ TABLE GT_TRACE_DATA INTO GS_TRACE_DATA WITH KEY MOTHER_ROLL = L_MOTHER_ROLL BINARY SEARCH.
  IF SY-SUBRC = 0.
    L_JR_CONV_BATCH = GS_TRACE_DATA-L_JR_CONV_BATCH.
    LOT_JR_CONV     = GS_TRACE_DATA-LOT_JR_CONV.
    L_SR_BASE_BATCH = GS_TRACE_DATA-L_SR_BASE_BATCH.
    LOT_SR_BASE     = GS_TRACE_DATA-LOT_SR_BASE.
    L_JR_BASE_BATCH = GS_TRACE_DATA-L_JR_BASE_BATCH.
    LOT_JR_BASE     = GS_TRACE_DATA-LOT_JR_BASE.
    IF LOT_SR_CONV IS INITIAL.
      LOT_SR_CONV = GS_TRACE_DATA-LOT_SR_CONV_SIBLING.
    ENDIF.

    IF GS_TRACE_DATA-LOT_SR_CONV_SIBLING IS NOT INITIAL AND GS_TRACE_DATA-LOT_SR_CONV_SIBLING NE LOT_SR_CONV.
      LOT_SR_CONV2 = GS_TRACE_DATA-LOT_SR_CONV_SIBLING.
    ENDIF.
    IF GS_TRACE_DATA-LOT_SR_CONV_SIBLING2 IS NOT INITIAL AND GS_TRACE_DATA-LOT_SR_CONV_SIBLING2 NE LOT_SR_CONV.
      IF LOT_SR_CONV2 IS INITIAL.
        LOT_SR_CONV2 = GS_TRACE_DATA-LOT_SR_CONV_SIBLING2.
      ENDIF.
    ENDIF.

    IF GS_TRACE_DATA-TTA_SRMAT IS NOT INITIAL OR
       GS_TRACE_DATA-TTA_JRMAT IS NOT INITIAL.
      GV_TTA = 'X'.
      GV_TTA_SRMAT = GS_TRACE_DATA-TTA_SRMAT.
      GV_TTA_JRMAT = GS_TRACE_DATA-TTA_JRMAT.
    ENDIF.
    RETURN.
  ENDIF.

  IF LOT_SR_CONV IS INITIAL.
    PERFORM GET_ORIGINAL_BATCH USING IT_DATA-CHARG CHANGING LV_SEARCH_SR.
    PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR
                             CHANGING L_JR_CONV_BATCH.
    " --- BEGIN FALLBACK WRAPPER ---
    " Jika JR gagal ditemukan, mungkin terputus oleh Change Grade (309) di tengah hierarki
    IF L_JR_CONV_BATCH IS INITIAL.

      PERFORM GET_VALID_ORDER_FROM_MSEG USING LV_SEARCH_SR CHANGING LV_FALLBACK_AUFNR_1.
      IF LV_FALLBACK_AUFNR_1 IS NOT INITIAL.
        PERFORM GET_VALID_COMPONENT_FROM_MSEG USING LV_FALLBACK_AUFNR_1 CHANGING LV_FALLBACK_PARENT_1.
        IF LV_FALLBACK_PARENT_1 IS NOT INITIAL.
          " Bypass change grade parent
          PERFORM GET_ORIGINAL_BATCH USING LV_FALLBACK_PARENT_1 CHANGING LV_SEARCH_SR.
          " Coba panggil lagi
          PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR
                             CHANGING L_JR_CONV_BATCH.
        ENDIF.
      ENDIF.
    ENDIF.
    " --- END FALLBACK WRAPPER ---

    IF L_JR_CONV_BATCH IS NOT INITIAL.
      REFRESH LT_SR.
      PERFORM CACHED_SR_BY_JR TABLES LT_SR
                             USING L_JR_CONV_BATCH.

      LOOP AT LT_SR.
        PERFORM GET_NEWEST_BATCH USING LT_SR-CHARG CHANGING LV_LATEST_SR.

        DATA: LV_TMP_LOT TYPE QALS-PRUEFLOS.
        CLEAR LV_TMP_LOT.
        SELECT SINGLE PRUEFLOS INTO LV_TMP_LOT FROM QALS WHERE CHARG = LV_LATEST_SR AND ART = 'Z04'.
        IF LV_TMP_LOT IS INITIAL.
          " Fallback change grade pada sibling
          PERFORM GET_ORIGINAL_BATCH USING LV_LATEST_SR CHANGING LV_SEARCH_SR.
          IF LV_SEARCH_SR NE LV_LATEST_SR.
            SELECT SINGLE PRUEFLOS INTO LV_TMP_LOT FROM QALS WHERE CHARG = LV_SEARCH_SR AND ART = 'Z04'.
          ENDIF.
        ENDIF.

        IF LV_TMP_LOT IS NOT INITIAL.
          IF LOT_SR_CONV IS INITIAL.
            LOT_SR_CONV = LV_TMP_LOT.
            GS_TRACE_DATA-LOT_SR_CONV_SIBLING = LV_TMP_LOT.
          ELSEIF LV_TMP_LOT NE LOT_SR_CONV AND LOT_SR_CONV2 IS INITIAL.
            LOT_SR_CONV2 = LV_TMP_LOT.
            GS_TRACE_DATA-LOT_SR_CONV_SIBLING2 = LV_TMP_LOT.
          ENDIF.
        ENDIF.

      ENDLOOP.
    ENDIF.
  ELSE.
    " Jika LOT_SR_CONV langsung ketemu, kita tetap butuh JR_CONV_BATCH untuk mencari LOT_JR_CONV dan SR_BASE_BATCH
    PERFORM GET_ORIGINAL_BATCH USING IT_DATA-CHARG CHANGING LV_SEARCH_SR.
    PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR
                             CHANGING L_JR_CONV_BATCH.
    " --- BEGIN FALLBACK WRAPPER ---
    " Jika JR gagal ditemukan, mungkin terputus oleh Change Grade (309) di tengah hierarki
    IF L_JR_CONV_BATCH IS INITIAL.

      PERFORM GET_VALID_ORDER_FROM_MSEG USING LV_SEARCH_SR CHANGING LV_FALLBACK_AUFNR_1.
      IF LV_FALLBACK_AUFNR_1 IS NOT INITIAL.
        PERFORM GET_VALID_COMPONENT_FROM_MSEG USING LV_FALLBACK_AUFNR_1 CHANGING LV_FALLBACK_PARENT_1.
        IF LV_FALLBACK_PARENT_1 IS NOT INITIAL.
          " Bypass change grade parent
          PERFORM GET_ORIGINAL_BATCH USING LV_FALLBACK_PARENT_1 CHANGING LV_SEARCH_SR.
          " Coba panggil lagi
          PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR
                             CHANGING L_JR_CONV_BATCH.
        ENDIF.
      ENDIF.
    ENDIF.
    " --- END FALLBACK WRAPPER ---
  ENDIF.

  " 2. JR Converting Lot
  IF L_JR_CONV_BATCH IS NOT INITIAL.
    SELECT SINGLE PRUEFLOS INTO LOT_JR_CONV FROM QALS WHERE CHARG = L_JR_CONV_BATCH AND ( ART = 'Z02' OR ART = 'Z03' ).
    IF LOT_JR_CONV IS INITIAL.
      PERFORM GET_JR_PREV_LOT USING L_JR_CONV_BATCH CHANGING LOT_JR_CONV.
    ENDIF.
  ENDIF.

  " 3. Cari SR Base Film Batch
  IF L_JR_CONV_BATCH IS NOT INITIAL.
    PERFORM GET_VALID_ORDER_FROM_MSEG USING L_JR_CONV_BATCH CHANGING L_AUFNR.

    IF L_AUFNR IS NOT INITIAL.
      PERFORM GET_VALID_COMPONENT_FROM_MSEG USING L_AUFNR CHANGING L_CHARG.
      IF L_CHARG IS NOT INITIAL.
        SELECT SINGLE MATNR INTO L_MATNR FROM MCH1 WHERE CHARG = L_CHARG.
      ENDIF.

      IF L_CHARG IS NOT INITIAL.
        L_LEN = STRLEN( L_MATNR ).
        L_TEMP = L_LEN - 1.
        IF L_MATNR(2) = 'SR' AND ( L_MATNR+L_TEMP(1) = 'A' OR L_MATNR+L_TEMP(1) = 'O' ).
          SELECT SINGLE LICHA INTO L_LICHA FROM MCH1 WHERE MATNR = L_MATNR AND CHARG = L_CHARG.
          IF L_LICHA IS NOT INITIAL.
            L_SR_BASE_BATCH = L_LICHA.
          ELSE.
            L_SR_BASE_BATCH = L_CHARG.
          ENDIF.
        ELSE.
          L_SR_BASE_BATCH = L_CHARG.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
    " Jika tidak ada JR Conv, mungkin inputnya langsung SR Base?
    L_SR_BASE_BATCH = IT_DATA-CHARG.
  ENDIF.

  " Fix dinamis (permintaan user 15/07/2026): JR yang ditemukan di atas (L_JR_CONV_BATCH)
  " ternyata tidak punya turunan SR Base Film (tidak dikonsumsi order manapun sebagai
  " komponen SR/JR). Artinya JR tsb sebenarnya JR Base Film (terminal, bukan JR Converting),
  " dan batch DO ini sendiri sudah SR Base Film - bukan SR Converting. Re-label supaya
  " tracing lanjut dengan benar ke JR Base Film, bukan berhenti/salah label.
  IF L_JR_CONV_BATCH IS NOT INITIAL AND L_SR_BASE_BATCH IS INITIAL.
    L_JR_BASE_BATCH = L_JR_CONV_BATCH.
    LOT_JR_BASE = LOT_JR_CONV.
    L_SR_BASE_BATCH = IT_DATA-CHARG.
    LOT_SR_BASE = LOT_SR_CONV.
    CLEAR: L_JR_CONV_BATCH, LOT_JR_CONV, LOT_SR_CONV.
  ENDIF.

  " 3. SR Base Film Lot
  IF L_SR_BASE_BATCH IS NOT INITIAL AND LOT_SR_BASE IS INITIAL.
    SELECT SINGLE PRUEFLOS INTO LOT_SR_BASE FROM QALS WHERE CHARG = L_SR_BASE_BATCH AND ART = 'Z04'.

    IF L_JR_BASE_BATCH IS INITIAL. " Skip re-search kalau JR Base sudah ketemu dari re-labeling di atas
      IF LOT_SR_BASE IS INITIAL.
        PERFORM GET_ORIGINAL_BATCH USING L_SR_BASE_BATCH CHANGING LV_SEARCH_SR.
        PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR
                             CHANGING L_JR_BASE_BATCH.
        " --- BEGIN FALLBACK WRAPPER ---
        " Jika JR gagal ditemukan, mungkin terputus oleh Change Grade (309) di tengah hierarki
        IF L_JR_BASE_BATCH IS INITIAL.

          PERFORM GET_VALID_ORDER_FROM_MSEG USING LV_SEARCH_SR CHANGING LV_FALLBACK_AUFNR_2.
          IF LV_FALLBACK_AUFNR_2 IS NOT INITIAL.
            PERFORM GET_VALID_COMPONENT_FROM_MSEG USING LV_FALLBACK_AUFNR_2 CHANGING LV_FALLBACK_PARENT_2.
            IF LV_FALLBACK_PARENT_2 IS NOT INITIAL.
              " Bypass change grade parent
              PERFORM GET_ORIGINAL_BATCH USING LV_FALLBACK_PARENT_2 CHANGING LV_SEARCH_SR.
              " Coba panggil lagi
              PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR
                             CHANGING L_JR_BASE_BATCH.
            ENDIF.
          ENDIF.
        ENDIF.
        " --- END FALLBACK WRAPPER ---

        IF L_JR_BASE_BATCH IS NOT INITIAL.
          REFRESH LT_SR.
          PERFORM CACHED_SR_BY_JR TABLES LT_SR
                             USING L_JR_BASE_BATCH.

          LOOP AT LT_SR.
            PERFORM GET_NEWEST_BATCH USING LT_SR-CHARG CHANGING LV_LATEST_SR.
            SELECT SINGLE PRUEFLOS INTO LOT_SR_BASE FROM QALS WHERE CHARG = LV_LATEST_SR AND ART = 'Z04'.
            IF LOT_SR_BASE IS NOT INITIAL.
              EXIT.
            ENDIF.
          ENDLOOP.
        ENDIF.
      ELSE.
        " Cari JR_BASE_BATCH untuk mencari LOT_JR_BASE
        PERFORM GET_ORIGINAL_BATCH USING L_SR_BASE_BATCH CHANGING LV_SEARCH_SR.
        PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR
                             CHANGING L_JR_BASE_BATCH.
        " --- BEGIN FALLBACK WRAPPER ---
        " Jika JR gagal ditemukan, mungkin terputus oleh Change Grade (309) di tengah hierarki
        IF L_JR_BASE_BATCH IS INITIAL.

          PERFORM GET_VALID_ORDER_FROM_MSEG USING LV_SEARCH_SR CHANGING LV_FALLBACK_AUFNR_2.
          IF LV_FALLBACK_AUFNR_2 IS NOT INITIAL.
            PERFORM GET_VALID_COMPONENT_FROM_MSEG USING LV_FALLBACK_AUFNR_2 CHANGING LV_FALLBACK_PARENT_2.
            IF LV_FALLBACK_PARENT_2 IS NOT INITIAL.
              " Bypass change grade parent
              PERFORM GET_ORIGINAL_BATCH USING LV_FALLBACK_PARENT_2 CHANGING LV_SEARCH_SR.
              " Coba panggil lagi
              PERFORM CACHED_JR_BY_SR USING LV_SEARCH_SR
                             CHANGING L_JR_BASE_BATCH.
            ENDIF.
          ENDIF.
        ENDIF.
        " --- END FALLBACK WRAPPER ---
      ENDIF.
    ENDIF. " penutup guard L_JR_BASE_BATCH IS INITIAL
  ENDIF.

  " 4. JR Base Film Lot
  IF L_JR_BASE_BATCH IS NOT INITIAL AND LOT_JR_BASE IS INITIAL.
    SELECT SINGLE PRUEFLOS INTO LOT_JR_BASE FROM QALS WHERE CHARG = L_JR_BASE_BATCH AND ( ART = 'Z02' OR ART = 'Z03' ).
    IF LOT_JR_BASE IS INITIAL.
      PERFORM GET_JR_PREV_LOT USING L_JR_BASE_BATCH CHANGING LOT_JR_BASE.
    ENDIF.
  ENDIF.

  " Outsource TTA: roll DO langsung TTA, atau SR Base Film (batch 9*)
  " di alur converting. Stage converting tetap logika lama.
  IF GV_TTA = 'X'.
    PERFORM TTA_TRACE USING IT_DATA-MATNR IT_DATA-CHARG
                      CHANGING L_SR_BASE_BATCH LOT_SR_BASE
                               L_JR_BASE_BATCH LOT_JR_BASE
                               GV_TTA_SRMAT GV_TTA_JRMAT.
  ELSEIF L_SR_BASE_BATCH IS NOT INITIAL AND
         L_SR_BASE_BATCH <> IT_DATA-CHARG.
    CLEAR LV_TTAMAT.
    LV_TTABAT = L_SR_BASE_BATCH.
    SELECT SINGLE MATNR INTO LV_TTAMAT FROM MCH1
      WHERE CHARG = L_SR_BASE_BATCH.
    IF SY-SUBRC = 0.
      PERFORM TTA_CHECK USING LV_TTAMAT LV_TTABAT SPACE
                        CHANGING GV_TTA.
    ENDIF.
    IF GV_TTA = 'X'.
      PERFORM TTA_TRACE USING LV_TTAMAT LV_TTABAT
                        CHANGING L_SR_BASE_BATCH LOT_SR_BASE
                                 L_JR_BASE_BATCH LOT_JR_BASE
                                 GV_TTA_SRMAT GV_TTA_JRMAT.
    ENDIF.
  ENDIF.
  IF GV_TTA = 'X' AND GV_TTA_SRMAT IS INITIAL AND
     GV_TTA_JRMAT IS INITIAL.
    CLEAR GV_TTA.
  ENDIF.
  " Setelah selesai mencari semuanya, simpan ke cache
  GS_TRACE_DATA-MOTHER_ROLL = L_MOTHER_ROLL.
  GS_TRACE_DATA-L_JR_CONV_BATCH = L_JR_CONV_BATCH.
  GS_TRACE_DATA-LOT_JR_CONV = LOT_JR_CONV.
  GS_TRACE_DATA-L_SR_BASE_BATCH = L_SR_BASE_BATCH.
  GS_TRACE_DATA-LOT_SR_BASE = LOT_SR_BASE.
  GS_TRACE_DATA-L_JR_BASE_BATCH = L_JR_BASE_BATCH.
  GS_TRACE_DATA-LOT_JR_BASE = LOT_JR_BASE.
  GS_TRACE_DATA-TTA_SRMAT = GV_TTA_SRMAT.
  GS_TRACE_DATA-TTA_JRMAT = GV_TTA_JRMAT.
  IF GS_TRACE_DATA-LOT_SR_CONV_SIBLING IS INITIAL AND LOT_SR_CONV IS NOT INITIAL.
    GS_TRACE_DATA-LOT_SR_CONV_SIBLING = LOT_SR_CONV.
  ENDIF.
  APPEND GS_TRACE_DATA TO GT_TRACE_DATA.
ENDFORM.                    "GET_TRACED_LOTS

*&---------------------------------------------------------------------*
*&      Form  GET_ORIGINAL_BATCH
*&---------------------------------------------------------------------*
FORM GET_ORIGINAL_BATCH USING P_BATCH CHANGING P_ORIGINAL_BATCH.
  DATA: LV_OLD_BATCH TYPE CHARG_D.
  P_ORIGINAL_BATCH = P_BATCH.
  DO.
    CLEAR LV_OLD_BATCH.
    SELECT CHARG INTO LV_OLD_BATCH FROM ZBATCHISTORY
      UP TO 1 ROWS
      WHERE NCHARG = P_ORIGINAL_BATCH
      ORDER BY BUDAT DESCENDING UZEIT DESCENDING.
    ENDSELECT.
    IF SY-SUBRC = 0 AND LV_OLD_BATCH IS NOT INITIAL.
      P_ORIGINAL_BATCH = LV_OLD_BATCH.
    ELSE.
      EXIT.
    ENDIF.
  ENDDO.
ENDFORM.                    "GET_ORIGINAL_BATCH

*&---------------------------------------------------------------------*
*&      Form  GET_NEWEST_BATCH
*&---------------------------------------------------------------------*
FORM GET_NEWEST_BATCH USING P_BATCH CHANGING P_NEWEST_BATCH.
  DATA: LV_NEW_BATCH TYPE CHARG_D.
  P_NEWEST_BATCH = P_BATCH.
  DO.
    CLEAR LV_NEW_BATCH.
    SELECT NCHARG INTO LV_NEW_BATCH FROM ZBATCHISTORY
      UP TO 1 ROWS
      WHERE CHARG = P_NEWEST_BATCH
      ORDER BY BUDAT DESCENDING UZEIT DESCENDING.
    ENDSELECT.
    IF SY-SUBRC = 0 AND LV_NEW_BATCH IS NOT INITIAL.
      P_NEWEST_BATCH = LV_NEW_BATCH.
    ELSE.
      EXIT.
    ENDIF.
  ENDDO.
ENDFORM.                    "GET_NEWEST_BATCH

*&---------------------------------------------------------------------*
*&      Form  GET_JR_PREV_LOT
*&---------------------------------------------------------------------*
* Aturan lot JR (QA/Alfa, 26/11/26), menggantikan GET_JR_SIBLING_LOT
* (+1..+20) dan fallback per MIC GET_JR_AVG (1 production order):
* - Dipakai bila lot JR tidak ada ATAU lot ada tapi tanpa hasil
*   (tidak ada QAMR ANZWERTG > 0).
* - Cari 20 sequence SEBELUMNYA (roll itu sendiri tidak dihitung),
*   terdekat duluan. Nomor roll JR: <line> <code> <MMY> <seq>.
* - Bulan sama dulu (seq-1 .. 001). Sisa jatah dari 1 bulan
*   sebelumnya, mulai sequence terakhir bulan itu, turun.
* - Tahun di MMY 1 digit: pilih batch dengan MCH1-ERSDA paling
*   dekat dengan ERSDA batch JR yang dicari.
* - Berhenti di roll pertama yang lot Z02/Z03-nya punya hasil.
*   Tidak ketemu: P_LOT tidak diubah.
*----------------------------------------------------------------------*
DATA: BEGIN OF GT_JRPREV OCCURS 0,
        CHARG TYPE CHARG_D,
        LOT   TYPE QALS-PRUEFLOS,
      END OF GT_JRPREV.
* 22/12/2026: fallback per MIC (lihat JR_PREV_MIC). GV_JRCOL = 'X':
* GET_JR_PREV_LOT hanya mengumpulkan lot 20 sequence sebelumnya.
DATA: GV_JRCOL TYPE C LENGTH 1,
      GV_JRCOL_CH TYPE CHARG_D.
DATA: BEGIN OF GT_JRCOLD OCCURS 0,
        CHARG TYPE CHARG_D,
      END OF GT_JRCOLD.
DATA: BEGIN OF GT_JRCAND OCCURS 0,
        CHARG TYPE CHARG_D,
        LOT   TYPE QALS-PRUEFLOS,
        MATNR TYPE QALS-MATNR,
      END OF GT_JRCAND.
DATA: BEGIN OF GT_JRRES OCCURS 0,
        LOT TYPE QALS-PRUEFLOS,
        MIC TYPE QAMV-VERWMERKM,
        VAL TYPE QAMR-MITTELWERT,
      END OF GT_JRRES.

FORM GET_JR_PREV_LOT USING P_BATCH TYPE CHARG_D
                     CHANGING P_LOT TYPE QALS-PRUEFLOS.
  DATA: LV_HAS TYPE C,
        LV_ATR TYPE AUSP-ATINN,
        LV_CUOBJ TYPE MCH1-CUOBJ_BM,
        LV_REF TYPE MCH1-ERSDA,
        LV_OBJEK TYPE AUSP-OBJEK,
        LV_ROLL TYPE AUSP-ATWRT,
        LV_LINES TYPE I,
        LV_IX TYPE I,
        LV_HEAD(50) TYPE C,
        LV_MY(10) TYPE C,
        LV_SEQC(10) TYPE C,
        LV_SEQ TYPE I,
        LV_MM TYPE I,
        LV_YY TYPE I,
        LV_PMY(3) TYPE C,
        LV_PREF(60) TYPE C,
        LV_PPREF(60) TYPE C,
        LV_REST TYPE I,
        LV_IDX TYPE I,
        LV_LAST TYPE I,
        LV_FOUND TYPE QALS-PRUEFLOS,
        LV_N2(2) TYPE N,
        LV_N1(1) TYPE N,
        LV_PAT TYPE AUSP-ATWRT,
        LV_YEAR(4) TYPE C.
  DATA: BEGIN OF LT_PART OCCURS 0,
          P(50) TYPE C,
        END OF LT_PART.
  DATA: BEGIN OF LT_AU OCCURS 0,
          OBJEK TYPE AUSP-OBJEK,
          ATWRT TYPE AUSP-ATWRT,
        END OF LT_AU.
  DATA: BEGIN OF LT_PV OCCURS 0,
          SEQ TYPE I,
          ERSDA TYPE MCH1-ERSDA,
          DIFF TYPE I,
        END OF LT_PV.

  IF P_BATCH IS INITIAL.
    RETURN.
  ENDIF.

  " Lot sendiri sudah punya hasil -> pakai lot sendiri.
  IF P_LOT IS NOT INITIAL.
    PERFORM JR_LOT_HAS_RESULT USING P_LOT CHANGING LV_HAS.
    IF LV_HAS = 'X'.
      RETURN.
    ENDIF.
  ENDIF.

  READ TABLE GT_JRPREV WITH KEY CHARG = P_BATCH.
  IF SY-SUBRC = 0 AND GV_JRCOL IS INITIAL.
    IF GT_JRPREV-LOT IS NOT INITIAL.
      P_LOT = GT_JRPREV-LOT.
    ENDIF.
    RETURN.
  ENDIF.

  LV_ATR = ATINN_ROLL.
  IF LV_ATR IS INITIAL.
    SELECT SINGLE ATINN INTO LV_ATR FROM CABN
      WHERE ATNAM = 'ZZNOMORROLL'.
  ENDIF.

  CLEAR LV_FOUND.
  SELECT SINGLE CUOBJ_BM ERSDA INTO (LV_CUOBJ, LV_REF)
    FROM MCH1 WHERE CHARG = P_BATCH.
  IF SY-SUBRC = 0 AND LV_CUOBJ IS NOT INITIAL
     AND LV_ATR IS NOT INITIAL.
    LV_OBJEK = LV_CUOBJ.
    SELECT SINGLE ATWRT INTO LV_ROLL FROM AUSP
      WHERE OBJEK = LV_OBJEK AND ATINN = LV_ATR
        AND KLART = '023' AND MAFID = 'O'.
  ENDIF.

  IF LV_ROLL IS NOT INITIAL.
    " Pecah: <head...> <MMY> <seq>
    SPLIT LV_ROLL AT SPACE INTO TABLE LT_PART.
    DELETE LT_PART WHERE P IS INITIAL.
    DESCRIBE TABLE LT_PART LINES LV_LINES.
    IF LV_LINES >= 3.
      READ TABLE LT_PART INDEX LV_LINES.
      LV_SEQC = LT_PART-P.
      LV_IX = LV_LINES - 1.
      READ TABLE LT_PART INDEX LV_IX.
      LV_MY = LT_PART-P.
      CLEAR LV_HEAD.
      LOOP AT LT_PART FROM 1 TO LV_IX.
        IF SY-TABIX = LV_IX.
          EXIT.
        ENDIF.
        IF LV_HEAD IS INITIAL.
          LV_HEAD = LT_PART-P.
        ELSE.
          CONCATENATE LV_HEAD LT_PART-P INTO LV_HEAD
            SEPARATED BY SPACE.
        ENDIF.
      ENDLOOP.

      IF LV_SEQC CO '0123456789 ' AND LV_SEQC IS NOT INITIAL
         AND STRLEN( LV_MY ) = 3 AND LV_MY CO '0123456789 '.
        LV_SEQ = LV_SEQC.
        LV_MM = LV_MY(2).
        LV_YY = LV_MY+2(1).
        CONCATENATE LV_HEAD LV_MY INTO LV_PREF SEPARATED BY SPACE.
        LV_REST = 20.

        " 1) Bulan yang sama: seq-1 turun sampai 001.
        LV_IDX = LV_SEQ - 1.
        WHILE LV_IDX >= 1 AND LV_REST > 0 AND LV_FOUND IS INITIAL.
          PERFORM JR_PREV_CHECK USING LV_PREF LV_IDX LV_REF LV_ATR
                                CHANGING LV_FOUND.
          LV_IDX = LV_IDX - 1.
          LV_REST = LV_REST - 1.
        ENDWHILE.

        " 2) Sisa jatah: 1 bulan sebelumnya, dari sequence terakhir.
        IF LV_FOUND IS INITIAL AND LV_REST > 0
           AND LV_MM >= 1 AND LV_MM <= 12.
          LV_MM = LV_MM - 1.
          IF LV_MM = 0.
            LV_MM = 12.
            LV_YY = LV_YY - 1.
            IF LV_YY < 0.
              LV_YY = 9.
            ENDIF.
          ENDIF.
          LV_N2 = LV_MM.
          LV_N1 = LV_YY.
          CONCATENATE LV_N2 LV_N1 INTO LV_PMY.
          CONCATENATE LV_HEAD LV_PMY INTO LV_PPREF
            SEPARATED BY SPACE.
          CONCATENATE LV_PPREF '___' INTO LV_PAT
            SEPARATED BY SPACE.

          REFRESH LT_AU.
          SELECT OBJEK ATWRT INTO TABLE LT_AU FROM AUSP
            WHERE ATINN = LV_ATR
              AND KLART = '023'
              AND MAFID = 'O'
              AND ATWRT LIKE LV_PAT.

          " Sequence terakhir: hanya batch dengan tahun terdekat.
          REFRESH LT_PV.
          LOOP AT LT_AU.
            CLEAR: LT_PV, LV_SEQC.
            SPLIT LT_AU-ATWRT AT SPACE INTO TABLE LT_PART.
            DELETE LT_PART WHERE P IS INITIAL.
            DESCRIBE TABLE LT_PART LINES LV_LINES.
            READ TABLE LT_PART INDEX LV_LINES.
            LV_SEQC = LT_PART-P.
            IF LV_SEQC CN '0123456789 ' OR LV_SEQC IS INITIAL.
              CONTINUE.
            ENDIF.
            LT_PV-SEQ = LV_SEQC.
            LV_CUOBJ = LT_AU-OBJEK.
            SELECT SINGLE ERSDA INTO LT_PV-ERSDA FROM MCH1
              WHERE CUOBJ_BM = LV_CUOBJ.
            IF SY-SUBRC <> 0.
              CONTINUE.
            ENDIF.
            LT_PV-DIFF = ABS( LT_PV-ERSDA - LV_REF ).
            " Beda dekade (selisih > 5 tahun) tidak valid.
            IF LV_REF IS NOT INITIAL AND LT_PV-DIFF > 1826.
              CONTINUE.
            ENDIF.
            APPEND LT_PV.
          ENDLOOP.

          IF LT_PV[] IS NOT INITIAL.
            SORT LT_PV BY DIFF ASCENDING.
            READ TABLE LT_PV INDEX 1.
            LV_YEAR = LT_PV-ERSDA(4).
            LV_LAST = 0.
            LOOP AT LT_PV.
              IF LT_PV-ERSDA(4) = LV_YEAR AND LT_PV-SEQ > LV_LAST.
                LV_LAST = LT_PV-SEQ.
              ENDIF.
            ENDLOOP.

            LV_IDX = LV_LAST.
            WHILE LV_IDX >= 1 AND LV_REST > 0
              AND LV_FOUND IS INITIAL.
              PERFORM JR_PREV_CHECK USING LV_PPREF LV_IDX LV_REF
                                          LV_ATR
                                    CHANGING LV_FOUND.
              LV_IDX = LV_IDX - 1.
              LV_REST = LV_REST - 1.
            ENDWHILE.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

  IF GV_JRCOL = 'X'.
    RETURN.
  ENDIF.

  CLEAR GT_JRPREV.
  GT_JRPREV-CHARG = P_BATCH.
  GT_JRPREV-LOT = LV_FOUND.
  APPEND GT_JRPREV.

  IF LV_FOUND IS NOT INITIAL.
    P_LOT = LV_FOUND.
  ENDIF.
ENDFORM.                    "GET_JR_PREV_LOT

*&---------------------------------------------------------------------*
*&      Form  JR_PREV_CHECK
*&---------------------------------------------------------------------*
* Satu kandidat roll <P_PREF> <P_IDX 3 digit>. Roll yang sama bisa
* punya >1 batch: tahun = batch ERSDA terdekat ke P_REF, lalu semua
* batch tahun itu dicek (terbaru dulu); ambil lot Z02/Z03 terbaru
* yang punya hasil.
* Batch dengan ERSDA > 5 tahun dari P_REF (beda dekade) dilewati.
*----------------------------------------------------------------------*
FORM JR_PREV_CHECK USING P_PREF P_IDX TYPE I P_REF TYPE MCH1-ERSDA
                         P_ATR TYPE AUSP-ATINN
                   CHANGING P_FOUND TYPE QALS-PRUEFLOS.
  DATA: LV_S(3) TYPE N,
        LV_ROLL TYPE AUSP-ATWRT,
        LV_CUOBJ TYPE MCH1-CUOBJ_BM,
        LV_DIFF TYPE I,
        LV_BEST TYPE I,
        LV_YEAR(4) TYPE C,
        LV_HAS TYPE C.
  DATA: BEGIN OF LT_OB OCCURS 0,
          OBJEK TYPE AUSP-OBJEK,
        END OF LT_OB.
  DATA: BEGIN OF LT_MC OCCURS 0,
          CHARG TYPE MCH1-CHARG,
          ERSDA TYPE MCH1-ERSDA,
        END OF LT_MC.
  DATA: BEGIN OF LT_ALL OCCURS 0,
          CHARG TYPE MCH1-CHARG,
          ERSDA TYPE MCH1-ERSDA,
          YEAR(4) TYPE C,
        END OF LT_ALL.
  DATA: BEGIN OF LT_QL OCCURS 0,
          PRUEFLOS TYPE QALS-PRUEFLOS,
        END OF LT_QL.

  CLEAR P_FOUND.
  IF P_IDX < 1 OR P_IDX > 999.
    RETURN.
  ENDIF.
  LV_S = P_IDX.
  CONCATENATE P_PREF LV_S INTO LV_ROLL SEPARATED BY SPACE.

  SELECT OBJEK INTO TABLE LT_OB FROM AUSP
    WHERE ATINN = P_ATR
      AND ATWRT = LV_ROLL
      AND KLART = '023'
      AND MAFID = 'O'.
  IF LT_OB[] IS INITIAL.
    RETURN.
  ENDIF.

  REFRESH LT_ALL.
  LV_BEST = -1.
  LOOP AT LT_OB.
    LV_CUOBJ = LT_OB-OBJEK.
    REFRESH LT_MC.
    SELECT CHARG ERSDA INTO TABLE LT_MC FROM MCH1
      WHERE CUOBJ_BM = LV_CUOBJ.
    LOOP AT LT_MC.
      LV_DIFF = ABS( LT_MC-ERSDA - P_REF ).
      " Beda dekade (selisih > 5 tahun) tidak valid.
      IF P_REF IS NOT INITIAL AND LV_DIFF > 1826.
        CONTINUE.
      ENDIF.
      LT_ALL-CHARG = LT_MC-CHARG.
      LT_ALL-ERSDA = LT_MC-ERSDA.
      LT_ALL-YEAR = LT_MC-ERSDA(4).
      APPEND LT_ALL.
      LV_DIFF = ABS( LT_MC-ERSDA - P_REF ).
      IF LV_BEST < 0 OR LV_DIFF < LV_BEST.
        LV_BEST = LV_DIFF.
        LV_YEAR = LT_MC-ERSDA(4).
      ENDIF.
    ENDLOOP.
  ENDLOOP.
  IF LT_ALL[] IS INITIAL.
    RETURN.
  ENDIF.

  SORT LT_ALL BY CHARG DESCENDING.
  LOOP AT LT_ALL WHERE YEAR = LV_YEAR.
    REFRESH LT_QL.
    SELECT PRUEFLOS INTO TABLE LT_QL FROM QALS
      WHERE CHARG = LT_ALL-CHARG
        AND ( ART = 'Z02' OR ART = 'Z03' ).
    SORT LT_QL BY PRUEFLOS DESCENDING.
    LOOP AT LT_QL.
      IF GV_JRCOL = 'X'.
        CLEAR GT_JRCAND.
        GT_JRCAND-CHARG = GV_JRCOL_CH.
        GT_JRCAND-LOT = LT_QL-PRUEFLOS.
        APPEND GT_JRCAND.
        CONTINUE.
      ENDIF.
      PERFORM JR_LOT_HAS_RESULT USING LT_QL-PRUEFLOS
                                CHANGING LV_HAS.
      IF LV_HAS = 'X'.
        P_FOUND = LT_QL-PRUEFLOS.
        EXIT.
      ENDIF.
    ENDLOOP.
    IF P_FOUND IS NOT INITIAL.
      EXIT.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "JR_PREV_CHECK

*&---------------------------------------------------------------------*
*&      Form  JR_LOT_HAS_RESULT
*&---------------------------------------------------------------------*
FORM JR_LOT_HAS_RESULT USING P_LOT TYPE QALS-PRUEFLOS
                       CHANGING P_HAS TYPE C.
  DATA: LV_CNT TYPE I.
  CLEAR P_HAS.
  IF P_LOT IS INITIAL.
    RETURN.
  ENDIF.
  SELECT COUNT( * ) INTO LV_CNT FROM QAMR
    WHERE PRUEFLOS = P_LOT AND ANZWERTG > 0.
  IF LV_CNT > 0.
    P_HAS = 'X'.
  ENDIF.
ENDFORM.                    "JR_LOT_HAS_RESULT

*&---------------------------------------------------------------------*
*&      Form  JR_PREV_COLLECT
*&---------------------------------------------------------------------*
* 22/12/2026: kumpulkan lot JR 20 sequence sebelum P_BATCH (terdekat
* duluan, aturan sequence/bulan = GET_JR_PREV_LOT) + hasil per MIC.
* Dibaca sekali per batch JR.
*----------------------------------------------------------------------*
FORM JR_PREV_COLLECT USING P_BATCH TYPE CHARG_D.
  DATA: LV_LOT TYPE QALS-PRUEFLOS.
  READ TABLE GT_JRCOLD WITH KEY CHARG = P_BATCH.
  CHECK SY-SUBRC <> 0.
  GT_JRCOLD-CHARG = P_BATCH.
  APPEND GT_JRCOLD.

  GV_JRCOL = 'X'.
  GV_JRCOL_CH = P_BATCH.
  CLEAR LV_LOT.
  PERFORM GET_JR_PREV_LOT USING P_BATCH CHANGING LV_LOT.
  CLEAR: GV_JRCOL, GV_JRCOL_CH.

  LOOP AT GT_JRCAND WHERE CHARG = P_BATCH.
    SELECT SINGLE MATNR INTO GT_JRCAND-MATNR FROM QALS
      WHERE PRUEFLOS = GT_JRCAND-LOT.
    MODIFY GT_JRCAND.
    READ TABLE GT_JRRES WITH KEY LOT = GT_JRCAND-LOT.
    IF SY-SUBRC <> 0.
      SELECT V~PRUEFLOS V~VERWMERKM R~MITTELWERT
        APPENDING TABLE GT_JRRES
        FROM QAMV AS V INNER JOIN QAMR AS R
          ON  R~PRUEFLOS = V~PRUEFLOS
          AND R~VORGLFNR = V~VORGLFNR
          AND R~MERKNR   = V~MERKNR
        WHERE V~PRUEFLOS = GT_JRCAND-LOT
          AND R~ANZWERTG > 0.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "JR_PREV_COLLECT

*&---------------------------------------------------------------------*
*&      Form  JR_PREV_MIC
*&---------------------------------------------------------------------*
* 22/12/2026 (QA): fallback JR per MIC. Dipakai bila MIC tidak ada di
* lot JR (P_LOT) atau hasilnya kosong. Cari di 20 sequence sebelumnya,
* berhenti di JR terdekat yang punya hasil untuk MIC ini. Tidak ada
* sampai 20 sequence: P_CNT = 0 (as-is).
* - Titik awal = batch JR asal roll DO (GT_TRACE_DATA), juga bila P_LOT
*   sendiri lot pengganti, supaya batas tetap 20 dari JR asal.
* - P_MODE: '' = MIC persis; 'T' (TTA) / 'N' (non-TTA) = MIC mapping,
*   boleh padanan MIC lot bila material lot = material P_LOT.
*----------------------------------------------------------------------*
FORM JR_PREV_MIC USING P_LOT TYPE QALS-PRUEFLOS
                       P_MIC
                       P_MODE
                 CHANGING P_REF  TYPE QALS-PRUEFLOS
                          P_QMIC TYPE QPMK-MKMNR
                          P_VAL  TYPE QAMR-MITTELWERT
                          P_CNT  TYPE I.
  DATA: LS_TRC TYPE TY_TRACE_DATA,
        LV_CH  TYPE CHARG_D,
        LV_MAT TYPE QALS-MATNR,
        LV_MIC TYPE QPMK-MKMNR,
        LV_QM  TYPE QPMK-MKMNR.
  DATA: LT_ORG TYPE STANDARD TABLE OF CHARG_D.

  CLEAR: P_REF, P_QMIC, P_VAL, P_CNT.
  CHECK P_LOT IS NOT INITIAL AND P_MIC IS NOT INITIAL.
  LV_MIC = P_MIC.
  SELECT SINGLE CHARG MATNR INTO (LV_CH, LV_MAT) FROM QALS
    WHERE PRUEFLOS = P_LOT.
  CHECK SY-SUBRC = 0.

  LOOP AT GT_TRACE_DATA INTO LS_TRC.
    IF LS_TRC-LOT_JR_CONV = P_LOT AND
       LS_TRC-L_JR_CONV_BATCH IS NOT INITIAL.
      APPEND LS_TRC-L_JR_CONV_BATCH TO LT_ORG.
    ENDIF.
    IF LS_TRC-LOT_JR_BASE = P_LOT AND
       LS_TRC-L_JR_BASE_BATCH IS NOT INITIAL.
      APPEND LS_TRC-L_JR_BASE_BATCH TO LT_ORG.
    ENDIF.
  ENDLOOP.
  IF LT_ORG IS INITIAL AND LV_CH IS NOT INITIAL.
    APPEND LV_CH TO LT_ORG.
  ENDIF.
  SORT LT_ORG.
  DELETE ADJACENT DUPLICATES FROM LT_ORG.

  LOOP AT LT_ORG INTO LV_CH.
    PERFORM JR_PREV_COLLECT USING LV_CH.
    LOOP AT GT_JRCAND WHERE CHARG = LV_CH AND LOT <> P_LOT.
      LV_QM = LV_MIC.
      READ TABLE GT_JRRES WITH KEY LOT = GT_JRCAND-LOT MIC = LV_QM.
      IF SY-SUBRC <> 0 AND P_MODE IS NOT INITIAL AND
         GT_JRCAND-MATNR = LV_MAT.
        IF P_MODE = 'T'.
          PERFORM TTA_MAP_MIC USING LV_MIC GV_TTA_JRMAT GT_JRCAND-LOT
                              CHANGING LV_QM.
        ELSE.
          PERFORM XMAT_MAP_MIC USING LV_MIC GT_JRCAND-LOT
                               CHANGING LV_QM.
        ENDIF.
        READ TABLE GT_JRRES WITH KEY LOT = GT_JRCAND-LOT MIC = LV_QM.
      ENDIF.
      IF SY-SUBRC = 0.
        P_REF  = GT_JRCAND-LOT.
        P_QMIC = LV_QM.
        P_VAL  = GT_JRRES-VAL.
        P_CNT  = 1.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDLOOP.
ENDFORM.                    "JR_PREV_MIC

*&---------------------------------------------------------------------*
*&      Form  GET_JR_SIBLING_LOT
*&---------------------------------------------------------------------*
FORM GET_JR_SIBLING_LOT USING P_BATCH TYPE CHARG_D
                        CHANGING P_LOT TYPE QALS-PRUEFLOS.
  DATA: LV_CUOBJ_BM TYPE MCH1-CUOBJ_BM,
        LV_OBJEK TYPE AUSP-OBJEK,
        LV_ROLL_STR TYPE AUSP-ATWRT.

  DATA: BEGIN OF LT_PARTS OCCURS 0,
          PART(50) TYPE C,
        END OF LT_PARTS.
  DATA: LV_PART(50) TYPE C,
        LV_PREFIX(50) TYPE C,
        LV_SEQ_STR(10) TYPE C,
        LV_SEQ_NUM TYPE I,
        LV_LINES TYPE I.

  DATA: LV_IDX TYPE I,
        LV_START TYPE I,
        LV_END TYPE I,
        LV_SEQ_NEW_STR TYPE C LENGTH 3,
        LV_BATCH_NEW TYPE CHARG_D,
        LV_ROLL_NEW TYPE AUSP-ATWRT.

  DATA: BEGIN OF LT_SIBLING_ROLLS OCCURS 0,
          ATWRT TYPE AUSP-ATWRT,
        END OF LT_SIBLING_ROLLS.

  DATA: BEGIN OF LT_CUOBJ OCCURS 0,
          OBJEK TYPE AUSP-OBJEK,
        END OF LT_CUOBJ.

  DATA: BEGIN OF LT_CUOBJ_BM OCCURS 0,
          CUOBJ_BM TYPE MCH1-CUOBJ_BM,
        END OF LT_CUOBJ_BM.

  DATA: BEGIN OF LT_BATCHES OCCURS 0,
          CHARG TYPE MCH1-CHARG,
        END OF LT_BATCHES.

  DATA: BEGIN OF LT_LOTS OCCURS 0,
          PRUEFLOS TYPE QALS-PRUEFLOS,
          CHARG TYPE QALS-CHARG,
        END OF LT_LOTS.

  CLEAR P_LOT.
  IF P_BATCH IS INITIAL.
    RETURN.
  ENDIF.



  " 2. Dapatkan CUOBJ_BM (Internal Object Number) dari tabel MCH1 untuk P_BATCH
  SELECT SINGLE CUOBJ_BM INTO LV_CUOBJ_BM
    FROM MCH1
    WHERE CHARG = P_BATCH.

  IF SY-SUBRC <> 0 OR LV_CUOBJ_BM IS INITIAL.
    RETURN.
  ENDIF.

  LV_OBJEK = LV_CUOBJ_BM.

  " 3. Dapatkan teks Nomor Roll dari AUSP
  SELECT SINGLE ATWRT INTO LV_ROLL_STR
    FROM AUSP
    WHERE OBJEK = LV_OBJEK
      AND ATINN = ATINN_ROLL
      AND KLART = '023'
      AND MAFID = 'O'.

  IF SY-SUBRC <> 0 OR LV_ROLL_STR IS INITIAL.
    RETURN.
  ENDIF.

  " 4. Ekstrak prefix dan sequence dari Nomor Roll (misal: "W CGA 108 001")
  SPLIT LV_ROLL_STR AT SPACE INTO TABLE LT_PARTS.
  DESCRIBE TABLE LT_PARTS LINES LV_LINES.

  IF LV_LINES >= 2.
    READ TABLE LT_PARTS INDEX LV_LINES.
    LV_SEQ_STR = LT_PARTS-PART.

    " Reconstruct prefix
    DATA: LV_IDX_PREFIX TYPE I.
    LV_IDX_PREFIX = 1.
    CLEAR LV_PREFIX.
    WHILE LV_IDX_PREFIX < LV_LINES.
      READ TABLE LT_PARTS INDEX LV_IDX_PREFIX.
      LV_PART = LT_PARTS-PART.
      IF LV_PREFIX IS INITIAL.
        LV_PREFIX = LV_PART.
      ELSE.
        CONCATENATE LV_PREFIX LV_PART INTO LV_PREFIX SEPARATED BY SPACE.
      ENDIF.
      LV_IDX_PREFIX = LV_IDX_PREFIX + 1.
    ENDWHILE.

    " Pastikan karakter terakhir (sequence) adalah angka
    IF LV_SEQ_STR CO '0123456789 '.
      LV_SEQ_NUM = LV_SEQ_STR.

* Update sibling search (info Aisyah, 06/08/26):
* - Kunci: Kode Film + Month-Year (di LV_PREFIX).
* - Line ikut otomatis (bagian token prefix).
* - Cari NAIK saja, terdekat duluan, maks +20.
* - Ketemu 1 lot valid -> langsung STOP.
*   (bukan average / ambil semua sibling).
      LV_START = LV_SEQ_NUM + 1.
      LV_END = LV_SEQ_NUM + 20.

      CLEAR P_LOT.
      LV_IDX = LV_START.

      WHILE LV_IDX <= LV_END
        AND P_LOT IS INITIAL.
        CLEAR: LV_SEQ_NEW_STR, LV_ROLL_NEW,
               LV_OBJEK, LV_CUOBJ_BM,
               LV_BATCH_NEW.
        REFRESH LT_LOTS.

        " Roll kandidat sequence terdekat
        UNPACK LV_IDX TO LV_SEQ_NEW_STR.
        CONCATENATE LV_PREFIX LV_SEQ_NEW_STR
          INTO LV_ROLL_NEW SEPARATED BY SPACE.

        " 5. Cek Nomor Roll kandidat di AUSP
        SELECT SINGLE OBJEK INTO LV_OBJEK
          FROM AUSP
          WHERE ATINN = ATINN_ROLL
            AND ATWRT = LV_ROLL_NEW
            AND KLART = '023'
            AND MAFID = 'O'.

        IF SY-SUBRC = 0
          AND LV_OBJEK IS NOT INITIAL.
          LV_CUOBJ_BM = LV_OBJEK.

          " 6. CHARG dari MCH1 kandidat ini
          SELECT SINGLE CHARG INTO LV_BATCH_NEW
            FROM MCH1
            WHERE CUOBJ_BM = LV_CUOBJ_BM.

          IF SY-SUBRC = 0
            AND LV_BATCH_NEW IS NOT INITIAL.

            " 7. Lot Inspeksi (QALS) kandidat ini
            SELECT PRUEFLOS CHARG
              INTO TABLE LT_LOTS
              FROM QALS
              WHERE CHARG = LV_BATCH_NEW
                AND ( ART = 'Z02'
                   OR ART = 'Z03' ).

            IF SY-SUBRC = 0.
              SORT LT_LOTS BY PRUEFLOS
                DESCENDING.
              READ TABLE LT_LOTS INDEX 1.
              IF SY-SUBRC = 0.
                P_LOT = LT_LOTS-PRUEFLOS.
                " Ketemu -> stop
              ENDIF.
            ENDIF.

          ENDIF.
        ENDIF.

        LV_IDX = LV_IDX + 1.
      ENDWHILE.

    ENDIF.
  ENDIF.
ENDFORM.                    "GET_JR_SIBLING_LOT

*&---------------------------------------------------------------------*
*&      Form  GET_VALID_ORDER_FROM_MSEG
*&---------------------------------------------------------------------*
* BKTXT dokumen GR (101) yang sedang di-trace. Di-set oleh GET_VALID_ORDER_FROM_MSEG,
* dibaca GET_VALID_COMPONENT_FROM_MSEG. BKTXT = identitas transaksi / nomor roll, dan
* merupakan penghubung yang benar antara posting 101 dan 261 dalam SATU production order.
*&---------------------------------------------------------------------*
*&      Form  GET_VALID_ORDER_FROM_MSEG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_CHARG    text
*      -->P_AUFNR    text
*----------------------------------------------------------------------*
FORM GET_VALID_ORDER_FROM_MSEG USING P_CHARG CHANGING P_AUFNR.
  DATA: LT_MSEG TYPE TABLE OF MSEG WITH HEADER LINE,
        LT_CANC TYPE TABLE OF MSEG WITH HEADER LINE.
  DATA: LV_COMBINE LIKE AFPO-AUFNR.
  CLEAR P_AUFNR.
  SELECT AUFNR MBLNR MJAHR ZEILE SMBLN SJAHR SMBLP BWART CHARG
    INTO CORRESPONDING FIELDS OF TABLE LT_MSEG
    FROM MSEG
    WHERE CHARG = P_CHARG AND BWART IN ('101', '102')
    %_HINTS ORACLE 'INDEX("MSEG" "MSEG~Z07")'.

  IF SY-SUBRC = 0.
    LT_CANC[] = LT_MSEG[].
    DELETE LT_CANC WHERE SMBLN IS INITIAL.
    LOOP AT LT_CANC.
      DELETE LT_MSEG WHERE MBLNR = LT_CANC-SMBLN AND MJAHR = LT_CANC-SJAHR AND ZEILE = LT_CANC-SMBLP.
    ENDLOOP.
    DELETE LT_MSEG WHERE SMBLN IS NOT INITIAL OR BWART = '102'.

    SORT LT_MSEG BY MBLNR DESCENDING ZEILE DESCENDING.
    READ TABLE LT_MSEG INDEX 1.
    IF SY-SUBRC = 0.
      P_AUFNR = LT_MSEG-AUFNR.

      " Fix A (user 18/07/2026): ambil BKTXT dokumen GR (101) ini, dipakai
      " GET_VALID_COMPONENT_FROM_MSEG untuk memilih komponen 261 pasangan roll ini.
      " Bukti: order 100000072887 punya 8 posting 261 / 4 batch berbeda, dibedakan
      " HANYA oleh BKTXT. Logic lama ambil MBLNR terbesar - salah roll tanpa gejala.
      SELECT SINGLE BKTXT INTO GV_TRACE_BKTXT
        FROM MKPF
        WHERE MBLNR = LT_MSEG-MBLNR
          AND MJAHR = LT_MSEG-MJAHR.

      " Fix B (user 18/07/2026): resolve COLLECTIVE ORDER. AUFNR dari MSEG 101 bisa
      " order referensi (mis. A29000002540) yang TIDAK punya komponen 261 sama sekali;
      " order asli dicari via AFPO-MILL_OC_AUFNR_U. Tanpa ini tracing MATI di hop
      " pertama sehingga MIC level Base Film (mis. PALZTH00) selalu kosong.
      CLEAR LV_COMBINE.
      SELECT SINGLE AUFNR INTO LV_COMBINE
        FROM AFPO
        WHERE MILL_OC_AUFNR_U = P_AUFNR.
      IF SY-SUBRC = 0 AND LV_COMBINE IS NOT INITIAL.
        P_AUFNR = LV_COMBINE.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.                    "GET_VALID_ORDER_FROM_MSEG

*&---------------------------------------------------------------------*
*&      Form  GET_VALID_COMPONENT_FROM_MSEG
*&---------------------------------------------------------------------*
FORM GET_VALID_COMPONENT_FROM_MSEG USING P_AUFNR CHANGING P_CHARG.
  DATA: BEGIN OF LT_MKPF OCCURS 0,
          MBLNR LIKE MKPF-MBLNR,
          MJAHR LIKE MKPF-MJAHR,
          BKTXT LIKE MKPF-BKTXT,
        END OF LT_MKPF.
  DATA: LT_MSEG TYPE TABLE OF MSEG WITH HEADER LINE,
        LT_CANC TYPE TABLE OF MSEG WITH HEADER LINE.
  CLEAR P_CHARG.
  SELECT AUFNR MBLNR MJAHR ZEILE SMBLN SJAHR SMBLP BWART CHARG MATNR
    INTO CORRESPONDING FIELDS OF TABLE LT_MSEG
    FROM MSEG
    WHERE AUFNR = P_AUFNR AND BWART IN ('261', '262', '901', '902') AND CHARG <> ''.

  IF SY-SUBRC = 0.
    LT_CANC[] = LT_MSEG[].
    DELETE LT_CANC WHERE SMBLN IS INITIAL.
    LOOP AT LT_CANC.
      DELETE LT_MSEG WHERE MBLNR = LT_CANC-SMBLN AND MJAHR = LT_CANC-SJAHR AND ZEILE = LT_CANC-SMBLP.
    ENDLOOP.
    DELETE LT_MSEG WHERE SMBLN IS NOT INITIAL OR BWART = '262' OR BWART = '902'.

    " Fix BKTXT (user 18/07/2026): buang komponen yang BUKAN milik transaksi/roll yang
    " sama dengan dokumen 101-nya. Satu order bisa punya banyak roll, dan BKTXT adalah
    " satu-satunya pembeda. Kalau BKTXT 101 kosong (data lama), filter dilewati.
    IF GV_TRACE_BKTXT IS NOT INITIAL AND LT_MSEG[] IS NOT INITIAL.
      CLEAR LT_MKPF. REFRESH LT_MKPF.
      SELECT MBLNR MJAHR BKTXT INTO TABLE LT_MKPF
        FROM MKPF
        FOR ALL ENTRIES IN LT_MSEG
        WHERE MBLNR = LT_MSEG-MBLNR
          AND MJAHR = LT_MSEG-MJAHR.
      SORT LT_MKPF BY MBLNR MJAHR.
      LOOP AT LT_MSEG.
        CLEAR LT_MKPF.
        READ TABLE LT_MKPF WITH KEY MBLNR = LT_MSEG-MBLNR
                                    MJAHR = LT_MSEG-MJAHR BINARY SEARCH.
        IF SY-SUBRC <> 0 OR LT_MKPF-BKTXT <> GV_TRACE_BKTXT.
          DELETE LT_MSEG.
        ENDIF.
      ENDLOOP.
    ENDIF.

    SORT LT_MSEG BY MBLNR DESCENDING ZEILE DESCENDING.
    LOOP AT LT_MSEG.
      " Pastikan yang diambil adalah material Base Film (SR/JR), bukan komponen pelengkap
      IF LT_MSEG-MATNR(2) = 'SR' OR LT_MSEG-MATNR(2) = 'JR'.
        P_CHARG = LT_MSEG-CHARG.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDIF.
ENDFORM.                    "GET_VALID_COMPONENT_FROM_MSEG


*&--------------------------------------------------------------------*
*&      Form  MICFMT
*&--------------------------------------------------------------------*
* Fix (user 18/07/2026): sebelumnya semua WRITE meng-hardcode DECIMALS 3,
* sehingga value tidak mengikuti master MIC (mis. SEWESTMZ STELLEN=0
* seharusnya tampil 55, bukan 54.842). Form ini mengambil STELLEN + unit
* dari QPMK per MIC dan per plant, hasilnya di-cache di GT_MICFMT.
*&--------------------------------------------------------------------*
*&      Form  GET_JR_AVG
*&--------------------------------------------------------------------*
* Enhancement (user 18/07/2026): untuk MIC ber-mapping JR (Converting /
* Base Film), nilai = RATA-RATA across semua sibling roll JR dalam 1
* mother roll (mis. E EWE 076 001..004), bukan hanya 1 roll yang di-slit
* ke SR-nya. Sebab QC merekam inspeksi JR sekali per order/jumbo di satu
* roll perwakilan; roll lain lot-nya kosong. Hanya lot dengan ANZWERTG>0
* yang ikut rata-rata (skip kosong). P_ISJR='X' bila INSLOT adalah lot JR
* (QALS ART Z02/Z03); bila bukan, caller pakai logika lama (SR tak berubah).
FORM GET_JR_AVG USING P_VBELN P_INSLOT P_MIC
         CHANGING P_ISJR
                  P_VAL TYPE QAMR-MITTELWERT
                  P_CNT TYPE I.
  DATA: L_ART TYPE QALS-ART.
  DATA: L_ICHARG TYPE QALS-CHARG.
  DATA: L_AUFNR TYPE MSEG-AUFNR.
  DATA: L_MK TYPE QAMV-MERKNR.
  DATA: L_MW TYPE QAMR-MITTELWERT, L_AZ TYPE QAMR-ANZWERTG.
  DATA: L_SUM TYPE QAMR-MITTELWERT.
  DATA: BEGIN OF LT_BCH OCCURS 0,
          CHARG TYPE MSEG-CHARG,
        END OF LT_BCH.
  DATA: BEGIN OF LT_JLOT OCCURS 0,
          LOT TYPE QALS-PRUEFLOS,
        END OF LT_JLOT.

  CLEAR: P_ISJR, P_VAL, P_CNT, L_SUM.
  SORT GT_JRAVG BY INSLOT MIC.
  READ TABLE GT_JRAVG INTO GS_JRAVG
       WITH KEY INSLOT = P_INSLOT MIC = P_MIC BINARY SEARCH.
  IF SY-SUBRC = 0.
    P_ISJR = GS_JRAVG-ISJR.
    P_VAL = GS_JRAVG-VAL.
    P_CNT = GS_JRAVG-CNT.
    RETURN.
  ENDIF.

  IF P_INSLOT IS NOT INITIAL.
    CLEAR: L_ART, L_ICHARG.
    SELECT SINGLE ART CHARG INTO (L_ART, L_ICHARG) FROM QALS
      WHERE PRUEFLOS = P_INSLOT.
    IF SY-SUBRC = 0 AND ( L_ART = 'Z02' OR L_ART = 'Z03' ).
      P_ISJR = 'X'.

      " 1) Langsung: nilai lot INSLOT sendiri (yg sudah
      "    ditentukan report per mapping base/converting).
      CLEAR L_MK.
      SELECT SINGLE MERKNR INTO L_MK FROM QAMV
        WHERE PRUEFLOS = P_INSLOT AND VERWMERKM = P_MIC.
      IF L_MK IS NOT INITIAL.
        CLEAR: L_MW, L_AZ.
        SELECT SINGLE MITTELWERT ANZWERTG
          INTO (L_MW, L_AZ) FROM QAMR
          WHERE PRUEFLOS = P_INSLOT AND MERKNR = L_MK.
        IF L_AZ > 0.
          P_VAL = L_MW.
          P_CNT = 1.
        ENDIF.
      ENDIF.

      " 2) MIC ini tanpa hasil di lot JR sendiri (22/12/26, QA): nilai
      "    dari JR terdekat yang punya hasil MIC ini, maks. 20
      "    sequence sebelumnya (JR_PREV_MIC). Lot tampil, kunci
      "    rata-rata dan ZLOG_COA tetap lot sendiri.
      IF P_CNT = 0.
        DATA: LV_PLOT TYPE QALS-PRUEFLOS,
              LV_PQM  TYPE QPMK-MKMNR.
        PERFORM JR_PREV_MIC USING P_INSLOT P_MIC SPACE
                            CHANGING LV_PLOT LV_PQM P_VAL P_CNT.
      ENDIF.
    ENDIF.
  ENDIF.

  CLEAR GS_JRAVG.
  GS_JRAVG-INSLOT = P_INSLOT.
  GS_JRAVG-MIC = P_MIC.
  GS_JRAVG-ISJR = P_ISJR.
  GS_JRAVG-VAL = P_VAL.
  GS_JRAVG-CNT = P_CNT.
  GS_JRAVG-REFLOT = LV_PLOT.
  APPEND GS_JRAVG TO GT_JRAVG.
ENDFORM.                    "GET_JR_AVG
*&--- Form SPLIT_ROLL ---
FORM SPLIT_ROLL USING P_BATCH P_ATR
             CHANGING P_PREF P_SEQ.
  DATA: L_CU TYPE MCH1-CUOBJ_BM.
  DATA: L_OB TYPE AUSP-OBJEK.
  DATA: L_RS TYPE AUSP-ATWRT.
  DATA: L_SEQ(10), L_PART(50), L_PREF(50).
  DATA: L_LN TYPE I, L_IX TYPE I.
  DATA: BEGIN OF L_LP OCCURS 0,
          PART(50),
        END OF L_LP.
  CLEAR: P_PREF, P_SEQ.
  IF P_ATR IS INITIAL. RETURN. ENDIF.
  CLEAR L_CU.
  SELECT SINGLE CUOBJ_BM INTO L_CU FROM MCH1
    WHERE CHARG = P_BATCH.
  IF L_CU IS INITIAL. RETURN. ENDIF.
  L_OB = L_CU. CLEAR L_RS.
  SELECT SINGLE ATWRT INTO L_RS FROM AUSP
    WHERE OBJEK = L_OB AND ATINN = P_ATR
      AND KLART = '023' AND MAFID = 'O'.
  IF L_RS IS INITIAL. RETURN. ENDIF.
  REFRESH L_LP.
  SPLIT L_RS AT SPACE INTO TABLE L_LP.
  DESCRIBE TABLE L_LP LINES L_LN.
  IF L_LN < 2. RETURN. ENDIF.
  READ TABLE L_LP INDEX L_LN.
  L_SEQ = L_LP-PART.
  CLEAR L_PREF. L_IX = 1.
  WHILE L_IX < L_LN.
    READ TABLE L_LP INDEX L_IX.
    L_PART = L_LP-PART.
    IF L_PREF IS INITIAL.
      L_PREF = L_PART.
    ELSE.
      CONCATENATE L_PREF L_PART INTO L_PREF
        SEPARATED BY SPACE.
    ENDIF.
    L_IX = L_IX + 1.
  ENDWHILE.
  P_PREF = L_PREF.
  IF L_SEQ CO '0123456789 '.
    P_SEQ = L_SEQ.
  ENDIF.
ENDFORM.                    "SPLIT_ROLL

*&---------------------------------------------------------------------*
*&      Form  GET_BAR_AVG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_VBELN    text
*      -->P_MIC      text
*      -->P_VAL      text
*      -->P_CNT      text
*----------------------------------------------------------------------*
FORM GET_BAR_AVG USING P_VBELN P_MIC
         CHANGING P_VAL TYPE QAMR-MITTELWERT
                  P_CNT TYPE I.
  DATA: L_NEWEST TYPE CHARG_D, L_LOT TYPE QALS-PRUEFLOS.
  DATA: L_MK TYPE QAMV-MERKNR, L_ALT TYPE QAMV-VERWMERKM.
  DATA: L_MW TYPE QASE-MESSWERT, L_SUM TYPE QAMR-MITTELWERT.
  DATA: BEGIN OF LT_CH OCCURS 0,
          CHARG TYPE LIPS-CHARG,
        END OF LT_CH.
  DATA: BEGIN OF LT_LOT OCCURS 0,
          LOT TYPE QALS-PRUEFLOS,
        END OF LT_LOT.

  CLEAR: P_VAL, P_CNT, L_SUM.
  SORT GT_BARAVG BY VBELN MIC.
  READ TABLE GT_BARAVG INTO GS_BARAVG
       WITH KEY VBELN = P_VBELN MIC = P_MIC BINARY SEARCH.
  IF SY-SUBRC = 0.
    P_VAL = GS_BARAVG-VAL.
    P_CNT = GS_BARAVG-CNT.
    RETURN.
  ENDIF.

  REFRESH LT_CH.
  LOOP AT IT_LOT WHERE VBELN = P_VBELN.
    IF IT_LOT-CHARG IS NOT INITIAL.
      LT_CH-CHARG = IT_LOT-CHARG.
      COLLECT LT_CH.
    ENDIF.
  ENDLOOP.

  REFRESH LT_LOT.
  LOOP AT LT_CH.
    CLEAR L_NEWEST.
    PERFORM GET_NEWEST_BATCH USING LT_CH-CHARG
                             CHANGING L_NEWEST.
    IF L_NEWEST IS INITIAL.
      L_NEWEST = LT_CH-CHARG.
    ENDIF.
    CLEAR L_LOT.
    SELECT SINGLE PRUEFLOS INTO L_LOT FROM QALS
      WHERE CHARG = L_NEWEST AND ART = 'Z04'.
    IF SY-SUBRC = 0 AND L_LOT IS NOT INITIAL.
      LT_LOT-LOT = L_LOT.
      COLLECT LT_LOT.
    ENDIF.
  ENDLOOP.

  LOOP AT LT_LOT.
    CLEAR L_MK.
    SELECT SINGLE MERKNR INTO L_MK FROM QAMV
      WHERE PRUEFLOS = LT_LOT-LOT AND VERWMERKM = P_MIC.
    IF SY-SUBRC <> 0 OR L_MK IS INITIAL.
      L_ALT = P_MIC.
      IF P_MIC CS 'MVTR'.
        REPLACE FIRST OCCURRENCE OF 'MVTR' IN L_ALT
                WITH 'WVTR'.
      ELSEIF P_MIC CS 'WVTR'.
        REPLACE FIRST OCCURRENCE OF 'WVTR' IN L_ALT
                WITH 'MVTR'.
      ELSEIF P_MIC CS 'O2TR'.
        REPLACE FIRST OCCURRENCE OF 'O2TR' IN L_ALT
                WITH 'OTR'.
      ELSEIF P_MIC CS 'OTR'.
        REPLACE FIRST OCCURRENCE OF 'OTR' IN L_ALT
                WITH 'O2TR'.
      ENDIF.
      IF L_ALT <> P_MIC.
        SELECT SINGLE MERKNR INTO L_MK FROM QAMV
          WHERE PRUEFLOS = LT_LOT-LOT AND VERWMERKM = L_ALT.
      ENDIF.
    ENDIF.
    IF L_MK IS NOT INITIAL.
      CLEAR L_MW.
      SELECT MESSWERT INTO L_MW FROM QASE
        UP TO 1 ROWS
        WHERE PRUEFLOS = LT_LOT-LOT AND MERKNR = L_MK
          AND ATTRIBUT = ''
        ORDER BY DETAILERG DESCENDING.
      ENDSELECT.
      IF SY-SUBRC = 0.
        L_SUM = L_SUM + L_MW.
        P_CNT = P_CNT + 1.
        CLEAR GS_BARLOT.
        GS_BARLOT-VBELN = P_VBELN.
        GS_BARLOT-MIC   = P_MIC.
        GS_BARLOT-LOT   = LT_LOT-LOT.
        GS_BARLOT-VAL   = L_MW.
        APPEND GS_BARLOT TO GT_BARLOT.
      ENDIF.
    ENDIF.
  ENDLOOP.

  IF P_CNT > 0.
    P_VAL = L_SUM / P_CNT.
  ENDIF.

  CLEAR GS_BARAVG.
  GS_BARAVG-VBELN = P_VBELN.
  GS_BARAVG-MIC = P_MIC.
  GS_BARAVG-VAL = P_VAL.
  GS_BARAVG-CNT = P_CNT.
  APPEND GS_BARAVG TO GT_BARAVG.
ENDFORM.                    "GET_BAR_AVG

*&---------------------------------------------------------------------*
*&      Form  MICFMT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_MIC      text
*      -->P_WRK      text
*      -->P_DEC      text
*      -->P_UOM      text
*----------------------------------------------------------------------*
FORM MICFMT USING P_MIC P_WRK
         CHANGING P_DEC TYPE I
                  P_UOM.
  DATA: LS_QPMK  TYPE QPMK,
        LV_QMFND TYPE C LENGTH 1.
  CLEAR: P_DEC, P_UOM.
  IF P_MIC IS INITIAL.
    RETURN.
  ENDIF.
  READ TABLE GT_MICFMT INTO GS_MICFMT
    WITH KEY MKMNR = P_MIC WERKS = P_WRK.
  IF SY-SUBRC <> 0.
    CLEAR GS_MICFMT.
    GS_MICFMT-MKMNR = P_MIC.
    GS_MICFMT-WERKS = P_WRK.
    PERFORM GET_QPMK_LATEST USING P_MIC P_WRK
                            CHANGING LS_QPMK LV_QMFND.
    IF LV_QMFND = 'X'.
      GS_MICFMT-STELLEN = LS_QPMK-STELLEN.
      GS_MICFMT-UOM     = LS_QPMK-MASSEINHSW.
    ENDIF.
    APPEND GS_MICFMT TO GT_MICFMT.
  ENDIF.
  P_DEC = GS_MICFMT-STELLEN.
  P_UOM = GS_MICFMT-UOM.
ENDFORM.                    "MICFMT


*&---------------------------------------------------------------------*
*&      Form  PREPARE_DYNAMIC_ROLL_COLUMNS
*&---------------------------------------------------------------------*
FORM PREPARE_DYNAMIC_ROLL_COLUMNS USING IV_VBELN TYPE LIPS-VBELN.
  DATA: LT_CFG TYPE TABLE OF ZMAP_COA_GRP_COL WITH HEADER LINE,
        LS_ROLL_LINE TYPE TY_COA_DYN_ROLL,
        LV_CNT TYPE I,
        LV_SEQ_NUM TYPE NUMC2,
        LV_SLOT TYPE I,
        LV_FNAME TYPE STRING,
        LV_RAW_VAL TYPE CHAR50,
        LV_VBELN_PAD TYPE LIKP-VBELN.
  FIELD-SYMBOLS: <F_HDR> TYPE ANY, <F_COL> TYPE ANY, <F_DATA> TYPE ANY.

  REFRESH: GT_DYN_ROLL.
  CLEAR: GS_DYN_HDR, GV_BATCH_COL_COUNT.

  " 1. Cari Customer KUNNR dari Delivery (LIKP)
  CLEAR LV_VBELN_PAD.
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = IV_VBELN
    IMPORTING
      OUTPUT = LV_VBELN_PAD.

  " 2. Kolom Batch List: customer -> group (ZMAP_COA_GRP_CST) -> kolom
  PERFORM GET_BATCH_COL_CFG USING LV_VBELN_PAD CHANGING LT_CFG[].

  " Jumlah kolom mapping dipakai SmartForm Batch List hingga 14 kolom.
  DESCRIBE TABLE LT_CFG LINES LV_CNT.
  IF LV_CNT > 14.
    MESSAGE 'Kolom Batch List lebih dari 14. Silakan hubungi Tim QA.' TYPE 'E'.
  ENDIF.
  GV_BATCH_COL_COUNT = LV_CNT.

  " 3. Bangun Header Dinamis GS_DYN_HDR
  CLEAR GS_DYN_HDR.
  LOOP AT LT_CFG.
    LV_SLOT = SY-TABIX.
    LV_SEQ_NUM = LV_SLOT.
    CONCATENATE 'GS_DYN_HDR-HDR' LV_SEQ_NUM INTO LV_FNAME.
    ASSIGN (LV_FNAME) TO <F_HDR>.
    IF <F_HDR> IS ASSIGNED.
      <F_HDR> = LT_CFG-FIELD_LABEL.
    ENDIF.
  ENDLOOP.

  " 4. Siapkan Batch Data
  DATA: LT_BATCHES LIKE TABLE OF IT_DATA WITH HEADER LINE.
  IF IT_LOT[] IS NOT INITIAL.
    LT_BATCHES[] = IT_LOT[].
  ELSE.
    LT_BATCHES[] = IT_DATA[].
  ENDIF.
  SORT LT_BATCHES BY CHARG.
  DELETE ADJACENT DUPLICATES FROM LT_BATCHES COMPARING CHARG.

  " 5. Bangun Baris Data GT_DYN_ROLL per Batch/Roll
  PERFORM PREPARE_HU_CACHE USING IV_VBELN.
  PERFORM PREPARE_CHAR_CACHE TABLES LT_BATCHES.
  PERFORM PREPARE_DATE_CACHE TABLES LT_BATCHES.
  REFRESH GT_DYN_ROLL.
  DATA: LV_BATCH_TABIX TYPE I.
  LOOP AT LT_BATCHES.
    LV_BATCH_TABIX = SY-TABIX.
    CLEAR: LS_ROLL_LINE.
    LOOP AT LT_CFG.
      LV_SLOT = SY-TABIX.
      LV_SEQ_NUM = LV_SLOT.
      CLEAR: LV_RAW_VAL.

      PERFORM GET_COA_COL_VALUE USING LT_CFG-FIELD_NAME
                                      LT_BATCHES
                                      LV_BATCH_TABIX
                             CHANGING LV_RAW_VAL.

      CONCATENATE 'LS_ROLL_LINE-COL' LV_SEQ_NUM INTO LV_FNAME.
      ASSIGN (LV_FNAME) TO <F_DATA>.
      IF <F_DATA> IS ASSIGNED.
        <F_DATA> = LV_RAW_VAL.
      ENDIF.
    ENDLOOP.
    APPEND LS_ROLL_LINE TO GT_DYN_ROLL.
  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  GET_COA_COL_VALUE
*&---------------------------------------------------------------------*
FORM GET_COA_COL_VALUE USING P_FIELD_NAME TYPE ANY
                             P_BATCH      STRUCTURE IT_DATA
                             P_ROW_NO     TYPE I
                    CHANGING P_RAW_VAL    TYPE ANY.
  DATA: LV_FLD        TYPE STRING,
        LV_SO_NUM     TYPE LIPS-VGBEL,
        LV_SO_POS     TYPE LIPS-VGPOS,
        LV_BSTNK_V    TYPE VBAK-BSTNK,
        LV_HPAL       TYPE C LENGTH 20,
        LV_HROL       TYPE C LENGTH 10,
        LV_HWGT       TYPE C LENGTH 20,
        LV_THICK_TXT  TYPE CHAR20,
        LV_THICK_STR  TYPE STRING,
        LV_TYPE_NAME  TYPE STRING,
        LV_ROLL_STR   TYPE STRING,
        LV_NTGEW_V    TYPE LIPS-NTGEW,
        LV_TH_P       TYPE P DECIMALS 1,
        LV_CORE_P     TYPE P DECIMALS 0,
        LV_JNT_CNT    TYPE I,
        LV_SPL_SUM    TYPE P DECIMALS 0,
        LV_KDMAT      TYPE VBAP-KDMAT,
        LV_KUNNR_V    TYPE LIKP-KUNAG.

  LV_FLD = P_FIELD_NAME.
  TRANSLATE LV_FLD TO UPPER CASE.
  CONDENSE LV_FLD.
  CLEAR P_RAW_VAL.

  CASE LV_FLD.
    WHEN 'DO_NUMBER'.
      P_RAW_VAL = P_BATCH-VBELN.

    WHEN 'PO_NUMBER'.
      CLEAR: LV_SO_NUM, LV_SO_POS, LV_BSTNK_V.
      SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
        WHERE VBELN = P_BATCH-VBELN AND CHARG = P_BATCH-CHARG.
      IF LV_SO_NUM IS INITIAL AND P_BATCH-UECHA IS NOT INITIAL.
        SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
          WHERE VBELN = P_BATCH-VBELN AND POSNR = P_BATCH-UECHA.
      ENDIF.
      IF LV_SO_NUM IS INITIAL.
        SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
          WHERE VBELN = P_BATCH-VBELN.
      ENDIF.
      IF LV_SO_NUM IS INITIAL.
        SELECT SINGLE VBELN POSNR INTO (LV_SO_NUM, LV_SO_POS) FROM MSKA
          WHERE MATNR = P_BATCH-MATNR AND CHARG = P_BATCH-CHARG.
      ENDIF.
      IF LV_SO_NUM IS INITIAL.
        SELECT SINGLE VBELV INTO LV_SO_NUM FROM VBFA
          WHERE VBELN = P_BATCH-VBELN AND VBTYP_V = 'C'.
      ENDIF.

      IF LV_SO_NUM IS NOT INITIAL.
        SELECT SINGLE BSTNK INTO LV_BSTNK_V FROM VBAK WHERE VBELN = LV_SO_NUM.
        IF LV_BSTNK_V IS INITIAL.
          IF LV_SO_POS IS NOT INITIAL.
            SELECT SINGLE BSTKD INTO LV_BSTNK_V FROM VBKD
              WHERE VBELN = LV_SO_NUM AND POSNR = LV_SO_POS.
          ENDIF.
          IF LV_BSTNK_V IS INITIAL.
            SELECT SINGLE BSTKD INTO LV_BSTNK_V FROM VBKD
              WHERE VBELN = LV_SO_NUM AND POSNR = '000000'.
          ENDIF.
        ENDIF.
      ENDIF.
      P_RAW_VAL = LV_BSTNK_V.

    WHEN 'NO_PALET'.
      CLEAR P_RAW_VAL.

    WHEN 'HU_NUMBER'.
      CLEAR LV_HPAL.
      PERFORM GET_HU_BOX_INFO USING P_BATCH-VBELN P_BATCH-CHARG
                           CHANGING LV_HPAL.
      P_RAW_VAL = LV_HPAL.

    WHEN 'TYPE'.
      CLEAR: LV_THICK_TXT, LV_THICK_STR, LV_TYPE_NAME.
      " 1. Jika ada ALIAS, utamakan ambil nilai ZZALIAS
      IF GV_ATINN_ALIAS IS NOT INITIAL.
        READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
          WITH KEY CHARG = P_BATCH-CHARG ATINN = GV_ATINN_ALIAS
          BINARY SEARCH.
        IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATWRT IS NOT INITIAL.
          P_RAW_VAL = GS_CHAR_CACHE-ATWRT.
        ENDIF.
      ENDIF.

      " 2. Jika tidak ada ALIAS, ambil Type Film sendiri (as is): ZZTYPE + Thickness
      IF P_RAW_VAL IS INITIAL.
        IF GV_ATINN_TYPE IS NOT INITIAL.
          READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
            WITH KEY CHARG = P_BATCH-CHARG ATINN = GV_ATINN_TYPE
            BINARY SEARCH.
          IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATWRT IS NOT INITIAL.
            LV_TYPE_NAME = GS_CHAR_CACHE-ATWRT.
          ENDIF.
        ENDIF.
        IF LV_TYPE_NAME IS INITIAL.
          LV_TYPE_NAME = P_BATCH-ZZTYPE.
        ENDIF.

        IF GV_ATINN_THICK IS NOT INITIAL.
          READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
            WITH KEY CHARG = P_BATCH-CHARG ATINN = GV_ATINN_THICK
            BINARY SEARCH.
          IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATFLV > 0.
            LV_TH_P = GS_CHAR_CACHE-ATFLV.
            WRITE LV_TH_P TO LV_THICK_TXT NO-GROUPING.
            CONDENSE LV_THICK_TXT.
            LV_THICK_STR = LV_THICK_TXT.
            REPLACE REGEX '[.,]0$' IN LV_THICK_STR WITH ''.
            LV_THICK_TXT = LV_THICK_STR.
          ENDIF.
        ENDIF.

        IF LV_THICK_TXT IS NOT INITIAL AND LV_TYPE_NAME IS NOT INITIAL.
          CONCATENATE LV_TYPE_NAME LV_THICK_TXT INTO P_RAW_VAL
            SEPARATED BY '-'.
        ELSEIF LV_TYPE_NAME IS NOT INITIAL.
          P_RAW_VAL = LV_TYPE_NAME.
        ELSEIF LV_THICK_TXT IS NOT INITIAL.
          P_RAW_VAL = LV_THICK_TXT.
        ENDIF.
      ENDIF.

    WHEN 'ROLL_NUMBER'.
      CLEAR LV_ROLL_STR.
      IF P_BATCH-NOMSR IS NOT INITIAL.
        LV_ROLL_STR = P_BATCH-NOMSR.
      ELSE.
        LV_ROLL_STR = P_BATCH-CHARG.
      ENDIF.
      CONDENSE LV_ROLL_STR.
      P_RAW_VAL = LV_ROLL_STR.

    WHEN 'BATCH_NUMBER'.
      P_RAW_VAL = P_BATCH-CHARG.

    WHEN 'WIDTH'.
      IF P_BATCH-ZZWIDTH IS NOT INITIAL.
        WRITE P_BATCH-ZZWIDTH TO P_RAW_VAL NO-GROUPING DECIMALS 0.
      ELSE.
        P_RAW_VAL = WIDTH.
      ENDIF.
      CONDENSE P_RAW_VAL.

    WHEN 'LENGTH'.
      IF P_BATCH-ZZLENGTH IS NOT INITIAL.
        WRITE P_BATCH-ZZLENGTH TO P_RAW_VAL NO-GROUPING DECIMALS 0.
      ELSE.
        P_RAW_VAL = CLENG.
      ENDIF.
      CONDENSE P_RAW_VAL.

    WHEN 'CORE'.
      IF GV_ATINN_CORE IS NOT INITIAL.
        READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
          WITH KEY CHARG = P_BATCH-CHARG ATINN = GV_ATINN_CORE BINARY SEARCH.
        IF SY-SUBRC = 0.
          IF GS_CHAR_CACHE-ATWRT IS NOT INITIAL.
            P_RAW_VAL = GS_CHAR_CACHE-ATWRT.
          ELSEIF GS_CHAR_CACHE-ATFLV > 0.
            LV_CORE_P = GS_CHAR_CACHE-ATFLV.
            WRITE LV_CORE_P TO P_RAW_VAL NO-GROUPING.
            CONDENSE P_RAW_VAL.
          ENDIF.
        ENDIF.
      ENDIF.

    WHEN 'WEIGHT_PER_ROL'.
      CLEAR LV_NTGEW_V.
      SELECT SINGLE NTGEW INTO LV_NTGEW_V FROM LIPS
        WHERE VBELN = P_BATCH-VBELN AND CHARG = P_BATCH-CHARG.
      IF SY-SUBRC = 0 AND LV_NTGEW_V > 0.
        WRITE LV_NTGEW_V TO P_RAW_VAL DECIMALS 2.
        CONDENSE P_RAW_VAL.
      ELSE.
        P_RAW_VAL = QUANT.
      ENDIF.

    WHEN 'JOINT' OR 'NUMBER_OF_JOINT'.
      LV_JNT_CNT = 0.
      IF GV_ATINN_SPLICE1 IS NOT INITIAL.
        READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
          WITH KEY CHARG = P_BATCH-CHARG
                   ATINN = GV_ATINN_SPLICE1 BINARY SEARCH.
        IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATFLV > 0.
          ADD 1 TO LV_JNT_CNT.
        ENDIF.
      ENDIF.
      IF GV_ATINN_SPLICE2 IS NOT INITIAL.
        READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
          WITH KEY CHARG = P_BATCH-CHARG
                   ATINN = GV_ATINN_SPLICE2 BINARY SEARCH.
        IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATFLV > 0.
          ADD 1 TO LV_JNT_CNT.
        ENDIF.
      ENDIF.
      IF GV_ATINN_SPLICE3 IS NOT INITIAL.
        READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
          WITH KEY CHARG = P_BATCH-CHARG
                   ATINN = GV_ATINN_SPLICE3 BINARY SEARCH.
        IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATFLV > 0.
          ADD 1 TO LV_JNT_CNT.
        ENDIF.
      ENDIF.
      IF LV_FLD = 'NUMBER_OF_JOINT'.
        " Jumlah joint (splice 1-3 yang terisi), mis. 0 / 1 / 2 / 3
        WRITE LV_JNT_CNT TO P_RAW_VAL LEFT-JUSTIFIED.
        CONDENSE P_RAW_VAL.
      ELSEIF LV_JNT_CNT > 0.
        P_RAW_VAL = 'JN'.
      ELSE.
        P_RAW_VAL = '-'.
      ENDIF.

    WHEN 'LENGTH_OF_SPLICE'.
      LV_SPL_SUM = 0.
      IF GV_ATINN_SPLICE1 IS NOT INITIAL.
        READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
          WITH KEY CHARG = P_BATCH-CHARG ATINN = GV_ATINN_SPLICE1 BINARY SEARCH.
        IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATFLV > 0.
          LV_SPL_SUM = LV_SPL_SUM + GS_CHAR_CACHE-ATFLV.
        ENDIF.
      ENDIF.
      IF GV_ATINN_SPLICE2 IS NOT INITIAL.
        READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
          WITH KEY CHARG = P_BATCH-CHARG ATINN = GV_ATINN_SPLICE2 BINARY SEARCH.
        IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATFLV > 0.
          LV_SPL_SUM = LV_SPL_SUM + GS_CHAR_CACHE-ATFLV.
        ENDIF.
      ENDIF.
      IF GV_ATINN_SPLICE3 IS NOT INITIAL.
        READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
          WITH KEY CHARG = P_BATCH-CHARG ATINN = GV_ATINN_SPLICE3 BINARY SEARCH.
        IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATFLV > 0.
          LV_SPL_SUM = LV_SPL_SUM + GS_CHAR_CACHE-ATFLV.
        ENDIF.
      ENDIF.
      IF LV_SPL_SUM > 0.
        WRITE LV_SPL_SUM TO P_RAW_VAL NO-GROUPING.
        CONDENSE P_RAW_VAL.
      ELSE.
        P_RAW_VAL = ''.
      ENDIF.

    WHEN 'TOTAL_ROLL'.
      " 03/12/2026 (Tim QA): Total Roll per baris Batch List = 1
      P_RAW_VAL = '1'.

    WHEN 'TOTAL_WEIGHT_PALET'.
      " 03/12/2026 (Tim QA): Total Weight Per Pallet dikosongkan
      P_RAW_VAL = ''.

    WHEN 'EXPIRED_DATE'.
      READ TABLE GT_DATE_CACHE INTO GS_DATE_CACHE
        WITH KEY CHARG = P_BATCH-CHARG BINARY SEARCH.
      IF SY-SUBRC = 0.
        P_RAW_VAL = GS_DATE_CACHE-EXP_DATE.
      ELSE.
        P_RAW_VAL = ''.
      ENDIF.

    WHEN 'EXPIRED_DAYS'.
      " ZZEXPIREDLIVE dalam hari, mis. 180 Days / 365 Days
      DATA LV_LIVE_COL TYPE CHAR20.
      CLEAR LV_LIVE_COL.
      READ TABLE GT_DATE_CACHE INTO GS_DATE_CACHE
        WITH KEY CHARG = P_BATCH-CHARG BINARY SEARCH.
      IF SY-SUBRC = 0 AND GS_DATE_CACHE-LIVE_DAYS > 0.
        PERFORM FMT_LIVE_DAYS USING GS_DATE_CACHE-LIVE_DAYS
                              CHANGING LV_LIVE_COL.
      ENDIF.
      P_RAW_VAL = LV_LIVE_COL.

    WHEN 'PRODUCTION_DATE'.
      READ TABLE GT_DATE_CACHE INTO GS_DATE_CACHE
        WITH KEY CHARG = P_BATCH-CHARG BINARY SEARCH.
      IF SY-SUBRC = 0.
        P_RAW_VAL = GS_DATE_CACHE-PROD_DATE.
      ELSE.
        P_RAW_VAL = ''.
      ENDIF.

    WHEN 'GG_PART_NUMBER'.
      CLEAR: LV_SO_NUM, LV_SO_POS, LV_KDMAT, LV_KUNNR_V.
      SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
        WHERE VBELN = P_BATCH-VBELN AND CHARG = P_BATCH-CHARG.
      IF LV_SO_NUM IS INITIAL AND P_BATCH-UECHA IS NOT INITIAL.
        SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
          WHERE VBELN = P_BATCH-VBELN AND POSNR = P_BATCH-UECHA.
      ENDIF.
      IF LV_SO_NUM IS INITIAL.
        SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
          WHERE VBELN = P_BATCH-VBELN.
      ENDIF.
      IF LV_SO_NUM IS INITIAL.
        SELECT SINGLE VBELN POSNR INTO (LV_SO_NUM, LV_SO_POS) FROM MSKA
          WHERE MATNR = P_BATCH-MATNR AND CHARG = P_BATCH-CHARG.
      ENDIF.
      IF LV_SO_NUM IS INITIAL.
        SELECT SINGLE VBELV INTO LV_SO_NUM FROM VBFA
          WHERE VBELN = P_BATCH-VBELN AND VBTYP_V = 'C'.
      ENDIF.

      IF LV_SO_NUM IS NOT INITIAL.
        IF LV_SO_POS IS NOT INITIAL.
          SELECT SINGLE KDMAT INTO LV_KDMAT FROM VBAP
            WHERE VBELN = LV_SO_NUM AND POSNR = LV_SO_POS.
        ENDIF.
        IF LV_KDMAT IS INITIAL.
          SELECT SINGLE KDMAT INTO LV_KDMAT FROM VBAP
            WHERE VBELN = LV_SO_NUM AND MATNR = P_BATCH-MATNR.
        ENDIF.
      ENDIF.

      IF LV_KDMAT IS INITIAL.
        SELECT SINGLE KDMAT INTO LV_KDMAT FROM LIPS
          WHERE VBELN = P_BATCH-VBELN AND CHARG = P_BATCH-CHARG.
        IF LV_KDMAT IS INITIAL AND P_BATCH-UECHA IS NOT INITIAL.
          SELECT SINGLE KDMAT INTO LV_KDMAT FROM LIPS
            WHERE VBELN = P_BATCH-VBELN AND POSNR = P_BATCH-UECHA.
        ENDIF.
      ENDIF.

      IF LV_KDMAT IS INITIAL.
        SELECT SINGLE KUNAG INTO LV_KUNNR_V FROM LIKP
          WHERE VBELN = P_BATCH-VBELN.
        IF LV_KUNNR_V IS NOT INITIAL.
          SELECT SINGLE KDMAT INTO LV_KDMAT FROM KNMT
            WHERE KUNNR = LV_KUNNR_V AND MATNR = P_BATCH-MATNR.
        ENDIF.
      ENDIF.

      IF LV_KDMAT IS NOT INITIAL.
        CONDENSE LV_KDMAT.
        P_RAW_VAL = LV_KDMAT.
      ELSE.
        P_RAW_VAL = ''.
      ENDIF.

    WHEN OTHERS.
      P_RAW_VAL = ''.
  ENDCASE.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  PREPARE_HU_CACHE
*&---------------------------------------------------------------------*
FORM PREPARE_HU_CACHE USING P_VBELN TYPE LIPS-VBELN.
  REFRESH GT_HU_CACHE.
  CHECK P_VBELN IS NOT INITIAL.

  DATA: LV_VBELN_PAD TYPE LIPS-VBELN.
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING INPUT  = P_VBELN
    IMPORTING OUTPUT = LV_VBELN_PAD.

  DATA: BEGIN OF LT_DELV_BATCH OCCURS 0,
          CHARG TYPE LIPS-CHARG,
        END OF LT_DELV_BATCH.
  SELECT CHARG FROM LIPS INTO TABLE LT_DELV_BATCH
    WHERE VBELN = LV_VBELN_PAD AND CHARG <> ''.
  IF LT_DELV_BATCH[] IS INITIAL.
    SELECT CHARG FROM LIPS INTO TABLE LT_DELV_BATCH
      WHERE VBELN = P_VBELN AND CHARG <> ''.
  ENDIF.

  DATA: BEGIN OF LT_VEPO OCCURS 0,
          VENUM TYPE VEPO-VENUM,
          CHARG TYPE VEPO-CHARG,
          VEMNG TYPE VEPO-VEMNG,
        END OF LT_VEPO.

  " 1. Bulk Select from VEPO using Index Z04 (VBELN)
  SELECT VENUM CHARG VEMNG FROM VEPO INTO TABLE LT_VEPO
    WHERE VBELN = LV_VBELN_PAD.
  IF LT_VEPO[] IS INITIAL AND P_VBELN IS NOT INITIAL.
    SELECT VENUM CHARG VEMNG FROM VEPO INTO TABLE LT_VEPO
      WHERE VBELN = P_VBELN.
  ENDIF.

  " 2. Check for missing batches and fallback to CHARG (Index Z01)
  DATA: BEGIN OF LT_MISSING_BATCH OCCURS 0,
          CHARG TYPE LIPS-CHARG,
        END OF LT_MISSING_BATCH.
  LOOP AT LT_DELV_BATCH.
    READ TABLE LT_VEPO WITH KEY CHARG = LT_DELV_BATCH-CHARG.
    IF SY-SUBRC <> 0.
      LT_MISSING_BATCH-CHARG = LT_DELV_BATCH-CHARG.
      APPEND LT_MISSING_BATCH.
    ENDIF.
  ENDLOOP.

  IF LT_MISSING_BATCH[] IS NOT INITIAL.
    DATA: LT_VEPO_CHG LIKE LT_VEPO OCCURS 0 WITH HEADER LINE.
    SELECT VENUM CHARG VEMNG FROM VEPO INTO TABLE LT_VEPO_CHG
      FOR ALL ENTRIES IN LT_MISSING_BATCH
      WHERE CHARG = LT_MISSING_BATCH-CHARG.
    LOOP AT LT_VEPO_CHG.
      APPEND LT_VEPO_CHG TO LT_VEPO.
    ENDLOOP.
  ENDIF.
  CHECK LT_VEPO[] IS NOT INITIAL.

  DATA: BEGIN OF LT_VKEYS OCCURS 0,
          VENUM TYPE VEKP-VENUM,
        END OF LT_VKEYS.
  LOOP AT LT_VEPO.
    LT_VKEYS-VENUM = LT_VEPO-VENUM.
    APPEND LT_VKEYS.
  ENDLOOP.
  SORT LT_VKEYS BY VENUM.
  DELETE ADJACENT DUPLICATES FROM LT_VKEYS.

  DATA: BEGIN OF LT_BOX_VEKP OCCURS 0,
          VENUM TYPE VEKP-VENUM,
          EXIDV TYPE VEKP-EXIDV,
          UEVEL TYPE VEKP-UEVEL,
          NTGEW TYPE VEKP-NTGEW,
        END OF LT_BOX_VEKP,
        BEGIN OF LT_PAL_KEYS OCCURS 0,
          VENUM TYPE VEKP-VENUM,
        END OF LT_PAL_KEYS,
        LT_PAL_VEKP LIKE LT_BOX_VEKP OCCURS 0 WITH HEADER LINE.

  " 3. Bulk Select Box HUs from VEKP using Primary Key (VENUM)
  IF LT_VKEYS[] IS NOT INITIAL.
    SELECT VENUM EXIDV UEVEL NTGEW FROM VEKP INTO TABLE LT_BOX_VEKP
      FOR ALL ENTRIES IN LT_VKEYS
      WHERE VENUM = LT_VKEYS-VENUM.
  ENDIF.

  LOOP AT LT_BOX_VEKP WHERE UEVEL IS NOT INITIAL.
    LT_PAL_KEYS-VENUM = LT_BOX_VEKP-UEVEL.
    APPEND LT_PAL_KEYS.
  ENDLOOP.
  SORT LT_PAL_KEYS BY VENUM.
  DELETE ADJACENT DUPLICATES FROM LT_PAL_KEYS.

  " 4. Bulk Select Pallet HUs from VEKP using Primary Key (VENUM)
  IF LT_PAL_KEYS[] IS NOT INITIAL.
    SELECT VENUM EXIDV UEVEL NTGEW FROM VEKP INTO TABLE LT_PAL_VEKP
      FOR ALL ENTRIES IN LT_PAL_KEYS
      WHERE VENUM = LT_PAL_KEYS-VENUM.
  ENDIF.

  " 5. Calculate total rolls per Pallet in-memory
  DATA: BEGIN OF LT_PAL_CNT OCCURS 0,
          PAL_VENUM TYPE VEKP-VENUM,
          COUNT     TYPE I,
        END OF LT_PAL_CNT.
  LOOP AT LT_VEPO.
    READ TABLE LT_BOX_VEKP WITH KEY VENUM = LT_VEPO-VENUM.
    IF SY-SUBRC = 0.
      IF LT_BOX_VEKP-UEVEL IS NOT INITIAL.
        LT_PAL_CNT-PAL_VENUM = LT_BOX_VEKP-UEVEL.
      ELSE.
        LT_PAL_CNT-PAL_VENUM = LT_BOX_VEKP-VENUM.
      ENDIF.
      LT_PAL_CNT-COUNT = 1.
      COLLECT LT_PAL_CNT.
    ENDIF.
  ENDLOOP.

  " 6. Build final In-Memory GT_HU_CACHE for instant O(log N) lookup
  LOOP AT LT_VEPO.
    CLEAR GS_HU_CACHE.
    GS_HU_CACHE-CHARG = LT_VEPO-CHARG.
    READ TABLE LT_BOX_VEKP WITH KEY VENUM = LT_VEPO-VENUM.
    IF SY-SUBRC = 0.
      IF LT_BOX_VEKP-UEVEL IS NOT INITIAL.
        SHIFT LT_BOX_VEKP-EXIDV LEFT DELETING LEADING '0'.
        GS_HU_CACHE-HU_NUMBER = LT_BOX_VEKP-EXIDV.

        READ TABLE LT_PAL_VEKP WITH KEY VENUM = LT_BOX_VEKP-UEVEL.
        IF SY-SUBRC = 0.
          SHIFT LT_PAL_VEKP-EXIDV LEFT DELETING LEADING '0'.
          GS_HU_CACHE-NO_PALET = LT_PAL_VEKP-EXIDV.
          WRITE LT_PAL_VEKP-NTGEW TO GS_HU_CACHE-TOT_WEIGHT DECIMALS 2.
          CONDENSE GS_HU_CACHE-TOT_WEIGHT.
          READ TABLE LT_PAL_CNT WITH KEY PAL_VENUM = LT_BOX_VEKP-UEVEL.
          IF SY-SUBRC = 0.
            WRITE LT_PAL_CNT-COUNT TO GS_HU_CACHE-TOT_ROLL NO-GROUPING.
            CONDENSE GS_HU_CACHE-TOT_ROLL.
          ENDIF.

        ENDIF.
      ELSE.
        SHIFT LT_BOX_VEKP-EXIDV LEFT DELETING LEADING '0'.
        GS_HU_CACHE-HU_NUMBER = LT_BOX_VEKP-EXIDV.
        WRITE LT_BOX_VEKP-NTGEW TO GS_HU_CACHE-TOT_WEIGHT DECIMALS 2.
        CONDENSE GS_HU_CACHE-TOT_WEIGHT.
        READ TABLE LT_PAL_CNT WITH KEY PAL_VENUM = LT_BOX_VEKP-VENUM.
        IF SY-SUBRC = 0.
          WRITE LT_PAL_CNT-COUNT TO GS_HU_CACHE-TOT_ROLL NO-GROUPING.
          CONDENSE GS_HU_CACHE-TOT_ROLL.
        ENDIF.

      ENDIF.
    ENDIF.
    APPEND GS_HU_CACHE TO GT_HU_CACHE.
  ENDLOOP.
  SORT GT_HU_CACHE BY CHARG.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  GET_HU_PALLET_INFO
*&---------------------------------------------------------------------*
FORM GET_HU_PALLET_INFO USING    P_VBELN      TYPE LIPS-VBELN
                                 P_CHARG      TYPE LIPS-CHARG
                        CHANGING P_NO_PALET   TYPE ANY
                                 P_TOT_ROLL   TYPE ANY
                                 P_TOT_WEIGHT TYPE ANY.
  CLEAR: P_NO_PALET, P_TOT_ROLL, P_TOT_WEIGHT.
  READ TABLE GT_HU_CACHE INTO GS_HU_CACHE
    WITH KEY CHARG = P_CHARG BINARY SEARCH.
  IF SY-SUBRC = 0.
    P_NO_PALET   = GS_HU_CACHE-NO_PALET.
    P_TOT_ROLL   = GS_HU_CACHE-TOT_ROLL.
    P_TOT_WEIGHT = GS_HU_CACHE-TOT_WEIGHT.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  GET_HU_BOX_INFO
*&---------------------------------------------------------------------*
FORM GET_HU_BOX_INFO USING    P_VBELN  TYPE LIPS-VBELN
                              P_CHARG  TYPE LIPS-CHARG
                     CHANGING P_HU_NUM TYPE ANY.
  CLEAR P_HU_NUM.
  READ TABLE GT_HU_CACHE INTO GS_HU_CACHE
    WITH KEY CHARG = P_CHARG BINARY SEARCH.
  IF SY-SUBRC = 0.
    P_HU_NUM = GS_HU_CACHE-HU_NUMBER.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  GET_HU_PALLET_TRIAS_INFO
*&---------------------------------------------------------------------*
FORM GET_HU_PALLET_TRIAS_INFO USING    P_VBELN TYPE LIPS-VBELN
                                       P_CHARG TYPE LIPS-CHARG
                              CHANGING P_PALID TYPE ANY.
  DATA: LT_FB_PALID TYPE TABLE OF ZPALLETR-PALID WITH HEADER LINE.

  CLEAR P_PALID.
  READ TABLE GT_HU_CACHE INTO GS_HU_CACHE
    WITH KEY CHARG = P_CHARG BINARY SEARCH.
  IF SY-SUBRC = 0.
    P_PALID = GS_HU_CACHE-NO_PALET_TRIAS.
  ENDIF.
  IF P_PALID IS INITIAL.
    DATA: LV_FALLBACK_EXIDV TYPE ZPALLETR-EXIDV.
    IF GS_HU_CACHE-NO_PALET IS NOT INITIAL.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING INPUT  = GS_HU_CACHE-NO_PALET
        IMPORTING OUTPUT = LV_FALLBACK_EXIDV.
      CLEAR LT_FB_PALID[].
      SELECT PALID INTO TABLE LT_FB_PALID FROM ZPALLETR
        UP TO 1 ROWS
        WHERE EXIDV = LV_FALLBACK_EXIDV
          AND STATUS IN ('C', 'E', 'P', 'L')
        ORDER BY DOCNO DESCENDING.
      IF LT_FB_PALID[] IS NOT INITIAL.
        READ TABLE LT_FB_PALID INDEX 1.
        P_PALID = LT_FB_PALID.
      ELSE.
        CLEAR LT_FB_PALID[].
        SELECT PALID INTO TABLE LT_FB_PALID FROM ZHMS
          UP TO 1 ROWS
          WHERE EXIDV = LV_FALLBACK_EXIDV
          ORDER BY PALID DESCENDING.
        IF LT_FB_PALID[] IS NOT INITIAL.
          READ TABLE LT_FB_PALID INDEX 1.
          P_PALID = LT_FB_PALID.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  GET_LOT_NUMBER
*&---------------------------------------------------------------------*
FORM GET_LOT_NUMBER USING    P_BATCH   STRUCTURE IT_DATA
                    CHANGING P_LOT_VAL TYPE ANY.
  DATA: LV_KUNNR_V    TYPE LIKP-KUNAG,
        LV_KDMAT      TYPE VBAP-KDMAT,
        LV_SO_NUM     TYPE LIPS-VGBEL,
        LV_SO_POS     TYPE LIPS-VGPOS,
        LV_PRTNO(25)  TYPE C,
        LV_EDATE_TXT  TYPE CHAR6,
        LV_PDATE_TXT  TYPE CHAR6,
        LV_PAD_EXIDV  TYPE VEKP-EXIDV,
        LV_ZHMS_PALID TYPE ZHMS-PALID,
        LV_STD_QTY    TYPE P DECIMALS 0,
        LV_STD(1)     TYPE C,
        LV_TOT_ROLL_N TYPE P DECIMALS 0,
        LT_ZHMS_PALID TYPE TABLE OF ZHMS-PALID WITH HEADER LINE.

  CLEAR P_LOT_VAL.

  " 1. Dapatkan Customer Material Number (KDMAT)
  CLEAR: LV_SO_NUM, LV_SO_POS, LV_KDMAT.
  SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
    WHERE VBELN = P_BATCH-VBELN AND CHARG = P_BATCH-CHARG.
  IF LV_SO_NUM IS INITIAL AND P_BATCH-UECHA IS NOT INITIAL.
    SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
      WHERE VBELN = P_BATCH-VBELN AND POSNR = P_BATCH-UECHA.
  ENDIF.
  IF LV_SO_NUM IS INITIAL.
    SELECT SINGLE VGBEL VGPOS INTO (LV_SO_NUM, LV_SO_POS) FROM LIPS
      WHERE VBELN = P_BATCH-VBELN.
  ENDIF.
  IF LV_SO_NUM IS INITIAL.
    SELECT SINGLE VBELV INTO LV_SO_NUM FROM VBFA
      WHERE VBELN = P_BATCH-VBELN AND VBTYP_V = 'C'.
  ENDIF.

  IF LV_SO_NUM IS NOT INITIAL.
    IF LV_SO_POS IS NOT INITIAL.
      SELECT SINGLE KDMAT INTO LV_KDMAT FROM VBAP
        WHERE VBELN = LV_SO_NUM AND POSNR = LV_SO_POS.
    ENDIF.
    IF LV_KDMAT IS INITIAL.
      SELECT SINGLE KDMAT INTO LV_KDMAT FROM VBAP
        WHERE VBELN = LV_SO_NUM AND MATNR = P_BATCH-MATNR.
    ENDIF.
  ENDIF.
  IF LV_KDMAT IS INITIAL.
    SELECT SINGLE KDMAT INTO LV_KDMAT FROM LIPS
      WHERE VBELN = P_BATCH-VBELN AND CHARG = P_BATCH-CHARG.
  ENDIF.
  IF LV_KDMAT IS INITIAL.
    SELECT SINGLE KUNAG INTO LV_KUNNR_V FROM LIKP WHERE VBELN = P_BATCH-VBELN.
    IF LV_KUNNR_V IS INITIAL.
      SELECT SINGLE KUNNR INTO LV_KUNNR_V FROM LIKP WHERE VBELN = P_BATCH-VBELN.
    ENDIF.
    IF LV_KUNNR_V IS NOT INITIAL.
      SELECT SINGLE KDMAT INTO LV_KDMAT FROM KNMT
        WHERE KUNNR = LV_KUNNR_V AND MATNR = P_BATCH-MATNR.
    ENDIF.
  ENDIF.

  " 2. Jika ada Customer Material (KDMAT), gunakan format Lot sesuai ZSD024A
  IF LV_KDMAT IS NOT INITIAL.
    " a. Ambil Pallet EXIDV & Sequence Pallet ID dari ZHMS
    CLEAR: LV_PAD_EXIDV, LV_ZHMS_PALID.
    READ TABLE GT_HU_CACHE INTO GS_HU_CACHE
      WITH KEY CHARG = P_BATCH-CHARG BINARY SEARCH.
    IF SY-SUBRC = 0 AND GS_HU_CACHE-NO_PALET IS NOT INITIAL.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING INPUT  = GS_HU_CACHE-NO_PALET
        IMPORTING OUTPUT = LV_PAD_EXIDV.
      CLEAR LT_ZHMS_PALID[].
      SELECT PALID INTO TABLE LT_ZHMS_PALID FROM ZHMS
        UP TO 1 ROWS
        WHERE EXIDV = LV_PAD_EXIDV
        ORDER BY PALID DESCENDING.
      IF LT_ZHMS_PALID[] IS NOT INITIAL.
        READ TABLE LT_ZHMS_PALID INDEX 1.
        LV_ZHMS_PALID = LT_ZHMS_PALID.
      ENDIF.
    ENDIF.

    IF LV_ZHMS_PALID IS INITIAL.
      P_LOT_VAL = 'Label A4 belum di cetak'.
      RETURN.
    ENDIF.

    " b. Validasi Master Part Gudang Garam di ZHMS
    CLEAR LV_STD_QTY.
    SELECT SINGLE PALID INTO LV_STD_QTY FROM ZHMS
      WHERE NOCOA = 'MASTER PART GUDANG GARAM' AND EXIDV = LV_KDMAT.
    IF SY-SUBRC <> 0.
      CONCATENATE 'Master Part' LV_KDMAT 'tidak ada' INTO P_LOT_VAL SEPARATED BY SPACE.
      RETURN.
    ENDIF.

    " c. Indikator Standar Kemasan (1 = sama dgn master part, 0 = beda)
    LV_STD = '0'.
    IF GS_HU_CACHE-TOT_ROLL IS NOT INITIAL.
      LV_TOT_ROLL_N = GS_HU_CACHE-TOT_ROLL.
      IF LV_STD_QTY = LV_TOT_ROLL_N.
        LV_STD = '1'.
      ENDIF.
    ENDIF.

    " d. Format Part Number: 25 char, right-aligned, leading zero
    LV_PRTNO = LV_KDMAT.
    CONDENSE LV_PRTNO NO-GAPS.
    SHIFT LV_PRTNO RIGHT DELETING TRAILING SPACE.
    TRANSLATE LV_PRTNO USING ' 0'.

    " e. Tanggal Kedaluwarsa (DDMMYY) & Tanggal Produksi (DDMMYY)
    CLEAR: LV_EDATE_TXT, LV_PDATE_TXT.
    READ TABLE GT_DATE_CACHE INTO GS_DATE_CACHE
      WITH KEY CHARG = P_BATCH-CHARG BINARY SEARCH.
    IF SY-SUBRC = 0.
      IF GS_DATE_CACHE-EXP_DATE IS NOT INITIAL.
        CONCATENATE GS_DATE_CACHE-EXP_DATE(2)
                    GS_DATE_CACHE-EXP_DATE+3(2)
                    GS_DATE_CACHE-EXP_DATE+8(2)
               INTO LV_EDATE_TXT.
      ENDIF.
      IF GS_DATE_CACHE-PROD_DATE IS NOT INITIAL.
        CONCATENATE GS_DATE_CACHE-PROD_DATE(2)
                    GS_DATE_CACHE-PROD_DATE+3(2)
                    GS_DATE_CACHE-PROD_DATE+8(2)
               INTO LV_PDATE_TXT.
      ENDIF.
    ENDIF.

    " Fallback jika GT_DATE_CACHE belum terisi
    IF LV_PDATE_TXT IS INITIAL OR LV_EDATE_TXT IS INITIAL.
      DATA: LV_PD_RAW TYPE SY-DATUM,
            LV_ED_RAW TYPE SY-DATUM.
      CALL FUNCTION 'Z_GET_PRODUCTION_DATE'
        EXPORTING
          MATNR = P_BATCH-MATNR
          CHARG = P_BATCH-CHARG
        IMPORTING
          PDATE = LV_PD_RAW.
      IF LV_PD_RAW IS INITIAL OR LV_PD_RAW = '00000000'.
        SELECT SINGLE HSDAT INTO LV_PD_RAW FROM MCH1 WHERE CHARG = P_BATCH-CHARG.
      ENDIF.
      IF LV_PD_RAW IS NOT INITIAL AND LV_PD_RAW <> '00000000' AND LV_PDATE_TXT IS INITIAL.
        CONCATENATE LV_PD_RAW+6(2) LV_PD_RAW+4(2) LV_PD_RAW+2(2) INTO LV_PDATE_TXT.
      ENDIF.

      SELECT SINGLE VFDAT INTO LV_ED_RAW FROM MCH1 WHERE CHARG = P_BATCH-CHARG.
      IF LV_ED_RAW IS NOT INITIAL AND LV_ED_RAW <> '00000000' AND LV_EDATE_TXT IS INITIAL.
        CONCATENATE LV_ED_RAW+6(2) LV_ED_RAW+4(2) LV_ED_RAW+2(2) INTO LV_EDATE_TXT.
      ENDIF.
    ENDIF.

    " f. Susun string Lot Gudang Garam persis rumus ZSD024A
    CONCATENATE LV_PRTNO
                LV_EDATE_TXT
                LV_PDATE_TXT
                LV_ZHMS_PALID
                LV_STD
           INTO P_LOT_VAL.
  ELSE.
    " --- CUSTOMER NON-GG: AMBIL INSPECTION LOT (QALS-PRUEFLOS) ---
    P_LOT_VAL = P_BATCH-INSLOT.
    IF P_LOT_VAL IS INITIAL AND P_BATCH-CHARG IS NOT INITIAL.
      SELECT SINGLE PRUEFLOS INTO P_LOT_VAL FROM QALS
        WHERE CHARG = P_BATCH-CHARG AND ART = 'Z04'.
      IF P_LOT_VAL IS INITIAL.
        SELECT SINGLE PRUEFLOS INTO P_LOT_VAL FROM QALS
          WHERE CHARG = P_BATCH-CHARG.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  PREPARE_DATE_CACHE
*&---------------------------------------------------------------------*
FORM PREPARE_DATE_CACHE TABLES PT_BATCHES STRUCTURE IT_DATA.
  DATA: LV_MATNR TYPE MCH1-MATNR,
        LV_PDATE TYPE SY-DATUM,
        LV_EXPD  TYPE SY-DATUM,
        LV_DAYS  TYPE I.

  REFRESH GT_DATE_CACHE.
  CHECK PT_BATCHES[] IS NOT INITIAL.

  LOOP AT PT_BATCHES.
    CLEAR: GS_DATE_CACHE, LV_MATNR, LV_PDATE, LV_EXPD, LV_DAYS.

    GS_DATE_CACHE-CHARG = PT_BATCHES-CHARG.
    LV_MATNR = PT_BATCHES-MATNR.
    IF LV_MATNR IS INITIAL.
      SELECT SINGLE MATNR INTO LV_MATNR FROM MCH1
        WHERE CHARG = PT_BATCHES-CHARG.
    ENDIF.

    " 1. Ambil Production Date sekali saja via Z_GET_PRODUCTION_DATE
    CALL FUNCTION 'Z_GET_PRODUCTION_DATE'
      EXPORTING
        MATNR = LV_MATNR
        CHARG = PT_BATCHES-CHARG
      IMPORTING
        PDATE = LV_PDATE.

    IF LV_PDATE IS NOT INITIAL AND LV_PDATE <> '00000000'.
      CONCATENATE LV_PDATE+6(2) '.' LV_PDATE+4(2) '.' LV_PDATE(4)
             INTO GS_DATE_CACHE-PROD_DATE.
    ENDIF.

    " 2. Dapatkan Shelf Life (ZZEXPIREDLIVE) dari GT_CHAR_CACHE
    IF GV_ATINN_LIVE IS NOT INITIAL.
      READ TABLE GT_CHAR_CACHE INTO GS_CHAR_CACHE
        WITH KEY CHARG = PT_BATCHES-CHARG ATINN = GV_ATINN_LIVE BINARY SEARCH.
      IF SY-SUBRC = 0 AND GS_CHAR_CACHE-ATFLV > 0.
        LV_DAYS = GS_CHAR_CACHE-ATFLV.
      ENDIF.
    ENDIF.

    " 3. Hitung Expired Date = PROD_DATE + ZZEXPIREDLIVE
    IF LV_PDATE IS NOT INITIAL AND LV_PDATE <> '00000000' AND LV_DAYS > 0.
      LV_EXPD = LV_PDATE + LV_DAYS.
    ENDIF.

    IF LV_EXPD IS NOT INITIAL AND LV_EXPD <> '00000000'.
      CONCATENATE LV_EXPD+6(2) '.' LV_EXPD+4(2) '.' LV_EXPD(4)
             INTO GS_DATE_CACHE-EXP_DATE.
    ENDIF.
    GS_DATE_CACHE-LIVE_DAYS = LV_DAYS.

    APPEND GS_DATE_CACHE TO GT_DATE_CACHE.
  ENDLOOP.

  SORT GT_DATE_CACHE BY CHARG.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  FMT_LIVE_DAYS
*&---------------------------------------------------------------------*
*       03/12/2026: ZZEXPIREDLIVE (hari) -> teks "365 Days"
*----------------------------------------------------------------------*
FORM FMT_LIVE_DAYS USING    PV_DAYS TYPE I
                   CHANGING PV_TEXT TYPE CHAR20.
  DATA LV_NUM TYPE CHAR10.
  CLEAR PV_TEXT.
  CHECK PV_DAYS > 0.
  WRITE PV_DAYS TO LV_NUM NO-GROUPING LEFT-JUSTIFIED.
  CONCATENATE LV_NUM 'Days' INTO PV_TEXT SEPARATED BY SPACE.
ENDFORM.                    "FMT_LIVE_DAYS

*&---------------------------------------------------------------------*
*&      Form  PREPARE_CHAR_CACHE
*&---------------------------------------------------------------------*
FORM PREPARE_CHAR_CACHE TABLES PT_BATCHES STRUCTURE IT_DATA.
  DATA: LT_CABN TYPE TABLE OF CABN WITH HEADER LINE,
        R_ATINN TYPE RANGE OF CABN-ATINN WITH HEADER LINE.

  REFRESH: GT_CHAR_CACHE, R_ATINN.
  CHECK PT_BATCHES[] IS NOT INITIAL.

  " 1. Ambil ATINN diawal via CABN sekali saja
  IF GV_ATINN_CODE IS INITIAL.
    SELECT * FROM CABN INTO TABLE LT_CABN
      WHERE ATNAM IN ('ZZCODE', 'ZZALIAS', 'ZZTYPE', 'ZZTHICKNESS',
                      'ZZGRAMMAGE', 'ZZCORE',
                      'ZZSPLICE-1', 'ZZSPLICE-2', 'ZZSPLICE-3',
                      'ZZEXPIREDLIVE').

    DEFINE _SET_ATINN.
      READ TABLE LT_CABN WITH KEY ATNAM = &1.
      IF SY-SUBRC = 0.
        &2 = LT_CABN-ATINN.
        CLEAR R_ATINN.
        R_ATINN-SIGN = 'I'. R_ATINN-OPTION = 'EQ'. R_ATINN-LOW = &2.
        APPEND R_ATINN.
      ENDIF.
    END-OF-DEFINITION.

    _SET_ATINN 'ZZALIAS'        GV_ATINN_ALIAS.
    _SET_ATINN 'ZZCODE'         GV_ATINN_CODE.
    _SET_ATINN 'ZZTYPE'         GV_ATINN_TYPE.
    _SET_ATINN 'ZZTHICKNESS'    GV_ATINN_THICK.
    _SET_ATINN 'ZZGRAMMAGE'     GV_ATINN_GRAMMAGE.
    _SET_ATINN 'ZZCORE'         GV_ATINN_CORE.
    _SET_ATINN 'ZZSPLICE-1'     GV_ATINN_SPLICE1.
    _SET_ATINN 'ZZSPLICE-2'     GV_ATINN_SPLICE2.
    _SET_ATINN 'ZZSPLICE-3'     GV_ATINN_SPLICE3.
    _SET_ATINN 'ZZEXPIREDLIVE'  GV_ATINN_LIVE.
  ELSE.
    DEFINE _FILL_R_ATINN.
      IF &1 IS NOT INITIAL.
        CLEAR R_ATINN.
        R_ATINN-SIGN = 'I'. R_ATINN-OPTION = 'EQ'. R_ATINN-LOW = &1.
        APPEND R_ATINN.
      ENDIF.
    END-OF-DEFINITION.
    _FILL_R_ATINN GV_ATINN_ALIAS.
    _FILL_R_ATINN GV_ATINN_CODE.
    _FILL_R_ATINN GV_ATINN_TYPE.
    _FILL_R_ATINN GV_ATINN_THICK.
    _FILL_R_ATINN GV_ATINN_GRAMMAGE.
    _FILL_R_ATINN GV_ATINN_CORE.
    _FILL_R_ATINN GV_ATINN_SPLICE1.
    _FILL_R_ATINN GV_ATINN_SPLICE2.
    _FILL_R_ATINN GV_ATINN_SPLICE3.
    _FILL_R_ATINN GV_ATINN_LIVE.
  ENDIF.

  " 2. Bulk SELECT MCH1 JOIN AUSP persis ZQMI_BARRIER_PASS_FAIL
  IF R_ATINN[] IS NOT INITIAL.
    SELECT MCH1~CHARG AUSP~ATINN AUSP~ATWRT AUSP~ATFLV
      INTO TABLE GT_CHAR_CACHE
      FROM MCH1
      JOIN AUSP ON AUSP~OBJEK = MCH1~CUOBJ_BM
      FOR ALL ENTRIES IN PT_BATCHES
      WHERE MCH1~CHARG = PT_BATCHES-CHARG
        AND AUSP~KLART = '023'
        AND AUSP~ATINN IN R_ATINN.
  ENDIF.

  SORT GT_CHAR_CACHE BY CHARG ATINN.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  GET_CHAR_DESC
*&---------------------------------------------------------------------*
FORM GET_CHAR_DESC USING    IV_ATINN TYPE CABN-ATINN
                            IV_ATWRT TYPE AUSP-ATWRT
                   CHANGING CV_DESC  TYPE ANY.
  TYPES: BEGIN OF TY_CDESC,
           ATINN TYPE CABN-ATINN,
           ATWRT TYPE AUSP-ATWRT,
           ATWTB TYPE CAWNT-ATWTB,
         END OF TY_CDESC.
  STATICS: ST_CDESC TYPE HASHED TABLE OF TY_CDESC
                     WITH UNIQUE KEY ATINN ATWRT.
  DATA: LS_CDESC TYPE TY_CDESC,
        LV_ATZHL TYPE CAWN-ATZHL,
        LV_ATWTB TYPE CAWNT-ATWTB.

  CLEAR CV_DESC.
  CHECK IV_ATINN IS NOT INITIAL AND IV_ATWRT IS NOT INITIAL.

  READ TABLE ST_CDESC INTO LS_CDESC
    WITH TABLE KEY ATINN = IV_ATINN ATWRT = IV_ATWRT.
  IF SY-SUBRC = 0.
    CV_DESC = LS_CDESC-ATWTB.
    RETURN.
  ENDIF.

  LS_CDESC-ATINN = IV_ATINN.
  LS_CDESC-ATWRT = IV_ATWRT.

  SELECT SINGLE ATZHL INTO LV_ATZHL FROM CAWN
    WHERE ATINN = IV_ATINN AND ATWRT = IV_ATWRT.
  IF SY-SUBRC = 0 AND LV_ATZHL IS NOT INITIAL.
    SELECT SINGLE ATWTB INTO LV_ATWTB FROM CAWNT
      WHERE ATINN = IV_ATINN AND ATZHL = LV_ATZHL AND SPRAS = SY-LANGU.
    IF LV_ATWTB IS INITIAL.
      SELECT SINGLE ATWTB INTO LV_ATWTB FROM CAWNT
        WHERE ATINN = IV_ATINN AND ATZHL = LV_ATZHL AND SPRAS = 'E'.
    ENDIF.
    IF LV_ATWTB IS INITIAL.
      SELECT SINGLE ATWTB INTO LV_ATWTB FROM CAWNT
        WHERE ATINN = IV_ATINN AND ATZHL = LV_ATZHL.
    ENDIF.
    LS_CDESC-ATWTB = LV_ATWTB.
  ENDIF.

  INSERT LS_CDESC INTO TABLE ST_CDESC.
  CV_DESC = LS_CDESC-ATWTB.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  INSERT_EXCEL_BARCODE_IMAGE
*&---------------------------------------------------------------------*
FORM INSERT_EXCEL_BARCODE_IMAGE USING P_SHEET TYPE OLE2_OBJECT
                                      P_CELL  TYPE OLE2_OBJECT
                                      P_TEXT  TYPE ANY.
  DATA: LV_RAW_TEXT    TYPE STRING,
        LV_TEMP_DIR    TYPE STRING,
        LV_FULL_PATH   TYPE STRING,
        LV_BMP_XSTR    TYPE XSTRING,
        LV_WIDTH_PX    TYPE I,
        LV_FILE_SIZE   TYPE I,
        LT_BIN_TAB     TYPE TABLE OF RAW255 WITH HEADER LINE,
        LV_FILE_EXISTS TYPE ABAP_BOOL,
        LV_C_LEFT      TYPE F,
        LV_C_TOP       TYPE F,
        LV_C_WIDTH     TYPE F,
        LV_C_HEIGHT    TYPE F,
        LO_SHAPES      TYPE OLE2_OBJECT,
        LO_SHAPE       TYPE OLE2_OBJECT,
        LO_PICS        TYPE OLE2_OBJECT,
        LO_PIC         TYPE OLE2_OBJECT.

  LV_RAW_TEXT = P_TEXT.
  CONDENSE LV_RAW_TEXT.
  CHECK LV_RAW_TEXT IS NOT INITIAL.

  " 1. Dapatkan direktori temp PC user via SAP GUI
  CALL METHOD CL_GUI_FRONTEND_SERVICES=>GET_TEMP_DIRECTORY
    CHANGING
      TEMP_DIR             = LV_TEMP_DIR
    EXCEPTIONS
      CNTL_ERROR           = 1
      ERROR_NO_GUI         = 2
      NOT_SUPPORTED_BY_GUI = 3
      OTHERS               = 4.
  IF SY-SUBRC <> 0 OR LV_TEMP_DIR IS INITIAL.
    LV_TEMP_DIR = 'C:\TEMP\'.
  ENDIF.
  IF LV_TEMP_DIR NA '\' AND LV_TEMP_DIR NA '/'.
    CONCATENATE LV_TEMP_DIR '\' INTO LV_TEMP_DIR.
  ENDIF.

  CONCATENATE LV_TEMP_DIR 'BC_' LV_RAW_TEXT '.BMP' INTO LV_FULL_PATH.

  " 2. Generate file BMP jika belum ada di temp PC
  CALL METHOD CL_GUI_FRONTEND_SERVICES=>FILE_EXIST
    EXPORTING
      FILE                 = LV_FULL_PATH
    RECEIVING
      RESULT               = LV_FILE_EXISTS
    EXCEPTIONS
      OTHERS               = 1.

  IF LV_FILE_EXISTS = ABAP_FALSE.
    PERFORM BUILD_CODE39_BMP USING LV_RAW_TEXT 35
                          CHANGING LV_BMP_XSTR LV_WIDTH_PX.
    CHECK LV_BMP_XSTR IS NOT INITIAL.

    LV_FILE_SIZE = XSTRLEN( LV_BMP_XSTR ).
    CALL FUNCTION 'SCMS_XSTRING_TO_BINARY'
      EXPORTING
        BUFFER     = LV_BMP_XSTR
      TABLES
        BINARY_TAB = LT_BIN_TAB.

    CALL METHOD CL_GUI_FRONTEND_SERVICES=>GUI_DOWNLOAD
      EXPORTING
        BIN_FILESIZE = LV_FILE_SIZE
        FILENAME     = LV_FULL_PATH
        FILETYPE     = 'BIN'
      CHANGING
        DATA_TAB     = LT_BIN_TAB[]
      EXCEPTIONS
        OTHERS       = 1.
    IF SY-SUBRC <> 0.
      RETURN.
    ENDIF.
  ENDIF.

  " 3. Baca koordinat sel Excel via OLE
  GET PROPERTY OF P_CELL 'Left'   = LV_C_LEFT.
  GET PROPERTY OF P_CELL 'Top'    = LV_C_TOP.
  GET PROPERTY OF P_CELL 'Width'  = LV_C_WIDTH.
  GET PROPERTY OF P_CELL 'Height' = LV_C_HEIGHT.

  LV_C_LEFT   = LV_C_LEFT + 2.
  LV_C_TOP    = LV_C_TOP + 2.
  LV_C_WIDTH  = LV_C_WIDTH - 4.
  LV_C_HEIGHT = LV_C_HEIGHT - 4.
  IF LV_C_WIDTH <= 0. LV_C_WIDTH = 50. ENDIF.
  IF LV_C_HEIGHT <= 0. LV_C_HEIGHT = 20. ENDIF.

  " 4. Sisipkan Picture via Shapes.AddPicture (LinkToFile = 0, SaveWithDocument = 1)
  CLEAR: LO_SHAPES, LO_SHAPE.
  GET PROPERTY OF P_SHEET 'Shapes' = LO_SHAPES.
  IF SY-SUBRC = 0 AND LO_SHAPES-HANDLE <> 0.
    CALL METHOD OF LO_SHAPES 'AddPicture' = LO_SHAPE
      EXPORTING
        #1 = LV_FULL_PATH
        #2 = 0   " LinkToFile = msoFalse
        #3 = 1   " SaveWithDocument = msoTrue
        #4 = LV_C_LEFT
        #5 = LV_C_TOP
        #6 = LV_C_WIDTH
        #7 = LV_C_HEIGHT.
    IF SY-SUBRC = 0 AND LO_SHAPE-HANDLE <> 0.
      SET PROPERTY OF LO_SHAPE 'Placement' = 1. " xlMoveAndSize
      FREE OBJECT LO_SHAPE.
    ENDIF.
    FREE OBJECT LO_SHAPES.
  ENDIF.

  " Fallback jika AddPicture tidak didukung di versi Excel tertentu
  IF SY-SUBRC <> 0 OR LO_SHAPE-HANDLE = 0.
    CLEAR: LO_PICS, LO_PIC.
    GET PROPERTY OF P_SHEET 'Pictures' = LO_PICS.
    IF SY-SUBRC = 0 AND LO_PICS-HANDLE <> 0.
      CALL METHOD OF LO_PICS 'Insert' = LO_PIC
        EXPORTING
          #1 = LV_FULL_PATH.
      IF SY-SUBRC = 0 AND LO_PIC-HANDLE <> 0.
        SET PROPERTY OF LO_PIC 'Left'      = LV_C_LEFT.
        SET PROPERTY OF LO_PIC 'Top'       = LV_C_TOP.
        SET PROPERTY OF LO_PIC 'Width'     = LV_C_WIDTH.
        SET PROPERTY OF LO_PIC 'Height'    = LV_C_HEIGHT.
        SET PROPERTY OF LO_PIC 'Placement' = 1.
        FREE OBJECT LO_PIC.
      ENDIF.
      FREE OBJECT LO_PICS.
    ENDIF.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  BUILD_CODE39_BMP
*&---------------------------------------------------------------------*
FORM BUILD_CODE39_BMP USING    IV_TEXT      TYPE STRING
                               IV_HEIGHT    TYPE I
                      CHANGING EV_BMP_BYTES TYPE XSTRING
                               EV_WIDTH     TYPE I.
  CONSTANTS: C_BLK TYPE X LENGTH 3 VALUE '000000',
             C_WHT TYPE X LENGTH 3 VALUE 'FFFFFF',
             C_PAD TYPE X LENGTH 1 VALUE '00',
             C_BM  TYPE X LENGTH 2 VALUE '424D',
             C_DIB TYPE X LENGTH 4 VALUE '28000000',
             C_OFF TYPE X LENGTH 4 VALUE '36000000',
             C_RES TYPE X LENGTH 4 VALUE '00000000',
             C_PLN TYPE X LENGTH 4 VALUE '01001800',
             C_DPI TYPE X LENGTH 4 VALUE '130B0000'.
  DATA: LV_TXT       TYPE STRING,
        LV_LEN       TYPE I,
        LV_POS       TYPE I,
        LV_CH        TYPE C,
        LV_PAT       TYPE CHAR9,
        LV_IDX       TYPE I,
        LV_OFF       TYPE I,
        LV_BIT       TYPE C,
        LV_REP       TYPE I,
        LV_W         TYPE I VALUE 0,
        LV_ROW       TYPE XSTRING,
        LV_BMP       TYPE XSTRING,
        LV_PAD_LEN   TYPE I,
        LV_H         TYPE I,
        LV_STRIDE    TYPE I,
        LV_IMG_SIZE  TYPE I,
        LV_FILE_SIZE TYPE I,
        LV_HDR       TYPE XSTRING,
        LV_X4        TYPE XSTRING.

  CLEAR: EV_BMP_BYTES, EV_WIDTH.
  CHECK IV_TEXT IS NOT INITIAL.

  LV_H = IV_HEIGHT.
  IF LV_H <= 0. LV_H = 35. ENDIF.

  CONCATENATE '*' IV_TEXT '*' INTO LV_TXT.
  TRANSLATE LV_TXT TO UPPER CASE.
  LV_LEN = STRLEN( LV_TXT ).

  " Quiet zone kiri 10px white
  DO 10 TIMES.
    CONCATENATE LV_ROW C_WHT INTO LV_ROW IN BYTE MODE.
  ENDDO.
  LV_W = 10.

  " Loop setiap karakter Code 39
  LV_POS = 0.
  WHILE LV_POS < LV_LEN.
    LV_CH = LV_TXT+LV_POS(1).
    PERFORM GET_C39_PAT USING LV_CH CHANGING LV_PAT.
    DO 9 TIMES.
      LV_IDX = SY-INDEX.
      LV_OFF = LV_IDX - 1.
      LV_BIT = LV_PAT+LV_OFF(1).
      IF LV_BIT = '1'.
        LV_REP = 4. " Wide bar / space
      ELSE.
        LV_REP = 2. " Narrow bar / space
      ENDIF.
      IF LV_IDX = 1 OR LV_IDX = 3 OR LV_IDX = 5 OR
         LV_IDX = 7 OR LV_IDX = 9.
        DO LV_REP TIMES.
          CONCATENATE LV_ROW C_BLK INTO LV_ROW IN BYTE MODE.
        ENDDO.
      ELSE.
        DO LV_REP TIMES.
          CONCATENATE LV_ROW C_WHT INTO LV_ROW IN BYTE MODE.
        ENDDO.
      ENDIF.
      LV_W = LV_W + LV_REP.
    ENDDO.
    " Inter-character gap 2px white
    DO 2 TIMES.
      CONCATENATE LV_ROW C_WHT INTO LV_ROW IN BYTE MODE.
    ENDDO.
    LV_W = LV_W + 2.
    LV_POS = LV_POS + 1.
  ENDWHILE.

  " Quiet zone kanan 10px white
  DO 10 TIMES.
    CONCATENATE LV_ROW C_WHT INTO LV_ROW IN BYTE MODE.
  ENDDO.
  LV_W = LV_W + 10.

  " Padding baris BMP ke kelipatan 4 bytes
  LV_STRIDE = LV_W * 3.
  LV_PAD_LEN = ( 4 - ( LV_STRIDE MOD 4 ) ) MOD 4.
  IF LV_PAD_LEN > 0.
    DO LV_PAD_LEN TIMES.
      CONCATENATE LV_ROW C_PAD INTO LV_ROW IN BYTE MODE.
    ENDDO.
  ENDIF.
  LV_STRIDE = LV_STRIDE + LV_PAD_LEN.
  LV_IMG_SIZE = LV_STRIDE * LV_H.
  LV_FILE_SIZE = 54 + LV_IMG_SIZE.

  " Susun Header BMP 54 Bytes
  LV_HDR = C_BM.
  PERFORM INT_TO_4BYTES_LE USING LV_FILE_SIZE CHANGING LV_X4.
  CONCATENATE LV_HDR LV_X4 C_RES C_OFF INTO LV_HDR IN BYTE MODE.
  CONCATENATE LV_HDR C_DIB INTO LV_HDR IN BYTE MODE.
  PERFORM INT_TO_4BYTES_LE USING LV_W CHANGING LV_X4.
  CONCATENATE LV_HDR LV_X4 INTO LV_HDR IN BYTE MODE.
  PERFORM INT_TO_4BYTES_LE USING LV_H CHANGING LV_X4.
  CONCATENATE LV_HDR LV_X4 INTO LV_HDR IN BYTE MODE.
  CONCATENATE LV_HDR C_PLN C_RES INTO LV_HDR IN BYTE MODE.
  PERFORM INT_TO_4BYTES_LE USING LV_IMG_SIZE CHANGING LV_X4.
  CONCATENATE LV_HDR LV_X4 INTO LV_HDR IN BYTE MODE.
  CONCATENATE LV_HDR C_DPI C_DPI C_RES C_RES INTO LV_HDR IN BYTE MODE.

  " Gabungkan Header dan baris piksel
  LV_BMP = LV_HDR.
  DO LV_H TIMES.
    CONCATENATE LV_BMP LV_ROW INTO LV_BMP IN BYTE MODE.
  ENDDO.

  EV_BMP_BYTES = LV_BMP.
  EV_WIDTH = LV_W.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  INT_TO_4BYTES_LE
*&---------------------------------------------------------------------*
FORM INT_TO_4BYTES_LE USING    IV_VAL TYPE I
                      CHANGING EV_X   TYPE XSTRING.
  DATA: LV_V  TYPE I,
        LV_B1 TYPE X LENGTH 1,
        LV_B2 TYPE X LENGTH 1,
        LV_B3 TYPE X LENGTH 1,
        LV_B4 TYPE X LENGTH 1.
  LV_V = IV_VAL.
  LV_B1 = LV_V MOD 256. LV_V = LV_V / 256.
  LV_B2 = LV_V MOD 256. LV_V = LV_V / 256.
  LV_B3 = LV_V MOD 256. LV_V = LV_V / 256.
  LV_B4 = LV_V MOD 256.
  CONCATENATE LV_B1 LV_B2 LV_B3 LV_B4 INTO EV_X IN BYTE MODE.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  GET_C39_PAT
*&---------------------------------------------------------------------*
FORM GET_C39_PAT USING    IV_C TYPE C
                 CHANGING EV_P TYPE CHAR9.
  CASE IV_C.
    WHEN '0'. EV_P = '000110100'.
    WHEN '1'. EV_P = '100100001'.
    WHEN '2'. EV_P = '001100001'.
    WHEN '3'. EV_P = '101100000'.
    WHEN '4'. EV_P = '000110001'.
    WHEN '5'. EV_P = '100110000'.
    WHEN '6'. EV_P = '001110000'.
    WHEN '7'. EV_P = '000100101'.
    WHEN '8'. EV_P = '100100100'.
    WHEN '9'. EV_P = '001100100'.
    WHEN 'A'. EV_P = '100001001'.
    WHEN 'B'. EV_P = '001001001'.
    WHEN 'C'. EV_P = '101001000'.
    WHEN 'D'. EV_P = '000011001'.
    WHEN 'E'. EV_P = '100011000'.
    WHEN 'F'. EV_P = '001011000'.
    WHEN 'G'. EV_P = '000001101'.
    WHEN 'H'. EV_P = '100001100'.
    WHEN 'I'. EV_P = '001001100'.
    WHEN 'J'. EV_P = '000011100'.
    WHEN 'K'. EV_P = '100000011'.
    WHEN 'L'. EV_P = '001000011'.
    WHEN 'M'. EV_P = '101000010'.
    WHEN 'N'. EV_P = '000010011'.
    WHEN 'O'. EV_P = '100010010'.
    WHEN 'P'. EV_P = '001010010'.
    WHEN 'Q'. EV_P = '000000111'.
    WHEN 'R'. EV_P = '100000110'.
    WHEN 'S'. EV_P = '001000110'.
    WHEN 'T'. EV_P = '000010110'.
    WHEN 'U'. EV_P = '110000001'.
    WHEN 'V'. EV_P = '011000001'.
    WHEN 'W'. EV_P = '111000000'.
    WHEN 'X'. EV_P = '010010001'.
    WHEN 'Y'. EV_P = '110010000'.
    WHEN 'Z'. EV_P = '011010000'.
    WHEN '-'. EV_P = '010000101'.
    WHEN '.'. EV_P = '110000100'.
    WHEN ' '. EV_P = '011000100'.
    WHEN '*'. EV_P = '010010100'.
    WHEN OTHERS. EV_P = '000110100'.
  ENDCASE.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  PARSE_LIMIT_TO_RAW
*&---------------------------------------------------------------------*
FORM PARSE_LIMIT_TO_RAW USING PV_STR TYPE ANY CHANGING CV_RAW TYPE F.
  DATA: LV_TMP TYPE STRING.
  LV_TMP = PV_STR.
  CONDENSE LV_TMP.
  REPLACE ALL OCCURRENCES OF ',' IN LV_TMP WITH '.'.
  TRY.
      CV_RAW = LV_TMP.
    CATCH CX_ROOT.
      CLEAR CV_RAW.
  ENDTRY.
ENDFORM.                    " PARSE_LIMIT_TO_RAW

*&---------------------------------------------------------------------*
*&      Form  GET_MT_LOTS
*&---------------------------------------------------------------------*
* Multi-level converting (16/10/2026, DO 0085006278):
* GET_TRACED_LOTS hanya menelusur 2 tingkat JR (Conv & Base). Bila JR
* Base hasil trace masih punya komponen SR/JR, silsilah > 2 tingkat
* (mis. SRGLBI-JRGLBI-SRGLAI-JRGLAI-SRGKAI-JRGKAI-SRAH8I-JRAH8I).
* Form ini menelusur penuh dari roll DO dan mengisi GT_MT_LOT (urutan
* terdekat dulu). Bukan multi-level -> GT_MT_LOT kosong, logika lama.
*----------------------------------------------------------------------*
FORM GET_MT_LOTS.
  DATA: LV_JRB   TYPE CHARG_D,
        LV_SR    TYPE CHARG_D,
        LV_ORG   TYPE CHARG_D,
        LV_JR    TYPE CHARG_D,
        LV_AUF   TYPE AUFNR,
        LV_CMP   TYPE CHARG_D,
        LV_MAT   TYPE MCH1-MATNR,
        LV_LICHA TYPE MCH1-LICHA,
        LV_LOT   TYPE QALS-PRUEFLOS,
        LV_LEN   TYPE I.
  DATA: LT_VIS   TYPE SORTED TABLE OF CHARG_D
          WITH UNIQUE KEY TABLE_LINE.

  REFRESH GT_MT_LOT.
  LV_JRB = GS_TRACE_DATA-L_JR_BASE_BATCH.
  IF LV_JRB IS INITIAL.
    RETURN.
  ENDIF.
  READ TABLE GT_MT_SNGL WITH TABLE KEY TABLE_LINE = LV_JRB
    TRANSPORTING NO FIELDS.
  IF SY-SUBRC = 0.
    RETURN.
  ENDIF.

  " Gate: JR Base masih punya komponen SR/JR -> multi-level
  CLEAR: LV_AUF, LV_CMP.
  PERFORM GET_VALID_ORDER_FROM_MSEG USING LV_JRB CHANGING LV_AUF.
  IF LV_AUF IS NOT INITIAL.
    PERFORM GET_VALID_COMPONENT_FROM_MSEG USING LV_AUF
                                          CHANGING LV_CMP.
  ENDIF.
  IF LV_CMP IS INITIAL.
    INSERT LV_JRB INTO TABLE GT_MT_SNGL.
    RETURN.
  ENDIF.

  " Telusur penuh: SR -> JR -> komponen (SR/JR) -> ... (maks 10 hop)
  LV_SR = IT_DATA-CHARG.
  DO 10 TIMES.
    INSERT LV_SR INTO TABLE LT_VIS.
    IF SY-SUBRC <> 0.
      EXIT.                                  " proteksi siklus
    ENDIF.
    CLEAR: LV_MAT, LV_JR.
    SELECT SINGLE MATNR INTO LV_MAT FROM MCH1 WHERE CHARG = LV_SR.
    IF LV_MAT(2) = 'JR'.
      LV_JR = LV_SR.
    ELSE.
      CLEAR LV_LOT.
      SELECT SINGLE PRUEFLOS INTO LV_LOT FROM QALS
        WHERE CHARG = LV_SR AND ART = 'Z04'.
      PERFORM GET_ORIGINAL_BATCH USING LV_SR CHANGING LV_ORG.
      IF LV_LOT IS INITIAL AND LV_ORG NE LV_SR.
        SELECT SINGLE PRUEFLOS INTO LV_LOT FROM QALS
          WHERE CHARG = LV_ORG AND ART = 'Z04'.
      ENDIF.
      IF LV_LOT IS NOT INITIAL.
        CLEAR GS_MT_LOT.
        GS_MT_LOT-STAGE = 'SR'.
        GS_MT_LOT-LOT   = LV_LOT.
        APPEND GS_MT_LOT TO GT_MT_LOT.
      ENDIF.
      PERFORM CACHED_JR_BY_SR USING LV_ORG
                             CHANGING LV_JR.
    ENDIF.
    IF LV_JR IS INITIAL.
      EXIT.
    ENDIF.

    CLEAR LV_LOT.
    SELECT SINGLE PRUEFLOS INTO LV_LOT FROM QALS
      WHERE CHARG = LV_JR AND ( ART = 'Z02' OR ART = 'Z03' ).
    IF LV_LOT IS INITIAL.
      PERFORM GET_JR_PREV_LOT USING LV_JR CHANGING LV_LOT.
    ENDIF.
    IF LV_LOT IS NOT INITIAL.
      CLEAR GS_MT_LOT.
      GS_MT_LOT-STAGE = 'JR'.
      GS_MT_LOT-LOT   = LV_LOT.
      APPEND GS_MT_LOT TO GT_MT_LOT.
    ENDIF.

    CLEAR: LV_AUF, LV_CMP.
    PERFORM GET_VALID_ORDER_FROM_MSEG USING LV_JR CHANGING LV_AUF.
    IF LV_AUF IS INITIAL.
      EXIT.
    ENDIF.
    PERFORM GET_VALID_COMPONENT_FROM_MSEG USING LV_AUF
                                          CHANGING LV_CMP.
    IF LV_CMP IS INITIAL.
      EXIT.
    ENDIF.
    " SR hasil change grade (akhiran A/O): pakai batch asal (LICHA)
    CLEAR: LV_MAT, LV_LICHA.
    SELECT SINGLE MATNR LICHA INTO (LV_MAT, LV_LICHA) FROM MCH1
      WHERE CHARG = LV_CMP.
    LV_LEN = STRLEN( LV_MAT ) - 1.
    IF LV_MAT(2) = 'SR' AND LV_LEN >= 0 AND LV_LICHA IS NOT INITIAL
       AND ( LV_MAT+LV_LEN(1) = 'A' OR LV_MAT+LV_LEN(1) = 'O' ).
      LV_CMP = LV_LICHA.
    ENDIF.
    LV_SR = LV_CMP.
  ENDDO.
ENDFORM.                    "GET_MT_LOTS

*&---------------------------------------------------------------------*
*&      Form  GET_AVG_KEY
*&---------------------------------------------------------------------*
* Fix 19/10/2026 (QM04): kunci rata-rata per DO. Roll yang nilainya dari
* rata-rata sibling SR memakai lot perwakilan grup JR (GT_AVGKEY), roll
* lain tetap memakai INSLOT-nya sendiri (perilaku lama).
*----------------------------------------------------------------------*
FORM GET_AVG_KEY USING P_VBELN P_CHARG P_MIC P_INSLOT
                 CHANGING P_KEY TYPE QALS-PRUEFLOS.
  P_KEY = P_INSLOT.
  READ TABLE GT_AVGKEY INTO GS_AVGKEY
       WITH KEY VBELN = P_VBELN CHARG = P_CHARG MIC = P_MIC.
  IF SY-SUBRC = 0.
    P_KEY = GS_AVGKEY-KEYLOT.
  ENDIF.
ENDFORM.                    "GET_AVG_KEY
*&---------------------------------------------------------------------*
*&      Form  SR_SIBLING_LOTS
*&---------------------------------------------------------------------*
* Semua lot SR (Z04) satu JR dengan P_LOT1, termasuk P_LOT1/P_LOT2.
* 23/12/2026: dipindah dari GET_MIC supaya popup Insp. Lot ZQM003 memakai
* daftar sibling yang sama dengan perhitungan rata-rata.
*----------------------------------------------------------------------*
FORM SR_SIBLING_LOTS TABLES PT_LOTS STRUCTURE GS_SIBLOT
                     USING  P_LOT1 TYPE QALS-PRUEFLOS
                            P_LOT2 TYPE QALS-PRUEFLOS.
  DATA: LV_C0   TYPE CHARG_D,
        LV_SR0  TYPE CHARG_D,
        LV_JRC  TYPE CHARG_D,
        LV_NEWB TYPE CHARG_D,
        LV_TLOT TYPE QALS-PRUEFLOS,
        LT_SRX  TYPE TABLE OF ZQM_GET_BATCH_SR WITH HEADER LINE.

  REFRESH PT_LOTS.
  CLEAR LV_C0.
  SELECT SINGLE CHARG INTO LV_C0 FROM QALS
    WHERE PRUEFLOS = P_LOT1.
  PERFORM GET_ORIGINAL_BATCH USING LV_C0
                             CHANGING LV_SR0.
  CLEAR LV_JRC.
  PERFORM CACHED_JR_BY_SR USING LV_SR0
                           CHANGING LV_JRC.
  IF LV_JRC IS NOT INITIAL.
    PERFORM CACHED_SR_BY_JR TABLES LT_SRX
                           USING LV_JRC.
    LOOP AT LT_SRX.
      PERFORM GET_NEWEST_BATCH
        USING LT_SRX-CHARG CHANGING LV_NEWB.
      CLEAR LV_TLOT.
      SELECT SINGLE PRUEFLOS INTO LV_TLOT
        FROM QALS WHERE CHARG = LV_NEWB
          AND ART = 'Z04'.
      IF LV_TLOT IS NOT INITIAL.
        PT_LOTS-LOT = LV_TLOT.
        COLLECT PT_LOTS.
      ENDIF.
    ENDLOOP.
  ENDIF.
  PT_LOTS-LOT = P_LOT1.
  COLLECT PT_LOTS.
  IF P_LOT2 IS NOT INITIAL.
    PT_LOTS-LOT = P_LOT2.
    COLLECT PT_LOTS.
  ENDIF.
ENDFORM.                    "SR_SIBLING_LOTS
*&---------------------------------------------------------------------*
*&      Form  GET_BATCH_COL_CFG
*&  Kolom Batch List untuk 1 DO:
*&  1. Customer DO (LIKP-KUNAG, fallback LIKP-KUNNR)
*&  2. Group customer dari ZMAP_COA_GRP_CST
*&  3. Kolom aktif group dari ZMAP_COA_GRP_COL urut SEQ_NO
*&  4. Tanpa group / group tanpa kolom aktif -> group default:
*&     DO ZELF = EXP-G, selain itu = DOM-G
*&---------------------------------------------------------------------*
FORM GET_BATCH_COL_CFG USING    PV_VBELN TYPE LIKP-VBELN
                       CHANGING PT_CFG   TYPE STANDARD TABLE.
  DATA: LV_KUNNR TYPE KUNNR,
        LV_LFART TYPE LIKP-LFART,
        LV_GRP   TYPE ZMAP_COA_GRP_CST-COA_GRP.

  REFRESH PT_CFG.
  SELECT SINGLE KUNAG LFART INTO (LV_KUNNR, LV_LFART) FROM LIKP
    WHERE VBELN = PV_VBELN.
  IF LV_KUNNR IS INITIAL.
    SELECT SINGLE KUNNR INTO LV_KUNNR FROM LIKP
      WHERE VBELN = PV_VBELN.
  ENDIF.

  IF LV_KUNNR IS NOT INITIAL.
    SELECT SINGLE COA_GRP INTO LV_GRP FROM ZMAP_COA_GRP_CST
      WHERE KUNNR = LV_KUNNR.
  ENDIF.
  IF LV_GRP IS NOT INITIAL.
    SELECT * FROM ZMAP_COA_GRP_COL
      INTO TABLE PT_CFG
      WHERE COA_GRP = LV_GRP
        AND ACTIVE  = 'X'
      ORDER BY SEQ_NO ASCENDING.
  ENDIF.

  IF PT_CFG IS INITIAL.
    IF LV_LFART = 'ZELF'.
      LV_GRP = 'EXP-G'.
    ELSE.
      LV_GRP = 'DOM-G'.
    ENDIF.
    SELECT * FROM ZMAP_COA_GRP_COL
      INTO TABLE PT_CFG
      WHERE COA_GRP = LV_GRP
        AND ACTIVE  = 'X'
      ORDER BY SEQ_NO ASCENDING.
  ENDIF.
ENDFORM.                    "GET_BATCH_COL_CFG
*&---------------------------------------------------------------------*
*&      Form  ALIAS_RESOLVE
*&---------------------------------------------------------------------*
*       Alias COA (ZZALIAS): tentukan jalur tiap roll. Roll beralias
*       dikelompokkan per VBELN + material alias. Jalur alias hanya
*       dipakai kalau seluruh tipe produksi dalam kelompok lolos;
*       selain itu roll dicetak as-is per MATNR (fallback).
*----------------------------------------------------------------------*
FORM ALIAS_RESOLVE.
  TYPES: BEGIN OF TY_AMX,
           VBELN TYPE LIPS-VBELN,
           MATNR TYPE MARA-MATNR,
           AMAT  TYPE MARA-MATNR,
           NOAL  TYPE C,
         END OF TY_AMX.
  DATA: LT_AMX   TYPE STANDARD TABLE OF TY_AMX,
        LT_MIXG  TYPE STANDARD TABLE OF TY_AMX,
        LS_AMX   TYPE TY_AMX,
        LS_AMX2  TYPE TY_AMX,
        LV_ALIAS TYPE AUSP-ATWRT,
        LV_AMAT  TYPE MARA-MATNR,
        LV_KUNNR TYPE KUNNR,
        LV_STAT  TYPE C LENGTH 7,
        LV_CNT   TYPE I.

  REFRESH: GT_AROLL, GT_AGRP, GT_AMAP, GT_AMIC, GT_AMIC_B, GT_ALOG.

  " 1) Per roll: ZZALIAS -> material alias
  LOOP AT IT_DATA.
    CLEAR: GS_AROLL, LV_ALIAS, LV_AMAT.
    GS_AROLL-VBELN = IT_DATA-VBELN.
    GS_AROLL-POSNR = IT_DATA-POSNR.
    GS_AROLL-CHARG = IT_DATA-CHARG.
    GS_AROLL-MATNR = IT_DATA-MATNR.
    READ TABLE IT_INOB WITH KEY MATNR = IT_DATA-MATNR
                                CHARG = IT_DATA-CHARG BINARY SEARCH.
    IF SY-SUBRC = 0 AND GV_ATINN_ALIAS IS NOT INITIAL.
      READ TABLE IT_AUSP WITH KEY OBJEK = IT_INOB-OBJEK
                                  ATINN = GV_ATINN_ALIAS BINARY SEARCH.
      IF SY-SUBRC = 0.
        LV_ALIAS = IT_AUSP-ATWRT.
      ENDIF.
    ENDIF.
    GS_AROLL-ALIAS = LV_ALIAS.
    IF LV_ALIAS IS INITIAL.
      GS_AROLL-PATH = 'NOALIAS'.
    ELSE.
      PERFORM ALIAS_CONVERT USING LV_ALIAS IT_DATA-MATNR
                            CHANGING LV_AMAT.
      IF LV_AMAT IS INITIAL.
        GS_AROLL-PATH = 'NOCONV'.
      ELSE.
        GS_AROLL-AMAT = LV_AMAT.
        GS_AROLL-PATH = 'ALIAS'.
      ENDIF.
    ENDIF.
    INSERT GS_AROLL INTO TABLE GT_AROLL.
  ENDLOOP.

  " 2) MIXED: dalam 1 DO, 1 MATNR punya roll dengan material alias
  "    berbeda, atau campur roll beralias dengan roll tanpa alias /
  "    NOCONV. Semua roll MATNR itu dicetak per tipe produksi.
  LOOP AT GT_AROLL INTO GS_AROLL.
    CLEAR LS_AMX.
    LS_AMX-VBELN = GS_AROLL-VBELN.
    LS_AMX-MATNR = GS_AROLL-MATNR.
    IF GS_AROLL-PATH = 'ALIAS'.
      LS_AMX-AMAT = GS_AROLL-AMAT.
    ELSE.
      LS_AMX-NOAL = 'X'.
    ENDIF.
    APPEND LS_AMX TO LT_AMX.
  ENDLOOP.
  SORT LT_AMX BY VBELN MATNR AMAT NOAL.
  DELETE ADJACENT DUPLICATES FROM LT_AMX COMPARING ALL FIELDS.
  LOOP AT LT_AMX INTO LS_AMX WHERE AMAT IS NOT INITIAL.
    CLEAR LV_CNT.
    LOOP AT LT_AMX INTO LS_AMX2 WHERE VBELN = LS_AMX-VBELN
                                  AND MATNR = LS_AMX-MATNR.
      LV_CNT = LV_CNT + 1.
    ENDLOOP.
    IF LV_CNT > 1.
      APPEND LS_AMX TO LT_MIXG.
    ENDIF.
  ENDLOOP.
  LOOP AT LT_MIXG INTO LS_AMX.
    LOOP AT GT_AROLL INTO GS_AROLL WHERE VBELN = LS_AMX-VBELN
                                     AND MATNR = LS_AMX-MATNR.
      GS_AROLL-PATH = 'MIXED'.
      MODIFY GT_AROLL FROM GS_AROLL TRANSPORTING PATH.
    ENDLOOP.
  ENDLOOP.

  " 3) Per kelompok VBELN + material alias
  LOOP AT GT_AROLL INTO GS_AROLL WHERE PATH = 'ALIAS'.
    READ TABLE GT_AGRP TRANSPORTING NO FIELDS
      WITH TABLE KEY VBELN = GS_AROLL-VBELN AMAT = GS_AROLL-AMAT.
    CHECK SY-SUBRC <> 0.
    CLEAR: GS_AGRP, LV_STAT.
    GS_AGRP-VBELN = GS_AROLL-VBELN.
    GS_AGRP-AMAT  = GS_AROLL-AMAT.
    GS_AGRP-ALIAS = GS_AROLL-ALIAS.
    READ TABLE LT_MIXG TRANSPORTING NO FIELDS
      WITH KEY VBELN = GS_AROLL-VBELN AMAT = GS_AROLL-AMAT.
    IF SY-SUBRC = 0.
      LV_STAT = 'MIXED'.
    ENDIF.
    IF LV_STAT IS INITIAL.
      CLEAR LV_KUNNR.
      SELECT SINGLE KUNAG INTO LV_KUNNR FROM LIKP
        WHERE VBELN = GS_AROLL-VBELN.
      PERFORM ALIAS_READ_MAP USING GS_AGRP-VBELN GS_AGRP-AMAT LV_KUNNR
                             CHANGING LV_STAT.
    ENDIF.
    IF LV_STAT IS INITIAL.
      PERFORM ALIAS_TRANSLATE_GROUP USING GS_AGRP-VBELN GS_AGRP-AMAT
                                    CHANGING LV_STAT GS_AGRP-NMAT.
    ENDIF.
    IF LV_STAT IS INITIAL.
      GS_AGRP-STATUS = 'ALIAS'.
    ELSE.
      GS_AGRP-STATUS = LV_STAT.
    ENDIF.
    INSERT GS_AGRP INTO TABLE GT_AGRP.
  ENDLOOP.

  " 4) Status kelompok berlaku untuk semua roll kelompok itu
  LOOP AT GT_AROLL INTO GS_AROLL WHERE PATH = 'ALIAS'.
    READ TABLE GT_AGRP INTO GS_AGRP
      WITH TABLE KEY VBELN = GS_AROLL-VBELN AMAT = GS_AROLL-AMAT.
    IF SY-SUBRC = 0 AND GS_AGRP-STATUS <> 'ALIAS'.
      GS_AROLL-PATH = GS_AGRP-STATUS.
      MODIFY GT_AROLL FROM GS_AROLL TRANSPORTING PATH.
    ENDIF.
  ENDLOOP.

  " 5) Buang data kelompok fallback, index balik untuk relabel MIC
  LOOP AT GT_AGRP INTO GS_AGRP WHERE STATUS <> 'ALIAS'.
    DELETE GT_AMIC WHERE VBELN = GS_AGRP-VBELN AND AMAT = GS_AGRP-AMAT.
    DELETE GT_AMAP WHERE VBELN = GS_AGRP-VBELN
                     AND MATNR = GS_AGRP-AMAT.
  ENDLOOP.
  GT_AMIC_B[] = GT_AMIC[].
ENDFORM.                    " ALIAS_RESOLVE
*&---------------------------------------------------------------------*
*&      Form  ALIAS_CONVERT
*&---------------------------------------------------------------------*
*       Alias -> material alias (1 alias = 1 material alias).
*       a) ZZCODE: teks nilai (CAWNT-ATWTB) = alias -> kode 3 huruf,
*          material = MATNR(2) + kode + karakter terakhir MATNR.
*       b) Cadangan MAKT: awalan teks material batch + alias.
*----------------------------------------------------------------------*
FORM ALIAS_CONVERT USING    P_ALIAS TYPE AUSP-ATWRT
                            P_MATNR TYPE MARA-MATNR
                   CHANGING P_AMAT  TYPE MARA-MATNR.
  DATA: LS_CV    TYPE TY_ACONV,
        LV_PFX   TYPE C LENGTH 2,
        LV_LAST  TYPE C LENGTH 1,
        LV_LEN   TYPE I,
        LV_ATZHL TYPE CAWN-ATZHL,
        LV_CODE  TYPE CAWN-ATWRT,
        LV_CMAT  TYPE MARA-MATNR,
        LV_MAKTX TYPE MAKT-MAKTX,
        LV_MAKTG TYPE MAKT-MAKTG,
        LV_LK    TYPE MAKT-MATNR,
        LV_T1    TYPE STRING,
        LV_T2    TYPE STRING,
        LV_S1    TYPE STRING.

  CLEAR P_AMAT.
  LV_LEN = STRLEN( P_MATNR ) - 1.
  IF LV_LEN < 2.
    RETURN.
  ENDIF.
  LV_PFX  = P_MATNR(2).
  LV_LAST = P_MATNR+LV_LEN(1).
  READ TABLE GT_ACONV INTO LS_CV
    WITH TABLE KEY ALIAS = P_ALIAS PFX = LV_PFX LAST = LV_LAST.
  IF SY-SUBRC = 0.
    P_AMAT = LS_CV-AMAT.
    RETURN.
  ENDIF.

  SELECT SINGLE ATZHL INTO LV_ATZHL FROM CAWNT
    WHERE ATINN = ATINN_CODE
      AND ATWTB = P_ALIAS.
  IF SY-SUBRC = 0.
    SELECT SINGLE ATWRT INTO LV_CODE FROM CAWN
      WHERE ATINN = ATINN_CODE
        AND ATZHL = LV_ATZHL.
    IF LV_CODE IS NOT INITIAL.
      CONCATENATE LV_PFX LV_CODE LV_LAST INTO LV_CMAT.
      SELECT SINGLE MATNR INTO P_AMAT FROM MARA
        WHERE MATNR = LV_CMAT.
      IF SY-SUBRC <> 0.
        CLEAR P_AMAT.
      ENDIF.
    ENDIF.
  ENDIF.

  IF P_AMAT IS INITIAL.
    SELECT SINGLE MAKTX INTO LV_MAKTX FROM MAKT
      WHERE MATNR = P_MATNR AND SPRAS = 'E'.
    LV_T1 = LV_MAKTX.
    CLEAR LV_T2.
    FIND REGEX '^(.*\s)\S+\s*$' IN LV_T1 SUBMATCHES LV_T2.
    IF LV_T2 IS NOT INITIAL.
      LV_S1 = P_ALIAS.
      CONDENSE LV_S1.
      CONCATENATE LV_T2 LV_S1 INTO LV_T2 RESPECTING BLANKS.
      TRANSLATE LV_T2 TO UPPER CASE.
      LV_MAKTG = LV_T2.
      CONCATENATE LV_PFX '%' INTO LV_LK.
      SELECT SINGLE MATNR INTO P_AMAT FROM MAKT
        WHERE MAKTG = LV_MAKTG
          AND SPRAS = 'E'
          AND MATNR LIKE LV_LK.
      IF SY-SUBRC <> 0.
        CLEAR P_AMAT.
      ENDIF.
    ENDIF.
  ENDIF.

  CLEAR LS_CV.
  LS_CV-ALIAS = P_ALIAS.
  LS_CV-PFX   = LV_PFX.
  LS_CV-LAST  = LV_LAST.
  LS_CV-AMAT  = P_AMAT.
  INSERT LS_CV INTO TABLE GT_ACONV.
ENDFORM.                    " ALIAS_CONVERT
*&---------------------------------------------------------------------*
*&      Form  ALIAS_READ_MAP
*&---------------------------------------------------------------------*
*       Mapping material alias (umum + override customer, aturan merge
*       sama dengan mapping as-is). Hasil ke GT_AMAP per VBELN + AMAT.
*----------------------------------------------------------------------*
FORM ALIAS_READ_MAP USING    P_VBELN TYPE LIPS-VBELN
                             P_AMAT  TYPE MARA-MATNR
                             P_KUNNR TYPE KUNNR
                    CHANGING P_STAT.
  DATA: LT_GEN   LIKE IT_ZMAP OCCURS 0 WITH HEADER LINE,
        LT_CUS   LIKE IT_ZMAP OCCURS 0 WITH HEADER LINE,
        LV_IX    TYPE SY-TABIX,
        LV_QTFND TYPE C LENGTH 1.

  SELECT MATNR MIC KUNNR METHOD MAPPING UOM MIC_DESC
         LOWER_LIMIT UPPER_LIMIT SEQ_NO
    INTO CORRESPONDING FIELDS OF TABLE LT_GEN
    FROM ZMAP_COA
    WHERE MATNR    = P_AMAT
      AND KUNNR    = ' '
      AND DELETION NE 'X'.
  IF P_KUNNR IS NOT INITIAL.
    SELECT MATNR MIC KUNNR METHOD MAPPING UOM MIC_DESC
           LOWER_LIMIT UPPER_LIMIT SEQ_NO
      INTO CORRESPONDING FIELDS OF TABLE LT_CUS
      FROM ZMAP_COA
      WHERE MATNR    = P_AMAT
        AND KUNNR    = P_KUNNR
        AND DELETION NE 'X'.
  ENDIF.
  " 08/12/2026: mapping customer berdiri sendiri (sama dgn as-is)
  IF LT_CUS[] IS NOT INITIAL.
    LT_GEN[] = LT_CUS[].
  ENDIF.
  SORT LT_GEN BY MIC ASCENDING.
  DELETE ADJACENT DUPLICATES FROM LT_GEN COMPARING MIC.

  IF LT_GEN[] IS INITIAL.
    P_STAT = 'NOMAP'.
    RETURN.
  ENDIF.
  LOOP AT LT_GEN.
    CLEAR GT_AMAP.
    MOVE-CORRESPONDING LT_GEN TO GT_AMAP.
    GT_AMAP-VBELN = P_VBELN.
    GT_AMAP-MATNR = P_AMAT.
    " Deskripsi COA = deskripsi MIC alias (bukan teks MIC batch)
    IF GT_AMAP-MIC_DESC IS INITIAL.
      PERFORM GET_QPMT_LATEST USING GT_AMAP-MIC ''
                              CHANGING GT_AMAP-MIC_DESC LV_QTFND.
    ENDIF.
    APPEND GT_AMAP.
  ENDLOOP.
ENDFORM.                    " ALIAS_READ_MAP
*&---------------------------------------------------------------------*
*&      Form  ALIAS_LOAD_PLAN
*&---------------------------------------------------------------------*
*       Kamus MIC inspection plan material + JR pasangannya (cache)
*----------------------------------------------------------------------*
FORM ALIAS_LOAD_PLAN USING P_MATNR TYPE MARA-MATNR.
  TYPES: BEGIN OF TY_PM,
           MIC  TYPE PLMK-VERWMERKM,
           DESC TYPE PLMK-KURZTEXT,
         END OF TY_PM.
  DATA: LT_PM TYPE STANDARD TABLE OF TY_PM,
        LS_PM TYPE TY_PM,
        LS_PL TYPE TY_APLAN,
        LV_JR TYPE MARA-MATNR.

  READ TABLE GT_APLAN_DONE TRANSPORTING NO FIELDS
    WITH TABLE KEY TABLE_LINE = P_MATNR.
  IF SY-SUBRC = 0.
    RETURN.
  ENDIF.
  INSERT P_MATNR INTO TABLE GT_APLAN_DONE.
  LV_JR = P_MATNR.
  LV_JR(2) = 'JR'.
  SELECT DISTINCT PLMK~VERWMERKM PLMK~KURZTEXT
    INTO TABLE LT_PM
    FROM MAPL INNER JOIN PLMK
      ON PLMK~PLNTY = MAPL~PLNTY AND PLMK~PLNNR = MAPL~PLNNR
    WHERE ( MAPL~MATNR = P_MATNR OR MAPL~MATNR = LV_JR )
      AND MAPL~PLNTY = 'Q'
      AND MAPL~LOEKZ = ' '
      AND PLMK~LOEKZ = ' '.
  LOOP AT LT_PM INTO LS_PM WHERE MIC IS NOT INITIAL.
    CLEAR LS_PL.
    LS_PL-MATNR = P_MATNR.
    LS_PL-MIC   = LS_PM-MIC.
    LS_PL-DESC  = LS_PM-DESC.
    INSERT LS_PL INTO TABLE GT_APLAN.
  ENDLOOP.
ENDFORM.                    " ALIAS_LOAD_PLAN
*&---------------------------------------------------------------------*
*&      Form  ALIAS_NORM_DESC
*&---------------------------------------------------------------------*
*       Deskripsi MIC tanpa spasi, huruf besar (untuk banding teks)
*----------------------------------------------------------------------*
FORM ALIAS_NORM_DESC USING    P_MATNR TYPE MARA-MATNR
                              P_MIC   TYPE QPMK-MKMNR
                     CHANGING P_TXT   TYPE STRING.
  DATA: LS_PL    TYPE TY_APLAN,
        LV_TXT   TYPE QPMT-KURZTEXT,
        LV_QTFND TYPE C LENGTH 1.

  CLEAR P_TXT.
  READ TABLE GT_APLAN INTO LS_PL
    WITH TABLE KEY MATNR = P_MATNR MIC = P_MIC.
  IF SY-SUBRC = 0.
    LV_TXT = LS_PL-DESC.
  ENDIF.
  IF LV_TXT IS INITIAL.
    PERFORM GET_QPMT_LATEST USING P_MIC ''
                            CHANGING LV_TXT LV_QTFND.
  ENDIF.
  P_TXT = LV_TXT.
  CONDENSE P_TXT NO-GAPS.
  TRANSLATE P_TXT TO UPPER CASE.
ENDFORM.                    " ALIAS_NORM_DESC
*&---------------------------------------------------------------------*
*&      Form  ALIAS_TRANSLATE_GROUP
*&---------------------------------------------------------------------*
*       MIC mapping alias -> MIC batch per tipe produksi (plan):
*       EXACT -> RULE -> SUFFIX -> DESC (level S/P/A sama) -> NONE.
*       Satu NONE (atau 2 MIC alias ke MIC batch yang sama) = seluruh
*       kelompok fallback.
*----------------------------------------------------------------------*
FORM ALIAS_TRANSLATE_GROUP USING    P_VBELN TYPE LIPS-VBELN
                                    P_AMAT  TYPE MARA-MATNR
                           CHANGING P_STAT
                                    P_NMAT  TYPE I.
  DATA: LT_MAT  TYPE STANDARD TABLE OF MARA-MATNR,
        LV_MAT  TYPE MARA-MATNR,
        LS_AR   TYPE TY_AROLL,
        LS_PL   TYPE TY_APLAN,
        LS_DUP  TYPE TY_AMIC,
        LV_AMIC TYPE QPMK-MKMNR,
        LV_NEW  TYPE QPMK-MKMNR,
        LV_HOW  TYPE C LENGTH 6,
        LV_HIT  TYPE I,
        LV_ADSC TYPE STRING,
        LV_BDSC TYPE STRING,
        LV_LOG  TYPE STRING,
        LV_ZMIC TYPE ZMAP_COA-MIC,
        LV_AKUN TYPE LIKP-KUNAG.
  SELECT SINGLE KUNAG INTO LV_AKUN FROM LIKP WHERE VBELN = P_VBELN.

  LOOP AT GT_AROLL INTO LS_AR WHERE VBELN = P_VBELN
                                AND AMAT  = P_AMAT
                                AND PATH  = 'ALIAS'.
    APPEND LS_AR-MATNR TO LT_MAT.
  ENDLOOP.
  SORT LT_MAT.
  DELETE ADJACENT DUPLICATES FROM LT_MAT.
  DESCRIBE TABLE LT_MAT LINES P_NMAT.
  PERFORM ALIAS_LOAD_PLAN USING P_AMAT.

  LOOP AT LT_MAT INTO LV_MAT.
    PERFORM ALIAS_LOAD_PLAN USING LV_MAT.
    LOOP AT GT_AMAP WHERE VBELN = P_VBELN AND MATNR = P_AMAT.
      CLEAR: LV_NEW, LV_HOW, LV_HIT, GS_AMIC.
      LV_AMIC = GT_AMAP-MIC.
      READ TABLE GT_APLAN INTO LS_PL
        WITH TABLE KEY MATNR = LV_MAT MIC = LV_AMIC.
      IF SY-SUBRC = 0.
        LV_NEW = LV_AMIC.
        LV_HOW = 'EXACT'.
      ENDIF.
      " 17/12/2026 MZOB-18: MIC alias yang juga ada di mapping COA
      " material batch sendiri (umum/customer), mis. MIC base film
      " PW18*, dipakai apa adanya walau tidak ada di plan SR/JR.
      IF LV_NEW IS INITIAL.
        SELECT SINGLE MIC INTO LV_ZMIC FROM ZMAP_COA
          WHERE MATNR = LV_MAT
            AND MIC   = LV_AMIC
            AND ( KUNNR = LV_AKUN OR KUNNR = ' ' )
            AND DELETION NE 'X'.
        IF SY-SUBRC = 0.
          LV_NEW = LV_AMIC.
          LV_HOW = 'MAP'.
        ENDIF.
      ENDIF.
      IF LV_NEW IS NOT INITIAL.
      ELSEIF STRLEN( LV_AMIC ) = 8.
        CONCATENATE LV_AMIC(1) LV_MAT+2(3) LV_AMIC+4(4) INTO LV_NEW.
        READ TABLE GT_APLAN INTO LS_PL
          WITH TABLE KEY MATNR = LV_MAT MIC = LV_NEW.
        IF SY-SUBRC = 0.
          LV_HOW = 'RULE'.
        ELSE.
          CLEAR LV_NEW.
          LOOP AT GT_APLAN INTO LS_PL WHERE MATNR = LV_MAT.
            IF STRLEN( LS_PL-MIC ) = 8 AND
               LS_PL-MIC(1) = LV_AMIC(1) AND
               LS_PL-MIC+4(4) = LV_AMIC+4(4).
              LV_HIT = LV_HIT + 1.
              LV_NEW = LS_PL-MIC.
            ENDIF.
          ENDLOOP.
          IF LV_HIT = 1.
            LV_HOW = 'SUFFIX'.
          ELSE.
            CLEAR LV_NEW.
          ENDIF.
        ENDIF.
      ENDIF.
      IF LV_NEW IS INITIAL.
        PERFORM ALIAS_NORM_DESC USING P_AMAT LV_AMIC CHANGING LV_ADSC.
        CLEAR LV_HIT.
        LOOP AT GT_APLAN INTO LS_PL WHERE MATNR = LV_MAT.
          CHECK LS_PL-MIC(1) = LV_AMIC(1).
          LV_BDSC = LS_PL-DESC.
          CONDENSE LV_BDSC NO-GAPS.
          TRANSLATE LV_BDSC TO UPPER CASE.
          IF LV_ADSC IS NOT INITIAL AND LV_ADSC = LV_BDSC.
            LV_HIT = LV_HIT + 1.
            LV_NEW = LS_PL-MIC.
          ENDIF.
        ENDLOOP.
        IF LV_HIT = 1.
          LV_HOW = 'DESC'.
        ELSE.
          CLEAR LV_NEW.
        ENDIF.
      ENDIF.

      GS_AMIC-VBELN = P_VBELN.
      GS_AMIC-AMAT  = P_AMAT.
      GS_AMIC-MATNR = LV_MAT.
      GS_AMIC-AMIC  = LV_AMIC.
      GS_AMIC-BMIC  = LV_NEW.
      GS_AMIC-HOW   = LV_HOW.
      IF LV_NEW IS INITIAL.
        GS_AMIC-HOW = 'NONE'.
        P_STAT = 'NONE'.
        CONCATENATE P_VBELN P_AMAT LV_MAT LV_AMIC 'NONE'
          INTO LV_LOG SEPARATED BY '|'.
        APPEND LV_LOG TO GT_ALOG.
      ELSE.
        LOOP AT GT_AMIC INTO LS_DUP WHERE VBELN = P_VBELN
                                      AND AMAT  = P_AMAT
                                      AND MATNR = LV_MAT
                                      AND BMIC  = LV_NEW.
          P_STAT = 'NONE'.
          CONCATENATE P_VBELN P_AMAT LV_MAT LV_AMIC LV_NEW 'DUPLIKAT'
            INTO LV_LOG SEPARATED BY '|'.
          APPEND LV_LOG TO GT_ALOG.
          EXIT.
        ENDLOOP.
        IF LV_HOW = 'RULE' OR LV_HOW = 'SUFFIX'.
          PERFORM ALIAS_NORM_DESC USING P_AMAT LV_AMIC CHANGING LV_ADSC.
          PERFORM ALIAS_NORM_DESC USING LV_MAT LV_NEW CHANGING LV_BDSC.
          IF LV_ADSC IS NOT INITIAL AND LV_BDSC IS NOT INITIAL
             AND LV_ADSC <> LV_BDSC.
            GS_AMIC-CHK = 'X'.
          ENDIF.
        ENDIF.
      ENDIF.
      INSERT GS_AMIC INTO TABLE GT_AMIC.
    ENDLOOP.
  ENDLOOP.
ENDFORM.                    " ALIAS_TRANSLATE_GROUP
*&---------------------------------------------------------------------*
*&      Form  ALIAS_FILL_ZMAP
*&---------------------------------------------------------------------*
*       IT_ZMAP untuk roll jalur alias: baris mapping material alias
*       dengan MIC sudah diterjemahkan ke MIC batch, supaya
*       GET_TRACED_LOTS / GET_MIC membaca lot dengan MIC batch.
*----------------------------------------------------------------------*
FORM ALIAS_FILL_ZMAP USING P_VBELN TYPE LIPS-VBELN
                           P_AMAT  TYPE MARA-MATNR
                           P_MATNR TYPE MARA-MATNR.
  CLEAR IT_ZMAP.
  REFRESH IT_ZMAP.
  LOOP AT GT_AMIC INTO GS_AMIC WHERE VBELN = P_VBELN
                                 AND AMAT  = P_AMAT
                                 AND MATNR = P_MATNR.
    READ TABLE GT_AMAP WITH KEY VBELN = P_VBELN
                                MATNR = P_AMAT
                                MIC   = GS_AMIC-AMIC.
    CHECK SY-SUBRC = 0.
    CLEAR IT_ZMAP.
    MOVE-CORRESPONDING GT_AMAP TO IT_ZMAP.
    IT_ZMAP-MATNR = P_MATNR.
    IT_ZMAP-MIC   = GS_AMIC-BMIC.
    APPEND IT_ZMAP.
  ENDLOOP.
  SORT IT_ZMAP BY MIC ASCENDING.
ENDFORM.                    " ALIAS_FILL_ZMAP
*&---------------------------------------------------------------------*
*&      Form  ALIAS_APPLY_LIMIT
*&---------------------------------------------------------------------*
*       Opsi D (keputusan QA 17.11.2026): upper/lower dari master
*       data material asli roll wakil, sama dengan cetak as-is:
*       ZMAP_COA material asli (umum, ditimpa customer bila diisi)
*       untuk MIC asli batch; sisi kosong = spec lot (QAMV),
*       tanpa lot = spec master MIC asli (QPMK).
*       Dalam 1 alias spec material asli pasti sama (info QA).
*----------------------------------------------------------------------*
FORM ALIAS_APPLY_LIMIT CHANGING PS_DATA LIKE IT_DATA.
  DATA: LV_KUN  TYPE LIKP-KUNAG,
        LV_LOW  TYPE ZMAP_COA-LOWER_LIMIT,
        LV_UPP  TYPE ZMAP_COA-UPPER_LIMIT,
        LV_CLOW TYPE ZMAP_COA-LOWER_LIMIT,
        LV_CUPP TYPE ZMAP_COA-UPPER_LIMIT.
  DATA: LV_MIN   TYPE QPMK-TOLERANZUN,
        LV_MAX   TYPE QPMK-TOLERANZOB,
        LV_DEC   TYPE I,
        LV_UOM   TYPE C LENGTH 30,
        LS_PLMK  TYPE PLMK,
        LV_PLFND TYPE C LENGTH 1,
        LS_QPMK  TYPE QPMK,
        LV_QMFND TYPE C LENGTH 1,
        LV_FND   TYPE C LENGTH 1,
        LV_NOINS TYPE QALS-PRUEFLOS,
        LS_AML   TYPE TY_AMIC,
        LV_LMIC  TYPE ZMAP_COA-MIC.
  CHECK PS_DATA-COA_PATH = 'ALIAS'.
  CHECK PS_DATA-BATCH_MIC IS NOT INITIAL.
  CLEAR: LV_KUN, LV_LOW, LV_UPP, LV_CLOW, LV_CUPP.
  " 23/12/2026 (DO PRD 0085461242): MIC kunci mapping = MIC material
  " asli hasil terjemahan alias (GT_AMIC), bukan MIC lot. BATCH_MIC bisa
  " MIC material lain bila lot lintas material (XMAT/TTA), sehingga
  " limit mapping tidak ketemu dan jatuh ke spec lot.
  LV_LMIC = PS_DATA-BATCH_MIC.
  READ TABLE GT_AMIC INTO LS_AML
    WITH KEY VBELN = PS_DATA-VBELN
             AMAT  = PS_DATA-COA_MAT
             MATNR = PS_DATA-MATNR
             AMIC  = PS_DATA-MIC.
  IF SY-SUBRC = 0 AND LS_AML-BMIC IS NOT INITIAL.
    LV_LMIC = LS_AML-BMIC.
  ENDIF.
  " Tanpa lot: spec dari plan (PLMK) lalu master QPMK terbaru
  IF PS_DATA-INSLOT IS INITIAL.
    CLEAR: LV_MIN, LV_MAX, LV_FND, LV_NOINS.
    PERFORM GET_PLAN_MIC USING LV_NOINS PS_DATA-BATCH_MIC ''
                               PS_DATA-MATNR PS_DATA-WERKS
                         CHANGING LS_PLMK LV_PLFND.
    IF LV_PLFND = 'X'.
      LV_MIN = LS_PLMK-TOLERANZUN.
      LV_MAX = LS_PLMK-TOLERANZOB.
      LV_FND = 'X'.
    ELSE.
      PERFORM GET_QPMK_LATEST USING PS_DATA-BATCH_MIC PS_DATA-WERKS
                              CHANGING LS_QPMK LV_QMFND.
      IF LV_QMFND = 'X'.
        LV_MIN = LS_QPMK-TOLERANZUN.
        LV_MAX = LS_QPMK-TOLERANZOB.
        LV_FND = 'X'.
      ENDIF.
    ENDIF.
    IF LV_FND = 'X'.
      PERFORM MICFMT USING PS_DATA-BATCH_MIC PS_DATA-WERKS
              CHANGING LV_DEC LV_UOM.
      WRITE LV_MIN TO PS_DATA-MICMIN EXPONENT 0
        DECIMALS LV_DEC LEFT-JUSTIFIED.
      WRITE LV_MAX TO PS_DATA-MICMAX EXPONENT 0
        DECIMALS LV_DEC LEFT-JUSTIFIED.
      PS_DATA-RAW_MICMIN = LV_MIN.
      PS_DATA-RAW_MICMAX = LV_MAX.
    ENDIF.
  ENDIF.
  SELECT SINGLE KUNAG INTO LV_KUN FROM LIKP
    WHERE VBELN = PS_DATA-VBELN.
  " 08/12/2026: mapping customer berdiri sendiri (tanpa limit umum)
  DATA LV_ALCUS TYPE C.
  PERFORM CUS_MAP_ON USING PS_DATA-MATNR LV_KUN CHANGING LV_ALCUS.
  IF LV_ALCUS IS INITIAL.
    SELECT SINGLE LOWER_LIMIT UPPER_LIMIT INTO (LV_LOW, LV_UPP)
      FROM ZMAP_COA
      WHERE MATNR    = PS_DATA-MATNR
        AND MIC      = LV_LMIC
        AND KUNNR    = ' '
        AND DELETION NE 'X'.
  ENDIF.
  IF LV_KUN IS NOT INITIAL.
    SELECT SINGLE LOWER_LIMIT UPPER_LIMIT INTO (LV_CLOW, LV_CUPP)
      FROM ZMAP_COA
      WHERE MATNR    = PS_DATA-MATNR
        AND MIC      = LV_LMIC
        AND KUNNR    = LV_KUN
        AND DELETION NE 'X'.
    IF SY-SUBRC = 0.
      IF LV_CLOW IS NOT INITIAL.
        LV_LOW = LV_CLOW.
      ENDIF.
      IF LV_CUPP IS NOT INITIAL.
        LV_UPP = LV_CUPP.
      ENDIF.
    ENDIF.
  ENDIF.
  IF LV_LOW IS NOT INITIAL.
    PS_DATA-MICMIN = LV_LOW.
    PERFORM PARSE_LIMIT_TO_RAW USING LV_LOW
      CHANGING PS_DATA-RAW_MICMIN.
  ENDIF.
  IF LV_UPP IS NOT INITIAL.
    PS_DATA-MICMAX = LV_UPP.
    PERFORM PARSE_LIMIT_TO_RAW USING LV_UPP
      CHANGING PS_DATA-RAW_MICMAX.
  ENDIF.
ENDFORM.                    " ALIAS_APPLY_LIMIT
*&---------------------------------------------------------------------*
*&      Form  ALIAS_MESSAGE
*&---------------------------------------------------------------------*
*       Info jalur alias setelah GET_DATA
*----------------------------------------------------------------------*
FORM ALIAS_MESSAGE.
  DATA: LV_MSG TYPE STRING,
        LV_TXT TYPE STRING,
        LV_NC  TYPE C LENGTH 10,
        LV_N   TYPE I.

  LOOP AT GT_AGRP INTO GS_AGRP.
    LV_N = LV_N + 1.
    CHECK LV_N = 1.
    IF GS_AGRP-STATUS = 'ALIAS'.
      WRITE GS_AGRP-NMAT TO LV_NC LEFT-JUSTIFIED.
      CONCATENATE 'COA gabungan alias' GS_AGRP-ALIAS
                  GS_AGRP-AMAT LV_NC 'tipe produksi'
        INTO LV_MSG SEPARATED BY SPACE.
    ELSE.
      CONCATENATE 'Alias' GS_AGRP-ALIAS 'dicetak per tipe produksi:'
                  GS_AGRP-STATUS
        INTO LV_MSG SEPARATED BY SPACE.
    ENDIF.
  ENDLOOP.
  IF LV_N = 0.
    LOOP AT GT_AROLL INTO GS_AROLL WHERE PATH = 'NOCONV'
                                     OR PATH = 'MIXED'.
      CONCATENATE 'Alias' GS_AROLL-ALIAS 'dicetak per tipe produksi:'
                  GS_AROLL-PATH
        INTO LV_MSG SEPARATED BY SPACE.
      LV_N = 1.
      EXIT.
    ENDLOOP.
  ELSEIF LV_N > 1.
    LV_N = LV_N - 1.
    WRITE LV_N TO LV_NC LEFT-JUSTIFIED.
    CONCATENATE '(+' LV_NC 'kelompok alias lain)' INTO LV_TXT.
    CONCATENATE LV_MSG LV_TXT INTO LV_MSG SEPARATED BY SPACE.
  ENDIF.
  IF LV_MSG IS NOT INITIAL.
    MESSAGE LV_MSG TYPE 'S'.
  ENDIF.
ENDFORM.                    " ALIAS_MESSAGE
*&---------------------------------------------------------------------*
*&      Form  TTA_CHECK
*&---------------------------------------------------------------------*
*       Roll outsource TTA: batch berawalan 9 DAN Z3 (token pertama
*       ZZNOMORROLL atau ZZPRODLINE). Keputusan QA 17.11.2026.
*----------------------------------------------------------------------*
FORM TTA_CHECK USING    P_MATNR P_CHARG P_NOMSR
               CHANGING P_TTA.
  DATA: LV_T1  TYPE STRING,
        LV_T2  TYPE STRING,
        LV_NM  TYPE STRING,
        LV_OBJ TYPE INOB-OBJEK,
        LV_CU  TYPE INOB-CUOBJ,
        LV_OB2 TYPE AUSP-OBJEK,
        LV_PL  TYPE AUSP-ATWRT,
        LV_RL  TYPE AUSP-ATWRT.
  CLEAR P_TTA.
  CHECK P_CHARG IS NOT INITIAL.
  CHECK P_CHARG(1) = '9'.
  LV_NM = P_NOMSR.
  IF GV_ATINN_PLINE IS INITIAL.
    CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
      EXPORTING
        INPUT  = 'ZZPRODLINE'
      IMPORTING
        OUTPUT = GV_ATINN_PLINE.
  ENDIF.
  LV_OBJ = P_MATNR.
  LV_OBJ+18 = P_CHARG.
  SELECT SINGLE CUOBJ INTO LV_CU FROM INOB
    WHERE KLART = '023'
      AND OBTAB = 'MCH1'
      AND OBJEK = LV_OBJ.
  CHECK SY-SUBRC = 0.
  LV_OB2 = LV_CU.
  IF LV_NM IS INITIAL.
    SELECT SINGLE ATWRT INTO LV_RL FROM AUSP
      WHERE OBJEK = LV_OB2
        AND ATINN = ATINN_ROLL
        AND KLART = '023'.
    LV_NM = LV_RL.
  ENDIF.
  SPLIT LV_NM AT SPACE INTO LV_T1 LV_T2.
  IF LV_T1 = 'Z3'.
    P_TTA = 'X'.
    RETURN.
  ENDIF.
  SELECT SINGLE ATWRT INTO LV_PL FROM AUSP
    WHERE OBJEK = LV_OB2
      AND ATINN = GV_ATINN_PLINE
      AND KLART = '023'.
  IF LV_PL = 'Z3'.
    P_TTA = 'X'.
  ENDIF.
ENDFORM.                    " TTA_CHECK
*&---------------------------------------------------------------------*
*&      Form  TTA_TRACE
*&---------------------------------------------------------------------*
*       Sama dengan ZEQM015 (ZQMR_TRACEABILITY_TR_TTE UPDATEDATA):
*       - GR 101 sah: pasangan batal dibuang, ambil yang paling awal
*       - order gabungan lewat AFPO-MILL_OC_AUFNR_U, komponen AUFM 261
*       - batch SR: MCH1-LICHA -> MSEG 601 (antar plant)
*       - GR tanpa order (SUBCONTRACT): MSEG 543 di dokumen GR itu
*       Batch hasil = SR TTA (lot Z04 = SR Base Film, boleh kosong),
*       lalu naik ke JR material I (lot Z02/Z03 = JR Base Film).
*       Tidak ketemu -> lot base film tidak diubah.
*----------------------------------------------------------------------*
FORM TTA_TRACE USING    P_MATNR P_CHARG
               CHANGING P_SRB P_SRLOT P_JRB P_JRLOT
                        P_SRMAT P_JRMAT.
  TYPES: BEGIN OF LTY_CMP,
           MATNR TYPE AUFM-MATNR,
           CHARG TYPE AUFM-CHARG,
         END OF LTY_CMP.
  DATA: LT_CMP TYPE STANDARD TABLE OF LTY_CMP,
        LS_CMP TYPE LTY_CMP,
        LV_AUF TYPE MSEG-AUFNR,
        LV_MBL TYPE MSEG-MBLNR,
        LV_DT  TYPE MKPF-CPUDT,
        LV_CMB TYPE AFPO-AUFNR,
        LV_TB  TYPE MSEG-CHARG,
        LV_TM  TYPE MSEG-MATNR,
        LV_B   TYPE MSEG-CHARG,
        LV_BM  TYPE MSEG-MATNR,
        LV_JM  TYPE MSEG-MATNR,
        LV_JC  TYPE MSEG-CHARG,
        LV_LOT TYPE QALS-PRUEFLOS,
        LV_L   TYPE I.
* Roll sendiri: vendor batch (601) / subcontract (543)
  PERFORM TTA_SRC USING P_MATNR P_CHARG CHANGING LV_TM LV_TB.
  IF LV_TB IS INITIAL.
*   Roll -> order -> komponen 261 -> vendor batch / subcontract
    PERFORM TTA_GR101 USING P_MATNR P_CHARG
                      CHANGING LV_AUF LV_MBL LV_DT.
    CHECK LV_AUF IS NOT INITIAL.
    PERFORM TTA_COMBINE USING LV_AUF CHANGING LV_CMB.
    SELECT MATNR CHARG INTO TABLE LT_CMP FROM AUFM
      WHERE AUFNR = LV_CMB
        AND BWART = '261'.
    SORT LT_CMP BY MATNR CHARG.
    DELETE ADJACENT DUPLICATES FROM LT_CMP COMPARING MATNR CHARG.
    LOOP AT LT_CMP INTO LS_CMP WHERE CHARG IS NOT INITIAL.
      PERFORM TTA_SRC USING LS_CMP-MATNR LS_CMP-CHARG
                      CHANGING LV_TM LV_TB.
      IF LV_TB IS NOT INITIAL.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDIF.
  CHECK LV_TB IS NOT INITIAL.
* SR TTA = SR Base Film
  P_SRB   = LV_TB.
  P_SRMAT = LV_TM.
  CLEAR: P_SRLOT, P_JRB, P_JRLOT, P_JRMAT.
  SELECT SINGLE PRUEFLOS INTO LV_LOT FROM QALS
    WHERE CHARG = LV_TB
      AND ART   = 'Z04'.
  P_SRLOT = LV_LOT.
* JR TTA material I = JR Base Film
  LV_B  = LV_TB.
  LV_BM = LV_TM.
  DO 5 TIMES.
    CLEAR: LV_AUF, LV_JM, LV_JC, LV_CMB.
    PERFORM TTA_GR101 USING LV_BM LV_B
                      CHANGING LV_AUF LV_MBL LV_DT.
    IF LV_AUF IS INITIAL.
*     SR hasil slitting: 531 di order JR
      SELECT SINGLE AUFNR INTO LV_AUF FROM MSEG
        WHERE MATNR = LV_BM
          AND CHARG = LV_B
          AND BWART = '531'
          AND AUFNR <> SPACE
          AND SMBLN = SPACE.
    ENDIF.
    IF LV_AUF IS INITIAL.
      EXIT.
    ENDIF.
    PERFORM TTA_COMBINE USING LV_AUF CHANGING LV_CMB.
    SELECT MATNR CHARG INTO (LV_JM, LV_JC) FROM AUFM
      UP TO 1 ROWS
      WHERE AUFNR = LV_CMB
        AND BWART = '261'
        AND MATNR LIKE 'JR%'.
    ENDSELECT.
    IF LV_JC IS INITIAL.
      EXIT.
    ENDIF.
    LV_L = STRLEN( LV_JM ) - 1.
    IF LV_L >= 0 AND LV_JM+LV_L(1) = 'I'.
      P_JRB   = LV_JC.
      P_JRMAT = LV_JM.
      EXIT.
    ENDIF.
    LV_B  = LV_JC.
    LV_BM = LV_JM.
  ENDDO.
  IF P_JRB IS NOT INITIAL.
    CLEAR LV_LOT.
    SELECT SINGLE PRUEFLOS INTO LV_LOT FROM QALS
      WHERE CHARG = P_JRB
        AND ( ART = 'Z02' OR ART = 'Z03' ).
    IF LV_LOT IS INITIAL.
      LV_TB = P_JRB.
      PERFORM GET_JR_PREV_LOT USING LV_TB CHANGING LV_LOT.
    ENDIF.
    P_JRLOT = LV_LOT.
  ENDIF.
ENDFORM.                    " TTA_TRACE
*&---------------------------------------------------------------------*
*&      Form  TTA_SRC
*&---------------------------------------------------------------------*
*       Batch asal satu level di atas (ZEQM015 IT_PREBATCH):
*       1. material SR: MCH1-LICHA -> MSEG 601 dengan CHARG = LICHA
*       2. GR 101 tanpa order (SUBCONTRACT): MSEG 543 di dokumen GR
*       Ambil yang pertama ketemu (urutan 601, lalu 543).
*----------------------------------------------------------------------*
FORM TTA_SRC USING    P_MATNR P_CHARG
             CHANGING P_TM P_TB.
  DATA: LV_LI  TYPE MCH1-LICHA,
        LV_MAT TYPE MARA-MATNR,
        LV_AUF TYPE MSEG-AUFNR,
        LV_MBL TYPE MSEG-MBLNR,
        LV_DT  TYPE MKPF-CPUDT.
  CLEAR: P_TM, P_TB.
  LV_MAT = P_MATNR.
  IF LV_MAT(2) = 'SR'.
    SELECT SINGLE LICHA INTO LV_LI FROM MCH1
      WHERE MATNR = P_MATNR
        AND CHARG = P_CHARG.
    IF LV_LI IS NOT INITIAL.
      SELECT SINGLE MATNR CHARG INTO (P_TM, P_TB) FROM MSEG
        WHERE CHARG = LV_LI
          AND BWART = '601'.
    ENDIF.
    IF P_TB IS NOT INITIAL.
      RETURN.
    ENDIF.
  ENDIF.
  PERFORM TTA_GR101 USING P_MATNR P_CHARG
                    CHANGING LV_AUF LV_MBL LV_DT.
  IF LV_AUF IS INITIAL AND LV_DT IS NOT INITIAL.
    SELECT SINGLE MATNR CHARG INTO (P_TM, P_TB) FROM MSEG
      WHERE MBLNR = LV_MBL
        AND BWART = '543'.
  ENDIF.
ENDFORM.                    " TTA_SRC
*&---------------------------------------------------------------------*
*&      Form  TTA_GR101
*&---------------------------------------------------------------------*
*       GR 101 sah seperti ZEQM015: 101/102 batch, buang pasangan yang
*       dibatalkan, urut tanggal-jam entri, ambil yang pertama.
*----------------------------------------------------------------------*
FORM TTA_GR101 USING    P_MATNR P_CHARG
               CHANGING P_AUF P_MBL P_DT.
  TYPES: BEGIN OF LTY_GR,
           AUFNR TYPE MSEG-AUFNR,
           MBLNR TYPE MSEG-MBLNR,
           MJAHR TYPE MSEG-MJAHR,
           ZEILE TYPE MSEG-ZEILE,
           CPUDT TYPE MSEG-CPUDT_MKPF,
           CPUTM TYPE MSEG-CPUTM_MKPF,
           SMBLN TYPE MSEG-SMBLN,
           SJAHR TYPE MSEG-SJAHR,
           SMBLP TYPE MSEG-SMBLP,
           BWART TYPE MSEG-BWART,
         END OF LTY_GR.
  DATA: LT_GR TYPE STANDARD TABLE OF LTY_GR,
        LT_RV TYPE STANDARD TABLE OF LTY_GR,
        LS_GR TYPE LTY_GR.
  CLEAR: P_AUF, P_MBL, P_DT.
  SELECT AUFNR MBLNR MJAHR ZEILE CPUDT_MKPF CPUTM_MKPF
         SMBLN SJAHR SMBLP BWART
    INTO TABLE LT_GR FROM MSEG
    WHERE BWART IN ('101','102')
      AND MATNR = P_MATNR
      AND CHARG = P_CHARG.
  LT_RV = LT_GR.
  DELETE LT_RV WHERE SMBLN IS INITIAL.
  LOOP AT LT_RV INTO LS_GR.
    DELETE LT_GR WHERE MBLNR = LS_GR-SMBLN
                   AND MJAHR = LS_GR-SJAHR
                   AND ZEILE = LS_GR-SMBLP.
  ENDLOOP.
  DELETE LT_GR WHERE SMBLN IS NOT INITIAL OR BWART = '102'.
  SORT LT_GR BY CPUDT CPUTM.
  READ TABLE LT_GR INTO LS_GR INDEX 1.
  CHECK SY-SUBRC = 0.
  P_AUF = LS_GR-AUFNR.
  P_MBL = LS_GR-MBLNR.
  SELECT SINGLE CPUDT INTO P_DT FROM MKPF
    WHERE MBLNR = P_MBL.
ENDFORM.                    " TTA_GR101
*&---------------------------------------------------------------------*
*&      Form  TTA_COMBINE
*&---------------------------------------------------------------------*
*       Order gabungan (MILL_OC), seperti VCOMBINE di ZEQM015.
*----------------------------------------------------------------------*
FORM TTA_COMBINE USING    P_AUF
                 CHANGING P_CMB.
  CLEAR P_CMB.
  SELECT SINGLE AUFNR INTO P_CMB FROM AFPO
    WHERE MILL_OC_AUFNR_U = P_AUF.
  IF P_CMB IS INITIAL.
    P_CMB = P_AUF.
  ENDIF.
ENDFORM.                    " TTA_COMBINE
*&---------------------------------------------------------------------*
*&      Form  TTA_MAP_MIC
*&---------------------------------------------------------------------*
*       MIC mapping -> MIC lot TTA, urutan sama dengan alias:
*       EXACT -> RULE -> SUFFIX -> DESC (level S/P/A sama). Kandidat =
*       inspection plan material TTA + MIC lot. Hasil harus ada di lot;
*       tidak ketemu -> P_QMIC = MIC mapping (value 0 seperti sekarang).
*----------------------------------------------------------------------*
FORM TTA_MAP_MIC USING    P_MIC
                          P_MATNR
                          P_LOT
                 CHANGING P_QMIC.
  TYPES: BEGIN OF TY_CND,
           MIC  TYPE QPMK-MKMNR,
           DESC TYPE QPMT-KURZTEXT,
         END OF TY_CND.
  DATA: LT_CND TYPE STANDARD TABLE OF TY_CND,
        LS_CND TYPE TY_CND,
        LS_PL  TYPE TY_APLAN,
        LV_MAT TYPE MARA-MATNR,
        LV_MIC TYPE QPMK-MKMNR,
        LV_NEW TYPE QPMK-MKMNR,
        LV_HIT TYPE I,
        LV_MK    TYPE QAMV-MERKNR,
        LV_DSC   TYPE QPMT-KURZTEXT,
        LV_QTFND TYPE C LENGTH 1,
        LV_ADS   TYPE STRING,
        LV_BDS   TYPE STRING.
  P_QMIC = P_MIC.
  CHECK P_MATNR IS NOT INITIAL.
  CHECK P_LOT IS NOT INITIAL.
  LV_MIC = P_MIC.
  LV_MAT = P_MATNR.
  SELECT SINGLE MERKNR INTO LV_MK FROM QAMV
    WHERE PRUEFLOS  = P_LOT
      AND VERWMERKM = LV_MIC.
  CHECK SY-SUBRC <> 0.
  PERFORM ALIAS_LOAD_PLAN USING LV_MAT.
  LOOP AT GT_APLAN INTO LS_PL WHERE MATNR = LV_MAT.
    LS_CND-MIC  = LS_PL-MIC.
    LS_CND-DESC = LS_PL-DESC.
    APPEND LS_CND TO LT_CND.
  ENDLOOP.
  SELECT VERWMERKM KURZTEXT APPENDING TABLE LT_CND
    FROM QAMV
    WHERE PRUEFLOS = P_LOT.
  SORT LT_CND BY MIC.
  DELETE ADJACENT DUPLICATES FROM LT_CND COMPARING MIC.
  CLEAR LV_NEW.
* EXACT / RULE
  IF STRLEN( LV_MIC ) = 8.
    CONCATENATE LV_MIC(1) LV_MAT+2(3) LV_MIC+4(4) INTO LV_NEW.
    READ TABLE LT_CND TRANSPORTING NO FIELDS
      WITH KEY MIC = LV_NEW BINARY SEARCH.
    IF SY-SUBRC <> 0.
      CLEAR LV_NEW.
    ENDIF.
  ENDIF.
* SUFFIX
  IF LV_NEW IS INITIAL AND STRLEN( LV_MIC ) = 8.
    CLEAR LV_HIT.
    LOOP AT LT_CND INTO LS_CND.
      CHECK STRLEN( LS_CND-MIC ) = 8.
      IF LS_CND-MIC(1) = LV_MIC(1) AND LS_CND-MIC+4(4) = LV_MIC+4(4).
        LV_HIT = LV_HIT + 1.
        LV_NEW = LS_CND-MIC.
      ENDIF.
    ENDLOOP.
    IF LV_HIT <> 1.
      CLEAR LV_NEW.
    ENDIF.
  ENDIF.
* DESC (level S/P/A sama)
  IF LV_NEW IS INITIAL.
    CLEAR LV_DSC.
    PERFORM GET_QPMT_LATEST USING LV_MIC ''
                            CHANGING LV_DSC LV_QTFND.
    LV_ADS = LV_DSC.
    CONDENSE LV_ADS NO-GAPS.
    TRANSLATE LV_ADS TO UPPER CASE.
    CLEAR LV_HIT.
    IF LV_ADS IS NOT INITIAL.
      LOOP AT LT_CND INTO LS_CND.
        CHECK LS_CND-MIC(1) = LV_MIC(1).
        LV_BDS = LS_CND-DESC.
        CONDENSE LV_BDS NO-GAPS.
        TRANSLATE LV_BDS TO UPPER CASE.
        IF LV_BDS = LV_ADS.
          LV_HIT = LV_HIT + 1.
          LV_NEW = LS_CND-MIC.
        ENDIF.
      ENDLOOP.
    ENDIF.
    IF LV_HIT <> 1.
      CLEAR LV_NEW.
    ENDIF.
  ENDIF.
* hasil harus ada di lot
  IF LV_NEW IS NOT INITIAL.
    SELECT SINGLE MERKNR INTO LV_MK FROM QAMV
      WHERE PRUEFLOS  = P_LOT
        AND VERWMERKM = LV_NEW.
    IF SY-SUBRC = 0.
      P_QMIC = LV_NEW.
    ENDIF.
  ENDIF.
ENDFORM.                    " TTA_MAP_MIC
*&---------------------------------------------------------------------*
*&      Form  XMAT_MAP_MIC
*&---------------------------------------------------------------------*
* 21/12/2026 (tracker no.26, DO PRD 0085463349): roll tahap mapping
* dibuat dari material lain (SRAPHI <- JR JRATBI). MIC mapping PAPH*
* tidak ada di lot (PATB*) -> terjemahkan dengan material lot aktual
* (aturan TTA_MAP_MIC: RULE/SUFFIX/DESC, hasil wajib ada di lot).
* Hanya bila MIC persis tidak ada di lot, MIC bukan barrier, dan tipe
* film lot (MATNR+2(3)) beda dengan tipe film MIC (MIC+1(3)).
*----------------------------------------------------------------------*
FORM XMAT_MAP_MIC USING    P_MIC
                           P_LOT
                  CHANGING P_QMIC.
  TYPES: BEGIN OF TY_XMC,
           MIC  TYPE QPMK-MKMNR,
           LOT  TYPE QALS-PRUEFLOS,
           QMIC TYPE QPMK-MKMNR,
         END OF TY_XMC.
  STATICS: ST_XMC TYPE HASHED TABLE OF TY_XMC
             WITH UNIQUE KEY MIC LOT.
  DATA: LS_XMC TYPE TY_XMC,
        LV_MIC TYPE QPMK-MKMNR,
        LV_MAT TYPE MARA-MATNR,
        LV_MK  TYPE QAMV-MERKNR.
  P_QMIC = P_MIC.
  CHECK P_LOT IS NOT INITIAL.
  LV_MIC = P_MIC.
  READ TABLE ST_XMC INTO LS_XMC
    WITH TABLE KEY MIC = LV_MIC LOT = P_LOT.
  IF SY-SUBRC = 0.
    P_QMIC = LS_XMC-QMIC.
    RETURN.
  ENDIF.
  LS_XMC-MIC  = LV_MIC.
  LS_XMC-LOT  = P_LOT.
  LS_XMC-QMIC = LV_MIC.
  DO 1 TIMES.
    CHECK STRLEN( LV_MIC ) = 8.
    " Barrier tetap lewat jalur MVTR/OTR di GET_MIC
    CHECK NOT ( LV_MIC CS 'MVTR' OR LV_MIC CS 'WVTR' OR
                LV_MIC CS 'OTR'  OR LV_MIC CS 'O2TR' ).
    SELECT SINGLE MERKNR INTO LV_MK FROM QAMV
      WHERE PRUEFLOS  = P_LOT
        AND VERWMERKM = LV_MIC.
    CHECK SY-SUBRC <> 0.
    SELECT SINGLE MATNR INTO LV_MAT FROM QALS
      WHERE PRUEFLOS = P_LOT.
    CHECK STRLEN( LV_MAT ) >= 5.
    " Tipe film sama = masalah mapping/plan, biarkan as-is
    CHECK LV_MIC+1(3) <> LV_MAT+2(3).
    PERFORM TTA_MAP_MIC USING LV_MIC LV_MAT P_LOT
                        CHANGING LS_XMC-QMIC.
  ENDDO.
  INSERT LS_XMC INTO TABLE ST_XMC.
  P_QMIC = LS_XMC-QMIC.
ENDFORM.                    " XMAT_MAP_MIC
*&---------------------------------------------------------------------*
*&      Form  SET_ITEM_SORT
*&---------------------------------------------------------------------*
*       Kunci urutan tampil per item DO: untuk tiap VBELN + material
*       COA diambil nomor item induk (UECHA) terkecil dari roll-nya.
*----------------------------------------------------------------------*
FORM SET_ITEM_SORT.
  TYPES: BEGIN OF TY_ISORT,
           VBELN   TYPE LIPS-VBELN,
           COA_MAT TYPE MARA-MATNR,
           ITEM    TYPE LIPS-UECHA,
         END OF TY_ISORT.
  DATA: LT_ISORT TYPE SORTED TABLE OF TY_ISORT
                 WITH UNIQUE KEY VBELN COA_MAT,
        LT_SRC   LIKE TABLE OF IT_DATA,
        LS_SRC   LIKE IT_DATA,
        LS_ISORT TYPE TY_ISORT.
  FIELD-SYMBOLS <LS_IS> TYPE TY_ISORT.

  " Sumber: roll (IT_LOT) + baris MIC (IT_DATA)
  LT_SRC[] = IT_LOT[].
  APPEND LINES OF IT_DATA TO LT_SRC.

  LOOP AT LT_SRC INTO LS_SRC.
    CLEAR LS_ISORT.
    LS_ISORT-VBELN   = LS_SRC-VBELN.
    LS_ISORT-COA_MAT = LS_SRC-COA_MAT.
    LS_ISORT-ITEM    = LS_SRC-UECHA.
    IF LS_ISORT-ITEM IS INITIAL.
      LS_ISORT-ITEM = LS_SRC-POSNR.
    ENDIF.
    READ TABLE LT_ISORT ASSIGNING <LS_IS>
      WITH TABLE KEY VBELN   = LS_ISORT-VBELN
                     COA_MAT = LS_ISORT-COA_MAT.
    IF SY-SUBRC <> 0.
      INSERT LS_ISORT INTO TABLE LT_ISORT.
    ELSEIF LS_ISORT-ITEM < <LS_IS>-ITEM.
      <LS_IS>-ITEM = LS_ISORT-ITEM.
    ENDIF.
  ENDLOOP.

  LOOP AT IT_DATA.
    CLEAR LS_ISORT.
    READ TABLE LT_ISORT INTO LS_ISORT
      WITH TABLE KEY VBELN   = IT_DATA-VBELN
                     COA_MAT = IT_DATA-COA_MAT.
    IT_DATA-ITEM_SORT = LS_ISORT-ITEM.
    " 08/12/2026: kolom Item = item induk terkecil material COA. Baris
    " MIC adalah rata-rata semua item, bukan milik roll wakil saja.
    IF LS_ISORT-ITEM IS NOT INITIAL.
      IT_DATA-UECHA = LS_ISORT-ITEM.
    ENDIF.
    MODIFY IT_DATA.
  ENDLOOP.
ENDFORM.                    " SET_ITEM_SORT
*&---------------------------------------------------------------------*
*&      Form  CUS_MAP_ON
*&---------------------------------------------------------------------*
*       08/12/2026: 'X' bila customer punya mapping COA aktif untuk
*       material ini (mapping customer berdiri sendiri). Cache per
*       material + customer.
*----------------------------------------------------------------------*
FORM CUS_MAP_ON USING    P_MATNR TYPE ANY
                         P_KUNNR TYPE ANY
                CHANGING P_ON    TYPE C.
  TYPES: BEGIN OF TY_CMO,
           MATNR TYPE ZMAP_COA-MATNR,
           KUNNR TYPE ZMAP_COA-KUNNR,
           ON    TYPE C,
         END OF TY_CMO.
  STATICS: ST_CMO TYPE HASHED TABLE OF TY_CMO
             WITH UNIQUE KEY MATNR KUNNR.
  DATA: LS_CMO TYPE TY_CMO,
        LV_MIC TYPE ZMAP_COA-MIC.

  CLEAR P_ON.
  CHECK P_KUNNR IS NOT INITIAL.
  LS_CMO-MATNR = P_MATNR.
  LS_CMO-KUNNR = P_KUNNR.
  READ TABLE ST_CMO INTO LS_CMO
    WITH TABLE KEY MATNR = LS_CMO-MATNR
                   KUNNR = LS_CMO-KUNNR.
  IF SY-SUBRC <> 0.
    SELECT SINGLE MIC INTO LV_MIC
      FROM ZMAP_COA
      WHERE MATNR    = LS_CMO-MATNR
        AND KUNNR    = LS_CMO-KUNNR
        AND DELETION NE 'X'.
    IF SY-SUBRC = 0.
      LS_CMO-ON = 'X'.
    ENDIF.
    INSERT LS_CMO INTO TABLE ST_CMO.
  ENDIF.
  P_ON = LS_CMO-ON.
ENDFORM.                    " CUS_MAP_ON

*&---------------------------------------------------------------------*
*& Perf 07/12/2026: pembungkus cache FM trace JR/SR (LZBARRIER).
*& Semua pemanggil mengosongkan target (CHARG_J / T_SR) sebelum panggil,
*& sehingga hasil cache = hasil panggilan FM langsung.
*&---------------------------------------------------------------------*
FORM CACHED_JR_BY_SR USING    P_CHARG_S TYPE CHARG_D
                     CHANGING P_CHARG_J TYPE CHARG_D.
  DATA: LV_J TYPE CHARG_D.
  READ TABLE GT_JRBYSR INTO GS_JRBYSR
    WITH TABLE KEY CHARG_S = P_CHARG_S.
  IF SY-SUBRC <> 0.
    CLEAR LV_J.
    CALL FUNCTION 'ZQM_GET_BATCH_JR_BY_SR'
      EXPORTING
        CHARG_S = P_CHARG_S
      IMPORTING
        CHARG_J = LV_J.
    CLEAR GS_JRBYSR.
    GS_JRBYSR-CHARG_S = P_CHARG_S.
    GS_JRBYSR-CHARG_J = LV_J.
    INSERT GS_JRBYSR INTO TABLE GT_JRBYSR.
  ENDIF.
  P_CHARG_J = GS_JRBYSR-CHARG_J.
ENDFORM.                    "CACHED_JR_BY_SR

FORM CACHED_SR_BY_JR TABLES PT_SR STRUCTURE ZQM_GET_BATCH_SR
                     USING  P_CHARGJR TYPE CHARG_D.
  DATA: LT_SR TYPE TABLE OF ZQM_GET_BATCH_SR.
  FIELD-SYMBOLS: <LS_C> TYPE TY_SRBYJR.
  READ TABLE GT_SRBYJR ASSIGNING <LS_C>
    WITH TABLE KEY CHARGJR = P_CHARGJR.
  IF SY-SUBRC <> 0.
    " T_CABN = GT_SRJR_CABN (diisi sekali di INITIALIZATION); FM
    " meneruskan T_CABN ke rekursi SS sehingga tidak SELECT CABN lagi.
    REFRESH LT_SR.
    CALL FUNCTION 'ZQM_GET_BATCH_SR_BY_JR'
      EXPORTING
        CHARGJR = P_CHARGJR
      TABLES
        T_SR    = LT_SR
        T_CABN  = GT_SRJR_CABN.
    CLEAR GS_SRBYJR.
    GS_SRBYJR-CHARGJR = P_CHARGJR.
    GS_SRBYJR-SR      = LT_SR.
    INSERT GS_SRBYJR INTO TABLE GT_SRBYJR ASSIGNING <LS_C>.
  ENDIF.
  APPEND LINES OF <LS_C>-SR TO PT_SR.
ENDFORM.                    "CACHED_SR_BY_JR

*&---------------------------------------------------------------------*
*&      Form  GET_DO_WIDTH
*&---------------------------------------------------------------------*
*       08/12/2026 (DO 85462141): Width header = semua ZZWIDTH unik
*       dari roll DO untuk material COA yang dicetak (baris dicentang),
*       urut angka. Teks ikut format karakteristik batch (ATWTB),
*       VB_BATCH_GET_DETAIL hanya 1x per nilai lebar yang berbeda.
*----------------------------------------------------------------------*
*      -->PV_VBELN  Nomor DO
*----------------------------------------------------------------------*
FORM GET_DO_WIDTH USING PV_VBELN.
  TYPES: BEGIN OF LTY_WID,
           ATFLV TYPE AUSP-ATFLV,
           MATNR TYPE MARA-MATNR,
           CHARG TYPE MCH1-CHARG,
           WERKS TYPE LIPS-WERKS,
         END OF LTY_WID.
  DATA: LT_WID   TYPE STANDARD TABLE OF LTY_WID,
        LS_WID   TYPE LTY_WID,
        LT_ROLL  LIKE TABLE OF IT_DATA,
        LS_ROLL  LIKE IT_DATA,
        LT_CMAT  TYPE STANDARD TABLE OF MARA-MATNR,
        LV_CMAT  TYPE MARA-MATNR,
        LV_VBELN TYPE LIPS-VBELN,
        LV_TOT   TYPE I,
        LV_IDX   TYPE I,
        LT_CHAR  TYPE STANDARD TABLE OF CLBATCH,
        LS_CHAR  TYPE CLBATCH.

  REFRESH IT_WIDTH.
  CLEAR IT_WIDTH.
  LV_VBELN = PV_VBELN.
* VBELN dari layar 0200 (Batch List) tanpa nol depan: samakan format
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = LV_VBELN
    IMPORTING
      OUTPUT = LV_VBELN.
* Material COA dari baris yang dicentang (as-is: COA_MAT = MATNR)
  LOOP AT IT_DATA WHERE CHK = 'X'.
    LV_CMAT = IT_DATA-COA_MAT.
    IF LV_CMAT IS INITIAL.
      LV_CMAT = IT_DATA-MATNR.
    ENDIF.
    COLLECT LV_CMAT INTO LT_CMAT.
  ENDLOOP.
  IF IT_LOT[] IS NOT INITIAL.
    LT_ROLL[] = IT_LOT[].
  ELSE.
    LT_ROLL[] = IT_DATA[].
  ENDIF.
  LOOP AT LT_ROLL INTO LS_ROLL.
    IF LS_ROLL-VBELN <> LV_VBELN OR LS_ROLL-ZZWIDTH <= 0.
      CONTINUE.
    ENDIF.
    LV_CMAT = LS_ROLL-COA_MAT.
    IF LV_CMAT IS INITIAL.
      LV_CMAT = LS_ROLL-MATNR.
    ENDIF.
    READ TABLE LT_CMAT WITH KEY TABLE_LINE = LV_CMAT
      TRANSPORTING NO FIELDS.
    IF SY-SUBRC <> 0 AND GV_WID_ALLMAT IS INITIAL.
      CONTINUE.
    ENDIF.
    LS_WID-ATFLV = LS_ROLL-ZZWIDTH.
    LS_WID-MATNR = LS_ROLL-MATNR.
    LS_WID-CHARG = LS_ROLL-CHARG.
    LS_WID-WERKS = LS_ROLL-WERKS.
    APPEND LS_WID TO LT_WID.
  ENDLOOP.
  SORT LT_WID BY ATFLV MATNR CHARG.
  DELETE ADJACENT DUPLICATES FROM LT_WID COMPARING ATFLV.

  DESCRIBE TABLE LT_WID LINES LV_TOT.
  LOOP AT LT_WID INTO LS_WID.
    LV_IDX = SY-TABIX.
    PERFORM SET_INDICATOR USING LV_IDX LV_TOT 2 3
      'Reading Batch Width...'.
    CLEAR IT_WIDTH.
    REFRESH LT_CHAR.
    CALL FUNCTION 'VB_INIT'
      EXPORTING
        INIT_RESET = 'X'.
    CALL FUNCTION 'VB_BATCH_GET_DETAIL'
      EXPORTING
        MATNR              = LS_WID-MATNR
        CHARG              = LS_WID-CHARG
        WERKS              = LS_WID-WERKS
        GET_CLASSIFICATION = 'X'
      TABLES
        CHAR_OF_BATCH      = LT_CHAR
      EXCEPTIONS
        OTHERS             = 9.
    IF SY-SUBRC = 0.
      READ TABLE LT_CHAR INTO LS_CHAR WITH KEY ATNAM = 'ZZWIDTH'.
      IF SY-SUBRC = 0.
        IT_WIDTH-WIDTH = LS_CHAR-ATWTB.
      ENDIF.
    ENDIF.
    IF IT_WIDTH-WIDTH IS INITIAL.
      WRITE LS_WID-ATFLV TO IT_WIDTH-WIDTH NO-GROUPING DECIMALS 0.
    ENDIF.
    CONDENSE IT_WIDTH-WIDTH.
    IT_WIDTH-CLENG = STRLEN( IT_WIDTH-WIDTH ) + 1.
    APPEND IT_WIDTH.
  ENDLOOP.
ENDFORM.                    "GET_DO_WIDTH

*&---------------------------------------------------------------------*
*&      Form  GET_BL_WIDTH
*&---------------------------------------------------------------------*
*       08/12/2026: Width header Batch List = semua ZZWIDTH unik dari
*       roll DO (semua material di list, tidak hanya yang dicentang).
*       IT_WIDTH dikembalikan seperti semula.
*----------------------------------------------------------------------*
FORM GET_BL_WIDTH CHANGING PV_WIDTH TYPE CHAR255.
  DATA: LT_SAVE LIKE TABLE OF IT_WIDTH,
        LV_LEN  TYPE I.

  CLEAR PV_WIDTH.
  LT_SAVE[] = IT_WIDTH[].
  GV_WID_ALLMAT = 'X'.
  PERFORM GET_DO_WIDTH USING VBELN.
  CLEAR GV_WID_ALLMAT.
  LOOP AT IT_WIDTH.
    LV_LEN = LV_LEN + IT_WIDTH-CLENG + 1.
    IF LV_LEN > 255.
      EXIT.
    ENDIF.
    IF PV_WIDTH IS INITIAL.
      PV_WIDTH = IT_WIDTH-WIDTH.
    ELSE.
      CONCATENATE PV_WIDTH ';' INTO PV_WIDTH.
      CONCATENATE PV_WIDTH IT_WIDTH-WIDTH INTO PV_WIDTH
        SEPARATED BY SPACE.
    ENDIF.
  ENDLOOP.
  IT_WIDTH[] = LT_SAVE[].
  CLEAR IT_WIDTH.
ENDFORM.                    "GET_BL_WIDTH

*&---------------------------------------------------------------------*
*&      Form  ADD_HDR_TEXT
*&---------------------------------------------------------------------*
*       Tambah 1 baris "label TAB nilai" ke teks header Smart Form
*----------------------------------------------------------------------*
FORM ADD_HDR_TEXT USING PV_LABEL PV_VALUE
                  CHANGING PV_TEXT TYPE STRING.
  DATA: LV_LBL  TYPE STRING,
        LV_VAL  TYPE STRING,
        LV_LINE TYPE STRING.
  LV_LBL = PV_LABEL.
  LV_VAL = PV_VALUE.
  CONDENSE: LV_LBL, LV_VAL.
  CONCATENATE LV_LBL LV_VAL INTO LV_LINE
    SEPARATED BY CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB.
  IF PV_TEXT IS INITIAL.
    PV_TEXT = LV_LINE.
  ELSE.
    CONCATENATE PV_TEXT CL_ABAP_CHAR_UTILITIES=>NEWLINE LV_LINE
      INTO PV_TEXT.
  ENDIF.
ENDFORM.                    "ADD_HDR_TEXT

*&---------------------------------------------------------------------*
*&      Form  BUILD_DOM_HDR_TEXT
*&---------------------------------------------------------------------*
*       Header ZQMF_COA (domestik): isi sama dengan template lama
*----------------------------------------------------------------------*
FORM BUILD_DOM_HDR_TEXT USING PV_QTY TYPE CHAR12
                        CHANGING PV_TEXT TYPE STRING.
  DATA: LV_DO  TYPE CHAR20,
        LV_QTY TYPE CHAR30,
        LV_WID TYPE CHAR255.
  CLEAR PV_TEXT.
  WRITE VBELN TO LV_DO.
  CONCATENATE PV_QTY 'kg' INTO LV_QTY SEPARATED BY SPACE.
  CONCATENATE WIDTH 'mm' INTO LV_WID SEPARATED BY SPACE.
  PERFORM ADD_HDR_TEXT USING 'Customer' NAME1 CHANGING PV_TEXT.
  PERFORM ADD_HDR_TEXT USING 'Delivery Number' LV_DO
    CHANGING PV_TEXT.
  PERFORM ADD_HDR_TEXT USING 'Product' PRODUCT CHANGING PV_TEXT.
  PERFORM ADD_HDR_TEXT USING 'Quantity' LV_QTY CHANGING PV_TEXT.
  PERFORM ADD_HDR_TEXT USING 'Width' LV_WID CHANGING PV_TEXT.
ENDFORM.                    "BUILD_DOM_HDR_TEXT

*&---------------------------------------------------------------------*
*&      Form  BUILD_EXP_HDR_TEXT
*&---------------------------------------------------------------------*
*       Header ZQMF_COA_EXPORT: 5 slot utama (label terisi) lalu field
*       tambahan (PREPARE_EXPORT_HEADER, label TAB nilai per baris)
*----------------------------------------------------------------------*
FORM BUILD_EXP_HDR_TEXT USING PV_L1 PV_V1 PV_L2 PV_V2 PV_L3 PV_V3
                              PV_L4 PV_V4 PV_L5 PV_V5
                              PV_EXTRA TYPE STRING
                        CHANGING PV_TEXT TYPE STRING.
  CLEAR PV_TEXT.
  IF PV_L1 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L1 PV_V1 CHANGING PV_TEXT.
  ENDIF.
  IF PV_L2 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L2 PV_V2 CHANGING PV_TEXT.
  ENDIF.
  IF PV_L3 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L3 PV_V3 CHANGING PV_TEXT.
  ENDIF.
  IF PV_L4 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L4 PV_V4 CHANGING PV_TEXT.
  ENDIF.
  IF PV_L5 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L5 PV_V5 CHANGING PV_TEXT.
  ENDIF.
  IF PV_EXTRA IS NOT INITIAL.
    IF PV_TEXT IS INITIAL.
      PV_TEXT = PV_EXTRA.
    ELSE.
      CONCATENATE PV_TEXT CL_ABAP_CHAR_UTILITIES=>NEWLINE PV_EXTRA
        INTO PV_TEXT.
    ENDIF.
  ENDIF.
ENDFORM.                    "BUILD_EXP_HDR_TEXT

*&---------------------------------------------------------------------*
*&      Form  BL_HDR_WRAP
*&---------------------------------------------------------------------*
*       Header Batch List: bila nilai lebih panjang dari lebar kolom
*       gabungan, teks turun baris dan tinggi baris dinaikkan
*       (sel gabungan tidak ikut AutoFit), agar tidak terpotong.
*----------------------------------------------------------------------*
*      -->PO_SHEET  Sheet
*      -->PV_ROW    Baris header
*      -->PV_C1     Kolom awal nilai
*      -->PV_C2     Kolom akhir nilai
*      -->PV_VALUE  Teks nilai
*      -->PO_VAL    Range nilai
*      -->PO_LBL    Range label
*----------------------------------------------------------------------*
FORM BL_HDR_WRAP USING PO_SHEET TYPE OLE2_OBJECT
                       PV_ROW TYPE I
                       PV_C1 TYPE I
                       PV_C2 TYPE I
                       PV_VALUE TYPE STRING
                       PO_VAL TYPE OLE2_OBJECT
                       PO_LBL TYPE OLE2_OBJECT.
  DATA: LO_COL  TYPE OLE2_OBJECT,
        LO_ROW  TYPE OLE2_OBJECT,
        LV_C    TYPE I,
        LV_W    TYPE F,
        LV_SUMW TYPE F,
        LV_LEN  TYPE I,
        LV_LINES TYPE I,
        LV_H    TYPE F.

  LV_LEN = STRLEN( PV_VALUE ).
  LV_C = PV_C1.
  WHILE LV_C <= PV_C2.
    CALL METHOD OF PO_SHEET 'Columns' = LO_COL
      EXPORTING #1 = LV_C.
    GET PROPERTY OF LO_COL 'ColumnWidth' = LV_W.
    LV_SUMW = LV_SUMW + LV_W.
    LV_C = LV_C + 1.
  ENDWHILE.
* Satuan ColumnWidth = lebar 1 angka; sisakan 10% untuk spasi/margin.
  LV_SUMW = LV_SUMW * '0.9'.
  IF LV_SUMW < 1 OR LV_LEN <= LV_SUMW.
    RETURN.
  ENDIF.
  LV_LINES = CEIL( LV_LEN / LV_SUMW ).
  SET PROPERTY OF PO_VAL 'WrapText' = -1.
  SET PROPERTY OF PO_VAL 'VerticalAlignment' = -4160.
  SET PROPERTY OF PO_LBL 'VerticalAlignment' = -4160.
  CALL METHOD OF PO_SHEET 'Rows' = LO_ROW
    EXPORTING #1 = PV_ROW.
  GET PROPERTY OF LO_ROW 'RowHeight' = LV_H.
  IF LV_H < 15.
    LV_H = 15.
  ENDIF.
  LV_H = LV_H * LV_LINES.
  IF LV_H > 409.
    LV_H = 409.
  ENDIF.
  SET PROPERTY OF LO_ROW 'RowHeight' = LV_H.
ENDFORM.                    "BL_HDR_WRAP

*&---------------------------------------------------------------------*
*&      Form  GET_PLAN_MIC
*&---------------------------------------------------------------------*
* 09/12/2026: MIC jalur cadangan (tidak ada di lot) ikut versi MIC di
* inspection plan, bukan versi acak master QPMK.
* Plan = plan lot tahap mapping (QALS-PLNNR/PLNAL; kosong -> MAPL
* material+plant lot). Multi-level: lot silsilah tahap sama
* (GT_MT_LOT). Tanpa lot: plan material+plant DO.
* Baris PLMK: VERWMERKM = MIC, GUELTIGAB <= hari ini, change state
* terbaru; terhapus (LOEKZ) = tidak ada di plan.
*----------------------------------------------------------------------*
*      -->P_INS     Lot tahap mapping (boleh kosong)
*      -->P_QMIC    MIC di lot (TTA: MIC lot, selain itu MIC mapping)
*      -->P_MAP     Teks Mapping for Get Insp.
*      -->P_MATNR   Material DO (cadangan tanpa lot)
*      -->P_WERKS   Plant DO
*      <--PS_PLMK   Baris PLMK terpilih
*      <--P_FOUND   'X' bila MIC ada di plan
*----------------------------------------------------------------------*
FORM GET_PLAN_MIC USING    P_INS   TYPE QALS-PRUEFLOS
                           P_QMIC  TYPE QPMK-MKMNR
                           P_MAP   TYPE CLIKE
                           P_MATNR TYPE LIPS-MATNR
                           P_WERKS TYPE LIPS-WERKS
                  CHANGING PS_PLMK TYPE PLMK
                           P_FOUND TYPE C.
  TYPES: BEGIN OF LTY_PLAN,
           PLNTY TYPE PLKO-PLNTY,
           PLNNR TYPE PLKO-PLNNR,
           PLNAL TYPE PLKO-PLNAL,
         END OF LTY_PLAN,
         BEGIN OF LTY_PLMC,
           PLNTY TYPE PLKO-PLNTY,
           PLNNR TYPE PLKO-PLNNR,
           PLNAL TYPE PLKO-PLNAL,
           MIC   TYPE PLMK-VERWMERKM,
           FOUND TYPE C LENGTH 1,
           PLMK  TYPE PLMK,
         END OF LTY_PLMC.
  STATICS: ST_PLMC TYPE HASHED TABLE OF LTY_PLMC
             WITH UNIQUE KEY PLNTY PLNNR PLNAL MIC.
  DATA: LT_LOT  TYPE STANDARD TABLE OF QALS-PRUEFLOS,
        LV_LOT  TYPE QALS-PRUEFLOS,
        LV_STG  TYPE C LENGTH 2,
        LS_QALS TYPE QALS,
        LT_PLAN TYPE STANDARD TABLE OF LTY_PLAN,
        LS_PLAN TYPE LTY_PLAN,
        LS_PLMC TYPE LTY_PLMC,
        LT_PLMK TYPE STANDARD TABLE OF PLMK,
        LS_PLMK TYPE PLMK.

  CLEAR: PS_PLMK, P_FOUND.
  CHECK P_QMIC IS NOT INITIAL.

  " 1. Lot tahap mapping (sama dengan NOLOT_STATUS)
  IF P_INS IS NOT INITIAL.
    APPEND P_INS TO LT_LOT.
  ELSE.
    IF P_MAP CS 'JR'.
      LV_STG = 'JR'.
    ELSE.
      LV_STG = 'SR'.
    ENDIF.
    LOOP AT GT_MT_LOT INTO GS_MT_LOT WHERE STAGE = LV_STG.
      APPEND GS_MT_LOT-LOT TO LT_LOT.
    ENDLOOP.
  ENDIF.

  " 2. Plan kandidat: plan lot, MAPL material+plant lot, lalu DO
  LOOP AT LT_LOT INTO LV_LOT.
    CLEAR LS_QALS.
    SELECT SINGLE * INTO LS_QALS FROM QALS WHERE PRUEFLOS = LV_LOT.
    CHECK SY-SUBRC = 0.
    IF LS_QALS-PLNNR IS NOT INITIAL AND LS_QALS-PLNTY = 'Q'.
      CLEAR LS_PLAN.
      LS_PLAN-PLNTY = LS_QALS-PLNTY.
      LS_PLAN-PLNNR = LS_QALS-PLNNR.
      LS_PLAN-PLNAL = LS_QALS-PLNAL.
      APPEND LS_PLAN TO LT_PLAN.
    ENDIF.
    SELECT PLNTY PLNNR PLNAL APPENDING TABLE LT_PLAN
      FROM MAPL
      WHERE MATNR = LS_QALS-MATNR
        AND WERKS = LS_QALS-WERK
        AND PLNTY = 'Q'
        AND LOEKZ = ' '.
  ENDLOOP.
  IF LT_LOT[] IS INITIAL AND P_MATNR IS NOT INITIAL.
    SELECT PLNTY PLNNR PLNAL APPENDING TABLE LT_PLAN
      FROM MAPL
      WHERE MATNR = P_MATNR
        AND WERKS = P_WERKS
        AND PLNTY = 'Q'
        AND LOEKZ = ' '.
  ENDIF.

  " 3. Baris MIC di plan (cache per plan+MIC)
  LOOP AT LT_PLAN INTO LS_PLAN.
    READ TABLE ST_PLMC INTO LS_PLMC
      WITH TABLE KEY PLNTY = LS_PLAN-PLNTY PLNNR = LS_PLAN-PLNNR
                     PLNAL = LS_PLAN-PLNAL MIC   = P_QMIC.
    IF SY-SUBRC <> 0.
      CLEAR LS_PLMC.
      LS_PLMC-PLNTY = LS_PLAN-PLNTY.
      LS_PLMC-PLNNR = LS_PLAN-PLNNR.
      LS_PLMC-PLNAL = LS_PLAN-PLNAL.
      LS_PLMC-MIC   = P_QMIC.
      REFRESH LT_PLMK.
      SELECT K~PLNTY K~PLNNR K~PLNKN K~MERKNR K~ZAEHL K~GUELTIGAB
             K~LOEKZ K~VERWMERKM K~QPMK_ZAEHL K~MKVERSION K~KURZTEXT
             K~TOLERANZUN K~TOLERANZOB K~MASSEINHSW K~STELLEN
        INTO CORRESPONDING FIELDS OF TABLE LT_PLMK
        FROM PLAS AS A INNER JOIN PLMK AS K
          ON K~PLNTY = A~PLNTY AND K~PLNNR = A~PLNNR
         AND K~PLNKN = A~PLNKN
        WHERE A~PLNTY = LS_PLAN-PLNTY
          AND A~PLNNR = LS_PLAN-PLNNR
          AND A~PLNAL = LS_PLAN-PLNAL
          AND A~LOEKZ = ' '
          AND K~VERWMERKM = P_QMIC
          AND K~GUELTIGAB <= SY-DATUM.
      " Change state terbaru per karakteristik plan
      SORT LT_PLMK BY GUELTIGAB DESCENDING ZAEHL DESCENDING.
      READ TABLE LT_PLMK INTO LS_PLMK INDEX 1.
      IF SY-SUBRC = 0 AND LS_PLMK-LOEKZ IS INITIAL.
        LS_PLMC-FOUND = 'X'.
        LS_PLMC-PLMK  = LS_PLMK.
      ENDIF.
      INSERT LS_PLMC INTO TABLE ST_PLMC.
    ENDIF.
    IF LS_PLMC-FOUND = 'X'.
      PS_PLMK = LS_PLMC-PLMK.
      P_FOUND = 'X'.
      RETURN.
    ENDIF.
  ENDLOOP.
ENDFORM.                    " GET_PLAN_MIC

*&---------------------------------------------------------------------*
*&      Form  NOLOT_STATUS
*&---------------------------------------------------------------------*
* 09/12/2026 (no.15 tracker COA, Pak Mugi): MIC mapping tidak ketemu di
* lot tahap "Mapping for Get Insp.". Status:
*  T = lot tahap tidak ditemukan (tidak bisa menilai mapping)
*  M = material lot punya inspection plan aktif, tapi MIC tidak ada di
*      plan -> mapping ZQM001A salah
*  L = MIC ada di plan (atau plan tidak ada / barrier) -> lot belum
*      lengkap
* Multi-level: bila lot tahap utama kosong, pakai lot silsilah tahap
* yang sama (GT_MT_LOT).
*----------------------------------------------------------------------*
FORM NOLOT_STATUS USING    P_INS  TYPE QALS-PRUEFLOS
                           P_QMIC TYPE QPMK-MKMNR
                           P_MAP  TYPE CLIKE
                  CHANGING P_ST   TYPE C.
  DATA: LT_LOT   TYPE STANDARD TABLE OF QALS-PRUEFLOS,
        LV_LOT   TYPE QALS-PRUEFLOS,
        LV_STG   TYPE C LENGTH 2,
        LV_MATNR TYPE QALS-MATNR,
        LV_WERK  TYPE QALS-WERK,
        LV_PLNNR TYPE MAPL-PLNNR,
        LV_MK    TYPE PLMK-VERWMERKM,
        LV_PLAN  TYPE C LENGTH 1.

  P_ST = 'L'.
  IF P_INS IS NOT INITIAL.
    APPEND P_INS TO LT_LOT.
  ELSE.
    IF P_MAP CS 'JR'.
      LV_STG = 'JR'.
    ELSE.
      LV_STG = 'SR'.
    ENDIF.
    LOOP AT GT_MT_LOT INTO GS_MT_LOT WHERE STAGE = LV_STG.
      APPEND GS_MT_LOT-LOT TO LT_LOT.
    ENDLOOP.
  ENDIF.
  IF LT_LOT[] IS INITIAL.
    P_ST = 'T'.
    RETURN.
  ENDIF.
  " Barrier MVTR/OTR dicocokkan longgar (WVTR/O2TR), tidak dinilai
  IF P_QMIC CS 'MVTR' OR P_QMIC CS 'OTR'.
    RETURN.
  ENDIF.

  CLEAR LV_PLAN.
  LOOP AT LT_LOT INTO LV_LOT.
    CLEAR: LV_MATNR, LV_WERK.
    SELECT SINGLE MATNR WERK INTO (LV_MATNR, LV_WERK)
      FROM QALS WHERE PRUEFLOS = LV_LOT.
    CHECK SY-SUBRC = 0.
    CLEAR LV_PLNNR.
    SELECT SINGLE PLNNR INTO LV_PLNNR FROM MAPL
      WHERE MATNR = LV_MATNR
        AND WERKS = LV_WERK
        AND PLNTY = 'Q'
        AND LOEKZ = ' '.
    CHECK SY-SUBRC = 0.
    LV_PLAN = 'X'.
    CLEAR LV_MK.
    SELECT SINGLE K~VERWMERKM INTO LV_MK
      FROM MAPL AS M INNER JOIN PLMK AS K
        ON K~PLNTY = M~PLNTY AND K~PLNNR = M~PLNNR
      WHERE M~MATNR = LV_MATNR
        AND M~WERKS = LV_WERK
        AND M~PLNTY = 'Q'
        AND M~LOEKZ = ' '
        AND K~VERWMERKM = P_QMIC
        AND K~LOEKZ = ' '.
    IF SY-SUBRC = 0.
      RETURN.                          " ada di plan -> 'L'
    ENDIF.
  ENDLOOP.
  IF LV_PLAN = 'X'.
    P_ST = 'M'.
  ENDIF.
ENDFORM.                    " NOLOT_STATUS

*&---------------------------------------------------------------------*
*&      Form  SET_LOT_STATUS
*&---------------------------------------------------------------------*
* 09/12/2026 (no.15): status final baris IT_DATA (sesudah rata-rata).
* INSLOT kosong = tidak ada roll yang MIC-nya ketemu di lot (status
* L/T/M dari GET_MIC). INSLOT terisi tapi value kosong/0 pengganti dan
* QAMR tidak punya hasil = R (belum di-record). 0 hasil uji asli tetap
* sah (tanpa status).
*----------------------------------------------------------------------*
FORM SET_LOT_STATUS CHANGING PS_DATA LIKE IT_DATA.
  DATA: LV_ANZ   TYPE QAMR-ANZWERTG,
        LV_CODE1 TYPE QAMR-CODE1.

  IF PS_DATA-INSLOT IS INITIAL.
    IF PS_DATA-LOT_ST IS INITIAL.
      PS_DATA-LOT_ST = 'L'.
    ENDIF.
    RETURN.
  ENDIF.
  CLEAR: PS_DATA-LOT_ST, PS_DATA-LOT_MAP.
  IF NOT ( PS_DATA-CMICMIT IS INITIAL OR PS_DATA-CMICMIT = '-'
           OR PS_DATA-CMICMIT = '0' ).
    RETURN.
  ENDIF.
  CLEAR: LV_ANZ, LV_CODE1.
  SELECT SINGLE R~ANZWERTG R~CODE1 INTO (LV_ANZ, LV_CODE1)
    FROM QAMV AS V INNER JOIN QAMR AS R
      ON R~PRUEFLOS = V~PRUEFLOS AND R~VORGLFNR = V~VORGLFNR
     AND R~MERKNR = V~MERKNR
    WHERE V~PRUEFLOS  = PS_DATA-INSLOT
      AND V~VERWMERKM = PS_DATA-BATCH_MIC.
  IF SY-SUBRC <> 0 OR ( LV_ANZ = 0 AND LV_CODE1 IS INITIAL ).
    PS_DATA-LOT_ST = 'R'.
  ENDIF.
ENDFORM.                    " SET_LOT_STATUS

*&---------------------------------------------------------------------*
*&      Form  GET_QPMK_LATEST
*&---------------------------------------------------------------------*
* 09/12/2026: ambil master MIC (QPMK) versi terbaru yg sudah berlaku
* (GUELTIGAB <= SY-DATUM), prioritas plant sesuai (WERKS), status
* aktif/released (LOEKZ = '2' prioritas, hindari LOEKZ = '4').
*----------------------------------------------------------------------*
FORM GET_QPMK_LATEST USING    P_MIC   TYPE QPMK-MKMNR
                              P_WERKS TYPE QPMK-WERKS
                     CHANGING PS_QPMK TYPE QPMK
                              P_FOUND TYPE C.
  TYPES: BEGIN OF LTY_QMC,
           MKMNR TYPE QPMK-MKMNR,
           WERKS TYPE QPMK-WERKS,
           FOUND TYPE C LENGTH 1,
           QPMK  TYPE QPMK,
         END OF LTY_QMC.
  STATICS: ST_QMC TYPE HASHED TABLE OF LTY_QMC
             WITH UNIQUE KEY MKMNR WERKS.
  DATA: LS_QMC  TYPE LTY_QMC,
        LT_QPMK TYPE STANDARD TABLE OF QPMK,
        LT_REL  TYPE STANDARD TABLE OF QPMK,
        LS_QPMK TYPE QPMK.

  CLEAR: PS_QPMK, P_FOUND.
  CHECK P_MIC IS NOT INITIAL.

  READ TABLE ST_QMC INTO LS_QMC
    WITH TABLE KEY MKMNR = P_MIC WERKS = P_WERKS.
  IF SY-SUBRC <> 0.
    CLEAR LS_QMC.
    LS_QMC-MKMNR = P_MIC.
    LS_QMC-WERKS = P_WERKS.

    IF P_WERKS IS NOT INITIAL.
      SELECT ZAEHLER MKMNR VERSION WERKS GUELTIGAB LOEKZ
             STELLEN MASSEINHSW TOLERANZUN TOLERANZOB
        INTO CORRESPONDING FIELDS OF TABLE LT_QPMK
        FROM QPMK
        WHERE MKMNR     = P_MIC
          AND WERKS     = P_WERKS
          AND GUELTIGAB <= SY-DATUM.
    ENDIF.
    IF LT_QPMK[] IS INITIAL.
      SELECT ZAEHLER MKMNR VERSION WERKS GUELTIGAB LOEKZ
             STELLEN MASSEINHSW TOLERANZUN TOLERANZOB
        INTO CORRESPONDING FIELDS OF TABLE LT_QPMK
        FROM QPMK
        WHERE MKMNR     = P_MIC
          AND GUELTIGAB <= SY-DATUM.
    ENDIF.

    IF LT_QPMK[] IS NOT INITIAL.
      LOOP AT LT_QPMK INTO LS_QPMK WHERE LOEKZ = '2'.
        APPEND LS_QPMK TO LT_REL.
      ENDLOOP.
      IF LT_REL[] IS NOT INITIAL.
        LT_QPMK[] = LT_REL[].
      ELSE.
        LT_REL[] = LT_QPMK[].
        DELETE LT_REL WHERE LOEKZ = '4'.
        IF LT_REL[] IS NOT INITIAL.
          LT_QPMK[] = LT_REL[].
        ENDIF.
      ENDIF.
      SORT LT_QPMK BY GUELTIGAB DESCENDING VERSION DESCENDING.
      READ TABLE LT_QPMK INTO LS_QPMK INDEX 1.
      IF SY-SUBRC = 0.
        LS_QMC-FOUND = 'X'.
        LS_QMC-QPMK  = LS_QPMK.
      ENDIF.
    ELSE.
      " Cadangan bila hanya ada versi masa depan (GUELTIGAB > hari ini)
      IF P_WERKS IS NOT INITIAL.
        SELECT ZAEHLER MKMNR VERSION WERKS GUELTIGAB LOEKZ
               STELLEN MASSEINHSW TOLERANZUN TOLERANZOB
          INTO CORRESPONDING FIELDS OF TABLE LT_QPMK
          FROM QPMK
          WHERE MKMNR = P_MIC
            AND WERKS = P_WERKS.
      ENDIF.
      IF LT_QPMK[] IS INITIAL.
        SELECT ZAEHLER MKMNR VERSION WERKS GUELTIGAB LOEKZ
               STELLEN MASSEINHSW TOLERANZUN TOLERANZOB
          INTO CORRESPONDING FIELDS OF TABLE LT_QPMK
          FROM QPMK
          WHERE MKMNR = P_MIC.
      ENDIF.
      IF LT_QPMK[] IS NOT INITIAL.
        REFRESH LT_REL.
        LOOP AT LT_QPMK INTO LS_QPMK WHERE LOEKZ = '2'.
          APPEND LS_QPMK TO LT_REL.
        ENDLOOP.
        IF LT_REL[] IS NOT INITIAL.
          LT_QPMK[] = LT_REL[].
        ELSE.
          LT_REL[] = LT_QPMK[].
          DELETE LT_REL WHERE LOEKZ = '4'.
          IF LT_REL[] IS NOT INITIAL.
            LT_QPMK[] = LT_REL[].
          ENDIF.
        ENDIF.
        SORT LT_QPMK BY GUELTIGAB ASCENDING VERSION ASCENDING.
        READ TABLE LT_QPMK INTO LS_QPMK INDEX 1.
        IF SY-SUBRC = 0.
          LS_QMC-FOUND = 'X'.
          LS_QMC-QPMK  = LS_QPMK.
        ENDIF.
      ENDIF.
    ENDIF.

    INSERT LS_QMC INTO TABLE ST_QMC.
  ENDIF.

  IF LS_QMC-FOUND = 'X'.
    PS_QPMK = LS_QMC-QPMK.
    P_FOUND = 'X'.
  ENDIF.
ENDFORM.                    " GET_QPMK_LATEST

*&---------------------------------------------------------------------*
*&      Form  GET_QPMT_LATEST
*&---------------------------------------------------------------------*
* 09/12/2026: ambil teks pendek MIC (QPMT) versi terbaru yg berlaku
* (GUELTIGAB <= SY-DATUM), bahasa E, tidak terhapus (GELOESCHT = ' ').
*----------------------------------------------------------------------*
FORM GET_QPMT_LATEST USING    P_MIC   TYPE QPMT-MKMNR
                              P_WERKS TYPE QPMK-WERKS
                     CHANGING P_TEXT  TYPE QPMT-KURZTEXT
                              P_FOUND TYPE C.
  TYPES: BEGIN OF LTY_QTC,
           MKMNR TYPE QPMT-MKMNR,
           WERKS TYPE QPMK-WERKS,
           FOUND TYPE C LENGTH 1,
           TEXT  TYPE QPMT-KURZTEXT,
         END OF LTY_QTC.
  STATICS: ST_QTC TYPE HASHED TABLE OF LTY_QTC
             WITH UNIQUE KEY MKMNR WERKS.
  DATA: LS_QTC  TYPE LTY_QTC,
        LT_QPMT TYPE STANDARD TABLE OF QPMT,
        LS_QPMT TYPE QPMT.

  CLEAR: P_TEXT, P_FOUND.
  CHECK P_MIC IS NOT INITIAL.

  READ TABLE ST_QTC INTO LS_QTC
    WITH TABLE KEY MKMNR = P_MIC WERKS = P_WERKS.
  IF SY-SUBRC <> 0.
    CLEAR LS_QTC.
    LS_QTC-MKMNR = P_MIC.
    LS_QTC-WERKS = P_WERKS.

    IF P_WERKS IS NOT INITIAL.
      SELECT ZAEHLER MKMNR VERSION GUELTIGAB KURZTEXT
        INTO CORRESPONDING FIELDS OF TABLE LT_QPMT
        FROM QPMT
        WHERE MKMNR     = P_MIC
          AND ZAEHLER   = P_WERKS
          AND SPRACHE   = 'E'
          AND GUELTIGAB <= SY-DATUM
          AND GELOESCHT = ' '.
    ENDIF.
    IF LT_QPMT[] IS INITIAL.
      SELECT ZAEHLER MKMNR VERSION GUELTIGAB KURZTEXT
        INTO CORRESPONDING FIELDS OF TABLE LT_QPMT
        FROM QPMT
        WHERE MKMNR     = P_MIC
          AND SPRACHE   = 'E'
          AND GUELTIGAB <= SY-DATUM
          AND GELOESCHT = ' '.
    ENDIF.
    IF LT_QPMT[] IS INITIAL.
      SELECT ZAEHLER MKMNR VERSION GUELTIGAB KURZTEXT
        INTO CORRESPONDING FIELDS OF TABLE LT_QPMT
        FROM QPMT
        WHERE MKMNR   = P_MIC
          AND SPRACHE = 'E'.
    ENDIF.
    IF LT_QPMT[] IS NOT INITIAL.
      SORT LT_QPMT BY GUELTIGAB DESCENDING VERSION DESCENDING.
      READ TABLE LT_QPMT INTO LS_QPMT INDEX 1.
      IF SY-SUBRC = 0.
        LS_QTC-FOUND = 'X'.
        LS_QTC-TEXT  = LS_QPMT-KURZTEXT.
      ENDIF.
    ENDIF.

    INSERT LS_QTC INTO TABLE ST_QTC.
  ENDIF.

  IF LS_QTC-FOUND = 'X'.
    P_TEXT  = LS_QTC-TEXT.
    P_FOUND = 'X'.
  ENDIF.
ENDFORM.                    " GET_QPMT_LATEST
