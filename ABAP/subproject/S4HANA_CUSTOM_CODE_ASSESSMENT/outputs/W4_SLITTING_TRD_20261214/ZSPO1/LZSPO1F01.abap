*&---------------------------------------------------------------------*
*&  Include           LZSPO1F01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  GET_HELP      B20K052439
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GET_HELP.

  IF USERDEFINED_F1_ID NE SPACE.
*   CALL FUNCTION 'POPUP_DISPLAY_TEXT'                      "*029d
    CALL FUNCTION 'POPUP_DISPLAY_TEXT_WITH_PARAMS'          "*029i
         EXPORTING
*             LANGUAGE       = SY-LANGU
              POPUP_TITLE    = TITLE
*             START_COLUMN   = 10
*             START_ROW      = 3
              TEXT_OBJECT    = USERDEFINED_F1_ID
              HELP_MODAL     = SPACE
*        IMPORTING
*             CANCELLED      =
         TABLES                                             "*029i
              PARAMETERS     = L_PARAMETER                  "*029i
       EXCEPTIONS
            TEXT_NOT_FOUND = 1
            OTHERS         = 2.
    CASE SY-SUBRC.
      WHEN 1.
        MESSAGE I130.
      WHEN 2.
        MESSAGE I130.
    ENDCASE.
  ELSE.
    MESSAGE I130.
  ENDIF.

ENDFORM.                               " GET_HELP

*&---------------------------------------------------------------------*
*&      Form  FORMAT_TEXT    B20K052439
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_TEXT_FRAGE  text                                           *
*----------------------------------------------------------------------*
FORM FORMAT_TEXT TABLES TEXT_TAB STRUCTURE TEXT_TAB1
                 USING    P_TEXT_FRAGE.
  REFRESH TEXT_TAB.
  MOVE P_TEXT_FRAGE TO RESTTEXT.
  WHILE RESTTEXT NE SPACE.
    CLEAR ZEILE.
    CALL FUNCTION 'TEXT_SPLIT'
         EXPORTING
              LENGTH = TEXTLENGTH
              TEXT   = RESTTEXT
         IMPORTING
              LINE   = ZEILE
              REST   = RESTTEXT
         EXCEPTIONS
              OTHERS = 1.
    CASE SY-SUBRC.
      WHEN 0.
        MOVE ZEILE TO TEXT_TAB-TEXTZEILE.
        APPEND TEXT_TAB.
      WHEN OTHERS.
        CLEAR RESTTEXT.
    ENDCASE.
  ENDWHILE.
ENDFORM.                               " FORMAT_TEXT

*&---------------------------------------------------------------------*
*&      Form  APPEND_ICON_TO_BUTTON    B20K052439
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_BUTTON_1  text                                             *
*      -->P_ICON_BUTTON_1  text                                        *
*----------------------------------------------------------------------*
FORM APPEND_ICON_TO_BUTTON
     USING    P_ICON_BUTTON_1
              IV_QUICKINFO_BUTTON_1 TYPE TEXT132            "*048i
     CHANGING P_BUTTON_1.

  DATA:  BUTTON_WITH_ICON(40)   TYPE C.

  CALL FUNCTION 'ICON_CREATE'
       EXPORTING
            NAME                  = P_ICON_BUTTON_1
            TEXT                  = P_BUTTON_1
      INFO                  = IV_QUICKINFO_BUTTON_1         "*048i
            ADD_STDINF            = ''
       IMPORTING
            RESULT                = BUTTON_WITH_ICON
       EXCEPTIONS
            ICON_NOT_FOUND        = 1
            OUTPUTFIELD_TOO_SHORT = 2
            OTHERS                = 3.

  CASE SY-SUBRC.
    WHEN 0.
      P_BUTTON_1 = BUTTON_WITH_ICON.
    WHEN OTHERS.

  ENDCASE.


ENDFORM.                               " APPEND_ICON_TO_BUTTON

*&---------------------------------------------------------------------*
*&      Form  CALCULATE_SCREEN_SIZE      B20K052439
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM CALCULATE_SCREEN_SIZE USING    TEXTLENGTH
                                    START_SPALTE
                                    START_ZEILE
                           CHANGING TAB_LEN1
                                    TAB_LEN2
                                    END_SPALTE
                                    END_ZEILE
                                    DYNPRO_NUMMER.
* Tabellenparameter
  DESCRIBE TABLE TEXT_TAB1  LINES TAB_LEN1.
  DESCRIBE TABLE TEXT_TAB2  LINES TAB_LEN2.
* Dynprogröße
  END_SPALTE   = START_SPALTE +  TEXTLENGTH + 11.
  IF TAB_LEN2 EQ '0'.
    DELTA_ZEILE = TAB_LEN1 + 1.
    DYNPRO_NUMMER = 500.
  ELSE.
    DELTA_ZEILE = TAB_LEN2 + 4.
    DYNPRO_NUMMER = 600.
  ENDIF.
  IF DELTA_ZEILE GT MAX_DYNP_LEN.
    DELTA_ZEILE = MAX_DYNP_LEN - 1 + TAB_LEN1.
    DYNPRO_NUMMER = 700.
  ENDIF.
  END_ZEILE    = START_ZEILE  +  DELTA_ZEILE.
ENDFORM.                               " CALCULATE_SCREEN_SIZE

*&---------------------------------------------------------------------*
*&      Form  MOVE_DOCU_TO_ITAB     B20K052439
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_TEXTLINES  text                                            *
*      -->P_TEXT_TAB2  text                                            *
*----------------------------------------------------------------------*
FORM MOVE_DOCU_TO_ITAB TABLES   P_TEXTLINES STRUCTURE TEXTLINES
                                P_TEXT_TAB  STRUCTURE TEXT_TAB2.

  DATA: LENGTH            TYPE I,
        TEXT_LENGTH       TYPE I,
        OFFSET            TYPE I VALUE '0',
        AUFZ_SIGN(2)      TYPE C VALUE 'o ',
        COUNT             TYPE I,      "only used for MB processing
        OFFSET_FLAG(1)    TYPE C VALUE SPACE,
        FORMAT_HEADER(10) TYPE C VALUE 'U1U2U3U4U5'.

  CONSTANTS: OFFSET_AUFZAEHLUNG TYPE I VALUE 2.

  CLASS CL_ABAP_LIST_UTILITIES DEFINITION LOAD.             "*012i

  CLEAR:     RESTTEXT, DIAGNOSETEXT.

  IF P_TEXTLINES[] IS INITIAL.
    CLEAR P_TEXT_TAB.
    REFRESH P_TEXT_TAB.
  ELSE.
    LOOP AT P_TEXTLINES.
      IF RESTTEXT NE SPACE.
        CASE P_TEXTLINES-TDFORMAT.

* Wenn Überschrift, Aufzählung oder Absatzformatierung,
* dann neue Zeile beginnen
* sonst Zeilen miteinander verbinden
* Formatierungszeichen merken
          WHEN '* ' OR 'AS'.
            PERFORM WRITE_TO_TEXT_TAB USING RESTTEXT OFFSET AUFZ_SIGN
                                      CHANGING P_TEXT_TAB-TEXTZEILE.
            APPEND P_TEXT_TAB.
            MOVE P_TEXTLINES-TDLINE TO RESTTEXT.
            OFFSET_FLAG = SPACE.
            OFFSET = 0.
          WHEN 'U1' OR 'U2' OR 'U3' OR 'U4' OR 'U5'.
            PERFORM WRITE_TO_TEXT_TAB USING RESTTEXT OFFSET AUFZ_SIGN
                                      CHANGING P_TEXT_TAB-TEXTZEILE.
            APPEND P_TEXT_TAB.
*           Vor Überschrift Leerzeile einfügen
            CLEAR P_TEXT_TAB.
            APPEND P_TEXT_TAB.
            MOVE P_TEXTLINES-TDLINE TO RESTTEXT.
            OFFSET_FLAG = SPACE.
            OFFSET = 0.
          WHEN 'B1'.
            PERFORM WRITE_TO_TEXT_TAB USING RESTTEXT OFFSET AUFZ_SIGN
                                      CHANGING P_TEXT_TAB-TEXTZEILE.
            APPEND P_TEXT_TAB.
*           Aufzählung mit 'o ' beginnen
            CONCATENATE AUFZ_SIGN P_TEXTLINES-TDLINE INTO RESTTEXT
                                                  SEPARATED BY SPACE.
            OFFSET_FLAG = 'X'.
            OFFSET = OFFSET_AUFZAEHLUNG.
          WHEN SPACE.
            IF SY-LANGU CA '123JM'.    "for MB processing
              CONCATENATE RESTTEXT P_TEXTLINES-TDLINE INTO RESTTEXT.
            ELSE.                      "for SB processing
              CONCATENATE RESTTEXT P_TEXTLINES-TDLINE INTO RESTTEXT
                                                  SEPARATED BY SPACE.
            ENDIF.
          WHEN OTHERS.
            OFFSET_FLAG = SPACE.
            OFFSET = 0.
            CONCATENATE RESTTEXT P_TEXTLINES-TDLINE INTO RESTTEXT
                                                   SEPARATED BY SPACE.
        ENDCASE.
*     Wenn kein Rest vorhanden, neue Zeile anfangen
*     und Formatierung merken
      ELSE.
        CASE P_TEXTLINES-TDFORMAT.
          WHEN 'B1'.
            OFFSET_FLAG = 'X'.
            OFFSET = OFFSET_AUFZAEHLUNG.
            CONCATENATE AUFZ_SIGN P_TEXTLINES-TDLINE INTO RESTTEXT
                                                  SEPARATED BY SPACE.
          WHEN OTHERS.
            OFFSET_FLAG = SPACE.
            OFFSET = 0.
            MOVE P_TEXTLINES-TDLINE TO RESTTEXT.
        ENDCASE.
      ENDIF.

*     Zeilenumbruch vorbereiten
      IF OFFSET_FLAG = SPACE.
        TEXT_LENGTH = TEXTLENGTH.
      ELSE.
        IF SY-LANGU CA '123JM' AND COUNT = 0.      "for MB processing
          TEXT_LENGTH = TEXTLENGTH.
          COUNT = COUNT + 1.
        ELSE.                          "for SB processing
          TEXT_LENGTH = TEXTLENGTH - OFFSET_AUFZAEHLUNG.
        ENDIF.
      ENDIF.
*     length = STRLEN( resttext ).                          "*012d
      LENGTH = CL_ABAP_LIST_UTILITIES=>DYNAMIC_OUTPUT_LENGTH( RESTTEXT )."*012i

*     Solange der übergebene Doku-Text zu lang ist, kleinschneiden und
*     häppchenweise in interne Tabelle schreiben
      WHILE LENGTH > TEXT_LENGTH.
        CALL FUNCTION 'TEXT_SPLIT'
             EXPORTING
                  LENGTH = TEXT_LENGTH
                  TEXT   = RESTTEXT
            AS_CHARACTER = 'X'                              "*012i
             IMPORTING
                  LINE   = ZEILE
                  REST   = RESTTEXT
             EXCEPTIONS
                  OTHERS = 1.
        CASE SY-SUBRC.
          WHEN 0.
            CLEAR P_TEXT_TAB.
            PERFORM WRITE_TO_TEXT_TAB USING ZEILE OFFSET AUFZ_SIGN
                                      CHANGING P_TEXT_TAB-TEXTZEILE.
*           Formatierungszeichen für Überschrift übergeben
            IF FORMAT_HEADER CS P_TEXTLINES-TDFORMAT.
              WRITE P_TEXTLINES-TDFORMAT TO P_TEXT_TAB-TEXTFORMAT.
            ENDIF.
            APPEND P_TEXT_TAB.
          WHEN OTHERS.
            CLEAR RESTTEXT.
        ENDCASE.
        LENGTH = STRLEN( RESTTEXT ).
      ENDWHILE.

*     Wenn Reststück zu einer Überschrift gehört, als ganzes in
*     eine Zeile schreiben
      CASE P_TEXTLINES-TDFORMAT.
        WHEN 'U1' OR 'U2' OR 'U3' OR 'U4' OR 'U5'.
          MOVE RESTTEXT TO P_TEXT_TAB-TEXTZEILE.
          MOVE P_TEXTLINES-TDFORMAT TO P_TEXT_TAB-TEXTFORMAT.
          APPEND P_TEXT_TAB.
          CLEAR RESTTEXT.
          CLEAR P_TEXT_TAB.
      ENDCASE.

    ENDLOOP.

* den allerletzten Rest in interne Tabelle schreiben
    IF RESTTEXT NE SPACE.
*      move resttext to p_text_tab-textzeile.
      MOVE RESTTEXT TO ZEILE.
      PERFORM WRITE_TO_TEXT_TAB USING ZEILE OFFSET AUFZ_SIGN
                                CHANGING P_TEXT_TAB-TEXTZEILE.
      APPEND P_TEXT_TAB.
    ENDIF.

  ENDIF.
ENDFORM.                               " MOVE_DOCU_TO_ITAB



*&---------------------------------------------------------------------*
*&      Form  INSERT_PARAMS        B20K052439
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_TEXTLINES  text                                            *
*      -->P_PARAMETER  text                                            *
*----------------------------------------------------------------------*
FORM INSERT_PARAMS TABLES   P_TEXTLINES STRUCTURE TEXTLINES
                            P_PARAMETER STRUCTURE SPAR.

*015d+
* Die größeren gelöschten Codingblöcke wurden nicht auskommentiert
* erhalten. Original im B20.
*015d-
  DATA:                                                     "*015i
          FIELD_LENGTH         TYPE I,
          LENGTH               TYPE I,
          LINE                 LIKE TLINE-TDLINE.           "*015i
*015d+
*015d-

  DESCRIBE FIELD P_TEXTLINES-TDLINE LENGTH FIELD_LENGTH
                                    IN CHARACTER MODE.

  LOOP AT P_TEXTLINES.
* Prüfen, ob Platzhalter vorhanden
*    IF p_textlines-tdline CP '*&*&*'.                      "*015d
    MOVE P_TEXTLINES-TDLINE TO DIAGNOSETEXT.
*015d+
*015d-
*015i+
    PERFORM REPLACE_PARAMETERS TABLES   P_PARAMETER
                               CHANGING DIAGNOSETEXT.
*015i-
*     Alle Parameter eingefügt

*     Nun muß noch geänderte Textzeile zurückgeschrieben werden
*     Wenn der Text durch Einfügen der Parameter zu lang geworden sein
*     sollte, muß er noch klein geschnitten werden.
    LENGTH = STRLEN( DIAGNOSETEXT ).
    WHILE LENGTH > FIELD_LENGTH.
      CALL FUNCTION 'TEXT_SPLIT'
        EXPORTING
          LENGTH = FIELD_LENGTH
          TEXT   = DIAGNOSETEXT
        IMPORTING
          LINE   = LINE
          REST   = DIAGNOSETEXT
        EXCEPTIONS
          OTHERS = 1.
      CASE SY-SUBRC.
        WHEN 0.
          MOVE LINE TO P_TEXTLINES-TDLINE.
          INSERT P_TEXTLINES.
          CLEAR P_TEXTLINES-TDFORMAT.
        WHEN OTHERS.
          CLEAR DIAGNOSETEXT.
      ENDCASE.
      LENGTH = STRLEN( DIAGNOSETEXT ).
    ENDWHILE.
    MOVE DIAGNOSETEXT TO P_TEXTLINES-TDLINE.
    MODIFY P_TEXTLINES.
* ENDIF.                                                    "*015d
  ENDLOOP.
ENDFORM.                               " INSERT_PARAMS

*&---------------------------------------------------------------------*
*&      Form  WRITE_TO_TEXT_TAB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_ZEILE  text                                                *
*      -->P_OFFSET  text                                               *
*      -->P_AUFZ_SIGN  text                                            *
*      <--P_P_TEXT_TAB-TEXTZEILE  text                                 *
*----------------------------------------------------------------------*
FORM WRITE_TO_TEXT_TAB USING    P_ZEILE
                                P_OFFSET
                                P_STRING
                       CHANGING P_TEXT-TEXTZEILE.

  DATA: HELP_STRING(2) TYPE C.

  CLEAR P_TEXT-TEXTZEILE.
  MOVE P_ZEILE TO HELP_STRING.
  IF HELP_STRING = P_STRING.
    WRITE P_ZEILE TO P_TEXT-TEXTZEILE.
  ELSE.
    CLEAR P_TEXT-TEXTZEILE.
    WRITE P_ZEILE TO P_TEXT-TEXTZEILE+P_OFFSET.
  ENDIF.
ENDFORM.                               " WRITE_TO_TEXT_TAB
*&---------------------------------------------------------------------*
*&      Form  PAGING
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_OK_CODE_SAVE  text                                         *
*      <--P_TEXT_TAB2_INDEX  text                                      *
*----------------------------------------------------------------------*
FORM PAGING USING    P_OK_CODE
                     P_TEXT_LINES
                     P_PAGE_LINES
            CHANGING P_TAB_INDEX.
  DATA: LAST_PAGE TYPE I.
  LAST_PAGE = P_TEXT_LINES - P_PAGE_LINES + 1.
  IF LAST_PAGE LT 1.
    LAST_PAGE = 1.
  ENDIF.

  CASE P_OK_CODE.
    WHEN 'P--'.
      P_TAB_INDEX = 1.
    WHEN 'P-'.
      P_TAB_INDEX = P_TAB_INDEX - P_PAGE_LINES.
      IF P_TAB_INDEX LT 1.
        P_TAB_INDEX = 1.
      ENDIF.
    WHEN 'P+'.
      P_TAB_INDEX = P_TAB_INDEX + P_PAGE_LINES.
      IF P_TAB_INDEX GT LAST_PAGE.
        P_TAB_INDEX = LAST_PAGE.
      ENDIF.
    WHEN 'P++'.
      P_TAB_INDEX = LAST_PAGE.
  ENDCASE.
ENDFORM.                               " PAGING

*&---------------------------------------------------------------------*
*&      Form  SET_CURSOR
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_OPTION  text                                               *
*----------------------------------------------------------------------*
FORM SET_CURSOR USING    P_OPTION.
  IF P_OPTION = '1'.
    SET CURSOR FIELD 'BUTTON_1'.
  ELSE.
    SET CURSOR FIELD 'BUTTON_2'.
  ENDIF.
ENDFORM.                               " SETCURSOR

* B20K058946
*&---------------------------------------------------------------------*
*&      Form  CHECK_SPOP
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_DYNPLEN  text                                              *
*      <--P_SPOP  text                                                 *
*----------------------------------------------------------------------*
FORM CHECK_SPOP CHANGING P_DYNPLEN
                         P_TEXTLEN
                         P_SPOP LIKE SPOP.
  DATA: LEN     TYPE I,
        MAXLEN  TYPE I,
        POS     TYPE I.

  DATA: LIMITER(4) TYPE C VALUE '*;;*'.

  CLASS CL_ABAP_LIST_UTILITIES DEFINITION LOAD.             "*012i

* doppelte Semikolon als Textbegrenzer eliminieren
  IF P_SPOP-TEXTLINE1 CP LIMITER.
    POS = SY-FDPOS.
    IF POS GT 0.
      MOVE P_SPOP-TEXTLINE1(POS) TO P_SPOP-TEXTLINE1.
    ENDIF.
  ENDIF.
  IF P_SPOP-TEXTLINE2 CP LIMITER.
    POS = SY-FDPOS.
    IF POS GT 0.
      MOVE P_SPOP-TEXTLINE2(POS) TO P_SPOP-TEXTLINE2.
    ENDIF.
  ENDIF.
  IF P_SPOP-TEXTLINE3 CP LIMITER.
    POS = SY-FDPOS.
    IF POS GT 0.
      MOVE P_SPOP-TEXTLINE3(POS) TO P_SPOP-TEXTLINE3.
    ENDIF.
  ENDIF.
  IF P_SPOP-DIAGNOSE CP LIMITER.
    POS = SY-FDPOS.
    IF POS GT 0.
      MOVE P_SPOP-DIAGNOSE(POS) TO P_SPOP-DIAGNOSE.
    ENDIF.
  ENDIF.
  IF P_SPOP-DIAGNOSE1 CP LIMITER.
    POS = SY-FDPOS.
    IF POS GT 0.
      MOVE P_SPOP-DIAGNOSE1(POS) TO P_SPOP-DIAGNOSE1.
    ENDIF.
  ENDIF.
  IF P_SPOP-DIAGNOSE2 CP LIMITER.
    POS = SY-FDPOS.
    IF POS GT 0.
      MOVE P_SPOP-DIAGNOSE2(POS) TO P_SPOP-DIAGNOSE2.
    ENDIF.
  ENDIF.
  IF P_SPOP-DIAGNOSE3 CP LIMITER.
    POS = SY-FDPOS.
    IF POS GT 0.
      MOVE P_SPOP-DIAGNOSE3(POS) TO P_SPOP-DIAGNOSE3.
    ENDIF.
  ENDIF.
  IF P_SPOP-TITEL CP LIMITER.
    POS = SY-FDPOS.
    IF POS GT 0.
      MOVE P_SPOP-TITEL(POS) TO P_SPOP-TITEL.
    ENDIF.
  ENDIF.

* Maximale Textlänge bestimmen
* MAXLEN = STRLEN( P_SPOP-TEXTLINE1 ).                      "*012d
  MAXLEN = CL_ABAP_LIST_UTILITIES=>DYNAMIC_OUTPUT_LENGTH( P_SPOP-TEXTLINE1 )."*012i
* len = STRLEN( p_spop-textline2 ).                         "*012d
  LEN = CL_ABAP_LIST_UTILITIES=>DYNAMIC_OUTPUT_LENGTH( P_SPOP-TEXTLINE2 )."*012i
  IF LEN GT MAXLEN.
    MAXLEN = LEN.
  ENDIF.
* len = STRLEN( p_spop-textline3 ).                         "*012d
  LEN = CL_ABAP_LIST_UTILITIES=>DYNAMIC_OUTPUT_LENGTH( P_SPOP-TEXTLINE3 )."*012i
  IF LEN GT MAXLEN.
    MAXLEN = LEN.
  ENDIF.
* len = STRLEN( p_spop-diagnose ).                          "*012d
  LEN = CL_ABAP_LIST_UTILITIES=>DYNAMIC_OUTPUT_LENGTH( P_SPOP-DIAGNOSE )."*012i
  IF LEN GT MAXLEN.
    MAXLEN = LEN.
  ENDIF.
* len = STRLEN( p_spop-diagnose1 ).                         "*012d
  LEN = CL_ABAP_LIST_UTILITIES=>DYNAMIC_OUTPUT_LENGTH( P_SPOP-DIAGNOSE1 )."*012i
  IF LEN GT MAXLEN.
    MAXLEN = LEN.
  ENDIF.
* len = STRLEN( p_spop-diagnose2 ).                         "*012d
  LEN = CL_ABAP_LIST_UTILITIES=>DYNAMIC_OUTPUT_LENGTH( P_SPOP-DIAGNOSE2 )."*012i
  IF LEN GT MAXLEN.
    MAXLEN = LEN.
  ENDIF.
* len = STRLEN( p_spop-diagnose3 ).                         "*012d
  LEN = CL_ABAP_LIST_UTILITIES=>DYNAMIC_OUTPUT_LENGTH( P_SPOP-DIAGNOSE3 )."*012i
  IF LEN GT MAXLEN.
    MAXLEN = LEN.
  ENDIF.
  IF MAXLEN GT ABSMAXLEN.
    MAXLEN = ABSMAXLEN.
  ELSEIF MAXLEN LE ABSMINLEN.
    MAXLEN = ABSMINLEN.
  ENDIF.
  P_TEXTLEN = MAXLEN.
  P_DYNPLEN = MAXLEN + DYNPOFFSET.



ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  TYPE_OF_POPUP
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_ICON_POPUP_TYPE  text                                      *
*----------------------------------------------------------------------*
FORM TYPE_OF_POPUP CHANGING P_ICON_POPUP_TYPE.

  DATA:  POPUP_ICON(40)    TYPE C,
         ICON_PATTERN(14)  TYPE C VALUE 'ICON_MESSAGE_*',
         ICON_QUESTION(21) TYPE C VALUE 'ICON_MESSAGE_QUESTION'.

*016i+
* Eventuell wird gar keine Ikone gewünscht.
  IF P_ICON_POPUP_TYPE = C_NO_ICON.
    CLEAR P_ICON_POPUP_TYPE.
    EXIT.
  ENDIF.
*016i-

* Nur bestimmte Ikonen zulässig
  IF NOT P_ICON_POPUP_TYPE CP ICON_PATTERN.
    MOVE ICON_QUESTION TO P_ICON_POPUP_TYPE.
  ENDIF.

* Darstellung der Ikone besorgen
  CALL FUNCTION 'ICON_CREATE'
       EXPORTING
            NAME                  = P_ICON_POPUP_TYPE
            TEXT                  = SPACE
*         INFO                  = ' '
            ADD_STDINF            = ''
       IMPORTING
            RESULT                = POPUP_ICON
       EXCEPTIONS
            ICON_NOT_FOUND        = 1
            OUTPUTFIELD_TOO_SHORT = 2
            OTHERS                = 3.

  CASE SY-SUBRC.
    WHEN 0.
      MOVE POPUP_ICON TO P_ICON_POPUP_TYPE.
    WHEN OTHERS.
      CALL FUNCTION 'ICON_CREATE'
           EXPORTING
                NAME                  = ICON_QUESTION
                TEXT                  = SPACE
*         INFO                  = ' '
                ADD_STDINF            = 'X'
           IMPORTING
                RESULT                = P_ICON_POPUP_TYPE
           EXCEPTIONS
                ICON_NOT_FOUND        = 1
                OUTPUTFIELD_TOO_SHORT = 2
                OTHERS                = 3.

  ENDCASE.


ENDFORM.                               " TYPE_OF_POPUP