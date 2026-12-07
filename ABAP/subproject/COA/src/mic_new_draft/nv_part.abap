
*======================================================================*
* MODE BARU (3 panel, gaya ZQM001B) - FORM
*======================================================================*

*&---------------------------------------------------------------------*
*&      Form  NV_MAIN
*&---------------------------------------------------------------------*
FORM NV_MAIN.
  DATA LV_ANS TYPE C LENGTH 1.

  T9000 = 'Mapping COA per Material'.
  PERFORM NV_LOCK.
  PERFORM NV_LOAD.

  DO.
    CALL SELECTION-SCREEN 9000.
    PERFORM NV_CHECK_GRIDS.
    IF GV_NV_DIRTY <> 'X' OR GV_NV_RO = 'X'.
      EXIT.
    ENDIF.
    CLEAR LV_ANS.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Perubahan belum disimpan'
        TEXT_QUESTION         = 'Simpan perubahan sebelum keluar?'
        TEXT_BUTTON_1         = 'Simpan'
        ICON_BUTTON_1         = 'ICON_SYSTEM_SAVE'
        TEXT_BUTTON_2         = 'Buang'
        ICON_BUTTON_2         = 'ICON_DELETE'
        DEFAULT_BUTTON        = '1'
        DISPLAY_CANCEL_BUTTON = 'X'
      IMPORTING
        ANSWER                = LV_ANS
      EXCEPTIONS
        OTHERS                = 1.
    CASE LV_ANS.
      WHEN '1'.
        PERFORM NV_SAVE.
        IF GV_NV_DIRTY <> 'X'.
          EXIT.
        ENDIF.
      WHEN '2'.
        EXIT.
      WHEN OTHERS.
        " kembali ke layar maintenance
    ENDCASE.
  ENDDO.

  PERFORM NV_FREE.
  PERFORM NV_UNLOCK.
ENDFORM.                    "NV_MAIN

*&---------------------------------------------------------------------*
*&      Form  NV_LOCK / NV_UNLOCK
*&---------------------------------------------------------------------*
FORM NV_LOCK.
  CLEAR: GV_NV_RO, GV_NV_LOCKED, GV_NV_LOCKBY.
  CALL FUNCTION 'ENQUEUE_E_TABLE'
    EXPORTING
      MODE_RSTABLE   = 'E'
      TABNAME        = 'ZMAP_COA'
    EXCEPTIONS
      FOREIGN_LOCK   = 1
      SYSTEM_FAILURE = 2
      OTHERS         = 3.
  IF SY-SUBRC <> 0.
    GV_NV_RO     = 'X'.
    GV_NV_LOCKBY = SY-MSGV1.
    RETURN.
  ENDIF.
  GV_NV_LOCKED = 'X'.
ENDFORM.                    "NV_LOCK

FORM NV_UNLOCK.
  IF GV_NV_LOCKED <> 'X'.
    RETURN.
  ENDIF.
  CALL FUNCTION 'DEQUEUE_E_TABLE'
    EXPORTING
      MODE_RSTABLE = 'E'
      TABNAME      = 'ZMAP_COA'.
  CLEAR GV_NV_LOCKED.
ENDFORM.                    "NV_UNLOCK

*&---------------------------------------------------------------------*
*&      Form  NV_LOAD
*&---------------------------------------------------------------------*
FORM NV_LOAD.
  DATA: LT_DB  TYPE STANDARD TABLE OF ZMAP_COA,
        LS_DB  TYPE ZMAP_COA,
        LS_A   TYPE TY_NV_ALL,
        LS_M   TYPE TY_NV_MAT.

  SELECT * FROM ZMAP_COA INTO TABLE LT_DB
    WHERE MATNR IN S_NMAT.

  REFRESH: GT_NV_ALL, GT_NV_MAT.
  CLEAR GV_NV_ROWID.
  LOOP AT LT_DB INTO LS_DB.
    CLEAR LS_A.
    MOVE-CORRESPONDING LS_DB TO LS_A.
    ADD 1 TO GV_NV_ROWID.
    LS_A-ROWID = GV_NV_ROWID.
    IF LS_A-KUNNR IS INITIAL.
      LS_A-PANEL = 'I'.
    ELSE.
      LS_A-PANEL = 'K'.
    ENDIF.
    APPEND LS_A TO GT_NV_ALL.
  ENDLOOP.

  PERFORM NV_FILL_NAME1.

  LOOP AT GT_NV_ALL INTO LS_A.
    READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS
      WITH KEY MATNR = LS_A-MATNR.
    IF SY-SUBRC <> 0.
      CLEAR LS_M.
      LS_M-MATNR = LS_A-MATNR.
      APPEND LS_M TO GT_NV_MAT.
    ENDIF.
  ENDLOOP.
  PERFORM NV_FILL_MAKTX.
  SORT GT_NV_MAT BY MATNR.

  READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS
    WITH KEY MATNR = GV_NV_MAT.
  IF SY-SUBRC <> 0.
    CLEAR GV_NV_MAT.
    READ TABLE GT_NV_MAT INTO LS_M INDEX 1.
    IF SY-SUBRC = 0.
      GV_NV_MAT = LS_M-MATNR.
    ENDIF.
  ENDIF.

  CLEAR GV_NV_DIRTY.
  PERFORM NV_REFRESH_MAT.
  PERFORM NV_REFRESH_VIEWS.
ENDFORM.                    "NV_LOAD

*&---------------------------------------------------------------------*
*&      Form  NV_FILL_NAME1
*&---------------------------------------------------------------------*
FORM NV_FILL_NAME1.
  TYPES: BEGIN OF LTY_K,
           KUNNR TYPE KNA1-KUNNR,
           NAME1 TYPE KNA1-NAME1,
         END OF LTY_K.
  DATA: LT_KEY TYPE STANDARD TABLE OF LTY_K,
        LT_K   TYPE SORTED TABLE OF LTY_K WITH UNIQUE KEY KUNNR,
        LS_K   TYPE LTY_K.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE KUNNR IS NOT INITIAL.
    LS_K-KUNNR = <A>-KUNNR.
    APPEND LS_K TO LT_KEY.
  ENDLOOP.
  IF LT_KEY IS INITIAL.
    RETURN.
  ENDIF.
  SORT LT_KEY BY KUNNR.
  DELETE ADJACENT DUPLICATES FROM LT_KEY COMPARING KUNNR.
  SELECT KUNNR NAME1 FROM KNA1 INTO TABLE LT_K
    FOR ALL ENTRIES IN LT_KEY
    WHERE KUNNR = LT_KEY-KUNNR.
  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE KUNNR IS NOT INITIAL.
    READ TABLE LT_K INTO LS_K WITH TABLE KEY KUNNR = <A>-KUNNR.
    IF SY-SUBRC = 0.
      <A>-NAME1 = LS_K-NAME1.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "NV_FILL_NAME1

*&---------------------------------------------------------------------*
*&      Form  NV_FILL_MAKTX
*&---------------------------------------------------------------------*
FORM NV_FILL_MAKTX.
  TYPES: BEGIN OF LTY_T,
           MATNR TYPE MAKT-MATNR,
           MAKTX TYPE MAKT-MAKTX,
         END OF LTY_T.
  DATA: LT_T TYPE SORTED TABLE OF LTY_T WITH UNIQUE KEY MATNR,
        LS_T TYPE LTY_T.
  FIELD-SYMBOLS <M> TYPE TY_NV_MAT.

  IF GT_NV_MAT IS INITIAL.
    RETURN.
  ENDIF.
  SELECT MATNR MAKTX FROM MAKT INTO TABLE LT_T
    FOR ALL ENTRIES IN GT_NV_MAT
    WHERE MATNR = GT_NV_MAT-MATNR
      AND SPRAS = SY-LANGU.
  LOOP AT GT_NV_MAT ASSIGNING <M> WHERE MAKTX IS INITIAL.
    READ TABLE LT_T INTO LS_T WITH TABLE KEY MATNR = <M>-MATNR.
    IF SY-SUBRC = 0.
      <M>-MAKTX = LS_T-MAKTX.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "NV_FILL_MAKTX

*&---------------------------------------------------------------------*
*&      Form  NV_REFRESH_MAT : hitung jumlah & warna panel material
*&---------------------------------------------------------------------*
FORM NV_REFRESH_MAT.
  DATA LS_STBL TYPE LVC_S_STBL.
  FIELD-SYMBOLS: <M> TYPE TY_NV_MAT,
                 <A> TYPE TY_NV_ALL.

  LOOP AT GT_NV_MAT ASSIGNING <M>.
    CLEAR: <M>-N_MIC, <M>-N_CST, <M>-N_DEL, <M>-N_CHG, <M>-INFO,
           <M>-ROWCOLOR.
    LOOP AT GT_NV_ALL ASSIGNING <A> WHERE MATNR = <M>-MATNR.
      IF <A>-DELETION = 'X'.
        ADD 1 TO <M>-N_DEL.
      ELSEIF <A>-PANEL = 'K'.
        ADD 1 TO <M>-N_CST.
      ELSE.
        ADD 1 TO <M>-N_MIC.
      ENDIF.
      IF <A>-STAT <> SPACE.
        ADD 1 TO <M>-N_CHG.
      ENDIF.
    ENDLOOP.
    IF <M>-N_CHG > 0.
      <M>-INFO = 'Belum disimpan'.
      <M>-ROWCOLOR = 'C300'.
    ENDIF.
    IF <M>-MATNR = GV_NV_MAT.
      <M>-ROWCOLOR = 'C510'.
    ENDIF.
  ENDLOOP.

  IF GO_NV_GRID_M IS BOUND.
    LS_STBL-ROW = 'X'.
    LS_STBL-COL = 'X'.
    GO_NV_GRID_M->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
  ENDIF.
ENDFORM.                    "NV_REFRESH_MAT

*&---------------------------------------------------------------------*
*&      Form  NV_BUILD_VIEWS : isi panel MIC & customer dari GT_NV_ALL
*&---------------------------------------------------------------------*
FORM NV_BUILD_VIEWS.
  DATA: LS_V   TYPE TY_NV_V,
        LS_STY TYPE LVC_S_STYL.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  REFRESH: GT_NV_MIC, GT_NV_CST.
  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE MATNR = GV_NV_MAT.
    CLEAR LS_V.
    MOVE-CORRESPONDING <A> TO LS_V.
    IF <A>-ERR = 'X'.
      LS_V-ROWCOLOR = 'C610'.
    ELSEIF <A>-DELETION = 'X'.
      LS_V-ROWCOLOR = 'C600'.
    ELSEIF <A>-STAT <> SPACE.
      LS_V-ROWCOLOR = 'C300'.
    ENDIF.
*   Key (Customer, MIC) hanya bisa diisi di baris baru
    IF <A>-STAT <> 'N'.
      LS_STY-FIELDNAME = 'KUNNR'.
      LS_STY-STYLE     = CL_GUI_ALV_GRID=>MC_STYLE_DISABLED.
      INSERT LS_STY INTO TABLE LS_V-CELLSTYLE.
      LS_STY-FIELDNAME = 'MIC'.
      INSERT LS_STY INTO TABLE LS_V-CELLSTYLE.
    ENDIF.
    IF <A>-PANEL = 'K'.
      APPEND LS_V TO GT_NV_CST.
    ELSE.
      APPEND LS_V TO GT_NV_MIC.
    ENDIF.
  ENDLOOP.
  SORT GT_NV_MIC BY SEQ_NO MIC.
  SORT GT_NV_CST BY KUNNR SEQ_NO MIC.
ENDFORM.                    "NV_BUILD_VIEWS

*&---------------------------------------------------------------------*
*&      Form  NV_REFRESH_VIEWS
*&---------------------------------------------------------------------*
FORM NV_REFRESH_VIEWS.
  DATA: LS_STBL TYPE LVC_S_STBL,
        LS_V    TYPE TY_NV_V,
        LT_ROW  TYPE LVC_T_ROW,
        LS_ROW  TYPE LVC_S_ROW.

  PERFORM NV_BUILD_VIEWS.
  IF GO_NV_GRID_I IS NOT BOUND.
    RETURN.
  ENDIF.
  LS_STBL-ROW = 'X'.
  LS_STBL-COL = 'X'.
  GO_NV_GRID_I->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
  GO_NV_GRID_K->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).

  IF GV_NV_SELID IS NOT INITIAL.
    READ TABLE GT_NV_MIC INTO LS_V WITH KEY ROWID = GV_NV_SELID.
    IF SY-SUBRC = 0.
      LS_ROW-INDEX = SY-TABIX.
      APPEND LS_ROW TO LT_ROW.
      GO_NV_GRID_I->SET_SELECTED_ROWS( IT_INDEX_ROWS = LT_ROW ).
    ENDIF.
    CLEAR GV_NV_SELID.
  ENDIF.
  PERFORM NV_SET_TITLES.
ENDFORM.                    "NV_REFRESH_VIEWS

*&---------------------------------------------------------------------*
*&      Form  NV_SET_TITLES
*&---------------------------------------------------------------------*
FORM NV_SET_TITLES.
  DATA: LV_T   TYPE LVC_TITLE,
        LV_MAT TYPE C LENGTH 40,
        LV_N   TYPE C LENGTH 10,
        LV_D   TYPE C LENGTH 10,
        LS_V   TYPE TY_NV_V,
        LV_ACT TYPE I,
        LV_DEL TYPE I.

  IF GO_NV_GRID_I IS NOT BOUND.
    RETURN.
  ENDIF.
  PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_MAT.

  LV_ACT = 0. LV_DEL = 0.
  LOOP AT GT_NV_MIC INTO LS_V.
    IF LS_V-DELETION = 'X'. ADD 1 TO LV_DEL. ELSE. ADD 1 TO LV_ACT. ENDIF.
  ENDLOOP.
  WRITE LV_ACT TO LV_N LEFT-JUSTIFIED.
  WRITE LV_DEL TO LV_D LEFT-JUSTIFIED.
  CONCATENATE 'MIC' LV_MAT '-' LV_N 'aktif,' LV_D
              'ditandai hapus (umum, semua customer)'
    INTO LV_T SEPARATED BY SPACE.
  GO_NV_GRID_I->SET_GRIDTITLE( LV_T ).

  LV_ACT = 0.
  LOOP AT GT_NV_CST INTO LS_V WHERE DELETION <> 'X'.
    ADD 1 TO LV_ACT.
  ENDLOOP.
  WRITE LV_ACT TO LV_N LEFT-JUSTIFIED.
  CONCATENATE 'Customer khusus' LV_MAT '-' LV_N
              'baris (menimpa mapping umum per MIC)'
    INTO LV_T SEPARATED BY SPACE.
  GO_NV_GRID_K->SET_GRIDTITLE( LV_T ).

  LV_ACT = LINES( GT_NV_MAT ).
  WRITE LV_ACT TO LV_N LEFT-JUSTIFIED.
  CONCATENATE 'Material (' LV_N ')' INTO LV_T SEPARATED BY SPACE.
  GO_NV_GRID_M->SET_GRIDTITLE( LV_T ).
ENDFORM.                    "NV_SET_TITLES

*&---------------------------------------------------------------------*
*&      Form  NV_MAT_OUT
*&---------------------------------------------------------------------*
FORM NV_MAT_OUT USING PV_MAT TYPE ZMAP_COA-MATNR
                CHANGING CV_OUT TYPE C.
  CLEAR CV_OUT.
  CALL FUNCTION 'CONVERSION_EXIT_MATN1_OUTPUT'
    EXPORTING
      INPUT  = PV_MAT
    IMPORTING
      OUTPUT = CV_OUT
    EXCEPTIONS
      OTHERS = 1.
  IF SY-SUBRC <> 0.
    CV_OUT = PV_MAT.
  ENDIF.
ENDFORM.                    "NV_MAT_OUT

*&---------------------------------------------------------------------*
*&      Form  NV_CHECK_GRIDS : ambil input grid lalu salin ke GT_NV_ALL
*&---------------------------------------------------------------------*
FORM NV_CHECK_GRIDS.
  IF GO_NV_GRID_I IS BOUND.
    GO_NV_GRID_I->CHECK_CHANGED_DATA( ).
  ENDIF.
  IF GO_NV_GRID_K IS BOUND.
    GO_NV_GRID_K->CHECK_CHANGED_DATA( ).
  ENDIF.
  PERFORM NV_SYNC_VIEWS.
ENDFORM.                    "NV_CHECK_GRIDS

*&---------------------------------------------------------------------*
*&      Form  NV_SYNC_VIEWS
*&---------------------------------------------------------------------*
FORM NV_SYNC_VIEWS.
  DATA LS_V TYPE TY_NV_V.
  LOOP AT GT_NV_MIC INTO LS_V.
    PERFORM NV_SYNC_ROW USING LS_V.
  ENDLOOP.
  LOOP AT GT_NV_CST INTO LS_V.
    PERFORM NV_SYNC_ROW USING LS_V.
  ENDLOOP.
ENDFORM.                    "NV_SYNC_VIEWS

*&---------------------------------------------------------------------*
*&      Form  NV_SYNC_ROW
*&---------------------------------------------------------------------*
FORM NV_SYNC_ROW USING PS_V TYPE TY_NV_V.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = PS_V-ROWID.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  IF <A>-SEQ_NO      = PS_V-SEQ_NO
     AND <A>-MIC_DESC    = PS_V-MIC_DESC
     AND <A>-LOWER_LIMIT = PS_V-LOWER_LIMIT
     AND <A>-UPPER_LIMIT = PS_V-UPPER_LIMIT
     AND <A>-UOM         = PS_V-UOM
     AND <A>-METHOD      = PS_V-METHOD
     AND <A>-MAPPING     = PS_V-MAPPING
     AND <A>-MIC         = PS_V-MIC
     AND <A>-KUNNR       = PS_V-KUNNR.
    RETURN.
  ENDIF.
  <A>-SEQ_NO      = PS_V-SEQ_NO.
  <A>-MIC_DESC    = PS_V-MIC_DESC.
  <A>-LOWER_LIMIT = PS_V-LOWER_LIMIT.
  <A>-UPPER_LIMIT = PS_V-UPPER_LIMIT.
  <A>-UOM         = PS_V-UOM.
  <A>-METHOD      = PS_V-METHOD.
  <A>-MAPPING     = PS_V-MAPPING.
  IF <A>-STAT = 'N'.
    <A>-MIC   = PS_V-MIC.
    <A>-KUNNR = PS_V-KUNNR.
  ELSE.
    <A>-STAT = 'U'.
  ENDIF.
  CLEAR: <A>-ERR, <A>-REMARK.
  GV_NV_DIRTY = 'X'.
ENDFORM.                    "NV_SYNC_ROW

*&---------------------------------------------------------------------*
*&      Form  NV_PICK_MAT
*&---------------------------------------------------------------------*
FORM NV_PICK_MAT USING PV_IDX.
  DATA LS_M TYPE TY_NV_MAT.
  PERFORM NV_CHECK_GRIDS.
  READ TABLE GT_NV_MAT INTO LS_M INDEX PV_IDX.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  GV_NV_MAT = LS_M-MATNR.
  PERFORM NV_REFRESH_MAT.
  PERFORM NV_REFRESH_VIEWS.
ENDFORM.                    "NV_PICK_MAT

*&---------------------------------------------------------------------*
*&      Form  NV_UCOMM : tombol toolbar ketiga grid
*&---------------------------------------------------------------------*
FORM NV_UCOMM USING PV_UCOMM TYPE SY-UCOMM.
  PERFORM NV_CHECK_GRIDS.
  CASE PV_UCOMM.
    WHEN 'M_ADD'. PERFORM NV_MAT_ADD USING SPACE.
    WHEN 'M_CPY'. PERFORM NV_MAT_ADD USING 'X'.
    WHEN 'M_DEL'. PERFORM NV_MAT_DEL.
    WHEN 'I_ADD'. PERFORM NV_ROW_ADD USING 'I'.
    WHEN 'I_UP'.  PERFORM NV_MOVE USING -1.
    WHEN 'I_DN'.  PERFORM NV_MOVE USING 1.
    WHEN 'I_DEL'. PERFORM NV_ROW_DEL USING GO_NV_GRID_I GT_NV_MIC 'X'.
    WHEN 'I_UND'. PERFORM NV_ROW_DEL USING GO_NV_GRID_I GT_NV_MIC SPACE.
    WHEN 'K_ADD'. PERFORM NV_ROW_ADD USING 'K'.
    WHEN 'K_DEL'. PERFORM NV_ROW_DEL USING GO_NV_GRID_K GT_NV_CST 'X'.
    WHEN 'K_UND'. PERFORM NV_ROW_DEL USING GO_NV_GRID_K GT_NV_CST SPACE.
  ENDCASE.
  PERFORM NV_REFRESH_MAT.
  PERFORM NV_REFRESH_VIEWS.
ENDFORM.                    "NV_UCOMM

*&---------------------------------------------------------------------*
*&      Form  NV_GET_SEL : ROWID baris terpilih di grid
*&---------------------------------------------------------------------*
FORM NV_GET_SEL USING PO_GRID TYPE REF TO CL_GUI_ALV_GRID
                      PT_VIEW TYPE TY_NV_T_V
                CHANGING PT_ID TYPE TY_NV_T_ID.
  DATA: LT_ROW TYPE LVC_T_ROW,
        LS_ROW TYPE LVC_S_ROW,
        LS_V   TYPE TY_NV_V.

  REFRESH PT_ID.
  PO_GRID->GET_SELECTED_ROWS( IMPORTING ET_INDEX_ROWS = LT_ROW ).
  LOOP AT LT_ROW INTO LS_ROW WHERE ROWTYPE IS INITIAL.
    READ TABLE PT_VIEW INTO LS_V INDEX LS_ROW-INDEX.
    IF SY-SUBRC = 0.
      APPEND LS_V-ROWID TO PT_ID.
    ENDIF.
  ENDLOOP.
  IF PT_ID IS INITIAL.
    MESSAGE 'Pilih baris dulu (klik kotak di kiri baris)' TYPE 'S'
      DISPLAY LIKE 'W'.
  ENDIF.
ENDFORM.                    "NV_GET_SEL

*&---------------------------------------------------------------------*
*&      Form  NV_MAT_ADD : material baru / copy MIC dari material terpilih
*&---------------------------------------------------------------------*
FORM NV_MAT_ADD USING PV_COPY TYPE C.
  DATA: LT_FLD  TYPE STANDARD TABLE OF SVAL,
        LS_FLD  TYPE SVAL,
        LV_RC   TYPE C LENGTH 1,
        LV_MAT  TYPE ZMAP_COA-MATNR,
        LV_CHK  TYPE MARA-MATNR,
        LV_TTL  TYPE C LENGTH 60,
        LV_OUT  TYPE C LENGTH 40,
        LS_M    TYPE TY_NV_MAT,
        LS_A    TYPE TY_NV_ALL,
        LT_NEW  TYPE STANDARD TABLE OF TY_NV_ALL,
        LT_DB   TYPE STANDARD TABLE OF ZMAP_COA,
        LS_DB   TYPE ZMAP_COA.

  IF PV_COPY = 'X'.
    IF GV_NV_MAT IS INITIAL.
      MESSAGE 'Pilih material sumber dulu' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_OUT.
    CONCATENATE 'Copy MIC dari' LV_OUT 'ke material'
      INTO LV_TTL SEPARATED BY SPACE.
  ELSE.
    LV_TTL = 'Material baru'.
  ENDIF.

  LS_FLD-TABNAME   = 'MARA'.
  LS_FLD-FIELDNAME = 'MATNR'.
  LS_FLD-FIELD_OBL = 'X'.
  APPEND LS_FLD TO LT_FLD.
  CALL FUNCTION 'POPUP_GET_VALUES'
    EXPORTING
      POPUP_TITLE     = LV_TTL
    IMPORTING
      RETURNCODE      = LV_RC
    TABLES
      FIELDS          = LT_FLD
    EXCEPTIONS
      ERROR_IN_FIELDS = 1
      OTHERS          = 2.
  IF SY-SUBRC <> 0 OR LV_RC = 'A'.
    RETURN.
  ENDIF.
  READ TABLE LT_FLD INTO LS_FLD INDEX 1.
  CALL FUNCTION 'CONVERSION_EXIT_MATN1_INPUT'
    EXPORTING
      INPUT        = LS_FLD-VALUE
    IMPORTING
      OUTPUT       = LV_MAT
    EXCEPTIONS
      LENGTH_ERROR = 1
      OTHERS       = 2.
  SELECT SINGLE MATNR INTO LV_CHK FROM MARA WHERE MATNR = LV_MAT.
  IF SY-SUBRC <> 0.
    MESSAGE 'Material tidak ditemukan di MARA' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

* Material sudah ada (di layar atau di DB tapi tersaring filter)
  READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS WITH KEY MATNR = LV_MAT.
  IF SY-SUBRC <> 0.
    SELECT * FROM ZMAP_COA INTO TABLE LT_DB WHERE MATNR = LV_MAT.
    LOOP AT LT_DB INTO LS_DB.
      CLEAR LS_A.
      MOVE-CORRESPONDING LS_DB TO LS_A.
      ADD 1 TO GV_NV_ROWID.
      LS_A-ROWID = GV_NV_ROWID.
      IF LS_A-KUNNR IS INITIAL.
        LS_A-PANEL = 'I'.
      ELSE.
        LS_A-PANEL = 'K'.
      ENDIF.
      APPEND LS_A TO GT_NV_ALL.
    ENDLOOP.
    IF LT_DB IS NOT INITIAL.
      PERFORM NV_FILL_NAME1.
    ENDIF.
    CLEAR LS_M.
    LS_M-MATNR = LV_MAT.
    APPEND LS_M TO GT_NV_MAT.
    PERFORM NV_FILL_MAKTX.
    SORT GT_NV_MAT BY MATNR.
  ENDIF.

  IF PV_COPY = 'X'.
    READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
      WITH KEY MATNR = LV_MAT.
    IF SY-SUBRC = 0.
      GV_NV_MAT = LV_MAT.
      MESSAGE 'Material tujuan sudah punya mapping, copy dibatalkan'
        TYPE 'S' DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    LOOP AT GT_NV_ALL INTO LS_A
      WHERE MATNR = GV_NV_MAT AND DELETION <> 'X'.
      LS_A-MATNR = LV_MAT.
      ADD 1 TO GV_NV_ROWID.
      LS_A-ROWID = GV_NV_ROWID.
      LS_A-STAT  = 'N'.
      CLEAR: LS_A-CPUDT, LS_A-CPUTM, LS_A-USNAM, LS_A-TERM1,
             LS_A-AEDAT, LS_A-PSOTM, LS_A-AENAM, LS_A-TERM2,
             LS_A-ERR, LS_A-REMARK.
      APPEND LS_A TO LT_NEW.
    ENDLOOP.
    APPEND LINES OF LT_NEW TO GT_NV_ALL.
    IF LT_NEW IS NOT INITIAL.
      GV_NV_DIRTY = 'X'.
    ENDIF.
  ENDIF.
  GV_NV_MAT = LV_MAT.
ENDFORM.                    "NV_MAT_ADD

*&---------------------------------------------------------------------*
*&      Form  NV_MAT_DEL : tandai hapus semua baris material terpilih
*&---------------------------------------------------------------------*
FORM NV_MAT_DEL.
  DATA: LV_ANS TYPE C LENGTH 1,
        LV_OUT TYPE C LENGTH 40,
        LV_Q   TYPE C LENGTH 200.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  IF GV_NV_MAT IS INITIAL.
    RETURN.
  ENDIF.
  PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_OUT.
  CONCATENATE 'Tandai hapus semua MIC & customer khusus material'
              LV_OUT '? (berlaku setelah Simpan)'
    INTO LV_Q SEPARATED BY SPACE.
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      TITLEBAR              = 'Hapus material'
      TEXT_QUESTION         = LV_Q
      TEXT_BUTTON_1         = 'Hapus'
      TEXT_BUTTON_2         = 'Batal'
      DEFAULT_BUTTON        = '2'
      DISPLAY_CANCEL_BUTTON = SPACE
    IMPORTING
      ANSWER                = LV_ANS
    EXCEPTIONS
      OTHERS                = 1.
  IF LV_ANS <> '1'.
    RETURN.
  ENDIF.
  DELETE GT_NV_ALL WHERE MATNR = GV_NV_MAT AND STAT = 'N'.
  LOOP AT GT_NV_ALL ASSIGNING <A>
    WHERE MATNR = GV_NV_MAT AND DELETION <> 'X'.
    <A>-DELETION = 'X'.
    <A>-STAT     = 'U'.
  ENDLOOP.
  GV_NV_DIRTY = 'X'.
ENDFORM.                    "NV_MAT_DEL

*&---------------------------------------------------------------------*
*&      Form  NV_ROW_ADD : baris kosong di panel MIC (I) / customer (K)
*&---------------------------------------------------------------------*
FORM NV_ROW_ADD USING PV_PANEL TYPE C.
  DATA: LS_A   TYPE TY_NV_ALL,
        LV_MAX TYPE ZMAP_COA-SEQ_NO.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  IF GV_NV_MAT IS INITIAL.
    MESSAGE 'Pilih atau buat material dulu' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  CLEAR LS_A.
  LS_A-MATNR = GV_NV_MAT.
  LS_A-PANEL = PV_PANEL.
  LS_A-STAT  = 'N'.
  ADD 1 TO GV_NV_ROWID.
  LS_A-ROWID = GV_NV_ROWID.
  IF PV_PANEL = 'I'.
    LV_MAX = 0.
    LOOP AT GT_NV_ALL ASSIGNING <A>
      WHERE MATNR = GV_NV_MAT AND PANEL = 'I'.
      IF <A>-SEQ_NO > LV_MAX.
        LV_MAX = <A>-SEQ_NO.
      ENDIF.
    ENDLOOP.
    LS_A-SEQ_NO = LV_MAX + 1.
  ENDIF.
  APPEND LS_A TO GT_NV_ALL.
  GV_NV_DIRTY = 'X'.
ENDFORM.                    "NV_ROW_ADD

*&---------------------------------------------------------------------*
*&      Form  NV_ROW_DEL : PV_DEL = X tandai hapus, SPACE = undelete
*&---------------------------------------------------------------------*
FORM NV_ROW_DEL USING PO_GRID TYPE REF TO CL_GUI_ALV_GRID
                      PT_VIEW TYPE TY_NV_T_V
                      PV_DEL  TYPE C.
  DATA: LT_ID TYPE TY_NV_T_ID,
        LV_ID TYPE I.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  PERFORM NV_GET_SEL USING PO_GRID PT_VIEW CHANGING LT_ID.
  LOOP AT LT_ID INTO LV_ID.
    READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = LV_ID.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    IF PV_DEL = 'X'.
      IF <A>-STAT = 'N'.
        DELETE GT_NV_ALL WHERE ROWID = LV_ID.
      ELSEIF <A>-DELETION <> 'X'.
        <A>-DELETION = 'X'.
        <A>-STAT     = 'U'.
      ENDIF.
    ELSEIF <A>-DELETION = 'X'.
      CLEAR <A>-DELETION.
      <A>-STAT = 'U'.
    ENDIF.
    GV_NV_DIRTY = 'X'.
  ENDLOOP.
ENDFORM.                    "NV_ROW_DEL

*&---------------------------------------------------------------------*
*&      Form  NV_MOVE : geser urutan (SEQ_NO) MIC umum
*&---------------------------------------------------------------------*
FORM NV_MOVE USING PV_DIR TYPE I.
  DATA: LT_ID   TYPE TY_NV_T_ID,
        LT_ORD  TYPE TY_NV_T_ID,
        LV_ID   TYPE I,
        LV_NB   TYPE I,
        LV_POS  TYPE I,
        LV_NPOS TYPE I,
        LV_SEQ  TYPE ZMAP_COA-SEQ_NO,
        LV_I    TYPE I,
        LS_V    TYPE TY_NV_V.
  FIELD-SYMBOLS: <A> TYPE TY_NV_ALL,
                 <B> TYPE TY_NV_ALL.

  PERFORM NV_GET_SEL USING GO_NV_GRID_I GT_NV_MIC CHANGING LT_ID.
  IF LINES( LT_ID ) <> 1.
    IF LT_ID IS NOT INITIAL.
      MESSAGE 'Pilih satu baris saja untuk digeser' TYPE 'S'
        DISPLAY LIKE 'W'.
    ENDIF.
    RETURN.
  ENDIF.
  READ TABLE LT_ID INTO LV_ID INDEX 1.

* Urutan tampil MIC aktif (yang ditandai hapus tidak ikut)
  LOOP AT GT_NV_MIC INTO LS_V WHERE DELETION <> 'X'.
    APPEND LS_V-ROWID TO LT_ORD.
    IF LS_V-ROWID = LV_ID.
      LV_POS = LINES( LT_ORD ).
    ENDIF.
  ENDLOOP.
  IF LV_POS = 0.
    RETURN.
  ENDIF.
  LV_NPOS = LV_POS + PV_DIR.
  IF LV_NPOS < 1 OR LV_NPOS > LINES( LT_ORD ).
    RETURN.
  ENDIF.
  READ TABLE LT_ORD INTO LV_NB INDEX LV_NPOS.

  READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = LV_ID.
  READ TABLE GT_NV_ALL ASSIGNING <B> WITH KEY ROWID = LV_NB.
  IF <A>-SEQ_NO <> <B>-SEQ_NO.
*   Tukar nilai urutan dua baris
    LV_SEQ      = <A>-SEQ_NO.
    <A>-SEQ_NO  = <B>-SEQ_NO.
    <B>-SEQ_NO  = LV_SEQ.
    IF <A>-STAT = SPACE. <A>-STAT = 'U'. ENDIF.
    IF <B>-STAT = SPACE. <B>-STAT = 'U'. ENDIF.
  ELSE.
*   Urutan kembar: nomori ulang 1..n sesuai urutan baru
    DELETE LT_ORD INDEX LV_POS.
    INSERT LV_ID INTO LT_ORD INDEX LV_NPOS.
    LOOP AT LT_ORD INTO LV_NB.
      LV_I = SY-TABIX.
      READ TABLE GT_NV_ALL ASSIGNING <B> WITH KEY ROWID = LV_NB.
      IF <B>-SEQ_NO <> LV_I.
        <B>-SEQ_NO = LV_I.
        IF <B>-STAT = SPACE. <B>-STAT = 'U'. ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.
  GV_NV_SELID = LV_ID.
  GV_NV_DIRTY = 'X'.
ENDFORM.                    "NV_MOVE

*&---------------------------------------------------------------------*
*&      Form  NV_VALIDATE : aturan sama dengan mode lama
*&---------------------------------------------------------------------*
FORM NV_VALIDATE CHANGING PS_A TYPE TY_NV_ALL.
  DATA: LV_MATNR TYPE MARA-MATNR,
        LV_KUNNR TYPE KNA1-KUNNR,
        LV_MIC   TYPE QPMK-MKMNR,
        LV_DEL   TYPE ZMAP_COA-DELETION.

  CLEAR: PS_A-ERR, PS_A-REMARK.
  PERFORM NORMALIZE_UOM CHANGING PS_A-UOM.

  IF PS_A-STAT = 'N'.
    SELECT SINGLE MATNR INTO LV_MATNR FROM MARA
      WHERE MATNR = PS_A-MATNR.
    IF SY-SUBRC <> 0.
      PS_A-ERR = 'X'.
      CONCATENATE 'Material:' PS_A-MATNR 'is not valid/found!'
        INTO PS_A-REMARK SEPARATED BY SPACE.
      RETURN.
    ENDIF.

    IF PS_A-MIC IS NOT INITIAL.
      SELECT SINGLE Q~MKMNR INTO LV_MIC
        FROM QPMK AS Q INNER JOIN MARC AS M ON M~WERKS EQ Q~ZAEHLER
        WHERE Q~MKMNR EQ PS_A-MIC
          AND Q~LOEKZ EQ '2'
          AND M~MATNR EQ PS_A-MATNR.
      IF SY-SUBRC <> 0.
        PS_A-ERR = 'X'.
        CONCATENATE 'MIC:' PS_A-MIC 'is not valid in master data!'
          INTO PS_A-REMARK SEPARATED BY SPACE.
        RETURN.
      ENDIF.
    ENDIF.

    IF PS_A-PANEL = 'K'.
      IF PS_A-KUNNR IS INITIAL.
        PS_A-ERR = 'X'.
        PS_A-REMARK = 'Isi Customer untuk mapping khusus customer'.
        RETURN.
      ENDIF.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          INPUT  = PS_A-KUNNR
        IMPORTING
          OUTPUT = PS_A-KUNNR.
      SELECT SINGLE KUNNR NAME1 INTO (LV_KUNNR, PS_A-NAME1)
        FROM KNA1 WHERE KUNNR = PS_A-KUNNR.
      IF SY-SUBRC <> 0.
        PS_A-ERR = 'X'.
        CONCATENATE 'Customer Number:' PS_A-KUNNR 'is not valid/found!'
          INTO PS_A-REMARK SEPARATED BY SPACE.
        RETURN.
      ENDIF.
    ENDIF.

    SELECT SINGLE DELETION INTO LV_DEL FROM ZMAP_COA
      WHERE MATNR = PS_A-MATNR
        AND MIC   = PS_A-MIC
        AND KUNNR = PS_A-KUNNR.
    IF SY-SUBRC = 0.
      PS_A-ERR = 'X'.
      IF LV_DEL = 'X'.
        PS_A-REMARK = 'Sudah ada di ZMAP_COA tapi ditandai hapus, pakai Undelete'.
      ELSE.
        PS_A-REMARK = 'Sudah ada di ZMAP_COA (Material + MIC + Customer)'.
      ENDIF.
      RETURN.
    ENDIF.
  ENDIF.

  IF PS_A-MAPPING IS INITIAL.
    PS_A-ERR = 'X'.
    PS_A-REMARK = 'Please fill the mapping value...!'.
    RETURN.
  ENDIF.
  CONDENSE PS_A-MAPPING.
  IF PS_A-MAPPING <> 'JR Base Film'
     AND PS_A-MAPPING <> 'JR Converting'
     AND PS_A-MAPPING <> 'SR Base Film'
     AND PS_A-MAPPING <> 'SR Converting'.
    PS_A-ERR = 'X'.
    PS_A-REMARK = 'Mapping wajib: JR Base Film / JR Converting / SR Base Film / SR Converting'.
    RETURN.
  ENDIF.

  CONDENSE: PS_A-LOWER_LIMIT, PS_A-UPPER_LIMIT.
  IF PS_A-LOWER_LIMIT IS NOT INITIAL
     AND ( NOT ( PS_A-LOWER_LIMIT CO '0123456789., ' )
           OR NOT ( PS_A-LOWER_LIMIT CA '0123456789' ) ).
    PS_A-ERR = 'X'.
    PS_A-REMARK = 'Lower Limit hanya boleh berisi angka, koma, atau titik!'.
    RETURN.
  ENDIF.
  IF PS_A-UPPER_LIMIT IS NOT INITIAL
     AND ( NOT ( PS_A-UPPER_LIMIT CO '0123456789., ' )
           OR NOT ( PS_A-UPPER_LIMIT CA '0123456789' ) ).
    PS_A-ERR = 'X'.
    PS_A-REMARK = 'Upper Limit hanya boleh berisi angka, koma, atau titik!'.
    RETURN.
  ENDIF.
ENDFORM.                    "NV_VALIDATE

*&---------------------------------------------------------------------*
*&      Form  NV_SAVE : validasi semua, lalu tulis sekaligus (all or nothing)
*&---------------------------------------------------------------------*
FORM NV_SAVE.
  DATA: LV_ERR  TYPE I,
        LV_CNT  TYPE I,
        LV_N    TYPE C LENGTH 10,
        LV_MSG  TYPE C LENGTH 100,
        LV_TERM TYPE ZMAP_COA-TERM1,
        LS_DB   TYPE ZMAP_COA.
  FIELD-SYMBOLS: <A> TYPE TY_NV_ALL,
                 <B> TYPE TY_NV_ALL.

  IF GV_NV_RO = 'X'.
    RETURN.
  ENDIF.
  PERFORM NV_CHECK_GRIDS.
  IF GV_NV_DIRTY <> 'X'.
    MESSAGE 'Tidak ada perubahan' TYPE 'S'.
    RETURN.
  ENDIF.

* Baris baru yang dibiarkan kosong dibuang (sama seperti mode lama)
  DELETE GT_NV_ALL WHERE STAT = 'N'
                     AND MIC IS INITIAL AND MIC_DESC IS INITIAL
                     AND KUNNR IS INITIAL AND METHOD IS INITIAL
                     AND UOM IS INITIAL AND MAPPING IS INITIAL
                     AND LOWER_LIMIT IS INITIAL
                     AND UPPER_LIMIT IS INITIAL.

  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE STAT <> SPACE.
    IF <A>-STAT = 'U' AND <A>-DELETION = 'X'.
      CLEAR: <A>-ERR, <A>-REMARK.
      CONTINUE.
    ENDIF.
    PERFORM NV_VALIDATE CHANGING <A>.
    IF <A>-ERR = 'X'.
      ADD 1 TO LV_ERR.
    ENDIF.
  ENDLOOP.

* Key kembar di antara baris baru
  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE STAT = 'N' AND ERR <> 'X'.
    LOOP AT GT_NV_ALL ASSIGNING <B>
      WHERE MATNR = <A>-MATNR AND MIC = <A>-MIC
        AND KUNNR = <A>-KUNNR AND ROWID <> <A>-ROWID.
      <A>-ERR = 'X'.
      <A>-REMARK = 'Kembar: Material + MIC + Customer sudah ada di layar'.
      ADD 1 TO LV_ERR.
      EXIT.
    ENDLOOP.
  ENDLOOP.

  IF LV_ERR > 0.
    PERFORM NV_REFRESH_MAT.
    PERFORM NV_REFRESH_VIEWS.
    WRITE LV_ERR TO LV_N LEFT-JUSTIFIED.
    CONCATENATE LV_N 'baris error, belum ada yang disimpan. Lihat kolom Remark'
                '(material berwarna kuning).'
      INTO LV_MSG SEPARATED BY SPACE.
    MESSAGE LV_MSG TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  CALL FUNCTION 'TERMINAL_ID_GET'
    EXPORTING
      USERNAME             = SY-UNAME
    IMPORTING
      TERMINAL             = LV_TERM
    EXCEPTIONS
      MULTIPLE_TERMINAL_ID = 1
      NO_TERMINAL_FOUND    = 2
      OTHERS               = 3.

  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE STAT <> SPACE.
    CLEAR LS_DB.
    MOVE-CORRESPONDING <A> TO LS_DB.
    IF <A>-STAT = 'N'.
      LS_DB-CPUDT = SY-DATUM.
      LS_DB-CPUTM = SY-UZEIT.
      LS_DB-USNAM = SY-UNAME.
      LS_DB-TERM1 = LV_TERM.
      INSERT ZMAP_COA FROM LS_DB.
    ELSE.
      LS_DB-AEDAT = SY-DATUM.
      LS_DB-PSOTM = SY-UZEIT.
      LS_DB-AENAM = SY-UNAME.
      LS_DB-TERM2 = LV_TERM.
      UPDATE ZMAP_COA FROM LS_DB.
    ENDIF.
    IF SY-SUBRC <> 0.
      ROLLBACK WORK.
      <A>-ERR = 'X'.
      <A>-REMARK = 'Gagal tulis ke ZMAP_COA, semua perubahan dibatalkan'.
      PERFORM NV_REFRESH_MAT.
      PERFORM NV_REFRESH_VIEWS.
      MESSAGE 'Gagal simpan, tidak ada data yang berubah' TYPE 'S'
        DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    ADD 1 TO LV_CNT.
  ENDLOOP.

  COMMIT WORK AND WAIT.
  PERFORM NV_LOAD.
  WRITE LV_CNT TO LV_N LEFT-JUSTIFIED.
  CONCATENATE LV_N 'baris tersimpan ke ZMAP_COA' INTO LV_MSG
    SEPARATED BY SPACE.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "NV_SAVE

*&---------------------------------------------------------------------*
*&      Form  NV_RELOAD
*&---------------------------------------------------------------------*
FORM NV_RELOAD.
  DATA LV_ANS TYPE C LENGTH 1.
  PERFORM NV_CHECK_GRIDS.
  IF GV_NV_DIRTY = 'X'.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Muat ulang'
        TEXT_QUESTION         = 'Perubahan yang belum disimpan akan dibuang. Lanjut?'
        TEXT_BUTTON_1         = 'Ya'
        TEXT_BUTTON_2         = 'Tidak'
        DEFAULT_BUTTON        = '2'
        DISPLAY_CANCEL_BUTTON = SPACE
      IMPORTING
        ANSWER                = LV_ANS
      EXCEPTIONS
        OTHERS                = 1.
    IF LV_ANS <> '1'.
      RETURN.
    ENDIF.
  ENDIF.
  PERFORM NV_LOAD.
ENDFORM.                    "NV_RELOAD

*&---------------------------------------------------------------------*
*&      Form  NV_UPLOAD : file template ZQM001 -> baris baru (belum simpan)
*&---------------------------------------------------------------------*
FORM NV_UPLOAD.
  DATA: LT_FILE  TYPE FILETABLE,
        LS_FILE  TYPE FILE_TABLE,
        LV_RC    TYPE I,
        LV_UACT  TYPE I,
        LV_FNAME TYPE STRING,
        LS_A     TYPE TY_NV_ALL,
        LS_M     TYPE TY_NV_MAT,
        LV_DEL   TYPE ZMAP_COA-DELETION,
        LV_ADD   TYPE I,
        LV_SKIP  TYPE I,
        LV_N1    TYPE C LENGTH 10,
        LV_N2    TYPE C LENGTH 10,
        LV_MSG   TYPE C LENGTH 120,
        LV_FIRST TYPE ZMAP_COA-MATNR.

  PERFORM NV_CHECK_GRIDS.
  CL_GUI_FRONTEND_SERVICES=>FILE_OPEN_DIALOG(
    EXPORTING  WINDOW_TITLE = 'Upload Mapping COA (txt tab-delimited)'
    CHANGING   FILE_TABLE   = LT_FILE
               RC           = LV_RC
               USER_ACTION  = LV_UACT
    EXCEPTIONS OTHERS       = 1 ).
  IF SY-SUBRC <> 0
     OR LV_UACT <> CL_GUI_FRONTEND_SERVICES=>ACTION_OK.
    RETURN.
  ENDIF.
  READ TABLE LT_FILE INTO LS_FILE INDEX 1.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  LV_FNAME = LS_FILE-FILENAME.

  CLEAR IT_UPLOAD[].
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      FILENAME            = LV_FNAME
      FILETYPE            = 'ASC'
      HAS_FIELD_SEPARATOR = 'X'
    TABLES
      DATA_TAB            = IT_UPLOAD
    EXCEPTIONS
      OTHERS              = 17.
  IF SY-SUBRC <> 0.
    MESSAGE 'Error saat membaca file upload!' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  LOOP AT IT_UPLOAD.
    IF IT_UPLOAD-MATNR IS INITIAL AND IT_UPLOAD-MIC IS INITIAL.
      CONTINUE.
    ENDIF.
    CLEAR LS_A.
    CALL FUNCTION 'CONVERSION_EXIT_MATN1_INPUT'
      EXPORTING
        INPUT        = IT_UPLOAD-MATNR
      IMPORTING
        OUTPUT       = LS_A-MATNR
      EXCEPTIONS
        LENGTH_ERROR = 1
        OTHERS       = 2.
    LS_A-MIC = IT_UPLOAD-MIC.
    IF IT_UPLOAD-KUNNR IS NOT INITIAL.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          INPUT  = IT_UPLOAD-KUNNR
        IMPORTING
          OUTPUT = LS_A-KUNNR.
    ENDIF.

*   Key sudah ada (di layar / di DB) -> dilewati, sama seperti mode lama
    READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
      WITH KEY MATNR = LS_A-MATNR MIC = LS_A-MIC KUNNR = LS_A-KUNNR.
    IF SY-SUBRC = 0.
      ADD 1 TO LV_SKIP.
      CONTINUE.
    ENDIF.
    SELECT SINGLE DELETION INTO LV_DEL FROM ZMAP_COA
      WHERE MATNR = LS_A-MATNR AND MIC = LS_A-MIC AND KUNNR = LS_A-KUNNR.
    IF SY-SUBRC = 0.
      ADD 1 TO LV_SKIP.
      CONTINUE.
    ENDIF.

    LS_A-MIC_DESC    = IT_UPLOAD-MIC_DESC.
    LS_A-LOWER_LIMIT = IT_UPLOAD-LOWER_LIMIT.
    LS_A-UPPER_LIMIT = IT_UPLOAD-UPPER_LIMIT.
    LS_A-UOM         = IT_UPLOAD-UOM.
    PERFORM NORMALIZE_UOM CHANGING LS_A-UOM.
    LS_A-METHOD      = IT_UPLOAD-METHOD.
    LS_A-MAPPING     = IT_UPLOAD-MAPPING.
    LS_A-SEQ_NO      = IT_UPLOAD-SEQ_NO.
    LS_A-STAT        = 'N'.
    IF LS_A-KUNNR IS INITIAL.
      LS_A-PANEL = 'I'.
    ELSE.
      LS_A-PANEL = 'K'.
    ENDIF.
    ADD 1 TO GV_NV_ROWID.
    LS_A-ROWID = GV_NV_ROWID.
    APPEND LS_A TO GT_NV_ALL.
    ADD 1 TO LV_ADD.
    IF LV_FIRST IS INITIAL.
      LV_FIRST = LS_A-MATNR.
    ENDIF.

    READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS
      WITH KEY MATNR = LS_A-MATNR.
    IF SY-SUBRC <> 0.
      CLEAR LS_M.
      LS_M-MATNR = LS_A-MATNR.
      APPEND LS_M TO GT_NV_MAT.
    ENDIF.
  ENDLOOP.

  IF LV_ADD > 0.
    PERFORM NV_FILL_MAKTX.
    SORT GT_NV_MAT BY MATNR.
    GV_NV_MAT   = LV_FIRST.
    GV_NV_DIRTY = 'X'.
  ENDIF.
  PERFORM NV_REFRESH_MAT.
  PERFORM NV_REFRESH_VIEWS.

  WRITE LV_ADD  TO LV_N1 LEFT-JUSTIFIED.
  WRITE LV_SKIP TO LV_N2 LEFT-JUSTIFIED.
  CONCATENATE LV_N1 'baris ditambah,' LV_N2
              'dilewati (sudah ada). Cek lalu klik Simpan.'
    INTO LV_MSG SEPARATED BY SPACE.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "NV_UPLOAD

*&---------------------------------------------------------------------*
*&      Form  NV_PBO_9000
*&---------------------------------------------------------------------*
FORM NV_PBO_9000.
  DATA LT_EXCL TYPE STANDARD TABLE OF SY-UCOMM.

  APPEND 'ONLI' TO LT_EXCL.
  APPEND 'PRIN' TO LT_EXCL.
  APPEND 'SPOS' TO LT_EXCL.
  APPEND 'GET'  TO LT_EXCL.
  APPEND 'VDEL' TO LT_EXCL.
  APPEND 'VSHO' TO LT_EXCL.
  APPEND 'LVUV' TO LT_EXCL.
  IF GV_NV_RO = 'X'.
    APPEND 'FC01' TO LT_EXCL.
    APPEND 'FC03' TO LT_EXCL.
  ENDIF.
  CALL FUNCTION 'RS_SET_SELSCREEN_STATUS'
    EXPORTING
      P_STATUS  = '%_00'
      P_PROGRAM = 'RSSYSTDB'
    TABLES
      P_EXCLUDE = LT_EXCL.

  IF GV_NV_RO = 'X'.
    CONCATENATE 'Mode tampilan: ZMAP_COA sedang diedit oleh' GV_NV_LOCKBY
      INTO NVHINT SEPARATED BY SPACE.
  ELSE.
    NVHINT = 'Klik material untuk lihat MIC & customer khusus. Simpan di toolbar atas.'.
  ENDIF.

  IF GO_NV_DOCK IS INITIAL.
    PERFORM NV_CREATE_CONTROLS.
  ENDIF.
ENDFORM.                    "NV_PBO_9000

*&---------------------------------------------------------------------*
*&      Form  NV_CREATE_CONTROLS
*&---------------------------------------------------------------------*
FORM NV_CREATE_CONTROLS.
  DATA: LO_C_LEFT  TYPE REF TO CL_GUI_CONTAINER,
        LO_C_RIGHT TYPE REF TO CL_GUI_CONTAINER,
        LO_C_TOP   TYPE REF TO CL_GUI_CONTAINER,
        LO_C_BOT   TYPE REF TO CL_GUI_CONTAINER,
        LT_FCAT    TYPE LVC_T_FCAT,
        LS_LAYO    TYPE LVC_S_LAYO,
        LT_EXCL    TYPE UI_FUNCTIONS,
        LT_DROP    TYPE LVC_T_DROP,
        LS_DROP    TYPE LVC_S_DROP.

  CREATE OBJECT GO_NV_DOCK
    EXPORTING
      REPID = SY-REPID
      DYNNR = '9000'
      SIDE  = CL_GUI_DOCKING_CONTAINER=>DOCK_AT_BOTTOM
      RATIO = 92
    EXCEPTIONS
      OTHERS = 1.
  IF SY-SUBRC <> 0.
    MESSAGE 'Container tidak bisa dibuat' TYPE 'E'.
  ENDIF.

  CREATE OBJECT GO_NV_SPL1
    EXPORTING
      PARENT  = GO_NV_DOCK
      ROWS    = 1
      COLUMNS = 2.
  GO_NV_SPL1->SET_COLUMN_WIDTH( ID = 1 WIDTH = 28 ).
  LO_C_LEFT  = GO_NV_SPL1->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  LO_C_RIGHT = GO_NV_SPL1->GET_CONTAINER( ROW = 1 COLUMN = 2 ).

  CREATE OBJECT GO_NV_SPL2
    EXPORTING
      PARENT  = LO_C_RIGHT
      ROWS    = 2
      COLUMNS = 1.
  GO_NV_SPL2->SET_ROW_HEIGHT( ID = 1 HEIGHT = 60 ).
  LO_C_TOP = GO_NV_SPL2->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  LO_C_BOT = GO_NV_SPL2->GET_CONTAINER( ROW = 2 COLUMN = 1 ).

  CREATE OBJECT GO_NV_HND.
  PERFORM NV_TB_EXCL CHANGING LT_EXCL.

  CLEAR LS_DROP.
  LS_DROP-HANDLE = 1.
  LS_DROP-VALUE  = 'JR Base Film'.   APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'JR Converting'.  APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'SR Base Film'.   APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'SR Converting'.  APPEND LS_DROP TO LT_DROP.

*-- Grid Material
  CREATE OBJECT GO_NV_GRID_M EXPORTING I_PARENT = LO_C_LEFT.
  PERFORM NV_FCAT_MAT CHANGING LT_FCAT.
  CLEAR LS_LAYO.
  LS_LAYO-GRID_TITLE = 'Material'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-SEL_MODE   = 'B'.
  LS_LAYO-NO_ROWMARK = 'X'.
  SET HANDLER GO_NV_HND->ON_TOOLBAR  FOR GO_NV_GRID_M.
  SET HANDLER GO_NV_HND->ON_UCOMM    FOR GO_NV_GRID_M.
  SET HANDLER GO_NV_HND->ON_HOTSPOT  FOR GO_NV_GRID_M.
  SET HANDLER GO_NV_HND->ON_DBLCLICK FOR GO_NV_GRID_M.
  GO_NV_GRID_M->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_NV_MAT
              IT_FIELDCATALOG      = LT_FCAT ).
  GO_NV_GRID_M->SET_TOOLBAR_INTERACTIVE( ).

*-- Grid MIC umum (KUNNR kosong)
  CREATE OBJECT GO_NV_GRID_I EXPORTING I_PARENT = LO_C_TOP.
  PERFORM NV_FCAT_ROW USING 'I' CHANGING LT_FCAT.
  CLEAR LS_LAYO.
  LS_LAYO-SEL_MODE   = 'A'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-STYLEFNAME = 'CELLSTYLE'.
  GO_NV_GRID_I->SET_DROP_DOWN_TABLE( IT_DROP_DOWN = LT_DROP ).
  SET HANDLER GO_NV_HND->ON_TOOLBAR     FOR GO_NV_GRID_I.
  SET HANDLER GO_NV_HND->ON_UCOMM       FOR GO_NV_GRID_I.
  SET HANDLER GO_NV_HND->ON_CHANGED_FIN FOR GO_NV_GRID_I.
  GO_NV_GRID_I->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_NV_MIC
              IT_FIELDCATALOG      = LT_FCAT ).
  GO_NV_GRID_I->REGISTER_EDIT_EVENT(
    I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_MODIFIED ).
  GO_NV_GRID_I->REGISTER_EDIT_EVENT(
    I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_ENTER ).
  GO_NV_GRID_I->SET_TOOLBAR_INTERACTIVE( ).

*-- Grid customer khusus (KUNNR terisi)
  CREATE OBJECT GO_NV_GRID_K EXPORTING I_PARENT = LO_C_BOT.
  PERFORM NV_FCAT_ROW USING 'K' CHANGING LT_FCAT.
  GO_NV_GRID_K->SET_DROP_DOWN_TABLE( IT_DROP_DOWN = LT_DROP ).
  SET HANDLER GO_NV_HND->ON_TOOLBAR     FOR GO_NV_GRID_K.
  SET HANDLER GO_NV_HND->ON_UCOMM       FOR GO_NV_GRID_K.
  SET HANDLER GO_NV_HND->ON_CHANGED_FIN FOR GO_NV_GRID_K.
  GO_NV_GRID_K->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_NV_CST
              IT_FIELDCATALOG      = LT_FCAT ).
  GO_NV_GRID_K->REGISTER_EDIT_EVENT(
    I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_MODIFIED ).
  GO_NV_GRID_K->REGISTER_EDIT_EVENT(
    I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_ENTER ).
  GO_NV_GRID_K->SET_TOOLBAR_INTERACTIVE( ).

  IF GV_NV_RO = 'X'.
    GO_NV_GRID_I->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 0 ).
    GO_NV_GRID_K->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 0 ).
  ELSE.
    GO_NV_GRID_I->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 1 ).
    GO_NV_GRID_K->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 1 ).
  ENDIF.

  PERFORM NV_SET_TITLES.
ENDFORM.                    "NV_CREATE_CONTROLS

*&---------------------------------------------------------------------*
*&      Form  NV_TB_EXCL
*&---------------------------------------------------------------------*
FORM NV_TB_EXCL CHANGING PT_EXCL TYPE UI_FUNCTIONS.
  REFRESH PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_COPY_ROW      TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_DELETE_ROW    TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_APPEND_ROW    TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_INSERT_ROW    TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_MOVE_ROW      TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_COPY          TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_CUT           TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_PASTE         TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_PASTE_NEW_ROW TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_UNDO          TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_GRAPH             TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_INFO              TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_PRINT             TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_VIEWS             TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_DETAIL            TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_CHECK             TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_REFRESH           TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SUM               TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SUBTOT            TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_MB_SUM               TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_MB_SUBTOT            TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_MB_VIEW              TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_MB_VARIANT           TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SORT              TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SORT_ASC          TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SORT_DSC          TO PT_EXCL.
ENDFORM.                    "NV_TB_EXCL

*&---------------------------------------------------------------------*
*&      Form  NV_FCAT_MAT
*&---------------------------------------------------------------------*
FORM NV_FCAT_MAT CHANGING PT_FCAT TYPE LVC_T_FCAT.
  DATA LS_FC TYPE LVC_S_FCAT.
  REFRESH PT_FCAT.
  DEFINE _NV_FC.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-SCRTEXT_M = &2.
    LS_FC-OUTPUTLEN = &3.
    APPEND LS_FC TO PT_FCAT.
  END-OF-DEFINITION.
  _NV_FC 'MATNR' 'Material'     18.
  _NV_FC 'MAKTX' 'Deskripsi'    20.
  _NV_FC 'N_MIC' 'MIC'           4.
  _NV_FC 'N_CST' 'Cust.'         4.
  _NV_FC 'N_DEL' 'Hapus'         4.
  _NV_FC 'INFO'  'Keterangan'   14.
  LOOP AT PT_FCAT INTO LS_FC WHERE FIELDNAME = 'MATNR'.
    LS_FC-HOTSPOT  = 'X'.
    LS_FC-CONVEXIT = 'MATN1'.
    MODIFY PT_FCAT FROM LS_FC.
  ENDLOOP.
ENDFORM.                    "NV_FCAT_MAT

*&---------------------------------------------------------------------*
*&      Form  NV_FCAT_ROW : PV_PANEL I = MIC umum, K = customer khusus
*&---------------------------------------------------------------------*
FORM NV_FCAT_ROW USING PV_PANEL TYPE C
                 CHANGING PT_FCAT TYPE LVC_T_FCAT.
  DATA LS_FC TYPE LVC_S_FCAT.
  REFRESH PT_FCAT.
* &1 field, &2 judul, &3 panjang, &4 edit, &5 ref tabel, &6 ref field
  DEFINE _NV_FR.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-SCRTEXT_M = &2.
    LS_FC-OUTPUTLEN = &3.
    LS_FC-EDIT      = &4.
    LS_FC-REF_TABLE = &5.
    LS_FC-REF_FIELD = &6.
    LS_FC-LOWERCASE = 'X'.
    APPEND LS_FC TO PT_FCAT.
  END-OF-DEFINITION.

  IF PV_PANEL = 'K'.
    _NV_FR 'KUNNR' 'Customer'  10 'X' 'KNA1' 'KUNNR'.
    _NV_FR 'NAME1' 'Nama'      25 ' ' ''     ''.
    _NV_FR 'MIC'   'MIC'        8 'X' 'QPMK' 'MKMNR'.
    _NV_FR 'SEQ_NO' 'Urut'      4 'X' 'ZMAP_COA' 'SEQ_NO'.
  ELSE.
    _NV_FR 'SEQ_NO' 'Urut'      4 'X' 'ZMAP_COA' 'SEQ_NO'.
    _NV_FR 'MIC'   'MIC'        8 'X' 'QPMK' 'MKMNR'.
  ENDIF.
  _NV_FR 'MIC_DESC'    'Deskripsi MIC' 30 'X' 'ZMAP_COA' 'MIC_DESC'.
  _NV_FR 'LOWER_LIMIT' 'Lower'         10 'X' 'ZMAP_COA' 'LOWER_LIMIT'.
  _NV_FR 'UPPER_LIMIT' 'Upper'         10 'X' 'ZMAP_COA' 'UPPER_LIMIT'.
  _NV_FR 'UOM'         'UoM'           10 'X' 'ZMAP_COA' 'UOM'.
  _NV_FR 'METHOD'      'Method'        16 'X' 'ZMAP_COA' 'METHOD'.
  _NV_FR 'MAPPING'     'Mapping'       14 'X' 'ZMAP_COA' 'MAPPING'.
  _NV_FR 'DELETION'    'Del'            3 ' ' ''         ''.
  _NV_FR 'REMARK'      'Remark'        40 ' ' ''         ''.

  LOOP AT PT_FCAT INTO LS_FC.
    CASE LS_FC-FIELDNAME.
      WHEN 'MAPPING'.
        LS_FC-DRDN_HNDL = 1.
      WHEN 'SEQ_NO' OR 'DELETION'.
        LS_FC-JUST = 'C'.
      WHEN 'KUNNR' OR 'MIC'.
        CLEAR LS_FC-LOWERCASE.
    ENDCASE.
    MODIFY PT_FCAT FROM LS_FC.
  ENDLOOP.
ENDFORM.                    "NV_FCAT_ROW

*&---------------------------------------------------------------------*
*&      Form  NV_FREE
*&---------------------------------------------------------------------*
FORM NV_FREE.
  IF GO_NV_GRID_M IS BOUND. GO_NV_GRID_M->FREE( ). ENDIF.
  IF GO_NV_GRID_I IS BOUND. GO_NV_GRID_I->FREE( ). ENDIF.
  IF GO_NV_GRID_K IS BOUND. GO_NV_GRID_K->FREE( ). ENDIF.
  IF GO_NV_SPL2   IS BOUND. GO_NV_SPL2->FREE( ).   ENDIF.
  IF GO_NV_SPL1   IS BOUND. GO_NV_SPL1->FREE( ).   ENDIF.
  IF GO_NV_DOCK   IS BOUND. GO_NV_DOCK->FREE( ).   ENDIF.
  CLEAR: GO_NV_GRID_M, GO_NV_GRID_I, GO_NV_GRID_K,
         GO_NV_SPL1, GO_NV_SPL2, GO_NV_DOCK, GO_NV_HND.
  CL_GUI_CFW=>FLUSH( ).
ENDFORM.                    "NV_FREE
