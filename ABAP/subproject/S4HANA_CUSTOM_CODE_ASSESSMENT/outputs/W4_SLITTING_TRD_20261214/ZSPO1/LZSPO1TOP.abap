FUNCTION-POOL ZSPO1 MESSAGE-ID S4.                        "MESSAGE-ID ..

* INCLUDE LZSPO1D...                         " Local class definition

TABLES: SPOP.

DATA: ABSMAXLEN            TYPE I VALUE 70,                "B20K058946
      ABSMINLEN            TYPE I VALUE 35,                "B20K058946
      DYNPOFFSET           TYPE I VALUE 10,                "B20K058946
      TEXTLEN              TYPE I.                         "B20K058946

DATA: OK_CODE(4)           TYPE C,
      OK_CODE_SAVE(4)      TYPE C,
      OPTION1              LIKE SPOP-OPTION1,
      OPTION2              LIKE SPOP-OPTION2,
      OPTION(1)            TYPE C,
      ANTWORT(1)           TYPE C,
      USERDEFINED_F1_ID    LIKE DOKHL-OBJECT,              "B20K052439
      CANCEL_OPTION(1)     TYPE C.                         "B20K052439


CONSTANTS TEXTLAENGE TYPE I VALUE 75.                      "B20K052439
CONSTANTS SEPARATE_LINE(77) TYPE C  VALUE
'----------------------------------------------------------------------'
.
CONSTANTS: C_NO_ICON(7) TYPE C VALUE 'NO_ICON'.             "*016i

DATA: BUTTON_1(152)           TYPE C,            "B20K052439"*048u
      BUTTON_2(152)           TYPE C,            "B20K052439"*048u
      BUTTON_3(60)            TYPE C,                      "B20K052439
      BUTTON_4(60)            TYPE C,                      "B20K052439
      ICON_BUTTON_3(60)       TYPE C,                      "B20K052439
      ICON_BUTTON_4(60)       TYPE C,                      "B20K052439
      ICON_POPUP_TYPE(60)     TYPE C,                      "B20K062151
      CURSORFIELD(30)         TYPE C,                      "B20K052439
      DUMMY_FIELD(10)         TYPE C,                      "B20K052439
      DISPLAY_MORE(10)        TYPE C,                      "B20K052439
      TEXTLENGTH              TYPE I,                      "B20K052439
      DYNPRO_NUMMER           TYPE I,                      "B20K052439
      DIAGNOSETEXT(400)       TYPE C,                      "B20K052439
      FRAGETEXT(400)          TYPE C,                      "B20K052439
      DUMMYTEXT(400)          TYPE C,                      "B20K052439
      RESTTEXT(400)           TYPE C,                      "B20K052439
      ZEILE(TEXTLAENGE)       TYPE C,                      "B20K052439
      START_SPALTE            LIKE SY-CUCOL,               "B20K052439
      START_ZEILE             LIKE SY-CUROW,               "B20K052439
      END_SPALTE              LIKE SY-CUCOL,               "B20K052439
      END_ZEILE               LIKE SY-CUROW,               "B20K052439
      DELTA_ZEILE             LIKE SY-CUROW.               "B20K052439

* interne Tabelle für Aufnahme des formatierten Fragetextes
DATA: BEGIN OF TEXT_TAB1 OCCURS 3,                         "B20K052439
         TEXTZEILE LIKE ZEILE,                             "B20K052439
      END OF TEXT_TAB1,                                    "B20K052439
      TEXT_TAB1_INDEX         LIKE SY-INDEX,               "B20K052439
      TAB_LEN1                TYPE I.                      "B20K052439

* interne Tabelle für Aufnahme des formatierten Diagnosetextes
DATA: BEGIN OF TEXT_TAB2 OCCURS 20,                        "B20K052439
         TEXTZEILE  LIKE ZEILE,                            "B20K052439
         TEXTFORMAT LIKE TLINE-TDFORMAT,                   "B20K052439
      END OF TEXT_TAB2,                                    "B20K052439
      TEXT_TAB2_INDEX          LIKE SY-INDEX,              "B20K052439
      TAB_LEN2                 TYPE I.                     "B20K052439

* globale Variablen für Cursorverwaltung beim Step-Loop
  DATA:
      MAX_DYNP_LEN TYPE I VALUE '20',
      DYNP_LOOPS   TYPE I,
      LAST_PAGE    TYPE I.

* interne Tabelle für Textzeilen, die ausgegeben werden sollen

DATA: BEGIN OF TEXTLINES OCCURS 20.
        INCLUDE STRUCTURE TLINE.
DATA: END OF TEXTLINES.

 DATA: BEGIN OF TEXTZEILEN OCCURS 5,                   "B20K057791
         ZEILE(40) TYPE C,                             "B20K057791
       END OF TEXTZEILEN.                              "B20K057791
DATA: TEXTZEILEN_INDEX TYPE I.                         "B20K057791

* Längere Titelzeile für POPUP_TO_CONFIRM
DATA: TITLE(60) TYPE C.                                "B20K071317

* Parametertabelle für POPUP_TO_CONFIRM                     "*029i
* (l_* weil es die Tabelle vorher schon gab...)             "*029i
DATA: L_PARAMETER LIKE SPAR OCCURS 0 WITH HEADER LINE.      "*029i

*************************** Konstanten *******************************
* Kennzeichen der Dialogtextbausteine
DATA: DOCU_ID_DIALOG_TEXT  LIKE DOKHL-ID  VALUE 'DT'.

* angefaßt am 12.3.1997 B20K059957

* angefaßt am 12.1.1997:
DATA: BEGIN OF EXCLUDE OCCURS 10,
        FUNC LIKE RSNEWLENG-FCODE,
      END OF EXCLUDE.