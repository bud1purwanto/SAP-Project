FUNCTION ZPOPUP_TO_CONFIRM .
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(TITLEBAR) DEFAULT SPACE
*"     VALUE(DIAGNOSE_OBJECT) LIKE  DOKHL-OBJECT DEFAULT SPACE
*"     VALUE(TEXT_QUESTION)
*"     VALUE(TEXT_BUTTON_1) DEFAULT 'Ja'(001)
*"     VALUE(ICON_BUTTON_1) LIKE  ICON-NAME DEFAULT SPACE
*"     VALUE(TEXT_BUTTON_2) DEFAULT 'Nein'(002)
*"     VALUE(ICON_BUTTON_2) LIKE  ICON-NAME DEFAULT SPACE
*"     VALUE(DEFAULT_BUTTON) DEFAULT '1'
*"     VALUE(DISPLAY_CANCEL_BUTTON) DEFAULT 'X'
*"     VALUE(USERDEFINED_F1_HELP) LIKE  DOKHL-OBJECT DEFAULT SPACE
*"     VALUE(START_COLUMN) LIKE  SY-CUCOL DEFAULT 25
*"     VALUE(START_ROW) LIKE  SY-CUROW DEFAULT 6
*"     VALUE(POPUP_TYPE) LIKE  ICON-NAME OPTIONAL
*"     REFERENCE(IV_QUICKINFO_BUTTON_1) TYPE  TEXT132 DEFAULT SPACE
*"     REFERENCE(IV_QUICKINFO_BUTTON_2) TYPE  TEXT132 DEFAULT SPACE
*"  EXPORTING
*"     VALUE(ANSWER)
*"  TABLES
*"      PARAMETER STRUCTURE  SPAR OPTIONAL
*"  EXCEPTIONS
*"      TEXT_NOT_FOUND
*"----------------------------------------------------------------------

DATA: OVERLAY_HEADER LIKE THEAD.                          "*029u
*       l_parameter    LIKE spar OCCURS 0 WITH HEADER LINE. "*029d

* Initialisieren der Parameter
  ANSWER = 'A'.
  CLEAR:   BUTTON_1, BUTTON_2, BUTTON_3, BUTTON_4.
  CLEAR:   DYNP_LOOPS.

  CLEAR:   TEXT_TAB1, TEXT_TAB2, TEXTLINES, EXCLUDE.
  REFRESH: TEXT_TAB1, TEXT_TAB2, TEXTLINES, EXCLUDE.

  TITLE             = TITLEBAR.                             "B20K071317
  FRAGETEXT         = TEXT_QUESTION.
  MOVE TEXT_BUTTON_1 TO BUTTON_1(12).
  MOVE TEXT_BUTTON_2 TO BUTTON_2(12).
  OPTION            = DEFAULT_BUTTON.
  CANCEL_OPTION     = DISPLAY_CANCEL_BUTTON.
  USERDEFINED_F1_ID = USERDEFINED_F1_HELP.
  START_ZEILE       = START_ROW.
  START_SPALTE      = START_COLUMN.
  TEXT_TAB2_INDEX   = 1.
  ICON_POPUP_TYPE   = POPUP_TYPE.                           "B20K062151

* Typ des Popup bestimmen                                  "B20K062151
  PERFORM TYPE_OF_POPUP CHANGING ICON_POPUP_TYPE.           "B20K062151

* Der folgende Parameter hält die Fensterbreite variabel.
  IF USERDEFINED_F1_ID NE SPACE.
    TEXTLENGTH = 57.
  ELSE.
    TEXTLENGTH = 48.
  ENDIF.

*015i-
* Parameterliste sortieren
  IF NOT PARAMETER[] IS INITIAL.
    MOVE PARAMETER[] TO L_PARAMETER[].
    LOOP AT L_PARAMETER.                                    "*034i
      SHIFT L_PARAMETER-VALUE LEFT DELETING LEADING SPACE.  "*034i
      MODIFY L_PARAMETER.                                   "*034i
    ENDLOOP.                                                "*034i
    SORT L_PARAMETER.
  ENDIF.
*015i-

**Inhalt des Textbausteins beschaffen
  IF DIAGNOSE_OBJECT NE SPACE.
    CALL FUNCTION 'DOCU_GET_FOR_F1HELP'
         EXPORTING
              ID       = DOCU_ID_DIALOG_TEXT
              LANGU    = SY-LANGU
              OBJECT   = DIAGNOSE_OBJECT
         IMPORTING
              HEAD     = OVERLAY_HEADER
         TABLES
              LINE     = TEXTLINES
         EXCEPTIONS
              RET_CODE = 04.

    CASE SY-SUBRC.
      WHEN 4.
        MOVE TEXT-101 TO TEXTLINES-TDLINE.                  "B20K074949
        APPEND TEXTLINES.                                   "B20K074949
        CLEAR TEXTLINES.                                    "B20K074949
        APPEND TEXTLINES.                                   "B20K074949
*        message e130 raising text_not_found.               "B20K074949
    ENDCASE.

*   Parameter in den Diagnosetext einfügen
    IF NOT PARAMETER[] IS INITIAL.
*015d+
* Diese Sortierung muß vorverlegt werden, da sie später
* außerhalb der IF-ENDIF-Abfrage nochmals benötigt wird.
*      MOVE parameter[] TO l_parameter[].
*      SORT l_parameter.
*015d-
      PERFORM INSERT_PARAMS TABLES TEXTLINES L_PARAMETER.
    ENDIF.

*   Umsetzen des Dokuments aus der SE 61 in eine interne Tabelle.
    PERFORM MOVE_DOCU_TO_ITAB TABLES TEXTLINES TEXT_TAB2.

  ENDIF.

*015i+
* Parameter in den Fragetext schreiben.
  IF NOT L_PARAMETER[] IS INITIAL.
    PERFORM REPLACE_PARAMETERS TABLES   L_PARAMETER
                               CHANGING FRAGETEXT.
  ENDIF.
*015i-

**Initialisieren der Drucktasten
  IF DISPLAY_CANCEL_BUTTON = SPACE.
    MOVE 'CANC' TO EXCLUDE.
    APPEND EXCLUDE.
  ENDIF.
  IF USERDEFINED_F1_ID NE SPACE.
    ICON_BUTTON_3 = 'ICON_INFORMATION'.
    BUTTON_3 = 'Info'(201).
    IF DISPLAY_CANCEL_BUTTON = 'X'.
      ICON_BUTTON_4 = 'ICON_CANCEL'.
      BUTTON_4 = 'Abbrechen'(200).
    ENDIF.
  ELSEIF DISPLAY_CANCEL_BUTTON = 'X'.
*    icon_button_3 = 'ICON_CANCEL'.
    BUTTON_3 = 'Normal'(200).
  ENDIF.

* Belegen der Drucktasten mit Icons
  IF ICON_BUTTON_1 NE SPACE.
    PERFORM APPEND_ICON_TO_BUTTON
            USING    ICON_BUTTON_1
                     IV_QUICKINFO_BUTTON_1                  "*048i
            CHANGING BUTTON_1.
  ELSEIF NOT IV_QUICKINFO_BUTTON_1 IS INITIAL.              "*048i
    PERFORM APPEND_QUICKINFO_TO_BUTTON                      "*048i
            USING    IV_QUICKINFO_BUTTON_1                  "*048i
            CHANGING BUTTON_1.                              "*048i
  ENDIF.

  IF ICON_BUTTON_2 NE SPACE.
    PERFORM APPEND_ICON_TO_BUTTON
            USING    ICON_BUTTON_2
                     IV_QUICKINFO_BUTTON_2                  "*048i
            CHANGING BUTTON_2.
  ELSEIF NOT IV_QUICKINFO_BUTTON_2 IS INITIAL.              "*048i
    PERFORM APPEND_QUICKINFO_TO_BUTTON                      "*048i
            USING    IV_QUICKINFO_BUTTON_2                  "*048i
            CHANGING BUTTON_2.                              "*048i
  ENDIF.

  IF ICON_BUTTON_3 NE SPACE.
    PERFORM APPEND_ICON_TO_BUTTON
            USING    ICON_BUTTON_3
                     SPACE                                  "*048i
            CHANGING BUTTON_3.
  ENDIF.

  IF ICON_BUTTON_4 NE SPACE.
    PERFORM APPEND_ICON_TO_BUTTON
            USING    ICON_BUTTON_4
                     SPACE                                  "*048i
            CHANGING BUTTON_4.
  ENDIF.


* Aufbereitung des Fragetextes und Berechnung der Dynprogröße
  PERFORM FORMAT_TEXT TABLES TEXT_TAB1
                      USING FRAGETEXT.

  PERFORM CALCULATE_SCREEN_SIZE
              USING
                 TEXTLENGTH
                 START_SPALTE
                 START_ZEILE
              CHANGING
                 TAB_LEN1
                 TAB_LEN2
                 END_SPALTE
                 END_ZEILE
                 DYNPRO_NUMMER.


* Aufruf der Dialog-Dynpros

  CALL SCREEN DYNPRO_NUMMER STARTING AT START_SPALTE START_ZEILE
                            ENDING   AT END_SPALTE   END_ZEILE.


  ANSWER = ANTWORT.

ENDFUNCTION.