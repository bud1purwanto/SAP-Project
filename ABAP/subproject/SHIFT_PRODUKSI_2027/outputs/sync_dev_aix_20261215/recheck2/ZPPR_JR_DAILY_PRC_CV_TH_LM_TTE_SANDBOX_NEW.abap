*----------------------------------------------------------------------*
* Report ZPPR_JR_DAILY_PROCESS_CV_TH_LM
* ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*
* Description      : Report Jumbo Roll Harian ( Converting, Thermal, Laminating )
*
* Application Area - PP
* ABAPer           - New Company
* Date             - April 24, 2019
*----------------------------------------------------------------------*
* Amendment History
* ~~~~~~~~~~~~~~~~~
* Ref | Date     | Programmer  | Correction | Description
* ~~~   ~~~~~~~~   ~~~~~~~~~~    ~~~~~~~~~~   ~~~~~~~~~~~
*----------------------------------------------------------------------*

INCLUDE ZPPR_JR_DAILY_TTE_TOP.
INCLUDE ZPPR_JR_DAILY_TTE_F01.

START-OF-SELECTION.
" ADD VALIDASI ROLE NEW COMPANY
  IF V_WERKS-HIGH IS INITIAL.

    LOOP AT V_WERKS.
      AUTHORITY-CHECK OBJECT 'Z_WERKS'
      ID 'ZWERKS' FIELD V_WERKS-LOW.
      IF SY-SUBRC NE 0.
        MESSAGE 'No Authorization' TYPE 'E'.
      ENDIF.
    ENDLOOP.

  ELSE.
    AUTHORITY-CHECK OBJECT 'Z_WERKS'
     ID 'ZWERKS' FIELD V_WERKS-LOW
     ID 'ZWERKS' FIELD V_WERKS-HIGH.
    IF SY-SUBRC NE 0.
      MESSAGE 'No Authorization' TYPE 'E'.
    ENDIF.
  ENDIF.
  " END VALIDASI ROLE NEW COMPANY

  PERFORM GET_DATA.
  PERFORM GET_DATA_TYB. "Added by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
  PERFORM DISPLAY_DATA.

  TOP-OF-PAGE.
  PERFORM DISPLAY_HEADER.