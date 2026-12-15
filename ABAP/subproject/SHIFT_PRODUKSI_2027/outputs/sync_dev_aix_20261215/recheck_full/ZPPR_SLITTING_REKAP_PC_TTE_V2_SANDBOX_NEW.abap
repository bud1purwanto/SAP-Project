*----------------------------------------------------------------------*
* Report  ZPPR_SLITTING_REKAP_PC_V2
* ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*
* Description      : Report Slitting
*                    Enhancement
* Application Area - PP
* ABAPer           - New Company
* Date             - April 15, 2019
*----------------------------------------------------------------------*
* Amendment History                                                    *
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*
* Ref | Date     | Programmer  | Correction | Description              *
* ~~~   ~~~~~~~~   ~~~~~~~~~~    ~~~~~~~~~~   ~~~~~~~~~~~~~~~~~~~~~~~~~*
* 001 | ##.##.## |             |            | Program created          *
*----------------------------------------------------------------------*

INCLUDE ZPPR_SLITTING_REKAP_PC_TTE_TOP.
INCLUDE <ICON>.
INCLUDE ZABAPALV.                                    " Include Function ALV.
INCLUDE ZPPR_SLITTING_REKAP_PC_TTE_O01.
INCLUDE ZPPR_SLITTING_REKAP_PC_TTE_I01.
INCLUDE ZPPR_SLITTING_REKAP_PC_TTE_F01.

***************
INITIALIZATION.
***************
  PERFORM F_INITITIALIZATION.

******************************************************
AT SELECTION-SCREEN ON VALUE-REQUEST FOR ZLINE-LOW.
******************************************************
  PERFORM F_GET_VALUES_REQUEST CHANGING ZLINE-LOW.

AT SELECTION-SCREEN OUTPUT.
  IF MATKL[] IS INITIAL.
    MATKL-SIGN = 'I'.
    MATKL-OPTION = 'BT'.
    MATKL-LOW  = '300001'.
    MATKL-HIGH = '300017'.
    APPEND MATKL.
  ENDIF.
*  Diminta jgn di grey (7 Januari 2013)
*  LOOP AT SCREEN.
*    IF SCREEN-NAME = 'MATKL-LOW'.
*      SCREEN-INPUT = 0.
*      MODIFY SCREEN.
*    ENDIF.
*    IF SCREEN-NAME = 'MATKL-HIGH'.
*      SCREEN-INPUT = 0.
*      MODIFY SCREEN.
*    ENDIF.
*  ENDLOOP.


*-- Bagus 8 jan 13
* kalo ga dapet otorisasi radio button yang olap di hide
  AUTHORITY-CHECK OBJECT 'Z_OLAP' ID 'ZOLAP' FIELD '1'.
  IF SY-SUBRC NE 0.
    LOOP AT SCREEN.
      IF SCREEN-NAME = 'V_RB2'.
        SCREEN-ACTIVE = '0'.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.
****-------------****


*******************
START-OF-SELECTION.
*******************
  CLEAR: RIBUAN, PULUHAN.
  PERFORM GET_DEC_NOTATION CHANGING RIBUAN PULUHAN.
  PERFORM DEFINE_AUART.
*******  PERFORM get_data.

  IF V_RB1 = 'X'.
    " ADD VALIDASI ROLE NEW COMPANY
    IF WERKS-HIGH IS INITIAL.
      LOOP AT WERKS.
        AUTHORITY-CHECK OBJECT 'Z_WERKS' ID 'ZWERKS' FIELD WERKS-LOW.
        IF SY-SUBRC NE 0.
          MESSAGE 'No Authorization' TYPE 'E'.
        ENDIF.
      ENDLOOP.
    ELSE.
      AUTHORITY-CHECK OBJECT 'Z_WERKS'
       ID 'ZWERKS' FIELD WERKS-LOW
       ID 'ZWERKS' FIELD WERKS-HIGH.
      IF SY-SUBRC NE 0.
        MESSAGE 'No Authorization' TYPE 'E'.
      ENDIF.
    ENDIF.
    " END VALIDASI ROLE NEW COMPANY
    PERFORM GET_DATA.
    PERFORM GET_DATA_TYB. "Added by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
    PERFORM TO_SCREEN.
  ELSE.
    AUTHORITY-CHECK OBJECT 'ZOLAP'
             ID 'ACTVT' FIELD '01'
             ID 'ZTCODE' FIELD 'ZPP016N'.
    IF SY-SUBRC <> 0.
      MESSAGE 'No Authorization to download data...!'  TYPE 'I'. "#EC NOTEXT
      EXIT.
    ELSE.
      DATA: CON_NAME LIKE DBCON-CON_NAME.
      SELECT SINGLE CON_NAME
        INTO CON_NAME
        FROM DBCON
       WHERE CON_NAME = 'TRIASDB'.
      IF SY-SUBRC NE 0.
        MESSAGE 'Connection TRIASDB not found!'  TYPE 'I'.  "#EC NOTEXT
        EXIT.
      ELSE.
        PERFORM GET_DATA.
        UNASSIGN <FS_MSEG>.
        PERFORM FILL_SO.
        UNASSIGN <FS_MSEG>.
        READ TABLE IT_MSEG ASSIGNING <FS_MSEG> INDEX 1.
        IF SY-SUBRC = 0.
          PERFORM WRITE_DATA.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.
*******************
END-OF-SELECTION.
*******************