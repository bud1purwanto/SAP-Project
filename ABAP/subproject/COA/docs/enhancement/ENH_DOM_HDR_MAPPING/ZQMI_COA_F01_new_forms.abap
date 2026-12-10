*&---------------------------------------------------------------------*
*&      Form  BUILD_DOM_HDR_LINES
*&---------------------------------------------------------------------*
*       ENH-DOMHDR: baris header DO domestik dari mapping ZQM001B
*       (ZMAP_COA_HDR_CST customer -> group, ZMAP_COA_HDR_COL field).
*       Customer tanpa group / group tanpa field aktif -> DOM-G.
*       DOM-G kosong -> PT_LINES kosong, pemanggil pakai 5 baris lama.
*       Tanpa popup: nilai bawaan dari GET_HDR_DEFAULTS (global, sama
*       dengan popup export).
*----------------------------------------------------------------------*
*      -->PV_DO     Delivery Number (format sesuai pemanggil)
*      -->PV_QTY    Quantity sudah dengan satuan 'kg'
*      -->PV_WID    Width sudah dengan satuan 'mm'
*      <--PT_LINES  Baris header (label, nilai)
*----------------------------------------------------------------------*
FORM BUILD_DOM_HDR_LINES USING PV_DO  TYPE CHAR20
                               PV_QTY TYPE CHAR30
                               PV_WID TYPE CHAR255
                         CHANGING PT_LINES TYPE TT_EXP_HDR_LINE.
  DATA: LT_MAP   TYPE STANDARD TABLE OF ZMAP_COA_HDR_COL,
        LS_MAP   TYPE ZMAP_COA_HDR_COL,
        LT_DEF   TYPE TT_HDR_DEF,
        LV_VBELN TYPE LIKP-VBELN,
        LV_KUNNR TYPE KUNNR,
        LV_GRP   TYPE ZMAP_COA_HDR_CST-COA_GRP,
        LV_NEED  TYPE C LENGTH 1,
        LV_QTY12 TYPE CHAR12,
        LV_PROD  TYPE CHAR80,
        LV_VALUE TYPE CHAR255.

  CLEAR PT_LINES.
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = VBELN
    IMPORTING
      OUTPUT = LV_VBELN.
  SELECT SINGLE KUNAG INTO LV_KUNNR FROM LIKP
    WHERE VBELN = LV_VBELN.
  IF LV_KUNNR IS INITIAL.
    SELECT SINGLE KUNNR INTO LV_KUNNR FROM LIKP
      WHERE VBELN = LV_VBELN.
  ENDIF.
  IF LV_KUNNR IS NOT INITIAL.
    SELECT SINGLE COA_GRP INTO LV_GRP FROM ZMAP_COA_HDR_CST
      WHERE KUNNR = LV_KUNNR.
  ENDIF.
  IF LV_GRP IS NOT INITIAL.
    SELECT * FROM ZMAP_COA_HDR_COL INTO TABLE LT_MAP
      WHERE COA_GRP = LV_GRP AND ACTIVE = 'X'.
  ENDIF.
  IF LT_MAP IS INITIAL.
    SELECT * FROM ZMAP_COA_HDR_COL INTO TABLE LT_MAP
      WHERE COA_GRP = 'DOM-G' AND ACTIVE = 'X'.
  ENDIF.
  CHECK LT_MAP IS NOT INITIAL.
  SORT LT_MAP BY SEQ_NO FIELD_NAME.

* Nilai bawaan global hanya dimuat bila ada field di luar 5 bawaan.
  LOOP AT LT_MAP INTO LS_MAP
    WHERE FIELD_NAME <> 'CUSTOMER_NAME'
      AND FIELD_NAME <> 'DELIVERY_NUMBER'
      AND FIELD_NAME <> 'PRODUCT'
      AND FIELD_NAME <> 'QUANTITY'
      AND FIELD_NAME <> 'WIDTH'.
    LV_NEED = 'X'.
    EXIT.
  ENDLOOP.
  IF LV_NEED = 'X'.
    WRITE NTGEW TO LV_QTY12 DECIMALS 2.
    CONDENSE LV_QTY12.
    LV_PROD = PRODUCT.
    PERFORM GET_HDR_DEFAULTS USING LV_VBELN LV_QTY12 LV_PROD
      CHANGING LT_DEF.
  ENDIF.

  LOOP AT LT_MAP INTO LS_MAP.
    PERFORM GET_DOM_HDR_VALUE USING LS_MAP-FIELD_NAME PV_DO PV_QTY
                                    PV_WID LT_DEF
                              CHANGING LV_VALUE.
    PERFORM ADD_EXP_HDR_LINE USING 'X' LS_MAP-FIELD_LABEL LV_VALUE
      CHANGING PT_LINES.
  ENDLOOP.
ENDFORM.                    "BUILD_DOM_HDR_LINES

*&---------------------------------------------------------------------*
*&      Form  GET_DOM_HDR_VALUE
*&---------------------------------------------------------------------*
*       ENH-DOMHDR: nilai 1 field header domestik.
*       5 field bawaan diisi sama persis dengan header domestik lama
*       (Quantity 'kg', Width 'mm'). Field lain dari tabel nilai bawaan
*       global (GET_HDR_DEFAULTS); tanpa aturan = kosong.
*----------------------------------------------------------------------*
FORM GET_DOM_HDR_VALUE USING PV_FIELD TYPE ANY
                             PV_DO    TYPE CHAR20
                             PV_QTY   TYPE CHAR30
                             PV_WID   TYPE CHAR255
                             PT_DEF   TYPE TT_HDR_DEF
                       CHANGING PV_VALUE TYPE CHAR255.
  DATA LS_DEF TYPE TY_HDR_DEF.

  CLEAR PV_VALUE.
  CASE PV_FIELD.
    WHEN 'CUSTOMER_NAME'.
      PV_VALUE = NAME1.
    WHEN 'DELIVERY_NUMBER'.
      PV_VALUE = PV_DO.
    WHEN 'PRODUCT'.
      PV_VALUE = PRODUCT.
    WHEN 'QUANTITY'.
      PV_VALUE = PV_QTY.
    WHEN 'WIDTH'.
      PV_VALUE = PV_WID.
    WHEN OTHERS.
      READ TABLE PT_DEF INTO LS_DEF WITH KEY FIELD_NAME = PV_FIELD.
      IF SY-SUBRC = 0.
        PV_VALUE = LS_DEF-VALUE.
      ENDIF.
  ENDCASE.
  CONDENSE PV_VALUE.
ENDFORM.                    "GET_DOM_HDR_VALUE
