*&---------------------------------------------------------------------*
*& Report ZS4CCA_MKDDIC
*& Sekali jalan: buat 5 struktur DDIC pendukung ZPP001 di $TMP (ADB),
*& definisi disalin dari DEV (DD03L). Yang sudah ada dilewati.
*&---------------------------------------------------------------------*
REPORT zs4cca_mkddic.

PARAMETERS p_test AS CHECKBOX DEFAULT 'X'.

TYPES: BEGIN OF ty_f,
         st  TYPE tabname,
         fn  TYPE fieldname,
         rn  TYPE rollname,
       END OF ty_f.
DATA: gt_f   TYPE STANDARD TABLE OF ty_f WITH EMPTY KEY,
      gt_s   TYPE STANDARD TABLE OF tabname WITH EMPTY KEY.

START-OF-SELECTION.
  APPEND 'ZHEADER' TO gt_s.
  APPEND VALUE #( st = 'ZHEADER' fn = 'AUFNR' rn = 'AUFNR' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'MATNR' rn = 'MATNR_D' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'CHARG' rn = 'CHARG_D' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'VBELN1' rn = 'VBELN_VA' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'POSNR1' rn = 'POSNR' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'VBELN2' rn = 'ZVBELN_A1' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'POSNR2' rn = 'ZPOSNR_A1' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'VBELN3' rn = 'ZVBELN_A2' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'POSNR3' rn = 'ZPOSNR_A2' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'VBELN4' rn = 'ZVBELN_A3' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'POSNR4' rn = 'ZPOSNR_A3' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'ARBPL' rn = 'ARBPL' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'AUART' rn = 'AUART' ) TO gt_f.
  APPEND VALUE #( st = 'ZHEADER' fn = 'WERKS' rn = 'WERKS_D' ) TO gt_f.
  APPEND 'ZCHAR00' TO gt_s.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'MATNR' rn = 'MATNR' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHARG' rn = 'CHARG_D' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'WERKS' rn = 'WERKS_D' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'LGORT' rn = 'LGORT_D' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CUOBJ' rn = 'CUOBJ_BM' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CLASS' rn = 'KLASSE_D' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR01' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR02' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR03' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR04' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR05' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR06' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR07' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR08' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR09' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR10' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR11' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR12' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR13' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR14' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR15' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR16' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR17' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR18' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR19' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR20' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZCHAR00' fn = 'CHAR21' rn = 'ATWRT' ) TO gt_f.
  APPEND 'ZINPUT00' TO gt_s.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'AUFNR' rn = 'AUFNR' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'MATNR' rn = 'MATNR' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHARG' rn = 'CHARG_D' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CLASS' rn = 'KLASSE_D' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR01' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR02' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR03' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR04' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR05' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR06' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR07' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR08' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR09' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR10' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR11' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR12' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR13' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR14' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR15' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR16' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZINPUT00' fn = 'CHAR17' rn = 'ATWRT' ) TO gt_f.
  APPEND 'ZORDER00' TO gt_s.
  APPEND VALUE #( st = 'ZORDER00' fn = 'AUFNR' rn = 'AUFNR' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'VBELN' rn = 'VBELN_VA' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'POSNR' rn = 'POSNR_VA' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR01' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR02' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR03' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR04' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR05' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR06' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR07' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR08' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR09' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR10' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR11' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR12' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR13' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR14' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR15' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR16' rn = 'ATFLV' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR17' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR18' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR19' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR20' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR21' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR22' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR23' rn = 'ATWRT' ) TO gt_f.
  APPEND VALUE #( st = 'ZORDER00' fn = 'CHAR24' rn = 'ATWRT' ) TO gt_f.
  APPEND 'ZSCHAR_INT' TO gt_s.
  APPEND VALUE #( st = 'ZSCHAR_INT' fn = 'ATINN' rn = 'ATINN' ) TO gt_f.
  APPEND VALUE #( st = 'ZSCHAR_INT' fn = 'ATNAM' rn = 'ATNAM' ) TO gt_f.

  LOOP AT gt_s INTO DATA(lv_s).
    SELECT SINGLE tabname FROM dd02l WHERE tabname = @lv_s AND as4local = 'A' INTO @DATA(lv_ex).
    IF sy-subrc = 0.
      WRITE: / lv_s, 'sudah ada, dilewati'.
      CONTINUE.
    ENDIF.
    DATA(lv_text) = SWITCH ddtext( lv_s
      WHEN 'ZHEADER' THEN 'Structure Header of ZPP001S'
      WHEN 'ZCHAR00' THEN 'Structure for Characteristics BMBC Report'
      WHEN 'ZINPUT00' THEN 'Production Structure'
      WHEN 'ZORDER00' THEN 'Production Structure'
      WHEN 'ZSCHAR_INT' THEN 'Structure Internal Characteristics'
      ELSE lv_s ).
    DATA(ls_h) = VALUE dd02v( tabname = lv_s ddlanguage = 'E' tabclass = 'INTTAB'
                              ddtext = lv_text exclass = '0' ).
    DATA lt_p TYPE STANDARD TABLE OF dd03p WITH EMPTY KEY.
    CLEAR lt_p.
    LOOP AT gt_f INTO DATA(ls_f) WHERE st = lv_s.
      APPEND VALUE #( tabname = lv_s fieldname = ls_f-fn position = lines( lt_p ) + 1
                      rollname = ls_f-rn ddlanguage = 'E' comptype = 'E' ) TO lt_p.
    ENDLOOP.
    IF p_test = abap_true.
      WRITE: / lv_s, 'akan dibuat,', lines( lt_p ), 'field (uji, tidak ditulis)'.
      CONTINUE.
    ENDIF.
    CALL FUNCTION 'DDIF_TABL_PUT'
      EXPORTING name = lv_s dd02v_wa = ls_h
      TABLES dd03p_tab = lt_p
      EXCEPTIONS tabl_not_found = 1 name_inconsistent = 2 tabl_inconsistent = 3
                 put_failure = 4 put_refused = 5 OTHERS = 6.
    IF sy-subrc <> 0.
      WRITE: / lv_s, 'PUT gagal, subrc', sy-subrc.
      CONTINUE.
    ENDIF.
    CALL FUNCTION 'TR_TADIR_INTERFACE'
      EXPORTING wi_test_modus = ' ' wi_tadir_pgmid = 'R3TR' wi_tadir_object = 'TABL'
                wi_tadir_obj_name = CONV sobj_name( lv_s ) wi_tadir_devclass = '$TMP'
                wi_set_genflag = ' ' wi_tadir_author = sy-uname
      EXCEPTIONS OTHERS = 1.
    DATA lv_rc TYPE sy-subrc.
    CALL FUNCTION 'DDIF_TABL_ACTIVATE'
      EXPORTING name = lv_s auth_chk = ' '
      IMPORTING rc = lv_rc
      EXCEPTIONS not_found = 1 put_failure = 2 OTHERS = 3.
    IF sy-subrc = 0 AND lv_rc = 0.
      WRITE: / lv_s, 'dibuat dan aktif di $TMP'.
    ELSE.
      WRITE: / lv_s, 'aktivasi gagal, subrc', sy-subrc, 'rc', lv_rc.
    ENDIF.
  ENDLOOP.
