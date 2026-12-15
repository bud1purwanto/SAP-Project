*----------------------------------------------------------------------*
* Report ZPPR_JR_DAILY_PROCESS_CV_TH_LM
* ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*
* Description      : Report Jumbo Roll Harian ( Converting, Thermal, Laminating )
*
* Application Area - PP
* ABAPer           - Fina Oktavia Manurung
* Date             - October 25, 2012
*----------------------------------------------------------------------*
* Amendment History
* ~~~~~~~~~~~~~~~~~
* Ref | Date     | Programmer  | Correction | Description
* ~~~   ~~~~~~~~   ~~~~~~~~~~    ~~~~~~~~~~   ~~~~~~~~~~~
*----------------------------------------------------------------------*

INCLUDE ZPPR_JR_DAILY_TOP.
INCLUDE ZPPR_JR_DAILY_F01.

AT SELECTION-SCREEN OUTPUT. "Added by J. Budi on 07.05.2020
  AUTHORITY-CHECK OBJECT 'Z_OLAP' ID 'ZOLAP' FIELD '1'.
  IF SY-SUBRC NE 0.
    LOOP AT SCREEN.
      IF SCREEN-NAME = 'V_RB2'.
        SCREEN-ACTIVE = '0'.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.

START-OF-SELECTION.
  IF V_RB1 = 'X'.
    "Start - Added by AKBAR 05.02.2020 (Add Plant Auth ref ZEP011)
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
    "End - Added by AKBAR 05.02.2020 (Add Plant Auth ref ZEP011)

    PERFORM GET_DATA.
    PERFORM DISPLAY_DATA.
  ELSE.
    AUTHORITY-CHECK OBJECT 'ZOLAP' "Added by J. Budi on 07.05.2020
             ID 'ACTVT' FIELD '01'
             ID 'ZTCODE' FIELD 'ZPP011'.
    IF SY-SUBRC <> 0.
      MESSAGE 'No Authorization to download data...!'  TYPE 'I'. "#EC NOTEXT
      EXIT.
    ELSE.
      DATA: CON_NAME LIKE DBCON-CON_NAME.
      SELECT SINGLE CON_NAME
        INTO CON_NAME
        FROM DBCON
       WHERE CON_NAME = 'TRIASDB04'.
      IF SY-SUBRC NE 0.
        MESSAGE 'Connection TRIASDB04 not found!'  TYPE 'I'. "#EC NOTEXT
        EXIT.
      ELSE.
        PERFORM GET_DATA.
        UNASSIGN <FS_ITAB>.
        READ TABLE ITAB ASSIGNING <FS_ITAB> INDEX 1.
        IF SY-SUBRC = 0.
          PERFORM WRITE_DATA.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

TOP-OF-PAGE.
  PERFORM DISPLAY_HEADER.