*&---------------------------------------------------------------------*
*& Report     :  ZMAP_COA                                              *
*& Appl. Area :  QM / SD                                               *
*& Description:  Mapping Batch List & Header COA (TCode ZQM001B)       *
*&---------------------------------------------------------------------*
*& 01/12/2026: ZQM001 dipecah per otorisasi.                            *
*&   ZQM001A = Mapping COA (langsung ZMAP_COA_MIC, QA Staff)            *
*&   ZQM001B = Mapping Batch List & Header COA (program ini,            *
*&             QA Delivery), pilihan MIC disembunyikan                  *
*&---------------------------------------------------------------------*

REPORT ZMAP_COA.

SELECTION-SCREEN BEGIN OF BLOCK PARAMETER WITH FRAME TITLE TEXT-001.
PARAMETERS: RB_MIC   RADIOBUTTON GROUP RB DEFAULT 'X' MODIF ID MIC,
            RB_BATCH RADIOBUTTON GROUP RB,
            RB_HDR   RADIOBUTTON GROUP RB.
SELECTION-SCREEN END OF BLOCK PARAMETER.

INITIALIZATION.
  IF SY-TCODE = 'ZQM001B'.
    CLEAR RB_MIC.
    RB_BATCH = 'X'.
  ENDIF.

AT SELECTION-SCREEN OUTPUT.
  IF SY-TCODE = 'ZQM001B'.
    LOOP AT SCREEN.
      IF SCREEN-GROUP1 = 'MIC'.
        SCREEN-ACTIVE = 0.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.

START-OF-SELECTION.
  IF RB_MIC EQ 'X'.
    IF SY-TCODE = 'ZQM001B'.
      MESSAGE 'Mapping COA (MIC) lewat TCode ZQM001A.' TYPE 'S'
        DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    SUBMIT ZMAP_COA_MIC VIA SELECTION-SCREEN AND RETURN.
  ELSEIF RB_BATCH EQ 'X'.
    SUBMIT ZMAP_COA_BATCH WITH P_MODE = 'B' AND RETURN.
  ELSEIF RB_HDR EQ 'X'.
    SUBMIT ZMAP_COA_BATCH WITH P_MODE = 'H' AND RETURN.
  ENDIF.
END-OF-SELECTION.
