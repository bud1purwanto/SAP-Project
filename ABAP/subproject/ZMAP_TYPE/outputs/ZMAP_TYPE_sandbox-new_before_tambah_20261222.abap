*&---------------------------------------------------------------------*
*&  Report     :  ZMAP_TYPE                                            *
*&  Appl. Area :  MM                                                   *
*&  Created by :  J. Budi                                              *
*&  Created on :  23 Mei 2022                                          *
*&---------------------------------------------------------------------*

REPORT  ZMAP_TYPE.

TABLES: ZMAP_TYPE.

TABLES SSCRFIELDS.

* Panel Terpadu (menu Goto) : 3 ALV, pola sama dengan ZQM001A
TYPES: BEGIN OF TY_MP_CTX,
         TCODE    TYPE ZMAP_TYPE-TCODE,
         PROG     TYPE ZMAP_TYPE-PROG,
         NAME     TYPE C LENGTH 63,
         DESCR    TYPE C LENGTH 70,
         N_ACT    TYPE I,
         N_DEL    TYPE I,
         ROWCOLOR TYPE C LENGTH 4,
       END OF TY_MP_CTX,
       BEGIN OF TY_MP_GRP,
         TYPE     TYPE ZMAP_TYPE-TYPE,
         OPT      TYPE ZMAP_TYPE-OPT,
         ALL      TYPE C LENGTH 1,
         N_ACT    TYPE I,
         N_DEL    TYPE I,
         ROWCOLOR TYPE C LENGTH 4,
       END OF TY_MP_GRP,
       BEGIN OF TY_MP_ROW.
        INCLUDE STRUCTURE ZMAP_TYPE.
TYPES:   STATUS   TYPE C LENGTH 5,
         ROWCOLOR TYPE C LENGTH 4,
       END OF TY_MP_ROW.

CLASS LCL_MP_HANDLER DEFINITION DEFERRED.

DATA: GO_MP_DOCK TYPE REF TO CL_GUI_DOCKING_CONTAINER,
      GO_MP_SPL1 TYPE REF TO CL_GUI_SPLITTER_CONTAINER,
      GO_MP_SPL2 TYPE REF TO CL_GUI_SPLITTER_CONTAINER,
      GO_MP_CTX  TYPE REF TO CL_GUI_ALV_GRID,
      GO_MP_GRID TYPE REF TO CL_GUI_ALV_GRID,
      GO_MP_GRP  TYPE REF TO CL_GUI_ALV_GRID,
      GO_MP_HND  TYPE REF TO LCL_MP_HANDLER,
      GT_MP_ALL  TYPE STANDARD TABLE OF ZMAP_TYPE,
      GT_MP_CTX  TYPE STANDARD TABLE OF TY_MP_CTX,
      GT_MP_GRP  TYPE STANDARD TABLE OF TY_MP_GRP,
      GT_MP_ROWS TYPE STANDARD TABLE OF TY_MP_ROW,
      GS_MP_CTX  TYPE TY_MP_CTX,
      GS_MP_GRP  TYPE TY_MP_GRP.

CLASS LCL_EVENT_RECEIVER DEFINITION DEFERRED.  "for event handling

DATA: OK_CODE             LIKE SY-UCOMM,
      SAVE_OK             LIKE SY-UCOMM,
      DIALOG_BOX          TYPE REF TO CL_GUI_DIALOGBOX_CONTAINER,
      GRID1               TYPE REF TO CL_GUI_ALV_GRID,
      G_CUSTOM_CONTAINER  TYPE REF TO CL_GUI_CUSTOM_CONTAINER,
      GS_LAYOUT           TYPE LVC_S_LAYO,
      G_MAX               TYPE I VALUE 10,
      GT_FIELDCAT         TYPE LVC_T_FCAT,
      G_EVENT_RECEIVER    TYPE REF TO LCL_EVENT_RECEIVER,
      GS_VARIANT          TYPE DISVARIANT,
      LT_ROW_NO           TYPE LVC_T_ROID WITH HEADER LINE,
      WA_S_F4             TYPE LVC_S_F4 OCCURS 0,
      IT_S_F4             TYPE LVC_S_F4,
      IT_T_F4             TYPE LVC_T_F4.

DATA: GT_STABLE TYPE LVC_S_STBL.

DATA: BEGIN OF ITAB OCCURS 0.
        INCLUDE STRUCTURE ZMAP_TYPE.
DATA: ATWTB LIKE CAWNT-ATWTB.
DATA: CREATED1 TYPE C LENGTH 50.
DATA: CREATED2 TYPE C LENGTH 50.
DATA: BOX(1).
DATA: REMARK(100).
DATA: LINE_COLOR TYPE C LENGTH 4.
DATA: END OF ITAB.

DATA: IT_CHAR     TYPE STANDARD TABLE OF ZMAP_TYPE.
DATA: ITAB_TEMP   LIKE ITAB OCCURS 0 WITH HEADER LINE.

DATA: V_MSG       TYPE STRING,
      V_ANS(5)    TYPE C,
      V_ERR       TYPE C LENGTH 4 VALUE 'C600',
      V_OK        TYPE C LENGTH 4.

SELECTION-SCREEN BEGIN OF BLOCK BLK0 WITH FRAME TITLE TEXT-001.
PARAMETERS : R_CRT RADIOBUTTON GROUP R_UP USER-COMMAND AC DEFAULT 'X',
             R_EDT RADIOBUTTON GROUP R_UP,
             R_DSP RADIOBUTTON GROUP R_UP.
SELECTION-SCREEN END OF BLOCK BLK0.

SELECTION-SCREEN BEGIN OF BLOCK BLK1 WITH FRAME TITLE TEXT-002.
SELECT-OPTIONS: P_TCODE FOR ZMAP_TYPE-TCODE MODIF ID PRM.
SELECT-OPTIONS: P_PROG  FOR ZMAP_TYPE-PROG  MODIF ID PRM.
SELECT-OPTIONS: P_TYPE  FOR ZMAP_TYPE-TYPE  MODIF ID PRM.
SELECT-OPTIONS: P_OPT   FOR ZMAP_TYPE-OPT   MODIF ID PRM.
SELECT-OPTIONS: P_VALUE FOR ZMAP_TYPE-VALUE MODIF ID PRM.
SELECTION-SCREEN END OF BLOCK BLK1.

SELECTION-SCREEN BEGIN OF BLOCK BLK2 WITH FRAME TITLE TEXT-003.
PARAMETER: R_TCODE RADIOBUTTON GROUP RB DEFAULT 'X' MODIF ID PRM.
PARAMETER: R_TYPE RADIOBUTTON GROUP RB MODIF ID PRM.
PARAMETER: R_VALUE RADIOBUTTON GROUP RB MODIF ID PRM.
SELECTION-SCREEN END OF BLOCK BLK2.

SELECTION-SCREEN BEGIN OF BLOCK BLK3 WITH FRAME TITLE TEXT-004.
PARAMETER: R_DEL AS CHECKBOX DEFAULT 'X' MODIF ID DEL.
SELECTION-SCREEN END OF BLOCK BLK3.

SELECTION-SCREEN BEGIN OF SCREEN 9000 TITLE MP_TITLE.
SELECTION-SCREEN FUNCTION KEY 1.
SELECTION-SCREEN FUNCTION KEY 2.
SELECTION-SCREEN COMMENT /1(79) MP_HINT.
SELECTION-SCREEN END OF SCREEN 9000.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_TCODE-LOW.
  PERFORM F_HELP USING 'T-Code Help List' 'P_TCODE' 'TCODE'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_PROG-LOW.
  PERFORM F_HELP USING 'Program Help List' 'P_PROG' 'PROG'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_TYPE-LOW.
  PERFORM F_HELP USING 'Type Help List' 'P_TYPE' 'TYPE'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_OPT-LOW.
  PERFORM F_HELP USING 'Option Help List' 'P_OPT' 'OPT'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_VALUE-LOW.
  PERFORM F_HELP USING 'Value Help List' 'P_VALUE' 'VALUE'.

*----------------------------------------------------------------------*
*       CLASS LCL_EVENT_RECEIVER DEFINITION
*----------------------------------------------------------------------*
*
*----------------------------------------------------------------------*
CLASS LCL_EVENT_RECEIVER DEFINITION.
  PUBLIC SECTION.
    METHODS: CATCH_F4
             FOR EVENT ONF4 OF CL_GUI_ALV_GRID
             IMPORTING
                E_FIELDNAME
                E_FIELDVALUE
                ES_ROW_NO.

ENDCLASS.                    "LCL_EVENT_RECEIVER DEFINITION

*----------------------------------------------------------------------*
*       CLASS LCL_EVENT_RECEIVER IMPLEMENTATION
*----------------------------------------------------------------------*
*
*----------------------------------------------------------------------*
CLASS LCL_EVENT_RECEIVER IMPLEMENTATION.
  METHOD CATCH_F4.

*    CALL METHOD GRID1->CHECK_CHANGED_DATA.

    IF E_FIELDNAME EQ 'TCODE'.
      PERFORM F_HELP_TCODE USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ELSEIF E_FIELDNAME EQ 'PROG'.
      PERFORM F_HELP_PROG USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ELSEIF E_FIELDNAME EQ 'TYPE'.
      PERFORM F_HELP_TYPE USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ELSEIF E_FIELDNAME EQ 'OPT'.
      PERFORM F_HELP_OPT USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ELSEIF E_FIELDNAME EQ 'VALUE'.
      PERFORM F_HELP_VALUE USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ENDIF.

    CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.
  ENDMETHOD.                    "CATCH_F4
ENDCLASS.                    "LCL_EVENT_RECEIVER IMPLEMENTATION

CLASS LCL_MP_HANDLER DEFINITION.
  PUBLIC SECTION.
    METHODS:
      ON_CTX_HOT FOR EVENT HOTSPOT_CLICK OF CL_GUI_ALV_GRID
        IMPORTING E_ROW_ID,
      ON_CTX_DBL FOR EVENT DOUBLE_CLICK OF CL_GUI_ALV_GRID
        IMPORTING E_ROW,
      ON_GRP_HOT FOR EVENT HOTSPOT_CLICK OF CL_GUI_ALV_GRID
        IMPORTING E_ROW_ID,
      ON_GRP_DBL FOR EVENT DOUBLE_CLICK OF CL_GUI_ALV_GRID
        IMPORTING E_ROW.
ENDCLASS.                    "LCL_MP_HANDLER DEFINITION

CLASS LCL_MP_HANDLER IMPLEMENTATION.
  METHOD ON_CTX_HOT.
    PERFORM MP_PICK_CTX USING E_ROW_ID-INDEX.
  ENDMETHOD.                    "ON_CTX_HOT
  METHOD ON_CTX_DBL.
    PERFORM MP_PICK_CTX USING E_ROW-INDEX.
  ENDMETHOD.                    "ON_CTX_DBL
  METHOD ON_GRP_HOT.
    PERFORM MP_PICK_GRP USING E_ROW_ID-INDEX.
  ENDMETHOD.                    "ON_GRP_HOT
  METHOD ON_GRP_DBL.
    PERFORM MP_PICK_GRP USING E_ROW-INDEX.
  ENDMETHOD.                    "ON_GRP_DBL
ENDCLASS.                    "LCL_MP_HANDLER IMPLEMENTATION

AT SELECTION-SCREEN.
  CASE SY-DYNNR.
    WHEN '1000'.
      IF SSCRFIELDS-UCOMM = 'NV_OPEN' OR SY-UCOMM = 'NV_OPEN'.
        CLEAR SSCRFIELDS-UCOMM.
        PERFORM MP_OPEN.
        CLEAR SSCRFIELDS-UCOMM.
      ENDIF.
    WHEN '9000'.
      CASE SSCRFIELDS-UCOMM.
        WHEN 'FC01'.
          PERFORM MP_LOAD.
          PERFORM MP_REFRESH.
        WHEN 'FC02'.
          CLEAR SSCRFIELDS-UCOMM.
          SET SCREEN 0.
          LEAVE SCREEN.
      ENDCASE.
      CLEAR SSCRFIELDS-UCOMM.
  ENDCASE.

AT SELECTION-SCREEN OUTPUT.
  IF SY-DYNNR = '9000'.
    PERFORM MP_PBO.
    RETURN.
  ENDIF.
  IF SY-DYNNR = '1000'.
    PERFORM MP_PBO_1000.
  ENDIF.

  IF R_CRT <> 'X'.
    LOOP AT SCREEN.
      IF SCREEN-GROUP1 = 'PRM'.
        SCREEN-INPUT = 1.
        SCREEN-ACTIVE = 1.
        MODIFY SCREEN.
      ENDIF..
    ENDLOOP.
  ELSE.
    LOOP AT SCREEN.
      IF SCREEN-GROUP1 = 'PRM'.
        SCREEN-INPUT = 0.
        SCREEN-ACTIVE = 0.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.

  IF R_DSP EQ 'X'.
    LOOP AT SCREEN.
      IF SCREEN-GROUP1 = 'DEL'.
        SCREEN-INPUT = 1.
        SCREEN-ACTIVE = 1.
        MODIFY SCREEN.
      ENDIF..
    ENDLOOP.
  ELSE.
    LOOP AT SCREEN.
      IF SCREEN-GROUP1 = 'DEL'.
        SCREEN-INPUT = 0.
        SCREEN-ACTIVE = 0.
        MODIFY SCREEN.
      ENDIF.
    ENDLOOP.
  ENDIF.

START-OF-SELECTION.
  IF R_CRT = 'X'.
    DO 100 TIMES.
      APPEND ITAB.
    ENDDO.
  ELSE.
    PERFORM GET_DATA.
    IF ITAB[] IS NOT INITIAL.
    ELSE.
      MESSAGE 'Data not found...!' TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.
  ENDIF.

  CALL SCREEN 100.

END-OF-SELECTION.

*----------------------------------------------------------------------*
*  MODULE awal OUTPUT
*----------------------------------------------------------------------*
*
*----------------------------------------------------------------------*
MODULE AWAL OUTPUT.
  IF SY-UCOMM = ''.
    PERFORM DISPLAY_ALV.
  ENDIF.
ENDMODULE.                    "awal OUTPUT

*&---------------------------------------------------------------------*
*&      Form  GET_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_DATA.
  CLEAR ITAB. REFRESH: ITAB.

  SELECT *
  INTO CORRESPONDING FIELDS OF TABLE ITAB
  FROM ZMAP_TYPE
 WHERE TCODE IN P_TCODE
   AND PROG  IN P_PROG
   AND TYPE  IN P_TYPE
   AND OPT   IN P_OPT
   AND VALUE IN P_VALUE.

  IF R_EDT EQ 'X'.
    DELETE ITAB WHERE DELETION EQ 'X'.
  ELSEIF R_DSP EQ 'X'.
    IF R_DEL EQ ''.
      DELETE ITAB WHERE DELETION EQ 'X'.
    ENDIF.
  ENDIF.

  LOOP AT ITAB.
    IF ITAB-USNAM IS NOT INITIAL AND ITAB-TERM1 IS NOT INITIAL.
      CONCATENATE ITAB-USNAM '-' ITAB-TERM1 INTO ITAB-CREATED1.
    ELSE.
      IF ITAB-USNAM IS NOT INITIAL.
        ITAB-CREATED1 = ITAB-USNAM.
      ELSEIF ITAB-TERM1 IS NOT INITIAL.
        ITAB-CREATED1 = ITAB-TERM1.
      ENDIF.
    ENDIF.

    IF ITAB-AENAM IS NOT INITIAL AND ITAB-TERM2 IS NOT INITIAL.
      CONCATENATE ITAB-AENAM '-' ITAB-TERM2 INTO ITAB-CREATED2.
    ELSE.
      IF ITAB-AENAM IS NOT INITIAL.
        ITAB-CREATED2 = ITAB-AENAM.
      ELSEIF ITAB-TERM1 IS NOT INITIAL.
        ITAB-CREATED2 = ITAB-TERM2.
      ENDIF.
    ENDIF.

    IF ITAB-DELETION EQ 'X'.
      ITAB-LINE_COLOR = V_ERR.
    ENDIF.

    MODIFY ITAB.
  ENDLOOP.

  IF R_TCODE EQ 'X'.
    SORT ITAB BY TCODE PROG TYPE OPT VALUE TEXT1 TEXT2 TEXT3 TEXT4 TEXT5 ASCENDING.
  ELSEIF R_TYPE EQ 'X'.
    SORT ITAB BY TYPE TCODE PROG OPT VALUE TEXT1 TEXT2 TEXT3 TEXT4 TEXT5 ASCENDING.
  ELSEIF R_VALUE EQ 'X'.
    SORT ITAB BY VALUE TEXT1 TEXT2 TEXT3 TEXT4 TEXT5 TYPE TCODE PROG OPT ASCENDING.
  ENDIF.

  ITAB_TEMP[] = ITAB[].

ENDFORM.                    "GET_DATA

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE USER_COMMAND_0100 INPUT.

  CASE SY-UCOMM.
    WHEN 'EXIT'.
      SET SCREEN 0.

    WHEN 'CREATE'.
      PERFORM F_CREATE_DATA.
      CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.

    WHEN 'CLEAR'.
      PERFORM F_CLEAR_DATA.
      CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.

    WHEN 'CHANGE'.
      PERFORM F_CHANGE_DATA.
      CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.

    WHEN 'RELOAD'.
      PERFORM GET_DATA.
      CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.

    WHEN 'DELETE'.
      PERFORM F_DELETE_DATA.
      CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.

    WHEN 'UNDELETE'.
      PERFORM F_UNDELETE_DATA.
      CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.
  ENDCASE.

ENDMODULE.                 " USER_COMMAND_0100  INPUT

*&---------------------------------------------------------------------*
*&      Form  F_CREATE_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM F_CREATE_DATA.
  CALL METHOD GRID1->CHECK_CHANGED_DATA.

  LOOP AT ITAB.
    CLEAR: V_MSG, ITAB-REMARK, ITAB-DELETION.
    ITAB-LINE_COLOR = V_OK.

    "Check empty fill
    IF ITAB-TCODE IS INITIAL AND ITAB-PROG IS INITIAL AND ITAB-TYPE IS INITIAL AND ITAB-OPT IS INITIAL AND ITAB-VALUE IS INITIAL.
      CONTINUE.
    ENDIF.

    "Check empty fill
    IF ITAB-TCODE IS INITIAL AND ITAB-PROG IS INITIAL.
      ITAB-REMARK = 'Please fill t-code or program...!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

*    "Check empty fill
*    IF ITAB-PROG IS INITIAL.
*      ITAB-REMARK = 'Please fill program...!'.
*      ITAB-LINE_COLOR = V_ERR.
*      MODIFY ITAB.
*      CONTINUE.
*    ENDIF.

    IF ITAB-TCODE IS NOT INITIAL.
      SELECT SINGLE TCODE INTO ITAB-TCODE FROM TSTC WHERE TCODE EQ ITAB-TCODE.
      IF SY-SUBRC NE 0.
        CONCATENATE 'T-Code: ' ITAB-TCODE 'is not available...!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ENDIF.
    ENDIF.

    IF ITAB-PROG IS NOT INITIAL.
      SELECT SINGLE OBJ_NAME INTO ITAB-PROG FROM TADIR WHERE OBJ_NAME EQ ITAB-PROG.
      IF SY-SUBRC NE 0.
        CONCATENATE 'Program: ' ITAB-PROG 'is not available...!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ENDIF.
    ENDIF.

    "Check empty fill type
    IF ITAB-TYPE IS INITIAL.
      ITAB-REMARK = 'Please fill the type...!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    "Check empty fill value
    IF ITAB-VALUE IS INITIAL.
      ITAB-REMARK = 'Please fill the value...!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    "Check type is exist
    SELECT SINGLE TCODE DELETION INTO (ITAB-TCODE, ITAB-DELETION)
      FROM ZMAP_TYPE
     WHERE TCODE = ITAB-TCODE
       AND PROG  = ITAB-PROG
       AND TYPE  = ITAB-TYPE
       AND OPT   = ITAB-OPT
       AND VALUE = ITAB-VALUE.
    IF SY-SUBRC EQ 0.
      IF ITAB-DELETION EQ 'X'.
        CONCATENATE ITAB-TCODE ': Value' ITAB-VALUE 'is mark for deletion...!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ELSE.
        CONCATENATE ITAB-TCODE ': Value' ITAB-VALUE 'is exist...!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ENDIF.
    ENDIF.

    ITAB-CPUDT = SY-DATUM.
    ITAB-CPUTM = SY-UZEIT.
    ITAB-USNAM = SY-UNAME.

    CALL FUNCTION 'TERMINAL_ID_GET'
      EXPORTING
        USERNAME = SY-UNAME
      IMPORTING
        TERMINAL = ITAB-TERM1
      EXCEPTIONS
        OTHERS   = 1.

    INSERT ZMAP_TYPE FROM ITAB.

    CONCATENATE ITAB-TCODE ': Value' ITAB-VALUE 'Successfully added...!' INTO V_MSG SEPARATED BY SPACE.

    ITAB-REMARK = V_MSG.
    MODIFY ITAB.

  ENDLOOP.

ENDFORM.                    "F_CREATE_DATA

*&---------------------------------------------------------------------*
*&      Form  F_CHANGE_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM F_CHANGE_DATA.
  CALL METHOD GRID1->CHECK_CHANGED_DATA.

  LOOP AT ITAB.
    CLEAR: V_MSG, ITAB-REMARK.
    ITAB-LINE_COLOR = V_OK.

    "Check empty fill value
    IF ITAB-VALUE IS INITIAL.
      ITAB-REMARK = 'Please fill the value...!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    READ TABLE ITAB_TEMP WITH KEY TCODE = ITAB-TCODE PROG = ITAB-PROG TYPE = ITAB-TYPE OPT = ITAB-OPT VALUE = ITAB-VALUE.

    IF ITAB_TEMP-VALUE <> ITAB-VALUE
    OR ITAB_TEMP-TEXT1 <> ITAB-TEXT1
    OR ITAB_TEMP-TEXT2 <> ITAB-TEXT2
    OR ITAB_TEMP-TEXT3 <> ITAB-TEXT3
    OR ITAB_TEMP-TEXT4 <> ITAB-TEXT4
    OR ITAB_TEMP-TEXT5 <> ITAB-TEXT5.
    ELSE.
      CONCATENATE 'No update on t-code' ITAB-TCODE 'and type' ITAB-TYPE
      INTO V_MSG SEPARATED BY SPACE.
      ITAB-REMARK = V_MSG.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    ITAB-AEDAT = SY-DATUM.
    ITAB-PSOTM = SY-UZEIT.
    ITAB-AENAM = SY-UNAME.

    CALL FUNCTION 'TERMINAL_ID_GET'
      EXPORTING
        USERNAME = SY-UNAME
      IMPORTING
        TERMINAL = ITAB-TERM2
      EXCEPTIONS
        OTHERS   = 1.

    UPDATE ZMAP_TYPE
    SET
    TEXT1 = ITAB-TEXT1
    TEXT2 = ITAB-TEXT2
    TEXT3 = ITAB-TEXT3
    TEXT4 = ITAB-TEXT4
    TEXT5 = ITAB-TEXT5
    AEDAT = ITAB-AEDAT
    PSOTM = ITAB-PSOTM
    AENAM = ITAB-AENAM
    TERM2 = ITAB-TERM2
    WHERE TCODE = ITAB-TCODE AND PROG = ITAB-PROG AND TYPE = ITAB-TYPE AND OPT = ITAB-OPT AND VALUE = ITAB-VALUE.

    IF ITAB_TEMP-VALUE <> ITAB-VALUE.
      CONCATENATE V_MSG 'Value' ITAB-VALUE INTO V_MSG SEPARATED BY SPACE.
    ENDIF.
    IF ITAB_TEMP-TEXT1 <> ITAB-TEXT1.
      CONCATENATE V_MSG 'TEXT1' INTO V_MSG SEPARATED BY SPACE.
    ENDIF.
    IF ITAB_TEMP-TEXT2 <> ITAB-TEXT2.
      CONCATENATE V_MSG 'TEXT2' INTO V_MSG SEPARATED BY SPACE.
    ENDIF.
    IF ITAB_TEMP-TEXT3 <> ITAB-TEXT3.
      CONCATENATE V_MSG 'TEXT3' INTO V_MSG SEPARATED BY SPACE.
    ENDIF.
    IF ITAB_TEMP-TEXT4 <> ITAB-TEXT4.
      CONCATENATE V_MSG 'TEXT4' INTO V_MSG SEPARATED BY SPACE.
    ENDIF.
    IF ITAB_TEMP-TEXT5 <> ITAB-TEXT5.
      CONCATENATE V_MSG 'TEXT5' INTO V_MSG SEPARATED BY SPACE.
    ENDIF.

    CONCATENATE V_MSG 'Successfully updated on t-code' ITAB-TCODE 'and type' ITAB-TYPE '...!' INTO V_MSG SEPARATED BY SPACE.

    ITAB-REMARK = V_MSG.
    MODIFY ITAB.

  ENDLOOP.

  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE ITAB_TEMP
    FROM ZMAP_TYPE
   WHERE TCODE IN P_TCODE
     AND PROG  IN P_PROG
     AND TYPE  IN P_TYPE
     AND OPT   IN P_OPT.

ENDFORM.                    "F_CHANGE_DATA

*&---------------------------------------------------------------------*
*&      Form  F_DELETE_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM F_DELETE_DATA.
  CALL METHOD GRID1->CHECK_CHANGED_DATA.

  PERFORM SELECT_LINES.

  READ TABLE ITAB WITH KEY BOX = 'X'.
  IF SY-SUBRC NE 0.
    EXIT.
  ENDIF.

  CLEAR: V_ANS.
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      TITLEBAR              = 'Confirmation'
      TEXT_QUESTION         = 'Are you sure want to delete data?'
      TEXT_BUTTON_1         = 'Yes'
      TEXT_BUTTON_2         = 'No'
      DEFAULT_BUTTON        = '2'
      DISPLAY_CANCEL_BUTTON = ''
    IMPORTING
      ANSWER                = V_ANS.

  IF V_ANS NE 1.
    EXIT.
  ENDIF.

  LOOP AT ITAB WHERE BOX = 'X'.
    CLEAR: V_MSG, ITAB-REMARK.

    ITAB-AEDAT = SY-DATUM.
    ITAB-PSOTM = SY-UZEIT.
    ITAB-AENAM = SY-UNAME.
    ITAB-DELETION = 'X'.

    CALL FUNCTION 'TERMINAL_ID_GET'
      EXPORTING
        USERNAME = SY-UNAME
      IMPORTING
        TERMINAL = ITAB-TERM2
      EXCEPTIONS
        OTHERS   = 1.

    UPDATE ZMAP_TYPE
    SET
    AEDAT = ITAB-AEDAT
    PSOTM = ITAB-PSOTM
    AENAM = ITAB-AENAM
    TERM2 = ITAB-TERM2
    DELETION = ITAB-DELETION
    WHERE TCODE = ITAB-TCODE AND PROG = ITAB-PROG AND TYPE = ITAB-TYPE AND OPT = ITAB-OPT AND VALUE = ITAB-VALUE.

    CONCATENATE 'T-code' ITAB-TCODE 'and type' ITAB-TYPE ':' ITAB-VALUE 'successfully deleted...!' INTO V_MSG SEPARATED BY SPACE.

    ITAB-REMARK = V_MSG.
    MODIFY ITAB.
  ENDLOOP.

  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE ITAB_TEMP
    FROM ZMAP_TYPE
   WHERE TCODE IN P_TCODE
     AND PROG  IN P_PROG
     AND TYPE  IN P_TYPE
     AND OPT   IN P_OPT.

ENDFORM.                    "F_DELETE_DATA


*&---------------------------------------------------------------------*
*&      Form  F_UNDELETE_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM F_UNDELETE_DATA.
  CALL METHOD GRID1->CHECK_CHANGED_DATA.

  PERFORM SELECT_LINES.

  READ TABLE ITAB WITH KEY BOX = 'X'.
  IF SY-SUBRC NE 0.
    EXIT.
  ENDIF.

  READ TABLE ITAB WITH KEY BOX = 'X' DELETION = 'X'.
  IF SY-SUBRC NE 0.
    EXIT.
  ENDIF.

  CLEAR: V_ANS.
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      TITLEBAR              = 'Confirmation'
      TEXT_QUESTION         = 'Are you sure want to undeletion flag?'
      TEXT_BUTTON_1         = 'Yes'
      TEXT_BUTTON_2         = 'No'
      DEFAULT_BUTTON        = '2'
      DISPLAY_CANCEL_BUTTON = ''
    IMPORTING
      ANSWER                = V_ANS.

  IF V_ANS NE 1.
    EXIT.
  ENDIF.

  LOOP AT ITAB WHERE BOX = 'X' AND DELETION EQ 'X'.
    CLEAR: V_MSG, ITAB-REMARK.

    ITAB-AEDAT = SY-DATUM.
    ITAB-PSOTM = SY-UZEIT.
    ITAB-AENAM = SY-UNAME.
    ITAB-DELETION = ''.

    CALL FUNCTION 'TERMINAL_ID_GET'
      EXPORTING
        USERNAME = SY-UNAME
      IMPORTING
        TERMINAL = ITAB-TERM2
      EXCEPTIONS
        OTHERS   = 1.

    UPDATE ZMAP_TYPE
    SET
    AEDAT = ITAB-AEDAT
    PSOTM = ITAB-PSOTM
    AENAM = ITAB-AENAM
    TERM2 = ITAB-TERM2
    DELETION = ITAB-DELETION
    WHERE TCODE = ITAB-TCODE AND PROG = ITAB-PROG AND TYPE = ITAB-TYPE AND OPT = ITAB-OPT AND VALUE = ITAB-VALUE.

    CONCATENATE 'T-code' ITAB-TCODE 'and type' ITAB-TYPE ':' ITAB-VALUE 'successfully undeletion flag...!' INTO V_MSG SEPARATED BY SPACE.

    ITAB-REMARK = V_MSG.
    MODIFY ITAB.
  ENDLOOP.

  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE ITAB_TEMP
    FROM ZMAP_TYPE
   WHERE TCODE IN P_TCODE
     AND PROG  IN P_PROG
     AND TYPE  IN P_TYPE
     AND OPT   IN P_OPT.

  PERFORM GET_DATA.
ENDFORM.                    "F_DELETE_DATA

*&---------------------------------------------------------------------*
*&      Form  F_CLEAR_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM F_CLEAR_DATA.
  DELETE ITAB WHERE TCODE IS NOT INITIAL.
ENDFORM.                    "F_CLEAR_DATA

*&---------------------------------------------------------------------*
*&      Form  DISPLAY_ALV_SB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM DISPLAY_ALV.
  DATA: LT_EXCLUDE TYPE UI_FUNCTIONS.

  PERFORM PREPARE_LAYOUT CHANGING GS_LAYOUT .
  PERFORM PREPARE_FIELD_CATALOG CHANGING GT_FIELDCAT .
  IF R_CRT <> 'X'.
    PERFORM EXCLUDE_TB_FUNCTIONS CHANGING LT_EXCLUDE .
  ENDIF.

  CREATE OBJECT GRID1
    EXPORTING
      I_PARENT = DIALOG_BOX.

  PERFORM GET_F4.

  CREATE OBJECT G_EVENT_RECEIVER.
  SET HANDLER G_EVENT_RECEIVER->CATCH_F4 FOR GRID1.

  CALL METHOD GRID1->REGISTER_F4_FOR_FIELDS
    EXPORTING
      IT_F4 = IT_T_F4.

  CALL METHOD GRID1->REGISTER_EDIT_EVENT
    EXPORTING
      I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_ENTER.

  CALL METHOD GRID1->REGISTER_EDIT_EVENT
    EXPORTING
      I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_MODIFIED.

  CALL METHOD GRID1->SET_TABLE_FOR_FIRST_DISPLAY
    EXPORTING
      IS_LAYOUT            = GS_LAYOUT
      IT_TOOLBAR_EXCLUDING = LT_EXCLUDE
      IS_VARIANT           = GS_VARIANT
      I_SAVE               = 'A'
    CHANGING
      IT_OUTTAB            = ITAB[]
      IT_FIELDCATALOG      = GT_FIELDCAT.
ENDFORM.                    "DISPLAY_ALV_SB

*&---------------------------------------------------------------------*
*&      Form  SELECT_LINES
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM SELECT_LINES.
  ITAB-BOX = ''.
  MODIFY ITAB TRANSPORTING BOX WHERE BOX NE ''.

  CALL METHOD GRID1->CHECK_CHANGED_DATA.

  CALL METHOD GRID1->GET_SELECTED_ROWS
    IMPORTING
      ET_ROW_NO = LT_ROW_NO[].

  LOOP AT LT_ROW_NO.
    READ TABLE ITAB INDEX LT_ROW_NO-ROW_ID.
    IF SY-SUBRC = 0.
      ITAB-BOX = 'X'.
      MODIFY ITAB INDEX LT_ROW_NO-ROW_ID.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "set_lineselection


*&---------------------------------------------------------------------*
*&      Form  prepare_layout
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GS_LAYOUT  text
*----------------------------------------------------------------------*
FORM PREPARE_LAYOUT  CHANGING P_GS_LAYOUT TYPE LVC_S_LAYO.
  P_GS_LAYOUT-SMALLTITLE  = 'X' .
  P_GS_LAYOUT-BOX_FNAME   = 'BOX'.
  P_GS_LAYOUT-EDIT        = ''.
  P_GS_LAYOUT-SEL_MODE    = 'A'.
  P_GS_LAYOUT-INFO_FNAME  = 'LINE_COLOR'.
  GS_VARIANT-REPORT       = SY-REPID.
ENDFORM.                    " prepare_layout


*&---------------------------------------------------------------------*
*&      Module  STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE STATUS_0100 OUTPUT.
  IF R_CRT = 'X'.
    SET TITLEBAR 'MAIN101'.
    SET PF-STATUS 'MAIN101'.
  ELSEIF R_EDT = 'X'.
    SET TITLEBAR 'MAIN102'.
    SET PF-STATUS 'MAIN102'.
  ELSEIF R_DSP = 'X'.
    SET TITLEBAR 'MAIN103'.
    SET PF-STATUS 'MAIN103'.
  ENDIF.
ENDMODULE.                 " STATUS_0100  OUTPUT

*&---------------------------------------------------------------------*
*&      Form  PREPARE_FIELD_CATALOG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_FCAT     text
*----------------------------------------------------------------------*
FORM PREPARE_FIELD_CATALOG  CHANGING P_FCAT TYPE LVC_T_FCAT .
  DATA: V_POS LIKE SY-TABIX.
  DATA M_FIELDCAT TYPE LVC_S_FCAT .
  DATA: V_EDIT TYPE C VALUE 'X'.

  IF R_DSP = 'X'.
    V_EDIT = ''.
  ENDIF.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'TCODE'.
  M_FIELDCAT-OUTPUTLEN  = 20.
  M_FIELDCAT-REPTEXT    = 'Transaction Code'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-FIX_COLUMN = 'X'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  IF R_CRT = 'X'.
    M_FIELDCAT-EDIT = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'PROG'.
  M_FIELDCAT-OUTPUTLEN  = 40.
  M_FIELDCAT-REPTEXT    = 'Program Name / Source Code'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-FIX_COLUMN = 'X'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  IF R_CRT = 'X'.
    M_FIELDCAT-EDIT     = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'TYPE'.
  M_FIELDCAT-OUTPUTLEN  = 30.
  M_FIELDCAT-REPTEXT    = 'Type of Data'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-FIX_COLUMN = 'X'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  IF R_CRT = 'X'.
    M_FIELDCAT-EDIT     = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'OPT'.
  M_FIELDCAT-OUTPUTLEN  = 30.
  M_FIELDCAT-REPTEXT    = 'Option Parameter'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-FIX_COLUMN = 'X'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  IF R_CRT = 'X'.
    M_FIELDCAT-EDIT     = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'VALUE'.
  M_FIELDCAT-OUTPUTLEN  = 30.
  M_FIELDCAT-REPTEXT    = 'Value'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-FIX_COLUMN = 'X'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  IF R_CRT = 'X'.
    M_FIELDCAT-EDIT     = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'TEXT1'.
  M_FIELDCAT-OUTPUTLEN  = 20.
  M_FIELDCAT-REPTEXT    = 'Text 1'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  M_FIELDCAT-EDIT       = V_EDIT.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'TEXT2'.
  M_FIELDCAT-OUTPUTLEN  = 20.
  M_FIELDCAT-REPTEXT    = 'Text 2'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  M_FIELDCAT-EDIT       = V_EDIT.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'TEXT3'.
  M_FIELDCAT-OUTPUTLEN  = 30.
  M_FIELDCAT-REPTEXT    = 'Text 3'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  M_FIELDCAT-EDIT       = V_EDIT.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'TEXT4'.
  M_FIELDCAT-OUTPUTLEN  = 30.
  M_FIELDCAT-REPTEXT    = 'Text 4'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  M_FIELDCAT-EDIT       = V_EDIT.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'TEXT5'.
  M_FIELDCAT-OUTPUTLEN  = 45.
  M_FIELDCAT-REPTEXT    = 'Text 5'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  M_FIELDCAT-EDIT       = V_EDIT.
  APPEND M_FIELDCAT TO P_FCAT.

  IF R_DSP = 'X'.
    CLEAR M_FIELDCAT.
    M_FIELDCAT-COL_POS    = V_POS + 1.
    M_FIELDCAT-TABNAME    = 'ITAB'.
    M_FIELDCAT-FIELDNAME  = 'DELETION'.
    M_FIELDCAT-OUTPUTLEN  = 6.
*    M_FIELDCAT-COL_OPT    = 'X'.
    M_FIELDCAT-REPTEXT    = 'Del-Flag'.
    M_FIELDCAT-EDIT       = V_EDIT.
    M_FIELDCAT-JUST       = 'C'.
    APPEND M_FIELDCAT TO P_FCAT.

    CLEAR M_FIELDCAT.
    M_FIELDCAT-COL_POS    = V_POS + 1.
    M_FIELDCAT-TABNAME    = 'ITAB'.
    M_FIELDCAT-FIELDNAME  = 'CPUDT'.
    M_FIELDCAT-OUTPUTLEN  = 8.
    M_FIELDCAT-COL_OPT    = 'X'.
    M_FIELDCAT-REPTEXT    = 'Created On'.
    M_FIELDCAT-EDIT       = V_EDIT.
    APPEND M_FIELDCAT TO P_FCAT.

    CLEAR M_FIELDCAT.
    M_FIELDCAT-COL_POS    = V_POS + 1.
    M_FIELDCAT-TABNAME    = 'ITAB'.
    M_FIELDCAT-FIELDNAME  = 'CPUTM'.
    M_FIELDCAT-OUTPUTLEN  = 6.
    M_FIELDCAT-COL_OPT    = 'X'.
    M_FIELDCAT-REPTEXT    = 'Created At'.
    M_FIELDCAT-EDIT       = V_EDIT.
    APPEND M_FIELDCAT TO P_FCAT.

    CLEAR M_FIELDCAT.
    M_FIELDCAT-COL_POS    = V_POS + 1.
    M_FIELDCAT-TABNAME    = 'ITAB'.
    M_FIELDCAT-FIELDNAME  = 'CREATED1'.
    M_FIELDCAT-OUTPUTLEN  = 50.
    M_FIELDCAT-COL_OPT    = 'X'.
    M_FIELDCAT-REPTEXT    = 'Created By'.
    M_FIELDCAT-EDIT       = V_EDIT.
    APPEND M_FIELDCAT TO P_FCAT.

    CLEAR M_FIELDCAT.
    M_FIELDCAT-COL_POS    = V_POS + 1.
    M_FIELDCAT-TABNAME    = 'ITAB'.
    M_FIELDCAT-FIELDNAME  = 'AEDAT'.
    M_FIELDCAT-OUTPUTLEN  = 8.
    M_FIELDCAT-COL_OPT    = 'X'.
    M_FIELDCAT-REPTEXT    = 'Changed On'.
    M_FIELDCAT-EDIT       = V_EDIT.
    APPEND M_FIELDCAT TO P_FCAT.

    CLEAR M_FIELDCAT.
    M_FIELDCAT-COL_POS    = V_POS + 1.
    M_FIELDCAT-TABNAME    = 'ITAB'.
    M_FIELDCAT-FIELDNAME  = 'PSOTM'.
    M_FIELDCAT-OUTPUTLEN  = 6.
    M_FIELDCAT-COL_OPT    = 'X'.
    M_FIELDCAT-REPTEXT    = 'Changed At'.
    M_FIELDCAT-EDIT       = V_EDIT.
    APPEND M_FIELDCAT TO P_FCAT.

    CLEAR M_FIELDCAT.
    M_FIELDCAT-COL_POS    = V_POS + 1.
    M_FIELDCAT-TABNAME    = 'ITAB'.
    M_FIELDCAT-FIELDNAME  = 'CREATED2'.
    M_FIELDCAT-OUTPUTLEN  = 50.
    M_FIELDCAT-COL_OPT    = 'X'.
    M_FIELDCAT-REPTEXT    = 'Changed By'.
    M_FIELDCAT-EDIT       = V_EDIT.
    APPEND M_FIELDCAT TO P_FCAT.

    EXIT.
  ENDIF.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-FIELDNAME  = 'REMARK'.
  M_FIELDCAT-OUTPUTLEN  = 60.
  M_FIELDCAT-REPTEXT    = 'Remarks'.
  APPEND M_FIELDCAT TO P_FCAT.
ENDFORM.                    "PREPARE_FIELD_CATALOG

*&---------------------------------------------------------------------*
*&      Form  exclude_tb_functions
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PT_EXCLUDE text
*----------------------------------------------------------------------*
FORM EXCLUDE_TB_FUNCTIONS CHANGING PT_EXCLUDE TYPE UI_FUNCTIONS.
  DATA LS_EXCLUDE TYPE UI_FUNC.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_COPY_ROW.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_DELETE_ROW.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_APPEND_ROW.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_INSERT_ROW.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_MOVE_ROW.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_COPY.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_CUT.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_PASTE.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_PASTE_NEW_ROW.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
  LS_EXCLUDE = CL_GUI_ALV_GRID=>MC_FC_LOC_UNDO.
  APPEND LS_EXCLUDE TO PT_EXCLUDE.
ENDFORM.                               " EXCLUDE_TB_FUNCTIONS

*&---------------------------------------------------------------------*
*&      Form  GET_F4
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_F4.
  IT_S_F4-FIELDNAME  = 'TCODE'.
  IT_S_F4-REGISTER   = 'X'.
  IT_S_F4-GETBEFORE  = ''.
  IT_S_F4-CHNGEAFTER = ''.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_S_F4-FIELDNAME  = 'PROG'.
  IT_S_F4-REGISTER   = 'X'.
  IT_S_F4-GETBEFORE  = ''.
  IT_S_F4-CHNGEAFTER = ''.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_S_F4-FIELDNAME  = 'TYPE'.
  IT_S_F4-REGISTER   = 'X'.
  IT_S_F4-GETBEFORE  = ''.
  IT_S_F4-CHNGEAFTER = ''.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_S_F4-FIELDNAME  = 'OPT'.
  IT_S_F4-REGISTER   = 'X'.
  IT_S_F4-GETBEFORE  = ''.
  IT_S_F4-CHNGEAFTER = ''.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_S_F4-FIELDNAME  = 'VALUE'.
  IT_S_F4-REGISTER   = 'X'.
  IT_S_F4-GETBEFORE  = ''.
  IT_S_F4-CHNGEAFTER = ''.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_T_F4[] = WA_S_F4[].
ENDFORM.                    "GET_F4

*&---------------------------------------------------------------------*
*&      Form  F_HELP
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->TITLE      text
*      -->DYNPRO     text
*      -->RETFIELD   text
*----------------------------------------------------------------------*
FORM F_HELP USING TITLE DYNPRO RETFIELD.
  DATA: IT_MAPPING LIKE ZMAP_TYPE OCCURS 0.

  SELECT * INTO CORRESPONDING FIELDS OF TABLE IT_MAPPING FROM ZMAP_TYPE.

  SORT IT_MAPPING BY (RETFIELD).
  DELETE ADJACENT DUPLICATES FROM IT_MAPPING COMPARING (RETFIELD).

  IF IT_MAPPING[] IS NOT INITIAL.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD     = RETFIELD
        WINDOW_TITLE = TITLE
        VALUE_ORG    = 'S'
        DYNPPROG     = SY-REPID
        DYNPNR       = SY-DYNNR
        DYNPROFIELD  = DYNPRO
      TABLES
        VALUE_TAB    = IT_MAPPING.
  ELSE.
    MESSAGE 'No values found!' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.                    "F_HELP

*&---------------------------------------------------------------------*
*&      Form  F_HELP_TCODE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM F_HELP_TCODE USING ROW VALUE.
  DATA: IT_TSTCT  LIKE TSTCT OCCURS 0,
        IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE,
        V_PARAM   TYPE C LENGTH 50.

  IF VALUE IS NOT INITIAL.
    V_PARAM = VALUE && '%'.
  ELSE.
    V_PARAM = 'Z%%%'.
  ENDIF.

  SELECT * INTO CORRESPONDING FIELDS OF TABLE IT_TSTCT FROM TSTCT WHERE TCODE LIKE V_PARAM.

  SORT IT_TSTCT BY TCODE.
  DELETE ADJACENT DUPLICATES FROM IT_TSTCT COMPARING TCODE.

  IF IT_TSTCT[] IS NOT INITIAL.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD     = 'TCODE'
        WINDOW_TITLE = 'T-Code Help List'
        VALUE_ORG    = 'S'
      TABLES
        VALUE_TAB    = IT_TSTCT
        RETURN_TAB   = IT_RETURN[].

    IF SY-SUBRC = 0.
      READ TABLE IT_RETURN INDEX 1.
      IF SY-SUBRC EQ 0.
        READ TABLE ITAB INDEX ROW.
        IF SY-SUBRC EQ 0.
          ITAB-TCODE = IT_RETURN-FIELDVAL.
          MODIFY ITAB INDEX ROW.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
    MESSAGE 'No values found!' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.                    "F_HELP_TCODE

*&---------------------------------------------------------------------*
*&      Form  F_HELP_PROG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ROW        text
*      -->VALUE      text
*----------------------------------------------------------------------*
FORM F_HELP_PROG USING ROW VALUE.
  DATA: IT_TRDIRT  LIKE TRDIRT OCCURS 0,
        IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE,
        V_PARAM   TYPE C LENGTH 50.

  IF VALUE IS NOT INITIAL.
    V_PARAM = VALUE && '%'.
  ELSE.
    V_PARAM = 'Z%%%'.
  ENDIF.

  SELECT * INTO CORRESPONDING FIELDS OF TABLE IT_TRDIRT FROM TRDIRT WHERE NAME LIKE V_PARAM.

  SORT IT_TRDIRT BY NAME.
  DELETE ADJACENT DUPLICATES FROM IT_TRDIRT COMPARING NAME.

  IF IT_TRDIRT[] IS NOT INITIAL.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD     = 'NAME'
        WINDOW_TITLE = 'Program Help List'
        VALUE_ORG    = 'S'
      TABLES
        VALUE_TAB    = IT_TRDIRT
        RETURN_TAB   = IT_RETURN[].

    IF SY-SUBRC = 0.
      READ TABLE IT_RETURN INDEX 1.
      IF SY-SUBRC EQ 0.
        READ TABLE ITAB INDEX ROW.
        IF SY-SUBRC EQ 0.
          ITAB-PROG = IT_RETURN-FIELDVAL.
          MODIFY ITAB INDEX ROW.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
    MESSAGE 'No values found!' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.                    "F_HELP_PROG

*&---------------------------------------------------------------------*
*&      Form  F_HELP_TYPE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ROW        text
*      -->VALUE      text
*----------------------------------------------------------------------*
FORM F_HELP_TYPE USING ROW VALUE.
  DATA: IT_MAPPING LIKE ZMAP_TYPE OCCURS 0,
        IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE,
        V_PARAM   TYPE C LENGTH 50.

  IF VALUE IS NOT INITIAL.
    V_PARAM = VALUE && '%'.
  ELSE.
    V_PARAM = '%'.
  ENDIF.

  SELECT * INTO CORRESPONDING FIELDS OF TABLE IT_MAPPING FROM ZMAP_TYPE WHERE TYPE LIKE V_PARAM.

  SORT IT_MAPPING BY TYPE.
  DELETE ADJACENT DUPLICATES FROM IT_MAPPING COMPARING TYPE.

  IF IT_MAPPING[] IS NOT INITIAL.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD     = 'TYPE'
        WINDOW_TITLE = 'Type Help List'
        VALUE_ORG    = 'S'
      TABLES
        VALUE_TAB    = IT_MAPPING
        RETURN_TAB   = IT_RETURN[].

    IF SY-SUBRC = 0.
      READ TABLE IT_RETURN INDEX 1.
      IF SY-SUBRC EQ 0.
        READ TABLE ITAB INDEX ROW.
        IF SY-SUBRC EQ 0.
          ITAB-TYPE = IT_RETURN-FIELDVAL.
          MODIFY ITAB INDEX ROW.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
    MESSAGE 'No values found!' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.                    "F_HELP_TYPE


*&---------------------------------------------------------------------*
*&      Form  F_HELP_TYPE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ROW        text
*      -->VALUE      text
*----------------------------------------------------------------------*
FORM F_HELP_OPT USING ROW VALUE.
  DATA: IT_MAPPING LIKE ZMAP_TYPE OCCURS 0,
        IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE,
        V_PARAM   TYPE C LENGTH 50.

  IF VALUE IS NOT INITIAL.
    V_PARAM = VALUE && '%'.
  ELSE.
    V_PARAM = '%'.
  ENDIF.

  SELECT * INTO CORRESPONDING FIELDS OF TABLE IT_MAPPING FROM ZMAP_TYPE WHERE OPT LIKE V_PARAM.

  SORT IT_MAPPING BY OPT.
  DELETE ADJACENT DUPLICATES FROM IT_MAPPING COMPARING OPT.

  IF IT_MAPPING[] IS NOT INITIAL.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD     = 'OPT'
        WINDOW_TITLE = 'Type Help List'
        VALUE_ORG    = 'S'
      TABLES
        VALUE_TAB    = IT_MAPPING
        RETURN_TAB   = IT_RETURN[].

    IF SY-SUBRC = 0.
      READ TABLE IT_RETURN INDEX 1.
      IF SY-SUBRC EQ 0.
        READ TABLE ITAB INDEX ROW.
        IF SY-SUBRC EQ 0.
          ITAB-OPT = IT_RETURN-FIELDVAL.
          MODIFY ITAB INDEX ROW.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
    MESSAGE 'No values found!' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.                    "F_HELP_TYPE

*&---------------------------------------------------------------------*
*&      Form  F_HELP_VALUE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ROW        text
*      -->VALUE      text
*----------------------------------------------------------------------*
FORM F_HELP_VALUE USING ROW VALUE.
  DATA: IT_MAPPING LIKE ZMAP_TYPE OCCURS 0,
        IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE,
        V_PARAM   TYPE C LENGTH 50.

  IF VALUE IS NOT INITIAL.
    V_PARAM = VALUE && '%'.
  ELSE.
    V_PARAM = '%'.
  ENDIF.

  READ TABLE ITAB INDEX ROW.
  IF ITAB-TYPE IS NOT INITIAL.
    SELECT * INTO CORRESPONDING FIELDS OF TABLE IT_MAPPING FROM ZMAP_TYPE WHERE TYPE EQ ITAB-TYPE AND VALUE LIKE V_PARAM.
  ELSE.
    SELECT * INTO CORRESPONDING FIELDS OF TABLE IT_MAPPING FROM ZMAP_TYPE WHERE VALUE LIKE V_PARAM.
  ENDIF.

  SORT IT_MAPPING BY VALUE.
  DELETE ADJACENT DUPLICATES FROM IT_MAPPING COMPARING VALUE.

  IF IT_MAPPING[] IS NOT INITIAL.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        RETFIELD     = 'VALUE'
        WINDOW_TITLE = 'Type Help List'
        VALUE_ORG    = 'S'
      TABLES
        VALUE_TAB    = IT_MAPPING
        RETURN_TAB   = IT_RETURN[].

    IF SY-SUBRC = 0.
      READ TABLE IT_RETURN INDEX 1.
      IF SY-SUBRC EQ 0.
        READ TABLE ITAB INDEX ROW.
        IF SY-SUBRC EQ 0.
          ITAB-VALUE = IT_RETURN-FIELDVAL.
          MODIFY ITAB INDEX ROW.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
    MESSAGE 'No values found!' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.                    "F_HELP_VALUE

FORM MP_OPEN.
  MP_TITLE = 'Mapping ZMAP_TYPE per Program'.
  MP_HINT  = 'Mode tampilan. Klik T-code/Program di kiri, lalu Type di bawah.'.
  CLEAR: GS_MP_CTX, GS_MP_GRP.
  GS_MP_GRP-ALL = 'X'.
  PERFORM MP_LOAD.
  CALL SELECTION-SCREEN 9000.
  PERFORM MP_FREE.
ENDFORM.                    "MP_OPEN

FORM MP_PBO_1000.
  DATA LT_EXCLUDE TYPE STANDARD TABLE OF SY-UCOMM.

  APPEND 'FC01' TO LT_EXCLUDE.
  APPEND 'FC02' TO LT_EXCLUDE.
  APPEND 'FC03' TO LT_EXCLUDE.
  APPEND 'FC04' TO LT_EXCLUDE.
  APPEND 'FC05' TO LT_EXCLUDE.
  CALL FUNCTION 'RS_SET_SELSCREEN_STATUS'
    EXPORTING
      P_STATUS  = 'SEL1000'
      P_PROGRAM = SY-REPID
    TABLES
      P_EXCLUDE = LT_EXCLUDE.
ENDFORM.


FORM MP_PBO.
  DATA: LT_EXCL TYPE STANDARD TABLE OF SY-UCOMM,
        LS_BTN  TYPE SMP_DYNTXT.

  LS_BTN-ICON_ID   = ICON_REFRESH.
  LS_BTN-ICON_TEXT = 'Muat ulang'.
  LS_BTN-QUICKINFO = 'Baca ulang mapping dari database'.
  SSCRFIELDS-FUNCTXT_01 = LS_BTN.
  LS_BTN-ICON_ID   = ICON_LIST.
  LS_BTN-ICON_TEXT = 'Mode Klasik'.
  LS_BTN-QUICKINFO = 'Kembali ke layar pilihan awal'.
  SSCRFIELDS-FUNCTXT_02 = LS_BTN.

  APPEND 'ONLI' TO LT_EXCL.
  APPEND 'PRIN' TO LT_EXCL.
  APPEND 'SPOS' TO LT_EXCL.
  APPEND 'GET'  TO LT_EXCL.
  APPEND 'VDEL' TO LT_EXCL.
  APPEND 'VSHO' TO LT_EXCL.
  APPEND 'LVUV' TO LT_EXCL.
  CALL FUNCTION 'RS_SET_SELSCREEN_STATUS'
    EXPORTING
      P_STATUS  = '%_00'
      P_PROGRAM = 'RSSYSTDB'
    TABLES
      P_EXCLUDE = LT_EXCL.

  IF GO_MP_DOCK IS INITIAL.
    PERFORM MP_CREATE.
  ENDIF.
ENDFORM.                    "MP_PBO

* Kiri T-code/Program, kanan atas mapping, kanan bawah Type/Option
FORM MP_CREATE.
  DATA: LO_LEFT  TYPE REF TO CL_GUI_CONTAINER,
        LO_RIGHT TYPE REF TO CL_GUI_CONTAINER,
        LO_TOP   TYPE REF TO CL_GUI_CONTAINER,
        LO_BOT   TYPE REF TO CL_GUI_CONTAINER,
        LT_FCAT  TYPE LVC_T_FCAT,
        LT_EXCL  TYPE UI_FUNCTIONS,
        LS_LAYO  TYPE LVC_S_LAYO.

  CREATE OBJECT GO_MP_DOCK
    EXPORTING
      REPID = SY-REPID
      DYNNR = '9000'
      SIDE  = CL_GUI_DOCKING_CONTAINER=>DOCK_AT_BOTTOM
      RATIO = 92
    EXCEPTIONS
      OTHERS = 1.
  IF SY-SUBRC <> 0.
    CLEAR GO_MP_DOCK.
    MP_HINT = 'Panel ALV tidak tersedia di sesi SAP GUI ini.'.
    RETURN.
  ENDIF.

  CREATE OBJECT GO_MP_SPL1
    EXPORTING
      PARENT  = GO_MP_DOCK
      ROWS    = 1
      COLUMNS = 2.
  GO_MP_SPL1->SET_COLUMN_WIDTH( ID = 1 WIDTH = 34 ).
  LO_LEFT  = GO_MP_SPL1->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  LO_RIGHT = GO_MP_SPL1->GET_CONTAINER( ROW = 1 COLUMN = 2 ).
  CREATE OBJECT GO_MP_SPL2
    EXPORTING
      PARENT  = LO_RIGHT
      ROWS    = 2
      COLUMNS = 1.
  GO_MP_SPL2->SET_ROW_HEIGHT( ID = 1 HEIGHT = 60 ).
  LO_TOP = GO_MP_SPL2->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  LO_BOT = GO_MP_SPL2->GET_CONTAINER( ROW = 2 COLUMN = 1 ).

  CREATE OBJECT GO_MP_HND.
  PERFORM MP_TB_EXCL CHANGING LT_EXCL.
  LS_LAYO-GRID_TITLE = 'Mapping'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-SEL_MODE   = 'B'.
  LS_LAYO-NO_ROWMARK = 'X'.

  CREATE OBJECT GO_MP_CTX EXPORTING I_PARENT = LO_LEFT.
  PERFORM MP_FCAT USING 'C' CHANGING LT_FCAT.
  SET HANDLER GO_MP_HND->ON_CTX_HOT FOR GO_MP_CTX.
  SET HANDLER GO_MP_HND->ON_CTX_DBL FOR GO_MP_CTX.
  GO_MP_CTX->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_MP_CTX
              IT_FIELDCATALOG      = LT_FCAT ).

  CREATE OBJECT GO_MP_GRID EXPORTING I_PARENT = LO_TOP.
  PERFORM MP_FCAT USING 'R' CHANGING LT_FCAT.
  GO_MP_GRID->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_MP_ROWS
              IT_FIELDCATALOG      = LT_FCAT ).

  CREATE OBJECT GO_MP_GRP EXPORTING I_PARENT = LO_BOT.
  PERFORM MP_FCAT USING 'G' CHANGING LT_FCAT.
  SET HANDLER GO_MP_HND->ON_GRP_HOT FOR GO_MP_GRP.
  SET HANDLER GO_MP_HND->ON_GRP_DBL FOR GO_MP_GRP.
  GO_MP_GRP->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_MP_GRP
              IT_FIELDCATALOG      = LT_FCAT ).

  PERFORM MP_TITLES.
ENDFORM.                    "MP_CREATE

* C = T-code/Program, R = mapping, G = Type/Option
FORM MP_FCAT USING PV_PANEL TYPE C
             CHANGING CT_FCAT TYPE LVC_T_FCAT.
  DATA LS_FC TYPE LVC_S_FCAT.

  REFRESH CT_FCAT.
  DEFINE _MP_FC.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-SCRTEXT_M = &2.
    LS_FC-OUTPUTLEN = &3.
    APPEND LS_FC TO CT_FCAT.
  END-OF-DEFINITION.

  CASE PV_PANEL.
    WHEN 'C'.
      _MP_FC 'NAME'  'T-code / Program' 27.
      _MP_FC 'N_ACT' 'Aktif'             6.
      _MP_FC 'N_DEL' 'Hapus'             6.
      _MP_FC 'DESCR' 'Deskripsi'        35.
    WHEN 'R'.
      _MP_FC 'TYPE'   'Type'         16.
      _MP_FC 'OPT'    'Option'       16.
      _MP_FC 'VALUE'  'Value'        22.
      _MP_FC 'TEXT1'  'Text 1'       14.
      _MP_FC 'TEXT2'  'Text 2'       14.
      _MP_FC 'TEXT3'  'Text 3'       14.
      _MP_FC 'TEXT4'  'Text 4'       14.
      _MP_FC 'TEXT5'  'Text 5'       20.
      _MP_FC 'STATUS' 'Status'        7.
      _MP_FC 'CPUDT'  'Dibuat'       10.
      _MP_FC 'USNAM'  'Dibuat oleh'  12.
      _MP_FC 'AEDAT'  'Diubah'       10.
      _MP_FC 'AENAM'  'Diubah oleh'  12.
    WHEN 'G'.
      _MP_FC 'TYPE'  'Type'   30.
      _MP_FC 'OPT'   'Option' 30.
      _MP_FC 'N_ACT' 'Aktif'   7.
      _MP_FC 'N_DEL' 'Hapus'   7.
  ENDCASE.

  LOOP AT CT_FCAT INTO LS_FC.
    CASE LS_FC-FIELDNAME.
      WHEN 'NAME'.
        LS_FC-HOTSPOT = 'X'.
      WHEN 'N_ACT' OR 'N_DEL'.
        LS_FC-INTTYPE = 'I'.
        LS_FC-NO_ZERO = 'X'.
        LS_FC-JUST    = 'R'.
      WHEN 'TYPE' OR 'OPT'.
        IF PV_PANEL = 'G'.
          LS_FC-HOTSPOT = 'X'.
        ELSE.
          LS_FC-FIX_COLUMN = 'X'.
        ENDIF.
      WHEN 'VALUE'.
        LS_FC-FIX_COLUMN = 'X'.
      WHEN 'CPUDT' OR 'AEDAT'.
        LS_FC-REF_TABLE = 'ZMAP_TYPE'.
        LS_FC-REF_FIELD = LS_FC-FIELDNAME.
      WHEN OTHERS.
        CONTINUE.
    ENDCASE.
    MODIFY CT_FCAT FROM LS_FC.
  ENDLOOP.
ENDFORM.                    "MP_FCAT

FORM MP_TB_EXCL CHANGING PT_EXCL TYPE UI_FUNCTIONS.
  REFRESH PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_COPY_ROW      TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_DELETE_ROW    TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_APPEND_ROW    TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_INSERT_ROW    TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_MOVE_ROW      TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_COPY          TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_CUT           TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_PASTE         TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_PASTE_NEW_ROW TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_LOC_UNDO          TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_GRAPH             TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_INFO              TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_PRINT             TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_VIEWS             TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_DETAIL            TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_CHECK             TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_REFRESH           TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SUM               TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SUBTOT            TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_MB_SUM               TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_MB_SUBTOT            TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_MB_VIEW              TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_MB_VARIANT           TO PT_EXCL.
ENDFORM.                    "MP_TB_EXCL

* Baca seluruh mapping lalu susun daftar T-code/Program
FORM MP_LOAD.
  DATA: LS_A     TYPE ZMAP_TYPE,
        LS_C     TYPE TY_MP_CTX,
        LV_TEXT  TYPE C LENGTH 70.
  FIELD-SYMBOLS <C> TYPE TY_MP_CTX.

  REFRESH: GT_MP_ALL, GT_MP_CTX.
  SELECT * FROM ZMAP_TYPE INTO TABLE GT_MP_ALL.
  SORT GT_MP_ALL BY TCODE PROG TYPE OPT VALUE.

  LOOP AT GT_MP_ALL INTO LS_A.
    IF <C> IS NOT ASSIGNED OR LS_C-TCODE <> LS_A-TCODE
                           OR LS_C-PROG  <> LS_A-PROG.
      CLEAR LS_C.
      LS_C-TCODE = LS_A-TCODE.
      LS_C-PROG  = LS_A-PROG.
      IF LS_A-TCODE IS INITIAL.
        LS_C-NAME = LS_A-PROG.
      ELSEIF LS_A-PROG IS INITIAL.
        LS_C-NAME = LS_A-TCODE.
      ELSE.
        CONCATENATE LS_A-TCODE '/' LS_A-PROG INTO LS_C-NAME
          SEPARATED BY SPACE.
      ENDIF.
      CLEAR LV_TEXT.
      IF LS_A-TCODE IS NOT INITIAL.
        SELECT SINGLE TTEXT FROM TSTCT INTO LV_TEXT
          WHERE SPRSL = SY-LANGU AND TCODE = LS_A-TCODE.
      ELSE.
        SELECT SINGLE TEXT FROM TRDIRT INTO LV_TEXT
          WHERE NAME = LS_A-PROG AND SPRSL = SY-LANGU.
      ENDIF.
      LS_C-DESCR = LV_TEXT.
      APPEND LS_C TO GT_MP_CTX ASSIGNING <C>.
    ENDIF.
    IF LS_A-DELETION = 'X'.
      ADD 1 TO <C>-N_DEL.
    ELSE.
      ADD 1 TO <C>-N_ACT.
    ENDIF.
  ENDLOOP.
  SORT GT_MP_CTX BY NAME.

  READ TABLE GT_MP_CTX TRANSPORTING NO FIELDS
    WITH KEY TCODE = GS_MP_CTX-TCODE PROG = GS_MP_CTX-PROG.
  IF SY-SUBRC <> 0.
    CLEAR: GS_MP_CTX, GS_MP_GRP.
    GS_MP_GRP-ALL = 'X'.
    READ TABLE GT_MP_CTX INTO GS_MP_CTX INDEX 1.
  ENDIF.
  PERFORM MP_BUILD.
ENDFORM.                    "MP_LOAD

* Isi panel kanan sesuai T-code/Program dan Type/Option terpilih
FORM MP_BUILD.
  DATA: LS_A   TYPE ZMAP_TYPE,
        LS_R   TYPE TY_MP_ROW,
        LS_G   TYPE TY_MP_GRP,
        LS_TOT TYPE TY_MP_GRP.
  FIELD-SYMBOLS: <C> TYPE TY_MP_CTX,
                 <G> TYPE TY_MP_GRP.

  REFRESH: GT_MP_ROWS, GT_MP_GRP.
  LOOP AT GT_MP_CTX ASSIGNING <C>.
    CLEAR <C>-ROWCOLOR.
    IF <C>-TCODE = GS_MP_CTX-TCODE AND <C>-PROG = GS_MP_CTX-PROG.
      <C>-ROWCOLOR = 'C510'.
    ENDIF.
  ENDLOOP.

  LOOP AT GT_MP_ALL INTO LS_A
    WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG.
    READ TABLE GT_MP_GRP ASSIGNING <G>
      WITH KEY TYPE = LS_A-TYPE OPT = LS_A-OPT.
    IF SY-SUBRC <> 0.
      CLEAR LS_G.
      LS_G-TYPE = LS_A-TYPE.
      LS_G-OPT  = LS_A-OPT.
      APPEND LS_G TO GT_MP_GRP ASSIGNING <G>.
    ENDIF.
    IF LS_A-DELETION = 'X'.
      ADD 1 TO: <G>-N_DEL, LS_TOT-N_DEL.
    ELSE.
      ADD 1 TO: <G>-N_ACT, LS_TOT-N_ACT.
    ENDIF.
  ENDLOOP.

* Pilihan Type/Option yang sudah tidak ada kembali ke Semua
  IF GS_MP_GRP-ALL IS INITIAL.
    READ TABLE GT_MP_GRP TRANSPORTING NO FIELDS
      WITH KEY TYPE = GS_MP_GRP-TYPE OPT = GS_MP_GRP-OPT.
    IF SY-SUBRC <> 0.
      GS_MP_GRP-ALL = 'X'.
    ENDIF.
  ENDIF.
  LS_TOT-TYPE = '(SEMUA)'.
  LS_TOT-ALL  = 'X'.
  INSERT LS_TOT INTO GT_MP_GRP INDEX 1.
  LOOP AT GT_MP_GRP ASSIGNING <G>.
    IF <G>-ALL = GS_MP_GRP-ALL AND ( <G>-ALL = 'X' OR
       ( <G>-TYPE = GS_MP_GRP-TYPE AND <G>-OPT = GS_MP_GRP-OPT ) ).
      <G>-ROWCOLOR = 'C510'.
    ENDIF.
  ENDLOOP.

  LOOP AT GT_MP_ALL INTO LS_A
    WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG.
    IF GS_MP_GRP-ALL IS INITIAL AND
       ( LS_A-TYPE <> GS_MP_GRP-TYPE OR LS_A-OPT <> GS_MP_GRP-OPT ).
      CONTINUE.
    ENDIF.
    CLEAR LS_R.
    MOVE-CORRESPONDING LS_A TO LS_R.
    IF LS_A-DELETION = 'X'.
      LS_R-STATUS   = 'Hapus'.
      LS_R-ROWCOLOR = 'C600'.
    ELSE.
      LS_R-STATUS   = 'Aktif'.
    ENDIF.
    APPEND LS_R TO GT_MP_ROWS.
  ENDLOOP.
ENDFORM.                    "MP_BUILD

FORM MP_PICK_CTX USING PV_INDEX.
  DATA LS_C TYPE TY_MP_CTX.

  READ TABLE GT_MP_CTX INTO LS_C INDEX PV_INDEX.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  GS_MP_CTX = LS_C.
  CLEAR GS_MP_GRP.
  GS_MP_GRP-ALL = 'X'.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
ENDFORM.                    "MP_PICK_CTX

FORM MP_PICK_GRP USING PV_INDEX.
  DATA LS_G TYPE TY_MP_GRP.

  READ TABLE GT_MP_GRP INTO LS_G INDEX PV_INDEX.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  GS_MP_GRP = LS_G.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
ENDFORM.                    "MP_PICK_GRP

FORM MP_REFRESH.
  DATA LS_STBL TYPE LVC_S_STBL.

  IF GO_MP_GRP IS NOT BOUND.
    RETURN.
  ENDIF.
  LS_STBL-ROW = 'X'.
  LS_STBL-COL = 'X'.
  PERFORM MP_TITLES.
  GO_MP_CTX->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
  GO_MP_GRID->REFRESH_TABLE_DISPLAY( ).
  GO_MP_GRP->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
ENDFORM.                    "MP_REFRESH

FORM MP_TITLES.
  DATA: LV_T TYPE LVC_TITLE,
        LV_N TYPE C LENGTH 10,
        LV_CNT TYPE I.

  IF GO_MP_GRP IS NOT BOUND.
    RETURN.
  ENDIF.
  LV_CNT = LINES( GT_MP_CTX ).
  WRITE LV_CNT TO LV_N LEFT-JUSTIFIED.
  CONCATENATE 'T-code / Program (' LV_N ')' INTO LV_T
    SEPARATED BY SPACE.
  GO_MP_CTX->SET_GRIDTITLE( LV_T ).

  LV_CNT = LINES( GT_MP_ROWS ).
  WRITE LV_CNT TO LV_N LEFT-JUSTIFIED.
  CONCATENATE 'Mapping' GS_MP_CTX-NAME ':' LV_N 'baris' INTO LV_T
    SEPARATED BY SPACE.
  GO_MP_GRID->SET_GRIDTITLE( LV_T ).

  LV_T = 'Type / Option (klik Type = saring mapping di atas)'.
  GO_MP_GRP->SET_GRIDTITLE( LV_T ).
ENDFORM.                    "MP_TITLES

FORM MP_FREE.
  IF GO_MP_CTX  IS BOUND. GO_MP_CTX->FREE( ).  ENDIF.
  IF GO_MP_GRID IS BOUND. GO_MP_GRID->FREE( ). ENDIF.
  IF GO_MP_GRP  IS BOUND. GO_MP_GRP->FREE( ).  ENDIF.
  IF GO_MP_SPL2 IS BOUND. GO_MP_SPL2->FREE( ). ENDIF.
  IF GO_MP_SPL1 IS BOUND. GO_MP_SPL1->FREE( ). ENDIF.
  IF GO_MP_DOCK IS BOUND. GO_MP_DOCK->FREE( ). ENDIF.
  CLEAR: GO_MP_CTX, GO_MP_GRID, GO_MP_GRP, GO_MP_SPL2,
         GO_MP_SPL1, GO_MP_DOCK, GO_MP_HND.
  FREE: GT_MP_ALL, GT_MP_CTX, GT_MP_GRP, GT_MP_ROWS.
  CL_GUI_CFW=>FLUSH( ).
ENDFORM.                    "MP_FREE
