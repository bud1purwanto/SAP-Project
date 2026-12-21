*&---------------------------------------------------------------------*
*&  Include           ZQMI_CERTIFICATE_F02
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE STATUS_0100 OUTPUT.
  SET PF-STATUS 'PF0100'.
*  SET TITLEBAR 'xxx'.

ENDMODULE.                 " STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_0100 INPUT.
  DATA : T_DETAIL LIKE STANDARD TABLE OF IT_DATA WITH HEADER LINE,
         T_DETAIL1 LIKE STANDARD TABLE OF IT_DATA WITH HEADER LINE,
         IT_DETAIL1 LIKE STANDARD TABLE OF IT_DETAIL WITH HEADER LINE,
         IT_DETAIL2 LIKE STANDARD TABLE OF IT_DETAIL WITH HEADER LINE,
         CSTAT TYPE I,
         CTR TYPE I,
         MICMITV TYPE P DECIMALS 2,
         MICMIT TYPE P DECIMALS 2,
         CMIT TYPE C LENGTH 17,
         MSTAT TYPE I,
         MAX TYPE C LENGTH 6,
         HTYPE  LIKE  DD01V-DATATYPE.
  CASE SY-UCOMM.
    WHEN 'BACK'.
      LEAVE TO SCREEN 0.
    WHEN 'XPORT'.
      PERFORM DOWNLOAD.
    WHEN 'SELALL'.
      PERFORM SELALL.
    WHEN 'DESALL'.
      PERFORM DESALL.
    WHEN 'SELMAP'.
      PERFORM SELMAPPING.
    WHEN 'EXEC'.
      CLEAR:CSTAT, TBATCH, IT_DETAIL, T_DETAIL1, IT_DETAIL1, T_DETAIL,IT_WIDTH,WIDTH,CLENG,HTYPE,CMIT.
      REFRESH: TBATCH, IT_DETAIL, T_DETAIL1, IT_DETAIL1, T_DETAIL,IT_WIDTH.

      LOOP AT IT_DATA WHERE CHK EQ 'X'.
        CLEAR : MAX, IT_DETAIL.
        VBELN = IT_DATA-VBELN.
        IT_DETAIL-MIC = IT_DATA-MIC.
        IT_DETAIL-NUM = IT_DATA-NUM.
        IT_DETAIL-NUMMIC = IT_DATA-NUMMIC.
        IT_DETAIL-MICDES = IT_DATA-MICDES.
        IT_DETAIL-UOM = IT_DATA-UOM.
        IT_DETAIL-METHOD = IT_DATA-METHOD.
        SELECT MAX( VERSION ) INTO MAX
          FROM QPMK
          WHERE MKMNR = IT_DATA-MIC
          AND WERKS = IT_DATA-WERKS.

        SELECT SINGLE TOLERANZUN TOLERANZOB INTO (IT_DETAIL-MICMIN,IT_DETAIL-MICMAX)
          FROM QPMK
          WHERE MKMNR = IT_DATA-MIC
          AND VERSION = MAX
          AND WERKS = IT_DATA-WERKS.
        IT_DETAIL-CMICMIT = IT_DATA-CMICMIT.
        IT_DETAIL-CHK = IT_DATA-CHK.
        CONDENSE IT_DETAIL-CMICMIT.
        CLEAR IT_WIDTH.
        CALL FUNCTION 'VB_INIT'
          EXPORTING
            INIT_RESET = 'X'.
        CALL FUNCTION 'VB_BATCH_GET_DETAIL'
          EXPORTING
            MATNR              = IT_DATA-MATNR
            CHARG              = IT_DATA-CHARG
            WERKS              = IT_DATA-WERKS
            GET_CLASSIFICATION = 'X'
          TABLES
            CHAR_OF_BATCH      = TBATCH
          EXCEPTIONS
            NO_MATERIAL        = 1
            NO_BATCH           = 2
            NO_PLANT           = 3
            MATERIAL_NOT_FOUND = 4
            PLANT_NOT_FOUND    = 5
            NO_AUTHORITY       = 6
            BATCH_NOT_EXIST    = 7
            LOCK_ON_BATCH      = 8
            OTHERS             = 9.
        IF SY-SUBRC <> 0.
* Implement suitable error handling here
        ENDIF.
*        BREAK-POINT.
        READ TABLE TBATCH WITH KEY ATNAM = 'ZZWIDTH'.
        IF SY-SUBRC EQ 0.
*          IT_WIDTH-WIDTHP = TBATCH-ATWTB.
          WRITE TBATCH-ATWTB TO IT_WIDTH-WIDTH DECIMALS 2.
          IT_WIDTH-CLENG = STRLEN( IT_WIDTH-WIDTH ) + 1.
          APPEND IT_WIDTH.
        ENDIF.
        CMIT = IT_DETAIL-CMICMIT.
        REPLACE ALL OCCURRENCES OF '.' IN CMIT WITH ' '.
        CALL FUNCTION 'NUMERIC_CHECK'
          EXPORTING
            STRING_IN = CMIT
          IMPORTING
            HTYPE     = HTYPE.
        IF HTYPE EQ 'NUMC'.
          IT_DETAIL-TYPE = 'X'.
        ELSE.
          IT_DETAIL-TYPE = 'Y'.
        ENDIF.
        APPEND IT_DETAIL.
      ENDLOOP.

      READ TABLE TBATCH WITH KEY ATNAM = 'ZZCODE'.
      IF SY-SUBRC EQ 0.
        PRODUCT = TBATCH-ATWTB.
        READ TABLE TBATCH WITH KEY ATNAM = 'ZZALIAS'.
        IF SY-SUBRC = 0.
          PRODUCT = TBATCH-ATWTB.  "ambil value ALIAS
        ENDIF.
      ENDIF.
      SORT IT_WIDTH BY WIDTH ASCENDING.
      DELETE ADJACENT DUPLICATES FROM IT_WIDTH COMPARING WIDTH.
      LOOP AT IT_WIDTH.
        CLENG = CLENG + IT_WIDTH-CLENG.
        IF CLENG LE 40.
          CONCATENATE WIDTH IT_WIDTH-WIDTH INTO WIDTH SEPARATED BY ';'.
          SHIFT WIDTH LEFT DELETING LEADING ';'.
        ELSE.
          EXIT.
        ENDIF.
      ENDLOOP.
      CLEAR : NTGEW, QUANT.
      SELECT SINGLE KNA1~NAME1 NTGEW INTO (NAME1,QUANT)
        FROM KNA1
        JOIN LIKP ON LIKP~KUNAG = KNA1~KUNNR
        WHERE LIKP~VBELN = VBELN.
      NTGEW = QUANT.
      IF IT_DATA[] IS INITIAL.
        MESSAGE 'Tidak ada data yang dipilih!' TYPE 'I'.
      ELSE.
        T_DETAIL[] = IT_DATA[].
        DELETE T_DETAIL WHERE CHK NE 'X'.
        T_DETAIL1[] = T_DETAIL[].
        SORT T_DETAIL BY VBELN ASCENDING.
        DELETE ADJACENT DUPLICATES FROM T_DETAIL COMPARING VBELN.
        SORT T_DETAIL1 BY MATNR ASCENDING.
        DELETE ADJACENT DUPLICATES FROM T_DETAIL1 COMPARING MATNR.
        CLEAR : CSTAT,MSTAT.
        CSTAT = LINES( T_DETAIL ).
        MSTAT = LINES( T_DETAIL1 ).
        IF CSTAT NE 1.
          MESSAGE 'Pilih 1 ODO!' TYPE 'I'.
        ELSEIF MSTAT NE 1.
          MESSAGE 'Tipe film tidak boleh berbeda!' TYPE 'I'.
        ELSE.
          CLEAR: CTR,MICMIT,IT_DETAIL1.
          REFRESH IT_DETAIL1.
          IT_DETAIL1[] = IT_DETAIL[].
          IT_DETAIL2[] = IT_DETAIL[].
          SORT IT_DETAIL BY MIC ASCENDING.
          DELETE ADJACENT DUPLICATES FROM IT_DETAIL COMPARING MIC.
          DELETE IT_DETAIL2 WHERE CMICMIT EQ ''.
          DELETE IT_DETAIL2 WHERE CMICMIT EQ '0.00'.
          DELETE IT_DETAIL2 WHERE CMICMIT IS INITIAL.
          SORT IT_DETAIL2 BY MIC TYPE ASCENDING.
          DELETE ADJACENT DUPLICATES FROM IT_DETAIL2 COMPARING MIC TYPE.
          LOOP AT IT_DETAIL.
            CTR = 0.
            LOOP AT IT_DETAIL2 WHERE MIC = IT_DETAIL-MIC.
              CTR = CTR + 1.
            ENDLOOP.
            IF  CTR GE 2.
              CLEAR CSTAT.
              CSTAT = 5.
            ENDIF.
          ENDLOOP.
          IF CSTAT NE 5.
            LOOP AT IT_DETAIL WHERE TYPE EQ 'X' .
              CLEAR : CTR,MICMIT,MICMITV.
              CTR = 0.
              LOOP AT IT_DETAIL1 WHERE MIC = IT_DETAIL-MIC.
                MICMIT = MICMIT + IT_DETAIL1-CMICMIT.
                CTR = CTR + 1.
              ENDLOOP.
              IF CTR NE 0.
                MICMITV = MICMIT / CTR.
*              IT_DETAIL-CMICMIT = MICMITV.
                WRITE MICMITV TO IT_DETAIL-CMICMIT DECIMALS 2.
                CONDENSE IT_DETAIL-CMICMIT.
                MODIFY IT_DETAIL.
              ENDIF.
            ENDLOOP.
            SHIFT VBELN LEFT DELETING LEADING '0'.
            SORT IT_DETAIL BY NUMMIC NUM ASCENDING.
            CALL SCREEN 0200.
          ELSE.
            MESSAGE 'Value mic tidak dapat qualitatif dan quantitatif!' TYPE 'I'.
          ENDIF.
        ENDIF.
      ENDIF.
  ENDCASE.
  CLEAR SY-UCOMM.
ENDMODULE.                 " USER_COMMAND_0100  INPUT

*&SPWIZARD: OUTPUT MODULE FOR TC 'TCERTI'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: UPDATE LINES FOR EQUIVALENT SCROLLBAR
MODULE TCERTI_CHANGE_TC_ATTR OUTPUT.
  DESCRIBE TABLE IT_DATA LINES TCERTI-LINES.
ENDMODULE.                    "TCERTI_CHANGE_TC_ATTR OUTPUT

*&SPWIZARD: OUTPUT MODULE FOR TC 'TCERTI'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: GET LINES OF TABLECONTROL
MODULE TCERTI_GET_LINES OUTPUT.
  G_TCERTI_LINES = SY-LOOPC.
ENDMODULE.                    "TCERTI_GET_LINES OUTPUT

*&SPWIZARD: INPUT MODULE FOR TC 'TCERTI'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: PROCESS USER COMMAND
MODULE TCERTI_USER_COMMAND INPUT.
  OK_CODE = SY-UCOMM.
  PERFORM USER_OK_TC USING    'TCERTI'
                              'IT_DATA'
                              ' '
                     CHANGING OK_CODE.
  SY-UCOMM = OK_CODE.
ENDMODULE.                    "TCERTI_USER_COMMAND INPUT

*----------------------------------------------------------------------*
*   INCLUDE TABLECONTROL_FORMS                                         *
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  USER_OK_TC                                               *
*&---------------------------------------------------------------------*
FORM USER_OK_TC USING    P_TC_NAME TYPE DYNFNAM
                         P_TABLE_NAME
                         P_MARK_NAME
                CHANGING P_OK      LIKE SY-UCOMM.

*&SPWIZARD: BEGIN OF LOCAL DATA----------------------------------------*
  DATA: L_OK              TYPE SY-UCOMM,
        L_OFFSET          TYPE I.
*&SPWIZARD: END OF LOCAL DATA------------------------------------------*

*&SPWIZARD: Table control specific operations                          *
*&SPWIZARD: evaluate TC name and operations                            *
  SEARCH P_OK FOR P_TC_NAME.
  IF SY-SUBRC <> 0.
    EXIT.
  ENDIF.
  L_OFFSET = STRLEN( P_TC_NAME ) + 1.
  L_OK = P_OK+L_OFFSET.
*&SPWIZARD: execute general and TC specific operations                 *
  CASE L_OK.
    WHEN 'INSR'.                      "insert row
      PERFORM FCODE_INSERT_ROW USING    P_TC_NAME
                                        P_TABLE_NAME.
      CLEAR P_OK.

    WHEN 'DELE'.                      "delete row
      PERFORM FCODE_DELETE_ROW USING    P_TC_NAME
                                        P_TABLE_NAME
                                        P_MARK_NAME.
      CLEAR P_OK.

    WHEN 'P--' OR                     "top of list
         'P-'  OR                     "previous page
         'P+'  OR                     "next page
         'P++'.                       "bottom of list
      PERFORM COMPUTE_SCROLLING_IN_TC USING P_TC_NAME
                                            L_OK.
      CLEAR P_OK.
*     WHEN 'L--'.                       "total left
*       PERFORM FCODE_TOTAL_LEFT USING P_TC_NAME.
*
*     WHEN 'L-'.                        "column left
*       PERFORM FCODE_COLUMN_LEFT USING P_TC_NAME.
*
*     WHEN 'R+'.                        "column right
*       PERFORM FCODE_COLUMN_RIGHT USING P_TC_NAME.
*
*     WHEN 'R++'.                       "total right
*       PERFORM FCODE_TOTAL_RIGHT USING P_TC_NAME.
*
    WHEN 'MARK'.                      "mark all filled lines
      PERFORM FCODE_TC_MARK_LINES USING P_TC_NAME
                                        P_TABLE_NAME
                                        P_MARK_NAME   .
      CLEAR P_OK.

    WHEN 'DMRK'.                      "demark all filled lines
      PERFORM FCODE_TC_DEMARK_LINES USING P_TC_NAME
                                          P_TABLE_NAME
                                          P_MARK_NAME .
      CLEAR P_OK.

*     WHEN 'SASCEND'   OR
*          'SDESCEND'.                  "sort column
*       PERFORM FCODE_SORT_TC USING P_TC_NAME
*                                   l_ok.

  ENDCASE.

ENDFORM.                              " USER_OK_TC

*&---------------------------------------------------------------------*
*&      Form  FCODE_INSERT_ROW                                         *
*&---------------------------------------------------------------------*
FORM FCODE_INSERT_ROW
              USING    P_TC_NAME           TYPE DYNFNAM
                       P_TABLE_NAME             .

*&SPWIZARD: BEGIN OF LOCAL DATA----------------------------------------*
  DATA L_LINES_NAME       LIKE FELD-NAME.
  DATA L_SELLINE          LIKE SY-STEPL.
  DATA L_LASTLINE         TYPE I.
  DATA L_LINE             TYPE I.
  DATA L_TABLE_NAME       LIKE FELD-NAME.
  FIELD-SYMBOLS <TC>                 TYPE CXTAB_CONTROL.
  FIELD-SYMBOLS <TABLE>              TYPE STANDARD TABLE.
  FIELD-SYMBOLS <LINES>              TYPE I.
*&SPWIZARD: END OF LOCAL DATA------------------------------------------*

  ASSIGN (P_TC_NAME) TO <TC>.

*&SPWIZARD: get the table, which belongs to the tc                     *
  CONCATENATE P_TABLE_NAME '[]' INTO L_TABLE_NAME. "table body
  ASSIGN (L_TABLE_NAME) TO <TABLE>.                "not headerline

*&SPWIZARD: get looplines of TableControl                              *
  CONCATENATE 'G_' P_TC_NAME '_LINES' INTO L_LINES_NAME.
  ASSIGN (L_LINES_NAME) TO <LINES>.

*&SPWIZARD: get current line                                           *
  GET CURSOR LINE L_SELLINE.
  IF SY-SUBRC <> 0.                   " append line to table
    L_SELLINE = <TC>-LINES + 1.
*&SPWIZARD: set top line                                               *
    IF L_SELLINE > <LINES>.
      <TC>-TOP_LINE = L_SELLINE - <LINES> + 1 .
    ELSE.
      <TC>-TOP_LINE = 1.
    ENDIF.
  ELSE.                               " insert line into table
    L_SELLINE = <TC>-TOP_LINE + L_SELLINE - 1.
    L_LASTLINE = <TC>-TOP_LINE + <LINES> - 1.
  ENDIF.
*&SPWIZARD: set new cursor line                                        *
  L_LINE = L_SELLINE - <TC>-TOP_LINE + 1.

*&SPWIZARD: insert initial line                                        *
  INSERT INITIAL LINE INTO <TABLE> INDEX L_SELLINE.
  <TC>-LINES = <TC>-LINES + 1.
*&SPWIZARD: set cursor                                                 *
  SET CURSOR LINE L_LINE.

ENDFORM.                              " FCODE_INSERT_ROW

*&---------------------------------------------------------------------*
*&      Form  FCODE_DELETE_ROW                                         *
*&---------------------------------------------------------------------*
FORM FCODE_DELETE_ROW
              USING    P_TC_NAME           TYPE DYNFNAM
                       P_TABLE_NAME
                       P_MARK_NAME   .

*&SPWIZARD: BEGIN OF LOCAL DATA----------------------------------------*
  DATA L_TABLE_NAME       LIKE FELD-NAME.

  FIELD-SYMBOLS <TC>         TYPE CXTAB_CONTROL.
  FIELD-SYMBOLS <TABLE>      TYPE STANDARD TABLE.
  FIELD-SYMBOLS <WA>.
  FIELD-SYMBOLS <MARK_FIELD>.
*&SPWIZARD: END OF LOCAL DATA------------------------------------------*

  ASSIGN (P_TC_NAME) TO <TC>.

*&SPWIZARD: get the table, which belongs to the tc                     *
  CONCATENATE P_TABLE_NAME '[]' INTO L_TABLE_NAME. "table body
  ASSIGN (L_TABLE_NAME) TO <TABLE>.                "not headerline

*&SPWIZARD: delete marked lines                                        *
  DESCRIBE TABLE <TABLE> LINES <TC>-LINES.

  LOOP AT <TABLE> ASSIGNING <WA>.

*&SPWIZARD: access to the component 'FLAG' of the table header         *
    ASSIGN COMPONENT P_MARK_NAME OF STRUCTURE <WA> TO <MARK_FIELD>.

    IF <MARK_FIELD> = 'X'.
      DELETE <TABLE> INDEX SYST-TABIX.
      IF SY-SUBRC = 0.
        <TC>-LINES = <TC>-LINES - 1.
      ENDIF.
    ENDIF.
  ENDLOOP.

ENDFORM.                              " FCODE_DELETE_ROW

*&---------------------------------------------------------------------*
*&      Form  COMPUTE_SCROLLING_IN_TC
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_TC_NAME  name of tablecontrol
*      -->P_OK       ok code
*----------------------------------------------------------------------*
FORM COMPUTE_SCROLLING_IN_TC USING    P_TC_NAME
                                      P_OK.
*&SPWIZARD: BEGIN OF LOCAL DATA----------------------------------------*
  DATA L_TC_NEW_TOP_LINE     TYPE I.
  DATA L_TC_NAME             LIKE FELD-NAME.
  DATA L_TC_LINES_NAME       LIKE FELD-NAME.
  DATA L_TC_FIELD_NAME       LIKE FELD-NAME.

  FIELD-SYMBOLS <TC>         TYPE CXTAB_CONTROL.
  FIELD-SYMBOLS <LINES>      TYPE I.
*&SPWIZARD: END OF LOCAL DATA------------------------------------------*

  ASSIGN (P_TC_NAME) TO <TC>.
*&SPWIZARD: get looplines of TableControl                              *
  CONCATENATE 'G_' P_TC_NAME '_LINES' INTO L_TC_LINES_NAME.
  ASSIGN (L_TC_LINES_NAME) TO <LINES>.


*&SPWIZARD: is no line filled?                                         *
  IF <TC>-LINES = 0.
*&SPWIZARD: yes, ...                                                   *
    L_TC_NEW_TOP_LINE = 1.
  ELSE.
*&SPWIZARD: no, ...                                                    *
    CALL FUNCTION 'SCROLLING_IN_TABLE'
      EXPORTING
        ENTRY_ACT             = <TC>-TOP_LINE
        ENTRY_FROM            = 1
        ENTRY_TO              = <TC>-LINES
        LAST_PAGE_FULL        = 'X'
        LOOPS                 = <LINES>
        OK_CODE               = P_OK
        OVERLAPPING           = 'X'
      IMPORTING
        ENTRY_NEW             = L_TC_NEW_TOP_LINE
      EXCEPTIONS
*       NO_ENTRY_OR_PAGE_ACT  = 01
*       NO_ENTRY_TO           = 02
*       NO_OK_CODE_OR_PAGE_GO = 03
        OTHERS                = 0.
  ENDIF.

*&SPWIZARD: get actual tc and column                                   *
  GET CURSOR FIELD L_TC_FIELD_NAME
             AREA  L_TC_NAME.

  IF SYST-SUBRC = 0.
    IF L_TC_NAME = P_TC_NAME.
*&SPWIZARD: et actual column                                           *
      SET CURSOR FIELD L_TC_FIELD_NAME LINE 1.
    ENDIF.
  ENDIF.

*&SPWIZARD: set the new top line                                       *
  <TC>-TOP_LINE = L_TC_NEW_TOP_LINE.


ENDFORM.                              " COMPUTE_SCROLLING_IN_TC

*&---------------------------------------------------------------------*
*&      Form  FCODE_TC_MARK_LINES
*&---------------------------------------------------------------------*
*       marks all TableControl lines
*----------------------------------------------------------------------*
*      -->P_TC_NAME  name of tablecontrol
*----------------------------------------------------------------------*
FORM FCODE_TC_MARK_LINES USING P_TC_NAME
                               P_TABLE_NAME
                               P_MARK_NAME.
*&SPWIZARD: EGIN OF LOCAL DATA-----------------------------------------*
  DATA L_TABLE_NAME       LIKE FELD-NAME.

  FIELD-SYMBOLS <TC>         TYPE CXTAB_CONTROL.
  FIELD-SYMBOLS <TABLE>      TYPE STANDARD TABLE.
  FIELD-SYMBOLS <WA>.
  FIELD-SYMBOLS <MARK_FIELD>.
*&SPWIZARD: END OF LOCAL DATA------------------------------------------*

  ASSIGN (P_TC_NAME) TO <TC>.

*&SPWIZARD: get the table, which belongs to the tc                     *
  CONCATENATE P_TABLE_NAME '[]' INTO L_TABLE_NAME. "table body
  ASSIGN (L_TABLE_NAME) TO <TABLE>.                "not headerline

*&SPWIZARD: mark all filled lines                                      *
  LOOP AT <TABLE> ASSIGNING <WA>.

*&SPWIZARD: access to the component 'FLAG' of the table header         *
    ASSIGN COMPONENT P_MARK_NAME OF STRUCTURE <WA> TO <MARK_FIELD>.

    <MARK_FIELD> = 'X'.
  ENDLOOP.
ENDFORM.                                          "fcode_tc_mark_lines

*&---------------------------------------------------------------------*
*&      Form  FCODE_TC_DEMARK_LINES
*&---------------------------------------------------------------------*
*       demarks all TableControl lines
*----------------------------------------------------------------------*
*      -->P_TC_NAME  name of tablecontrol
*----------------------------------------------------------------------*
FORM FCODE_TC_DEMARK_LINES USING P_TC_NAME
                                 P_TABLE_NAME
                                 P_MARK_NAME .
*&SPWIZARD: BEGIN OF LOCAL DATA----------------------------------------*
  DATA L_TABLE_NAME       LIKE FELD-NAME.

  FIELD-SYMBOLS <TC>         TYPE CXTAB_CONTROL.
  FIELD-SYMBOLS <TABLE>      TYPE STANDARD TABLE.
  FIELD-SYMBOLS <WA>.
  FIELD-SYMBOLS <MARK_FIELD>.
*&SPWIZARD: END OF LOCAL DATA------------------------------------------*

  ASSIGN (P_TC_NAME) TO <TC>.

*&SPWIZARD: get the table, which belongs to the tc                     *
  CONCATENATE P_TABLE_NAME '[]' INTO L_TABLE_NAME. "table body
  ASSIGN (L_TABLE_NAME) TO <TABLE>.                "not headerline

*&SPWIZARD: demark all filled lines                                    *
  LOOP AT <TABLE> ASSIGNING <WA>.

*&SPWIZARD: access to the component 'FLAG' of the table header         *
    ASSIGN COMPONENT P_MARK_NAME OF STRUCTURE <WA> TO <MARK_FIELD>.

    <MARK_FIELD> = SPACE.
  ENDLOOP.
ENDFORM.                                          "fcode_tc_mark_lines
*&---------------------------------------------------------------------*
*&      Module  TCTIMB_MODIFY  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE TCTIMB_MODIFY INPUT.
  MODIFY IT_DATA
*    FROM WA_TIMBANG
    INDEX TCERTI-CURRENT_LINE.
ENDMODULE.                 " TCTIMB_MODIFY  INPUT

*&SPWIZARD: OUTPUT MODULE FOR TC 'TDETAIL'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: UPDATE LINES FOR EQUIVALENT SCROLLBAR
MODULE TDETAIL_CHANGE_TC_ATTR OUTPUT.
  DESCRIBE TABLE IT_DETAIL LINES TDETAIL-LINES.
ENDMODULE.                    "TDETAIL_CHANGE_TC_ATTR OUTPUT

*&SPWIZARD: OUTPUT MODULE FOR TC 'TDETAIL'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: GET LINES OF TABLECONTROL
MODULE TDETAIL_GET_LINES OUTPUT.
  G_TDETAIL_LINES = SY-LOOPC.
ENDMODULE.                    "TDETAIL_GET_LINES OUTPUT

*&SPWIZARD: INPUT MODULE FOR TC 'TDETAIL'. DO NOT CHANGE THIS LINE!
*&SPWIZARD: PROCESS USER COMMAND
MODULE TDETAIL_USER_COMMAND INPUT.
  OK_CODE = SY-UCOMM.
  PERFORM USER_OK_TC USING    'TDETAIL'
                              'IT_DETAIL'
                              ' '
                     CHANGING OK_CODE.
  SY-UCOMM = OK_CODE.
  CASE SY-UCOMM.
    WHEN 'BACK'.
      LEAVE TO SCREEN 0.
    WHEN 'DLOAD'.
      PERFORM DOWNLOAD_DETAIL.
    WHEN 'PRNT'.
      PERFORM F_PRINT.
  ENDCASE.
  CLEAR SY-UCOMM.
ENDMODULE.                    "TDETAIL_USER_COMMAND INPUT
*&---------------------------------------------------------------------*
*&      Module  STATUS_0200  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE STATUS_0200 OUTPUT.
  SET PF-STATUS 'PF0200'.
*  SET TITLEBAR 'xxx'.

ENDMODULE.                 " STATUS_0200  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  TDETAIL_MODIFY  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE TDETAIL_MODIFY INPUT.
  MODIFY IT_DETAIL
*    FROM WA_TIMBANG
    INDEX TDETAIL-CURRENT_LINE.
ENDMODULE.                 " TDETAIL_MODIFY  INPUT
