PROGRAM ZRGGBS000 .
*---------------------------------------------------------------------*
* Corrections/ repair
* wms092357 070703 Note 638886: template routines to be used for
*                  workaround to substitute bseg-bewar from bseg-xref1/2
*---------------------------------------------------------------------*
*                                                                     *
*   Substitutions: EXIT-Formpool for Uxxx-Exits                       *
*                                                                     *
*   This formpool is used by SAP for testing purposes only.           *
*                                                                     *
*   Note: If you define a new user exit, you have to enter your       *
*         user exit in the form routine GET_EXIT_TITLES.              *
*                                                                     *
*---------------------------------------------------------------------*
INCLUDE FGBBGD00.              "Standard data types


*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!*
*    PLEASE INCLUDE THE FOLLOWING "TYPE-POOL"  AND "TABLES" COMMANDS  *
*        IF THE ACCOUNTING MODULE IS INSTALLED IN YOUR SYSTEM         *
TYPE-POOLS: GB002. " TO BE INCLUDED IN                       "wms092357
TABLES: BKPF,      " ANY SYSTEM THAT                         "wms092357
        BSEG,      " HAS 'FI' INSTALLED                      "wms092357
        COBL,                                               "wms092357
        CSKS,                                               "wms092357
        ANLZ,
        VBAK,
        VBUK,
        LIKP,                                               "wms092357
        GLU1.                                               "wms092357
*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!*


*----------------------------------------------------------------------*
*       FORM GET_EXIT_TITLES                                           *
*----------------------------------------------------------------------*
*       returns name and title of all available standard-exits         *
*       every exit in this formpool has to be added to this form.      *
*       You have to specify a parameter type in order to enable the    *
*       code generation program to determine correctly how to          *
*       generate the user exit call, i.e. how many and what kind of    *
*       parameter(s) are used in the user exit.                        *
*       The following parameter types exist:                           *
*                                                                      *
*       TYPE                Description              Usage             *
*    ------------------------------------------------------------      *
*       C_EXIT_PARAM_NONE   Use no parameter         Subst. and Valid. *
*                           except B_RESULT                            *
*       C_EXIT_PARAM_FIELD  Use one field as param.  Only Substitution *
*       C_EXIT_PARAM_CLASS  Use a type as parameter  Subst. and Valid  *
*                                                                      *
*----------------------------------------------------------------------*
*  -->  EXIT_TAB  table with exit-name and exit-titles                 *
*                 structure: NAME(5), PARAM(1), TITEL(60)
*----------------------------------------------------------------------*
FORM GET_EXIT_TITLES TABLES ETAB.

  DATA: BEGIN OF EXITS OCCURS 50,
          NAME(5)   TYPE C,
          PARAM     LIKE C_EXIT_PARAM_NONE,
          TITLE(60) TYPE C,
        END OF EXITS.

  EXITS-NAME  = 'U100'.
  EXITS-PARAM = C_EXIT_PARAM_NONE.
  EXITS-TITLE = TEXT-100.             "Cost center from CSKS
  APPEND EXITS.

  EXITS-NAME  = 'U101'.
  EXITS-PARAM = C_EXIT_PARAM_FIELD.
  EXITS-TITLE = TEXT-101.             "Cost center from CSKS
  APPEND EXITS.

* begin of insertion                                          "wms092357
  EXITS-NAME  = 'U200'.
  EXITS-PARAM = C_EXIT_PARAM_FIELD.
  EXITS-TITLE = TEXT-200.             "Cons. transaction type
  APPEND EXITS.

  EXITS-NAME  = 'U999'.
  EXITS-PARAM = C_EXIT_PARAM_FIELD.
  EXITS-TITLE = TEXT-PRB.                  "Substitution FI partner bank type
  APPEND EXITS.

  EXITS-NAME  = 'U888'.
  EXITS-PARAM = C_EXIT_PARAM_FIELD.
  EXITS-TITLE = TEXT-888.
  APPEND EXITS.

  EXITS-NAME  = 'U800'.
  EXITS-PARAM = C_EXIT_PARAM_FIELD.
  EXITS-TITLE = TEXT-800.                  "Substitution WHT 1 for FB60
  APPEND EXITS.

  EXITS-NAME  = 'U001'.
  EXITS-PARAM = C_EXIT_PARAM_NONE.
  EXITS-TITLE = TEXT-111.                  "Substitution for sample expenses
  APPEND EXITS.

  EXITS-NAME  = 'U002'.
  EXITS-PARAM = C_EXIT_PARAM_NONE.
  EXITS-TITLE = TEXT-222.                  "Substitution for billing
  APPEND EXITS.

  EXITS-NAME  = 'U900'.
  EXITS-PARAM = C_EXIT_PARAM_FIELD.
  EXITS-TITLE = TEXT-900.             "PO text in accounting Document
  APPEND EXITS.

* end of insertion                                            "wms092357

************************************************************************
* PLEASE DELETE THE FIRST '*' FORM THE BEGINING OF THE FOLLOWING LINES *
*        IF THE ACCOUNTING MODULE IS INSTALLED IN YOUR SYSTEM:         *
*  EXITS-NAME  = 'U102'.
*  EXITS-PARAM = C_EXIT_PARAM_CLASS.
*  EXITS-TITLE = TEXT-102.             "Sum is used for the reference.
*  APPEND EXITS.


***********************************************************************
** EXIT EXAMPLES FROM PUBLIC SECTOR INDUSTRY SOLUTION
**
** PLEASE DELETE THE FIRST '*' FORM THE BEGINING OF THE FOLLOWING LINE
** TO ENABLE PUBLIC SECTOR EXAMPLE SUBSTITUTION EXITS
***********************************************************************
  INCLUDE RGGBS_PS_TITLES.

  REFRESH ETAB.
  LOOP AT EXITS.
    ETAB = EXITS.
    APPEND ETAB.
  ENDLOOP.

ENDFORM.                    "GET_EXIT_TITLES


* eject
*---------------------------------------------------------------------*
*       FORM U100                                                     *
*---------------------------------------------------------------------*
*       Reads the cost-center from the CSKS table .                   *
*---------------------------------------------------------------------*
FORM U100.

*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
* PLEASE DELETE THE FIRST '*' FORM THE BEGINING OF THE FOLLOWING LINES *
*        IF THE ACCOUNTING MODULE IS INSTALLED IN YOUR SYSTEM:         *
*  SELECT * FROM CSKS
*            WHERE KOSTL EQ COBL-KOSTL
*              AND KOKRS EQ COBL-KOKRS.
*    IF CSKS-DATBI >= SY-DATUM AND
*       CSKS-DATAB <= SY-DATUM.
*
*      MOVE CSKS-ABTEI TO COBL-KOSTL.
*
*    ENDIF.
*  ENDSELECT.

ENDFORM.                                                    "U100

* eject
*---------------------------------------------------------------------*
*       FORM U101                                                     *
*---------------------------------------------------------------------*
*       Reads the cost-center from the CSKS table for accounting      *
*       area '0001'.                                                  *
*       This exit uses a parameter for the cost_center so it can      *
*       be used irrespective of the table used in the callup point.   *
*---------------------------------------------------------------------*
FORM U101 USING COST_CENTER.

*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
* PLEASE DELETE THE FIRST '*' FORM THE BEGINING OF THE FOLLOWING LINES *
*        IF THE ACCOUNTING MODULE IS INSTALLED IN YOUR SYSTEM:         *
*  SELECT * FROM CSKS
*            WHERE KOSTL EQ COST_CENTER
*              AND KOKRS EQ '0001'.
*    IF CSKS-DATBI >= SY-DATUM AND
*       CSKS-DATAB <= SY-DATUM.
*
*      MOVE CSKS-ABTEI TO COST_CENTER .
*
*    ENDIF.
*  ENDSELECT.

ENDFORM.                                                    "U101

* eject
*---------------------------------------------------------------------*
*       FORM U102                                                     *
*---------------------------------------------------------------------*
*       Inserts the sum of the posting into the reference field.      *
*       This exit can be used in FI for the complete document.        *
*       The complete data is passed in one parameter.                 *
*---------------------------------------------------------------------*


*!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
* PLEASE DELETE THE FIRST '*' FORM THE BEGINING OF THE FOLLOWING LINES *
*        IF THE ACCOUNTING MODULE IS INSTALLED IN YOUR SYSTEM:         *
*FORM u102 USING bool_data TYPE gb002_015.
*DATA: SUM(10) TYPE C.
*
*    LOOP AT BOOL_DATA-BSEG INTO BSEG
*                    WHERE    SHKZG = 'S'.
*       BSEG-ZUONR = 'Test'.
*       MODIFY BOOL_DATA-BSEG FROM BSEG.
*       ADD BSEG-DMBTR TO SUM.
*    ENDLOOP.
*
*    BKPF-XBLNR = TEXT-001.
*    REPLACE '&' WITH SUM INTO BKPF-XBLNR.
*
*ENDFORM.


***********************************************************************
** EXIT EXAMPLES FROM PUBLIC SECTOR INDUSTRY SOLUTION
**
** PLEASE DELETE THE FIRST '*' FORM THE BEGINING OF THE FOLLOWING LINE
** TO ENABLE PUBLIC SECTOR EXAMPLE SUBSTITUTION EXITS
***********************************************************************
*INCLUDE rggbs_ps_forms.


*eject
* begin of insertion                                          "wms092357
*&---------------------------------------------------------------------*
*&      Form  u200
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM U200 USING E_RMVCT TYPE BSEG-BEWAR.
  PERFORM XREF_TO_RMVCT USING BKPF BSEG 1 CHANGING E_RMVCT.
ENDFORM.                    "u200

*eject
* begin of insertion                                          "wms092357
*&---------------------------------------------------------------------*
*&      Form  U900
*&---------------------------------------------------------------------*
*       FI Substitution for Text in Accounting Document
*----------------------------------------------------------------------*
FORM U900 USING SGTXT.
  DATA : ZSGTXT LIKE BSEG-SGTXT.
  CLEAR ZSGTXT.

  SELECT SINGLE EKPO~TXZ01 INTO (ZSGTXT)
    FROM EKPO
    WHERE EKPO~EBELN = BSEG-EBELN
    AND EKPO~EBELP = BSEG-EBELP.

  CONCATENATE BSEG-EBELN ZSGTXT INTO BSEG-SGTXT SEPARATED BY SPACE.
ENDFORM.                    "u900

* begin of insertion
*&---------------------------------------------------------------------*
*&      Form  U001
*&---------------------------------------------------------------------*
*       CO Substitution for sample expense posting to cost center
*&---------------------------------------------------------------------*

FORM U001.
  DATA : VTWEG LIKE LIPS-VTWEG.

    SELECT SINGLE LIPS~VTWEG INTO (COBL-VTWEG)
      FROM LIPS
      WHERE LIPS~VBELN = COBL-XBLNR.

    IF COBL-VTWEG     = '01'.
      COBL-KOSTL      = '0001101000'.
    ELSEIF COBL-VTWEG = '02'.
      COBL-KOSTL      = '0001102000'.
    ELSEIF COBL-VTWEG = '03'.
      COBL-KOSTL      = '0001101000'.
    ENDIF.


ENDFORM.     "U001

* begin of insertion
*&---------------------------------------------------------------------*
*&      Form  U002
*&---------------------------------------------------------------------*
*       CO Substitution for sample expense posting to cost center
*&---------------------------------------------------------------------*

FORM U002.

  IF COBL-HKONT = '0070005002'.

    IF COBL-FKART     = 'ZDIN'.
      COBL-KOSTL      = '0001101000'.
    ELSEIF COBL-FKART = 'ZEIN'.
      COBL-KOSTL      = '0001102000'.
    ENDIF.

  ENDIF.

ENDFORM.     "U002

*&---------------------------------------------------------------------*
*&      Form  U800
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->QSSKZ      text
*----------------------------------------------------------------------*
FORM U800 USING QSSKZ.
  IF BSEG-HKONT <> '11820201' OR BSEG-HKONT <> '11820202' OR BSEG-HKONT <> '11820203' OR BSEG-HKONT <> '70002002'
   OR BSEG-HKONT <> '70002102' OR BSEG-HKONT <> '70002202' OR  BSEG-HKONT <> '70002302' OR BSEG-HKONT <> '70002402'.

    BSEG-QSSKZ = ' '.

  ENDIF.

ENDFORM.                    "u800


*&---------------------------------------------------------------------*
*&      Form  xref_to_rmvct
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM XREF_TO_RMVCT
     USING    IS_BKPF         TYPE BKPF
              IS_BSEG         TYPE BSEG
              I_XREF_FIELD    TYPE I
     CHANGING C_RMVCT         TYPE RMVCT.

  DATA L_MSGV TYPE SYMSGV.
  STATICS ST_RMVCT TYPE HASHED TABLE OF RMVCT WITH UNIQUE DEFAULT KEY.

* either bseg-xref1 or bseg-xref2 must be used as source...
  IF I_XREF_FIELD <> 1 AND I_XREF_FIELD <> 2.
    MESSAGE X000(GK) WITH 'UNEXPECTED VALUE I_XREF_FIELD ='
      I_XREF_FIELD '(MUST BE = 1 OR = 2)' ''.
  ENDIF.
  IF ST_RMVCT IS INITIAL.
    SELECT TRTYP FROM T856 INTO TABLE ST_RMVCT.
  ENDIF.
  IF I_XREF_FIELD = 1.
    C_RMVCT = IS_BSEG-XREF1.
  ELSE.
    C_RMVCT = IS_BSEG-XREF2.
  ENDIF.
  IF C_RMVCT IS INITIAL.
    WRITE I_XREF_FIELD TO L_MSGV LEFT-JUSTIFIED.
    CONCATENATE TEXT-M00 L_MSGV INTO L_MSGV SEPARATED BY SPACE.
*   cons. transaction type is not specified => send an error message...
    MESSAGE E123(G3) WITH L_MSGV.
*   Bitte geben Sie im Feld &1 eine Konsolidierungsbewegungsart an
  ENDIF.
* c_rmvct <> initial...
  READ TABLE ST_RMVCT TRANSPORTING NO FIELDS FROM C_RMVCT.
  CHECK NOT SY-SUBRC IS INITIAL.
* cons. transaction type does not exist => send error message...
  WRITE I_XREF_FIELD TO L_MSGV LEFT-JUSTIFIED.
  CONCATENATE TEXT-M00 L_MSGV INTO L_MSGV SEPARATED BY SPACE.
  MESSAGE E124(G3) WITH C_RMVCT L_MSGV.
* KonsBewegungsart &1 ist ungültig (bitte Eingabe im Feld &2 korrigieren
ENDFORM.                    "xref_to_rmvct
* end of insertion                                            "wms092357


*&---------------------------------------------------------------------*
*&      Form  U999
*&---------------------------------------------------------------------*
*       FI Substituion --> Partner Bank Type
*----------------------------------------------------------------------*
FORM U999 USING BVTYP.
  IF BSEG-BVTYP EQ ''.
    MOVE '0001' TO BSEG-BVTYP.
    IF BKPF-WAERS = 'IDR'.
      MOVE 'ID01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'USD'.
      MOVE 'US01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'JPY'.
      MOVE 'JP01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'SGD'.
      MOVE 'SG01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'EUR'.
      MOVE 'EU01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'AUD'.
      MOVE 'AU01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'HKD'.
      MOVE 'HK01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'MYR'.
      MOVE 'MY01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'GBP'.
      MOVE 'GB01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'CHF'.
      MOVE 'CH01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'THB'.
      MOVE 'TH01' TO BSEG-BVTYP.
    ELSEIF BKPF-WAERS = 'RMB'.
      MOVE 'RM01' TO BSEG-BVTYP.
    ENDIF.
  ENDIF.
ENDFORM.                    " U999

*&---------------------------------------------------------------------*
*&      Form  U888
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->VALUT      text
*----------------------------------------------------------------------*
FORM U888 USING VALUT.

  DATA: VBUDAT LIKE BKPF-BUDAT.

  SELECT SINGLE BKPF~BUDAT INTO (VBUDAT)
    FROM BKPF
    WHERE BKPF~BELNR = BSEG-BELNR
    AND   BKPF~GJAHR = BSEG-GJAHR.

  BSEG-VALUT = VBUDAT.

ENDFORM.                    "U888
