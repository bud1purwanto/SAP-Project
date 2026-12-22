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
         INFO     TYPE C LENGTH 20,
         ROWCOLOR TYPE C LENGTH 4,
         CELLCOL  TYPE LVC_T_SCOL,
       END OF TY_MP_CTX,
       BEGIN OF TY_MP_GRP,
         TYPE     TYPE ZMAP_TYPE-TYPE,
         OPT      TYPE ZMAP_TYPE-OPT,
         ALL      TYPE C LENGTH 1,
         N_ACT    TYPE I,
         N_DEL    TYPE I,
         INFO     TYPE C LENGTH 20,
         ROWCOLOR TYPE C LENGTH 4,
         CELLCOL  TYPE LVC_T_SCOL,
       END OF TY_MP_GRP,
       BEGIN OF TY_MP_ROW.
        INCLUDE STRUCTURE ZMAP_TYPE.
TYPES:   STATUS    TYPE C LENGTH 8,
         REMARK    TYPE C LENGTH 80,
         NEWID     TYPE I,
         ERR       TYPE C LENGTH 1,
         ROWCOLOR  TYPE C LENGTH 4,
         CELLSTYLE TYPE LVC_T_STYL,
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
      GT_MP_NEW  TYPE STANDARD TABLE OF TY_MP_ROW,
      GT_MP_UPD  TYPE STANDARD TABLE OF TY_MP_ROW,
      GV_MP_ID   TYPE I,
      GV_MP_BUSY TYPE C LENGTH 1,
      GV_MP_HIDE_KEYS TYPE C LENGTH 1,
      GV_MP_MSG  TYPE C LENGTH 120,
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
SELECTION-SCREEN FUNCTION KEY 3.
SELECTION-SCREEN FUNCTION KEY 4.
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
      ON_TOOLBAR FOR EVENT TOOLBAR OF CL_GUI_ALV_GRID
        IMPORTING E_OBJECT SENDER,
      ON_UCOMM FOR EVENT USER_COMMAND OF CL_GUI_ALV_GRID
        IMPORTING E_UCOMM,
      ON_CHANGED FOR EVENT DATA_CHANGED_FINISHED OF CL_GUI_ALV_GRID
        IMPORTING E_MODIFIED,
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
  METHOD ON_TOOLBAR.
    DATA LS_BTN TYPE STB_BUTTON.
    DEFINE _MP_BTN.
      CLEAR LS_BTN.
      LS_BTN-FUNCTION  = &1.
      LS_BTN-ICON      = &2.
      LS_BTN-TEXT      = &3.
      LS_BTN-QUICKINFO = &4.
      APPEND LS_BTN TO E_OBJECT->MT_TOOLBAR.
    END-OF-DEFINITION.
    LS_BTN-BUTN_TYPE = 3.
    APPEND LS_BTN TO E_OBJECT->MT_TOOLBAR.
    IF SENDER = GO_MP_CTX.
      _MP_BTN 'MP_NEW' ICON_CREATE 'Baru'
              'Mapping untuk T-code/Program baru'.
    ELSEIF SENDER = GO_MP_GRP.
      _MP_BTN 'MG_ADD' ICON_INSERT_ROW 'Tambah'
              'Tambah Type/Option baru'.
      _MP_BTN 'MG_EDT' ICON_CHANGE 'Ubah'
              'Ganti nama Type/Option terpilih'.
      _MP_BTN 'MG_DEL' ICON_DELETE 'Hapus'
              'Tandai hapus semua mapping Type/Option terpilih'.
      _MP_BTN 'MG_UND' ICON_SYSTEM_UNDO 'Undelete'
              'Aktifkan lagi semua mapping Type/Option terpilih'.
      _MP_BTN 'MG_CAN' ICON_SYSTEM_UNDO 'Undo'
              'Buang perubahan Type/Option yang belum disimpan'.
    ELSE.
      _MP_BTN 'MP_ADD' ICON_INSERT_ROW 'Tambah'
              'Tambah baris mapping'.
      _MP_BTN 'MP_DEL' ICON_DELETE 'Hapus'
              'Tandai hapus baris terpilih'.
      _MP_BTN 'MP_UND' ICON_SYSTEM_UNDO 'Undelete'
              'Aktifkan lagi baris berstatus hapus'.
      _MP_BTN 'MP_CAN' ICON_SYSTEM_UNDO 'Undo'
              'Buang perubahan baris terpilih yang belum disimpan'.
    ENDIF.
  ENDMETHOD.                    "ON_TOOLBAR
  METHOD ON_UCOMM.
    CLEAR GV_MP_MSG.
    CASE E_UCOMM.
      WHEN 'MP_NEW'. PERFORM MP_CTX_NEW.
      WHEN 'MP_ADD'. PERFORM MP_ROW_ADD.
      WHEN 'MP_DEL'. PERFORM MP_ROW_FLAG USING 'X'.
      WHEN 'MP_UND'. PERFORM MP_ROW_FLAG USING ' '.
      WHEN 'MP_CAN'. PERFORM MP_ROW_CANCEL.
      WHEN 'MG_ADD'. PERFORM MP_GRP_ADD.
      WHEN 'MG_EDT'. PERFORM MP_GRP_EDIT.
      WHEN 'MG_DEL' OR 'MG_UND' OR 'MG_CAN'.
        PERFORM MP_GRP_ACTION USING E_UCOMM.
    ENDCASE.
  ENDMETHOD.                    "ON_UCOMM
  METHOD ON_CHANGED.
    IF GV_MP_BUSY = 'X'.
      RETURN.
    ENDIF.
    IF E_MODIFIED = 'X'.
      PERFORM MP_CHANGED.
    ENDIF.
*   Event susulan sel aktif setelah Simpan menghapus pesan sukses
    IF GV_MP_MSG IS NOT INITIAL AND GT_MP_NEW IS INITIAL
       AND GT_MP_UPD IS INITIAL.
      MESSAGE GV_MP_MSG TYPE 'S'.
    ENDIF.
    CLEAR GV_MP_MSG.
  ENDMETHOD.                    "ON_CHANGED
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

* Back/Exit/Cancel di panel: kembali ke layar awal lewat MP_OPEN
AT SELECTION-SCREEN ON EXIT-COMMAND.
  IF SY-DYNNR = '9000'.
    CLEAR: SSCRFIELDS-UCOMM, SY-UCOMM.
    SET SCREEN 0.
    LEAVE SCREEN.
  ENDIF.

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
          PERFORM MP_SAVE.
        WHEN 'FC02'.
          PERFORM MP_RELOAD.
        WHEN 'FC03'.
          PERFORM MP_LEGEND.
        WHEN 'FC04'.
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
    WHEN 'CANC'.
      LEAVE TO SCREEN 100.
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

    IF ITAB-TCODE IS NOT INITIAL.
      V_MSG = ITAB-TCODE.
    ELSE.
      V_MSG = ITAB-PROG.
    ENDIF.

    CONCATENATE V_MSG ': Value' ITAB-VALUE 'Successfully added...!' INTO V_MSG SEPARATED BY SPACE.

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
    SET PF-STATUS 'MAIN104'.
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
  DATA LV_ANS TYPE C LENGTH 1.

  MP_TITLE = 'Mapping ZMAP_TYPE per Program'.
  CLEAR MP_HINT.
  CLEAR: GS_MP_CTX, GS_MP_GRP, GV_MP_ID.
  REFRESH: GT_MP_NEW, GT_MP_UPD.
  PERFORM MP_LOAD.
  DO.
    CALL SELECTION-SCREEN 9000.
    PERFORM MP_SYNC.
    PERFORM MP_PURGE.
    IF GT_MP_NEW IS INITIAL AND GT_MP_UPD IS INITIAL.
      EXIT.
    ENDIF.
    CLEAR LV_ANS.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Perubahan belum disimpan'
        TEXT_QUESTION         = 'Simpan perubahan sebelum keluar?'
        TEXT_BUTTON_1         = 'Simpan'
        ICON_BUTTON_1         = 'ICON_SYSTEM_SAVE'
        TEXT_BUTTON_2         = 'Buang'
        ICON_BUTTON_2         = 'ICON_DELETE'
        DEFAULT_BUTTON        = '1'
        DISPLAY_CANCEL_BUTTON = 'X'
      IMPORTING
        ANSWER                = LV_ANS
      EXCEPTIONS
        OTHERS                = 1.
    CASE LV_ANS.
      WHEN '1'.
        PERFORM MP_SAVE.
        IF GT_MP_NEW IS INITIAL AND GT_MP_UPD IS INITIAL.
          EXIT.
        ENDIF.
      WHEN '2'.
        EXIT.
    ENDCASE.
  ENDDO.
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

  LS_BTN-ICON_ID   = ICON_SYSTEM_SAVE.
  LS_BTN-ICON_TEXT = 'Simpan'.
  LS_BTN-QUICKINFO = 'Simpan semua perubahan'.
  SSCRFIELDS-FUNCTXT_01 = LS_BTN.
  LS_BTN-ICON_ID   = ICON_REFRESH.
  LS_BTN-ICON_TEXT = 'Muat ulang'.
  LS_BTN-QUICKINFO = 'Baca ulang mapping dari database'.
  SSCRFIELDS-FUNCTXT_02 = LS_BTN.
  LS_BTN-ICON_ID   = ICON_INFORMATION.
  LS_BTN-ICON_TEXT = 'Legenda'.
  LS_BTN-QUICKINFO = 'Arti warna baris'.
  SSCRFIELDS-FUNCTXT_03 = LS_BTN.
  LS_BTN-ICON_ID   = ICON_LIST.
  LS_BTN-ICON_TEXT = 'Mode Klasik'.
  LS_BTN-QUICKINFO = 'Kembali ke layar pilihan awal'.
  SSCRFIELDS-FUNCTXT_04 = LS_BTN.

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
        LS_LAYO  TYPE LVC_S_LAYO,
        LS_LAYR  TYPE LVC_S_LAYO.

  CREATE OBJECT GO_MP_DOCK
    EXPORTING
      REPID = SY-REPID
      DYNNR = '9000'
      SIDE  = CL_GUI_DOCKING_CONTAINER=>DOCK_AT_BOTTOM
      EXTENSION = 5000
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
  GO_MP_SPL2->SET_ROW_HEIGHT( ID = 1 HEIGHT = 40 ).
  LO_TOP = GO_MP_SPL2->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  LO_BOT = GO_MP_SPL2->GET_CONTAINER( ROW = 2 COLUMN = 1 ).

  CREATE OBJECT GO_MP_HND.
  PERFORM MP_TB_EXCL CHANGING LT_EXCL.
  LS_LAYO-GRID_TITLE = 'Mapping'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-CTAB_FNAME = 'CELLCOL'.
  LS_LAYO-SEL_MODE   = 'B'.
  LS_LAYO-NO_ROWMARK = 'X'.

  CREATE OBJECT GO_MP_CTX EXPORTING I_PARENT = LO_LEFT.
  PERFORM MP_FCAT USING 'C' CHANGING LT_FCAT.
  SET HANDLER GO_MP_HND->ON_CTX_HOT FOR GO_MP_CTX.
  SET HANDLER GO_MP_HND->ON_CTX_DBL FOR GO_MP_CTX.
  SET HANDLER GO_MP_HND->ON_TOOLBAR FOR GO_MP_CTX.
  SET HANDLER GO_MP_HND->ON_UCOMM   FOR GO_MP_CTX.
  GO_MP_CTX->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_MP_CTX
              IT_FIELDCATALOG      = LT_FCAT ).
  GO_MP_CTX->SET_TOOLBAR_INTERACTIVE( ).

  CREATE OBJECT GO_MP_GRID EXPORTING I_PARENT = LO_BOT.
  CLEAR GV_MP_HIDE_KEYS.
  IF GS_MP_GRP-ALL IS INITIAL.
    GV_MP_HIDE_KEYS = 'X'.
  ENDIF.
  PERFORM MP_FCAT USING 'R' CHANGING LT_FCAT.
  LS_LAYR = LS_LAYO.
  LS_LAYR-SEL_MODE   = 'A'.
  LS_LAYR-STYLEFNAME = 'CELLSTYLE'.
  CLEAR LS_LAYR-CTAB_FNAME.
  CLEAR LS_LAYR-NO_ROWMARK.
  SET HANDLER GO_MP_HND->ON_TOOLBAR FOR GO_MP_GRID.
  SET HANDLER GO_MP_HND->ON_UCOMM   FOR GO_MP_GRID.
  SET HANDLER GO_MP_HND->ON_CHANGED FOR GO_MP_GRID.
  GO_MP_GRID->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYR
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_MP_ROWS
              IT_FIELDCATALOG      = LT_FCAT ).
  GO_MP_GRID->REGISTER_EDIT_EVENT(
    I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_MODIFIED ).
  GO_MP_GRID->REGISTER_EDIT_EVENT(
    I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_ENTER ).
  GO_MP_GRID->SET_TOOLBAR_INTERACTIVE( ).
  GO_MP_GRID->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 1 ).

  CREATE OBJECT GO_MP_GRP EXPORTING I_PARENT = LO_TOP.
  PERFORM MP_FCAT USING 'G' CHANGING LT_FCAT.
  SET HANDLER GO_MP_HND->ON_GRP_HOT FOR GO_MP_GRP.
  SET HANDLER GO_MP_HND->ON_GRP_DBL FOR GO_MP_GRP.
  SET HANDLER GO_MP_HND->ON_TOOLBAR FOR GO_MP_GRP.
  SET HANDLER GO_MP_HND->ON_UCOMM   FOR GO_MP_GRP.
  GO_MP_GRP->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_MP_GRP
              IT_FIELDCATALOG      = LT_FCAT ).
  GO_MP_GRP->SET_TOOLBAR_INTERACTIVE( ).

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
      _MP_FC 'INFO'  'Keterangan'       17.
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
      _MP_FC 'REMARK' 'Keterangan'   30.
      _MP_FC 'CPUDT'  'Dibuat'       10.
      _MP_FC 'USNAM'  'Dibuat oleh'  12.
      _MP_FC 'AEDAT'  'Diubah'       10.
      _MP_FC 'AENAM'  'Diubah oleh'  12.
    WHEN 'G'.
      _MP_FC 'TYPE'  'Type'   30.
      _MP_FC 'OPT'   'Option' 30.
      _MP_FC 'N_ACT' 'Aktif'   7.
      _MP_FC 'N_DEL' 'Hapus'   7.
      _MP_FC 'INFO'  'Keterangan' 17.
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
          LS_FC-TECH      = GV_MP_HIDE_KEYS.
          LS_FC-REF_TABLE  = 'ZMAP_TYPE'.
          LS_FC-REF_FIELD  = LS_FC-FIELDNAME.
        ENDIF.
      WHEN 'VALUE' OR 'TEXT1' OR 'TEXT2' OR 'TEXT3' OR 'TEXT4'
        OR 'TEXT5'.
        IF LS_FC-FIELDNAME = 'VALUE'.
          LS_FC-FIX_COLUMN = 'X'.
        ENDIF.
        LS_FC-EDIT      = 'X'.
*       Tanpa REF_FIELD: domain TEXT1-5 memaksa huruf besar
        LS_FC-LOWERCASE = 'X'.
        LS_FC-INTTYPE   = 'C'.
        CASE LS_FC-FIELDNAME.
          WHEN 'TEXT1' OR 'TEXT2'. LS_FC-INTLEN = 20.
          WHEN 'TEXT5'.            LS_FC-INTLEN = 45.
          WHEN OTHERS.             LS_FC-INTLEN = 30.
        ENDCASE.
        LS_FC-DD_OUTLEN = LS_FC-INTLEN.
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
        LS_N     TYPE TY_MP_ROW,
        LS_C     TYPE TY_MP_CTX.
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
      PERFORM MP_CTX_TEXT CHANGING LS_C.
      APPEND LS_C TO GT_MP_CTX ASSIGNING <C>.
    ENDIF.
    IF LS_A-DELETION = 'X'.
      ADD 1 TO <C>-N_DEL.
    ELSE.
      ADD 1 TO <C>-N_ACT.
    ENDIF.
  ENDLOOP.
* T-code/Program yang baru punya baris belum disimpan
  LOOP AT GT_MP_NEW INTO LS_N.
    READ TABLE GT_MP_CTX TRANSPORTING NO FIELDS
      WITH KEY TCODE = LS_N-TCODE PROG = LS_N-PROG.
    IF SY-SUBRC <> 0.
      CLEAR LS_C.
      LS_C-TCODE = LS_N-TCODE.
      LS_C-PROG  = LS_N-PROG.
      PERFORM MP_CTX_TEXT CHANGING LS_C.
      APPEND LS_C TO GT_MP_CTX.
    ENDIF.
  ENDLOOP.
  SORT GT_MP_CTX BY NAME.

  READ TABLE GT_MP_CTX TRANSPORTING NO FIELDS
    WITH KEY TCODE = GS_MP_CTX-TCODE PROG = GS_MP_CTX-PROG.
  IF SY-SUBRC <> 0.
    CLEAR: GS_MP_CTX, GS_MP_GRP.
    GS_MP_GRP-ALL = 'D'.
    READ TABLE GT_MP_CTX INTO GS_MP_CTX INDEX 1.
  ENDIF.
  PERFORM MP_BUILD.
ENDFORM.                    "MP_LOAD

* Isi panel kanan sesuai T-code/Program dan Type/Option terpilih
FORM MP_BUILD.
  DATA: LS_A   TYPE ZMAP_TYPE,
        LS_R   TYPE TY_MP_ROW,
        LS_G   TYPE TY_MP_GRP,
        LS_TOT TYPE TY_MP_GRP,
        LT_STY TYPE LVC_T_STYL,
        LT_STYK TYPE LVC_T_STYL,
        LS_U   TYPE TY_MP_ROW,
        LV_NEW TYPE C LENGTH 1,
        LV_UPD TYPE C LENGTH 1,
        LV_SEL TYPE C LENGTH 1,
        LS_STY TYPE LVC_S_STYL.
  FIELD-SYMBOLS: <C> TYPE TY_MP_CTX,
                 <G> TYPE TY_MP_GRP.

  REFRESH: GT_MP_ROWS, GT_MP_GRP.
  LOOP AT GT_MP_CTX ASSIGNING <C>.
    CLEAR: LV_NEW, LV_UPD, LV_SEL.
    READ TABLE GT_MP_NEW TRANSPORTING NO FIELDS
      WITH KEY TCODE = <C>-TCODE PROG = <C>-PROG.
    IF SY-SUBRC = 0.
      LV_NEW = 'X'.
    ENDIF.
    READ TABLE GT_MP_UPD TRANSPORTING NO FIELDS
      WITH KEY TCODE = <C>-TCODE PROG = <C>-PROG.
    IF SY-SUBRC = 0.
      LV_UPD = 'X'.
    ENDIF.
    IF <C>-TCODE = GS_MP_CTX-TCODE AND <C>-PROG = GS_MP_CTX-PROG.
      LV_SEL = 'X'.
    ENDIF.
    PERFORM MP_MARK USING LV_NEW LV_UPD LV_SEL 'NAME'
                    CHANGING <C>-ROWCOLOR <C>-INFO <C>-CELLCOL.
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

* Type/Option yang baru ada di baris belum disimpan
  LOOP AT GT_MP_NEW INTO LS_U
    WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG.
    READ TABLE GT_MP_GRP TRANSPORTING NO FIELDS
      WITH KEY TYPE = LS_U-TYPE OPT = LS_U-OPT.
    IF SY-SUBRC <> 0.
      CLEAR LS_G.
      LS_G-TYPE = LS_U-TYPE.
      LS_G-OPT  = LS_U-OPT.
      APPEND LS_G TO GT_MP_GRP.
    ENDIF.
  ENDLOOP.

* Konteks baru: pilih grup tunggal, atau tampilkan semua grup
  IF GS_MP_GRP-ALL = 'D'.
    GS_MP_GRP-ALL = 'X'.
    IF LINES( GT_MP_GRP ) = 1.
      READ TABLE GT_MP_GRP INTO GS_MP_GRP INDEX 1.
    ENDIF.
  ENDIF.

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
    CLEAR: LV_NEW, LV_UPD, LV_SEL.
    IF <G>-ALL IS INITIAL.
      READ TABLE GT_MP_NEW TRANSPORTING NO FIELDS
        WITH KEY TCODE = GS_MP_CTX-TCODE PROG = GS_MP_CTX-PROG
                 TYPE = <G>-TYPE OPT = <G>-OPT.
      IF SY-SUBRC = 0.
        LV_NEW = 'X'.
      ENDIF.
      READ TABLE GT_MP_UPD TRANSPORTING NO FIELDS
        WITH KEY TCODE = GS_MP_CTX-TCODE PROG = GS_MP_CTX-PROG
                 TYPE = <G>-TYPE OPT = <G>-OPT.
      IF SY-SUBRC = 0.
        LV_UPD = 'X'.
      ENDIF.
    ENDIF.
    IF <G>-ALL = GS_MP_GRP-ALL AND ( <G>-ALL = 'X' OR
       ( <G>-TYPE = GS_MP_GRP-TYPE AND <G>-OPT = GS_MP_GRP-OPT ) ).
      LV_SEL = 'X'.
    ENDIF.
    PERFORM MP_MARK USING LV_NEW LV_UPD LV_SEL 'TYPE'
                    CHANGING <G>-ROWCOLOR <G>-INFO <G>-CELLCOL.
*   Semua mapping Type/Option ini berstatus hapus
    IF <G>-ROWCOLOR IS INITIAL AND <G>-ALL IS INITIAL
       AND <G>-N_ACT = 0.
      <G>-ROWCOLOR = 'C600'.
    ENDIF.
  ENDLOOP.

* Baris baru tampil di atas dalam grupnya dan di (SEMUA)
  LOOP AT GT_MP_NEW INTO LS_R
    WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG.
    IF GS_MP_GRP-ALL IS INITIAL AND
       ( LS_R-TYPE <> GS_MP_GRP-TYPE OR LS_R-OPT <> GS_MP_GRP-OPT ).
      CONTINUE.
    ENDIF.
    LS_R-STATUS = 'Baru'.
    IF LS_R-ERR = 'X'.
      LS_R-ROWCOLOR = 'C610'.
    ELSE.
      LS_R-ROWCOLOR = 'C500'.
      LS_R-REMARK   = 'Belum disimpan'.
    ENDIF.
    APPEND LS_R TO GT_MP_ROWS.
  ENDLOOP.

* Kunci baris tersimpan selalu terkunci, Text hanya bila aktif
  LS_STY-STYLE = CL_GUI_ALV_GRID=>MC_STYLE_DISABLED.
  DEFINE _MP_STY.
    LS_STY-FIELDNAME = &1.
    INSERT LS_STY INTO TABLE LT_STY.
  END-OF-DEFINITION.
  _MP_STY 'TYPE'.
  _MP_STY 'OPT'.
  _MP_STY 'VALUE'.
  LT_STYK = LT_STY.
  _MP_STY 'TEXT1'.
  _MP_STY 'TEXT2'.
  _MP_STY 'TEXT3'.
  _MP_STY 'TEXT4'.
  _MP_STY 'TEXT5'.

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
    READ TABLE GT_MP_UPD INTO LS_U
      WITH KEY TCODE = LS_A-TCODE PROG = LS_A-PROG TYPE = LS_A-TYPE
               OPT = LS_A-OPT VALUE = LS_A-VALUE.
    IF SY-SUBRC = 0.
      LS_R = LS_U.
      IF LS_U-DELETION = LS_A-DELETION.
        LS_R-STATUS = 'Ubah'.
      ELSEIF LS_U-DELETION = 'X'.
        LS_R-STATUS = 'Hapus'.
      ELSE.
        LS_R-STATUS = 'Undelete'.
      ENDIF.
      IF LS_U-ERR = 'X'.
        LS_R-ROWCOLOR = 'C610'.
      ELSE.
        LS_R-ROWCOLOR = 'C300'.
        LS_R-REMARK   = 'Belum disimpan'.
      ENDIF.
    ENDIF.
    IF LS_R-DELETION = 'X'.
      LS_R-CELLSTYLE = LT_STY.
    ELSE.
      LS_R-CELLSTYLE = LT_STYK.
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
  PERFORM MP_SYNC.
  IF GS_MP_CTX-TCODE <> LS_C-TCODE OR GS_MP_CTX-PROG <> LS_C-PROG.
    GS_MP_CTX = LS_C.
    CLEAR GS_MP_GRP.
    GS_MP_GRP-ALL = 'D'.
  ENDIF.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
  PERFORM MP_TOP.
ENDFORM.                    "MP_PICK_CTX

FORM MP_PICK_GRP USING PV_INDEX.
  DATA LS_G TYPE TY_MP_GRP.

  READ TABLE GT_MP_GRP INTO LS_G INDEX PV_INDEX.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  PERFORM MP_SYNC.
  GS_MP_GRP = LS_G.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
  PERFORM MP_TOP.
ENDFORM.                    "MP_PICK_GRP

FORM MP_REFRESH.
  DATA: LS_STBL TYPE LVC_S_STBL,
        LT_FCAT TYPE LVC_T_FCAT,
        LV_HIDE_KEYS TYPE C LENGTH 1,
        LV_COL TYPE LVC_S_FCAT-COL_POS.
  FIELD-SYMBOLS <FC> TYPE LVC_S_FCAT.

  IF GO_MP_GRP IS NOT BOUND.
    RETURN.
  ENDIF.
  IF GS_MP_GRP-ALL IS INITIAL.
    LV_HIDE_KEYS = 'X'.
  ENDIF.
  IF LV_HIDE_KEYS <> GV_MP_HIDE_KEYS.
    GV_MP_HIDE_KEYS = LV_HIDE_KEYS.
    GO_MP_GRID->GET_FRONTEND_FIELDCATALOG(
      IMPORTING ET_FIELDCATALOG = LT_FCAT ).
    LV_COL = 2.
    SORT LT_FCAT STABLE BY COL_POS.
    LOOP AT LT_FCAT ASSIGNING <FC>.
      CASE <FC>-FIELDNAME.
        WHEN 'TYPE' OR 'OPT'.
          <FC>-TECH = GV_MP_HIDE_KEYS.
          CLEAR <FC>-NO_OUT.
          IF <FC>-FIELDNAME = 'TYPE'.
            <FC>-COL_POS = 1.
          ELSE.
            <FC>-COL_POS = 2.
          ENDIF.
        WHEN OTHERS.
          ADD 1 TO LV_COL.
          <FC>-COL_POS = LV_COL.
      ENDCASE.
    ENDLOOP.
    SORT LT_FCAT STABLE BY COL_POS.
    GO_MP_GRID->SET_FRONTEND_FIELDCATALOG( IT_FIELDCATALOG = LT_FCAT ).
  ENDIF.
  LS_STBL-ROW = 'X'.
  LS_STBL-COL = 'X'.
  PERFORM MP_TITLES.
  GO_MP_CTX->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
  GO_MP_GRID->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
  GO_MP_GRP->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
ENDFORM.                    "MP_REFRESH

* Kursor ke baris pertama mapping (baris baru ada di atas)
FORM MP_TOP.
  DATA: LS_ROW TYPE LVC_S_ROW,
        LS_COL TYPE LVC_S_COL.

  IF GO_MP_GRID IS NOT BOUND OR GT_MP_ROWS IS INITIAL.
    RETURN.
  ENDIF.
  LS_ROW-INDEX     = 1.
  LS_COL-FIELDNAME = 'VALUE'.
  GO_MP_GRID->SET_CURRENT_CELL_VIA_ID( IS_ROW_ID    = LS_ROW
                                       IS_COLUMN_ID = LS_COL ).
ENDFORM.                    "MP_TOP

FORM MP_TITLES.
  DATA: LV_T TYPE LVC_TITLE,
        LV_N TYPE C LENGTH 10,
        LV_CNT TYPE I.

  IF GO_MP_GRP IS NOT BOUND.
    RETURN.
  ENDIF.
  LV_CNT = LINES( GT_MP_CTX ).
  WRITE LV_CNT TO LV_N LEFT-JUSTIFIED.
  CONCATENATE 'T-code / Program (' LV_N ') - klik untuk pilih'
    INTO LV_T SEPARATED BY SPACE.
  GO_MP_CTX->SET_GRIDTITLE( LV_T ).

  LV_CNT = LINES( GT_MP_ROWS ).
  WRITE LV_CNT TO LV_N LEFT-JUSTIFIED.
  IF GS_MP_GRP-ALL = 'X'.
    CONCATENATE 'Mapping' GS_MP_CTX-NAME ':' LV_N 'baris' INTO LV_T
      SEPARATED BY SPACE.
  ELSE.
    CONCATENATE GS_MP_GRP-TYPE '/' GS_MP_GRP-OPT
                ':' LV_N 'baris' INTO LV_T
      SEPARATED BY SPACE.
  ENDIF.
  IF STRLEN( LV_T ) <= 47.
    CONCATENATE LV_T '(Text 1-5 bisa diubah)' INTO LV_T
      SEPARATED BY SPACE.
  ENDIF.
  GO_MP_GRID->SET_GRIDTITLE( LV_T ).

  LV_T = 'Type / Option (klik untuk saring Value dan Text)'.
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
  FREE: GT_MP_NEW, GT_MP_UPD, GT_MP_ALL,
        GT_MP_CTX, GT_MP_GRP, GT_MP_ROWS.
  CL_GUI_CFW=>FLUSH( ).
ENDFORM.                    "MP_FREE

FORM MP_CTX_TEXT CHANGING CS_C TYPE TY_MP_CTX.
  DATA LV_TEXT TYPE C LENGTH 70.

  IF CS_C-TCODE IS INITIAL.
    CS_C-NAME = CS_C-PROG.
  ELSEIF CS_C-PROG IS INITIAL.
    CS_C-NAME = CS_C-TCODE.
  ELSE.
    CONCATENATE CS_C-TCODE '/' CS_C-PROG INTO CS_C-NAME
      SEPARATED BY SPACE.
  ENDIF.
  IF CS_C-TCODE IS NOT INITIAL.
    SELECT SINGLE TTEXT FROM TSTCT INTO LV_TEXT
      WHERE SPRSL = SY-LANGU AND TCODE = CS_C-TCODE.
  ELSE.
    SELECT SINGLE TEXT FROM TRDIRT INTO LV_TEXT
      WHERE NAME = CS_C-PROG AND SPRSL = SY-LANGU.
  ENDIF.
  CS_C-DESCR = LV_TEXT.
ENDFORM.                    "MP_CTX_TEXT

* Ambil isian grid ke buffer baris baru (NEW) dan perubahan (UPD)
FORM MP_SYNC.
  IF GO_MP_GRID IS BOUND.
    GV_MP_BUSY = 'X'.
    GO_MP_GRID->CHECK_CHANGED_DATA( ).
    CLEAR GV_MP_BUSY.
  ENDIF.
  PERFORM MP_SYNC_ROWS.
ENDFORM.                    "MP_SYNC

* Isi sel baru berubah: warnai ulang, baris terpilih dipertahankan
FORM MP_CHANGED.
  DATA: LT_ROW TYPE LVC_T_ROW.

  GO_MP_GRID->GET_SELECTED_ROWS( IMPORTING ET_INDEX_ROWS = LT_ROW ).
  PERFORM MP_SYNC_ROWS.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
  IF LT_ROW IS NOT INITIAL.
    GO_MP_GRID->SET_SELECTED_ROWS( IT_INDEX_ROWS = LT_ROW ).
  ENDIF.
ENDFORM.                    "MP_CHANGED

FORM MP_SYNC_ROWS.
  DATA LS_R TYPE TY_MP_ROW.
  FIELD-SYMBOLS <N> TYPE TY_MP_ROW.

  LOOP AT GT_MP_ROWS INTO LS_R WHERE NEWID > 0.
    READ TABLE GT_MP_NEW ASSIGNING <N> WITH KEY NEWID = LS_R-NEWID.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    IF <N>-TYPE  = LS_R-TYPE  AND <N>-OPT   = LS_R-OPT   AND
       <N>-VALUE = LS_R-VALUE AND <N>-TEXT1 = LS_R-TEXT1 AND
       <N>-TEXT2 = LS_R-TEXT2 AND <N>-TEXT3 = LS_R-TEXT3 AND
       <N>-TEXT4 = LS_R-TEXT4 AND <N>-TEXT5 = LS_R-TEXT5.
      CONTINUE.
    ENDIF.
    <N>-TYPE  = LS_R-TYPE.
    <N>-OPT   = LS_R-OPT.
    <N>-VALUE = LS_R-VALUE.
    <N>-TEXT1 = LS_R-TEXT1.
    <N>-TEXT2 = LS_R-TEXT2.
    <N>-TEXT3 = LS_R-TEXT3.
    <N>-TEXT4 = LS_R-TEXT4.
    <N>-TEXT5 = LS_R-TEXT5.
    CLEAR: <N>-ERR, <N>-REMARK.
  ENDLOOP.
  LOOP AT GT_MP_ROWS INTO LS_R WHERE NEWID = 0.
    PERFORM MP_STAGE USING LS_R.
  ENDLOOP.
ENDFORM.                    "MP_SYNC_ROWS

* Catat perubahan satu baris tersimpan. Sama dengan DB = tidak dicatat
FORM MP_STAGE USING PS_R TYPE TY_MP_ROW.
  DATA: LS_A TYPE ZMAP_TYPE,
        LS_U TYPE TY_MP_ROW,
        LV_X TYPE SY-TABIX.

  READ TABLE GT_MP_ALL INTO LS_A
    WITH KEY TCODE = PS_R-TCODE PROG = PS_R-PROG TYPE = PS_R-TYPE
             OPT = PS_R-OPT VALUE = PS_R-VALUE BINARY SEARCH.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  READ TABLE GT_MP_UPD INTO LS_U
    WITH KEY TCODE = PS_R-TCODE PROG = PS_R-PROG TYPE = PS_R-TYPE
             OPT = PS_R-OPT VALUE = PS_R-VALUE.
  IF SY-SUBRC = 0.
    LV_X = SY-TABIX.
  ENDIF.

  IF LS_A-TEXT1 = PS_R-TEXT1 AND LS_A-TEXT2 = PS_R-TEXT2 AND
     LS_A-TEXT3 = PS_R-TEXT3 AND LS_A-TEXT4 = PS_R-TEXT4 AND
     LS_A-TEXT5 = PS_R-TEXT5 AND LS_A-DELETION = PS_R-DELETION.
    IF LV_X > 0.
      DELETE GT_MP_UPD INDEX LV_X.
    ENDIF.
    RETURN.
  ENDIF.
  IF LV_X > 0 AND
     LS_U-TEXT1 = PS_R-TEXT1 AND LS_U-TEXT2 = PS_R-TEXT2 AND
     LS_U-TEXT3 = PS_R-TEXT3 AND LS_U-TEXT4 = PS_R-TEXT4 AND
     LS_U-TEXT5 = PS_R-TEXT5 AND LS_U-DELETION = PS_R-DELETION.
    RETURN.
  ENDIF.
  CLEAR LS_U.
  MOVE-CORRESPONDING LS_A TO LS_U.
  LS_U-TEXT1    = PS_R-TEXT1.
  LS_U-TEXT2    = PS_R-TEXT2.
  LS_U-TEXT3    = PS_R-TEXT3.
  LS_U-TEXT4    = PS_R-TEXT4.
  LS_U-TEXT5    = PS_R-TEXT5.
  LS_U-DELETION = PS_R-DELETION.
  IF LV_X > 0.
    MODIFY GT_MP_UPD FROM LS_U INDEX LV_X.
  ELSE.
    APPEND LS_U TO GT_MP_UPD.
  ENDIF.
ENDFORM.                    "MP_STAGE

* Baris tanpa Value dan Text dianggap belum diisi
FORM MP_PURGE.
  DELETE GT_MP_NEW WHERE VALUE IS INITIAL AND TEXT1 IS INITIAL
                     AND TEXT2 IS INITIAL AND TEXT3 IS INITIAL
                     AND TEXT4 IS INITIAL AND TEXT5 IS INITIAL.
ENDFORM.                    "MP_PURGE

FORM MP_ROW_ADD.
  DATA: LS_N TYPE TY_MP_ROW,
        LV_OK TYPE C LENGTH 1.

  IF GS_MP_CTX-TCODE IS INITIAL AND GS_MP_CTX-PROG IS INITIAL.
    MESSAGE 'Pilih T-code/Program dulu' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  PERFORM MP_SYNC.
  LS_N-TCODE = GS_MP_CTX-TCODE.
  LS_N-PROG  = GS_MP_CTX-PROG.
  LS_N-TYPE = GS_MP_GRP-TYPE.
  LS_N-OPT  = GS_MP_GRP-OPT.
  IF GS_MP_GRP-ALL = 'X'.
    CLEAR: LS_N-TYPE, LS_N-OPT.
    PERFORM MP_GRP_POPUP USING 'Type / Option untuk mapping baru'
                         CHANGING LS_N-TYPE LS_N-OPT LV_OK.
    IF LV_OK IS INITIAL.
      RETURN.
    ENDIF.
    CLEAR GS_MP_GRP.
    GS_MP_GRP-TYPE = LS_N-TYPE.
    GS_MP_GRP-OPT  = LS_N-OPT.
  ENDIF.
  ADD 1 TO GV_MP_ID.
  LS_N-NEWID = GV_MP_ID.
  INSERT LS_N INTO GT_MP_NEW INDEX 1.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
  PERFORM MP_TOP.
  CALL METHOD CL_GUI_CONTROL=>SET_FOCUS
    EXPORTING CONTROL = GO_MP_GRID
    EXCEPTIONS OTHERS = 1.
ENDFORM.                    "MP_ROW_ADD

* Baris terpilih di grid mapping, tanpa pilihan = baris kursor
FORM MP_GET_SEL CHANGING CT_ROW TYPE LVC_T_ROW.
  DATA: LS_ROW TYPE LVC_S_ROW,
        LV_ROW TYPE I.

  REFRESH CT_ROW.
  GO_MP_GRID->GET_SELECTED_ROWS( IMPORTING ET_INDEX_ROWS = CT_ROW ).
  DELETE CT_ROW WHERE ROWTYPE IS NOT INITIAL.
  IF CT_ROW IS INITIAL.
    GO_MP_GRID->GET_CURRENT_CELL( IMPORTING E_ROW = LV_ROW ).
    IF LV_ROW > 0.
      LS_ROW-INDEX = LV_ROW.
      APPEND LS_ROW TO CT_ROW.
    ENDIF.
  ENDIF.
ENDFORM.                    "MP_GET_SEL

* Batalkan: buang baris baru / kembalikan nilai tersimpan
FORM MP_ROW_CANCEL.
  DATA: LT_ROW TYPE LVC_T_ROW,
        LV_CNT TYPE I.

  PERFORM MP_SYNC.
  PERFORM MP_GET_SEL CHANGING LT_ROW.
  PERFORM MP_APPLY_CANCEL USING LT_ROW CHANGING LV_CNT.
  IF LV_CNT = 0.
    MESSAGE 'Pilih baris yang belum disimpan' TYPE 'S'
      DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
ENDFORM.                    "MP_ROW_CANCEL

FORM MP_APPLY_CANCEL USING PT_ROW TYPE LVC_T_ROW
                     CHANGING CV_CNT TYPE I.
  DATA: LS_ROW TYPE LVC_S_ROW,
        LS_R   TYPE TY_MP_ROW.

  CLEAR CV_CNT.
  LOOP AT PT_ROW INTO LS_ROW.
    READ TABLE GT_MP_ROWS INTO LS_R INDEX LS_ROW-INDEX.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    IF LS_R-NEWID > 0.
      DELETE GT_MP_NEW WHERE NEWID = LS_R-NEWID.
    ELSE.
      DELETE GT_MP_UPD
        WHERE TCODE = LS_R-TCODE AND PROG  = LS_R-PROG
          AND TYPE  = LS_R-TYPE  AND OPT   = LS_R-OPT
          AND VALUE = LS_R-VALUE.
    ENDIF.
    IF SY-SUBRC = 0.
      ADD 1 TO CV_CNT.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "MP_APPLY_CANCEL

* Hapus (X) / Undelete (kosong), baru ditulis saat Simpan
FORM MP_ROW_FLAG USING PV_DEL TYPE C.
  DATA: LT_ROW TYPE LVC_T_ROW,
        LV_CNT TYPE I.

  PERFORM MP_SYNC.
  PERFORM MP_GET_SEL CHANGING LT_ROW.
  PERFORM MP_APPLY_FLAG USING LT_ROW PV_DEL CHANGING LV_CNT.
  IF LV_CNT = 0.
    IF PV_DEL = 'X'.
      MESSAGE 'Pilih baris aktif yang akan dihapus' TYPE 'S'
        DISPLAY LIKE 'W'.
    ELSE.
      MESSAGE 'Pilih baris berstatus hapus' TYPE 'S'
        DISPLAY LIKE 'W'.
    ENDIF.
    RETURN.
  ENDIF.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
ENDFORM.                    "MP_ROW_FLAG

FORM MP_APPLY_FLAG USING PT_ROW TYPE LVC_T_ROW
                         PV_DEL TYPE C
                   CHANGING CV_CNT TYPE I.
  DATA: LS_ROW TYPE LVC_S_ROW,
        LS_R   TYPE TY_MP_ROW.

  CLEAR CV_CNT.
  LOOP AT PT_ROW INTO LS_ROW.
    READ TABLE GT_MP_ROWS INTO LS_R INDEX LS_ROW-INDEX.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    IF LS_R-NEWID > 0.
      IF PV_DEL = 'X'.
        DELETE GT_MP_NEW WHERE NEWID = LS_R-NEWID.
        ADD 1 TO CV_CNT.
      ENDIF.
    ELSEIF LS_R-DELETION <> PV_DEL.
      LS_R-DELETION = PV_DEL.
      PERFORM MP_STAGE USING LS_R.
      ADD 1 TO CV_CNT.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "MP_APPLY_FLAG

* Muat ulang membuang perubahan yang belum disimpan
FORM MP_RELOAD.
  DATA LV_ANS TYPE C LENGTH 1.

  PERFORM MP_SYNC.
  PERFORM MP_PURGE.
  IF GT_MP_NEW IS NOT INITIAL OR GT_MP_UPD IS NOT INITIAL.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Muat ulang'
        TEXT_QUESTION         = 'Buang perubahan yang belum disimpan?'
        TEXT_BUTTON_1         = 'Buang'
        TEXT_BUTTON_2         = 'Batal'
        DEFAULT_BUTTON        = '2'
        DISPLAY_CANCEL_BUTTON = ' '
      IMPORTING
        ANSWER                = LV_ANS
      EXCEPTIONS
        OTHERS                = 1.
    IF LV_ANS <> '1'.
      RETURN.
    ENDIF.
  ENDIF.
  REFRESH: GT_MP_NEW, GT_MP_UPD.
  PERFORM MP_LOAD.
  PERFORM MP_REFRESH.
ENDFORM.                    "MP_RELOAD

* Cek T-code/Program, aturan sama dengan Create mode klasik
FORM MP_CHECK_CTX USING PV_TCODE TYPE ZMAP_TYPE-TCODE
                        PV_PROG  TYPE ZMAP_TYPE-PROG
                  CHANGING CV_MSG TYPE C.
  DATA: LV_TCODE TYPE TSTC-TCODE,
        LV_OBJ   TYPE TADIR-OBJ_NAME.

  CLEAR CV_MSG.
  IF PV_TCODE IS INITIAL AND PV_PROG IS INITIAL.
    CV_MSG = 'Isi T-code atau Program'.
    RETURN.
  ENDIF.
  IF PV_TCODE IS NOT INITIAL.
    SELECT SINGLE TCODE FROM TSTC INTO LV_TCODE
      WHERE TCODE = PV_TCODE.
    IF SY-SUBRC <> 0.
      CONCATENATE 'T-code' PV_TCODE 'tidak ada' INTO CV_MSG
        SEPARATED BY SPACE.
      RETURN.
    ENDIF.
  ENDIF.
  IF PV_PROG IS NOT INITIAL.
    SELECT SINGLE OBJ_NAME FROM TADIR INTO LV_OBJ
      WHERE OBJ_NAME = PV_PROG.
    IF SY-SUBRC <> 0.
      CONCATENATE 'Program' PV_PROG 'tidak ada' INTO CV_MSG
        SEPARATED BY SPACE.
    ENDIF.
  ENDIF.
ENDFORM.                    "MP_CHECK_CTX

* Tombol Baru: T-code/Program yang belum punya mapping
FORM MP_CTX_NEW.
  DATA: LT_F   TYPE STANDARD TABLE OF SVAL,
        LS_F   TYPE SVAL,
        LV_RC  TYPE C LENGTH 1,
        LV_MSG TYPE C LENGTH 80,
        LS_C   TYPE TY_MP_CTX,
        LS_G   TYPE TY_MP_GRP,
        LV_OK  TYPE C LENGTH 1.

  PERFORM MP_SYNC.
  LS_F-TABNAME   = 'ZMAP_TYPE'.
  LS_F-FIELDNAME = 'TCODE'.
  LS_F-FIELDTEXT = 'T-code'.
  APPEND LS_F TO LT_F.
  LS_F-FIELDNAME = 'PROG'.
  LS_F-FIELDTEXT = 'Program'.
  APPEND LS_F TO LT_F.
  CALL FUNCTION 'POPUP_GET_VALUES'
    EXPORTING
      POPUP_TITLE = 'Mapping untuk T-code / Program baru'
    IMPORTING
      RETURNCODE  = LV_RC
    TABLES
      FIELDS      = LT_F
    EXCEPTIONS
      OTHERS      = 1.
  IF SY-SUBRC <> 0 OR LV_RC = 'A'.
    RETURN.
  ENDIF.
  READ TABLE LT_F INTO LS_F WITH KEY FIELDNAME = 'TCODE'.
  LS_C-TCODE = LS_F-VALUE.
  READ TABLE LT_F INTO LS_F WITH KEY FIELDNAME = 'PROG'.
  LS_C-PROG = LS_F-VALUE.
  TRANSLATE: LS_C-TCODE TO UPPER CASE, LS_C-PROG TO UPPER CASE.
  PERFORM MP_CHECK_CTX USING LS_C-TCODE LS_C-PROG CHANGING LV_MSG.
  IF LV_MSG IS NOT INITIAL.
    MESSAGE LV_MSG TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.
  PERFORM MP_GRP_POPUP USING 'Type / Option untuk mapping baru'
                       CHANGING LS_G-TYPE LS_G-OPT LV_OK.
  IF LV_OK IS INITIAL.
    RETURN.
  ENDIF.
  READ TABLE GT_MP_CTX TRANSPORTING NO FIELDS
    WITH KEY TCODE = LS_C-TCODE PROG = LS_C-PROG.
  IF SY-SUBRC <> 0.
    PERFORM MP_CTX_TEXT CHANGING LS_C.
    INSERT LS_C INTO GT_MP_CTX INDEX 1.
  ENDIF.
  GS_MP_CTX = LS_C.
  GS_MP_GRP = LS_G.
  PERFORM MP_ROW_ADD.
ENDFORM.                    "MP_CTX_NEW

* Validasi semua baris baru, CV_FIRST = pesan error pertama
FORM MP_VALIDATE CHANGING CV_ERR TYPE I
                          CV_FIRST TYPE C.
  DATA: LV_DEL TYPE ZMAP_TYPE-DELETION,
        LV_MSG TYPE C LENGTH 80.
  FIELD-SYMBOLS: <N> TYPE TY_MP_ROW,
                 <T> TYPE TY_MP_ROW.

  CLEAR: CV_ERR, CV_FIRST.
  LOOP AT GT_MP_NEW ASSIGNING <N>.
    CLEAR: <N>-ERR, <N>-REMARK.
    PERFORM MP_CHECK_CTX USING <N>-TCODE <N>-PROG CHANGING LV_MSG.
    IF LV_MSG IS INITIAL.
      IF <N>-TYPE IS INITIAL.
        LV_MSG = 'Type wajib diisi'.
      ELSEIF <N>-VALUE IS INITIAL.
        LV_MSG = 'Value wajib diisi'.
      ELSE.
        SELECT SINGLE DELETION FROM ZMAP_TYPE INTO LV_DEL
          WHERE TCODE = <N>-TCODE AND PROG = <N>-PROG
            AND TYPE  = <N>-TYPE  AND OPT  = <N>-OPT
            AND VALUE = <N>-VALUE.
        IF SY-SUBRC = 0.
          IF LV_DEL = 'X'.
            LV_MSG = 'Sudah ada, berstatus hapus. Pakai Undelete'.
          ELSE.
            LV_MSG = 'Mapping ini sudah ada'.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
    IF LV_MSG IS INITIAL.
      LOOP AT GT_MP_NEW ASSIGNING <T>
        WHERE TCODE = <N>-TCODE AND PROG = <N>-PROG
          AND TYPE  = <N>-TYPE  AND OPT  = <N>-OPT
          AND VALUE = <N>-VALUE AND NEWID <> <N>-NEWID.
        LV_MSG = 'Kembar dengan baris baru lain'.
        EXIT.
      ENDLOOP.
    ENDIF.
    IF LV_MSG IS NOT INITIAL.
      <N>-ERR    = 'X'.
      <N>-REMARK = LV_MSG.
      ADD 1 TO CV_ERR.
      IF CV_FIRST IS INITIAL.
        CV_FIRST = LV_MSG.
*       Tampilkan T-code/Program yang error
        READ TABLE GT_MP_CTX INTO GS_MP_CTX
          WITH KEY TCODE = <N>-TCODE PROG = <N>-PROG.
      ENDIF.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "MP_VALIDATE

FORM MP_SAVE.
  DATA: LV_ERR   TYPE I,
        LV_FIRST TYPE C LENGTH 80,
        LV_N     TYPE C LENGTH 10,
        LV_ANS   TYPE C LENGTH 1,
        LV_SUM   TYPE C LENGTH 80,
        LV_MSG   TYPE C LENGTH 120.

  CLEAR GV_MP_MSG.
  PERFORM MP_SYNC.
  PERFORM MP_PURGE.
  IF GT_MP_NEW IS INITIAL AND GT_MP_UPD IS INITIAL.
    PERFORM MP_BUILD.
    PERFORM MP_REFRESH.
    MESSAGE 'Tidak ada perubahan untuk disimpan' TYPE 'S'.
    RETURN.
  ENDIF.

  PERFORM MP_SUMMARY CHANGING LV_SUM.
  PERFORM MP_VALIDATE CHANGING LV_ERR LV_FIRST.
  IF LV_ERR = 0 AND GT_MP_UPD IS NOT INITIAL.
    CONCATENATE 'Simpan perubahan:' LV_SUM INTO LV_MSG
      SEPARATED BY SPACE.
    CONCATENATE LV_MSG '?' INTO LV_MSG.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Simpan ke ZMAP_TYPE'
        TEXT_QUESTION         = LV_MSG
        TEXT_BUTTON_1         = 'Simpan'
        ICON_BUTTON_1         = 'ICON_SYSTEM_SAVE'
        TEXT_BUTTON_2         = 'Batal'
        DEFAULT_BUTTON        = '1'
        DISPLAY_CANCEL_BUTTON = ' '
      IMPORTING
        ANSWER                = LV_ANS
      EXCEPTIONS
        OTHERS                = 1.
    IF LV_ANS <> '1'.
      PERFORM MP_BUILD.
      PERFORM MP_REFRESH.
      RETURN.
    ENDIF.
  ENDIF.
  IF LV_ERR = 0.
    PERFORM MP_WRITE CHANGING LV_ERR LV_FIRST.
  ENDIF.
  IF LV_ERR > 0.
    ROLLBACK WORK.
    PERFORM MP_BUILD.
    PERFORM MP_REFRESH.
    WRITE LV_ERR TO LV_N LEFT-JUSTIFIED.
    CONCATENATE LV_N 'baris error, belum ada yang disimpan:' LV_FIRST
      INTO LV_MSG SEPARATED BY SPACE.
    MESSAGE LV_MSG TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  COMMIT WORK AND WAIT.
  REFRESH: GT_MP_NEW, GT_MP_UPD.
  PERFORM MP_LOAD.
  PERFORM MP_REFRESH.
  CONCATENATE 'Tersimpan ke ZMAP_TYPE:' LV_SUM INTO LV_MSG
    SEPARATED BY SPACE.
  GV_MP_MSG = LV_MSG.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "MP_SAVE

* Ringkasan: n baru, n diubah, n dihapus, n undelete
FORM MP_SUMMARY CHANGING CV_SUM TYPE C.
  DATA: LS_U  TYPE TY_MP_ROW,
        LS_A  TYPE ZMAP_TYPE,
        LV_NN TYPE I,
        LV_NU TYPE I,
        LV_ND TYPE I,
        LV_NA TYPE I.

  LV_NN = LINES( GT_MP_NEW ).
  LOOP AT GT_MP_UPD INTO LS_U.
    READ TABLE GT_MP_ALL INTO LS_A
      WITH KEY TCODE = LS_U-TCODE PROG = LS_U-PROG TYPE = LS_U-TYPE
               OPT = LS_U-OPT VALUE = LS_U-VALUE BINARY SEARCH.
    IF LS_U-DELETION = LS_A-DELETION.
      ADD 1 TO LV_NU.
    ELSEIF LS_U-DELETION = 'X'.
      ADD 1 TO LV_ND.
    ELSE.
      ADD 1 TO LV_NA.
    ENDIF.
  ENDLOOP.
  CLEAR CV_SUM.
  PERFORM MP_SUM_ADD USING LV_NN 'baru'     CHANGING CV_SUM.
  PERFORM MP_SUM_ADD USING LV_NU 'diubah'   CHANGING CV_SUM.
  PERFORM MP_SUM_ADD USING LV_ND 'dihapus'  CHANGING CV_SUM.
  PERFORM MP_SUM_ADD USING LV_NA 'undelete' CHANGING CV_SUM.
ENDFORM.                    "MP_SUMMARY

FORM MP_SUM_ADD USING PV_N TYPE I
                      PV_WORD TYPE C
                CHANGING CV_SUM TYPE C.
  DATA LV_T TYPE C LENGTH 30.

  IF PV_N = 0.
    RETURN.
  ENDIF.
  WRITE PV_N TO LV_T LEFT-JUSTIFIED.
  CONCATENATE LV_T PV_WORD INTO LV_T SEPARATED BY SPACE.
  IF CV_SUM IS INITIAL.
    CV_SUM = LV_T.
  ELSE.
    CONCATENATE CV_SUM ',' INTO CV_SUM.
    CONCATENATE CV_SUM LV_T INTO CV_SUM SEPARATED BY SPACE.
  ENDIF.
ENDFORM.                    "MP_SUM_ADD

* Tulis tanpa commit, commit/rollback di MP_SAVE
FORM MP_WRITE CHANGING CV_ERR TYPE I
                       CV_FIRST TYPE C.
  DATA: LS_DB   TYPE ZMAP_TYPE,
        LS_CUR  TYPE ZMAP_TYPE,
        LS_A    TYPE ZMAP_TYPE,
        LV_TERM TYPE ZMAP_TYPE-TERM1,
        LV_MSG  TYPE C LENGTH 80.
  FIELD-SYMBOLS <N> TYPE TY_MP_ROW.

  CALL FUNCTION 'TERMINAL_ID_GET'
    EXPORTING
      USERNAME = SY-UNAME
    IMPORTING
      TERMINAL = LV_TERM
    EXCEPTIONS
      OTHERS   = 1.

  LOOP AT GT_MP_NEW ASSIGNING <N>.
    CLEAR LS_DB.
    MOVE-CORRESPONDING <N> TO LS_DB.
    LS_DB-CPUDT = SY-DATUM.
    LS_DB-CPUTM = SY-UZEIT.
    LS_DB-USNAM = SY-UNAME.
    LS_DB-TERM1 = LV_TERM.
    INSERT ZMAP_TYPE FROM LS_DB.
    IF SY-SUBRC <> 0.
      LV_MSG = 'Gagal tambah ke ZMAP_TYPE'.
      EXIT.
    ENDIF.
  ENDLOOP.

  IF LV_MSG IS INITIAL.
    LOOP AT GT_MP_UPD ASSIGNING <N>.
      CLEAR: <N>-ERR, <N>-REMARK.
      READ TABLE GT_MP_ALL INTO LS_A
        WITH KEY TCODE = <N>-TCODE PROG = <N>-PROG TYPE = <N>-TYPE
                 OPT = <N>-OPT VALUE = <N>-VALUE BINARY SEARCH.
*     Tolak bila sesi lain sudah mengubah baris ini
      SELECT SINGLE FOR UPDATE * FROM ZMAP_TYPE INTO LS_CUR
        WHERE TCODE = <N>-TCODE AND PROG = <N>-PROG
          AND TYPE  = <N>-TYPE  AND OPT  = <N>-OPT
          AND VALUE = <N>-VALUE.
      IF SY-SUBRC <> 0 OR LS_CUR <> LS_A.
        LV_MSG = 'Sudah diubah sesi lain. Muat ulang dulu'.
        EXIT.
      ENDIF.
      LS_CUR-TEXT1    = <N>-TEXT1.
      LS_CUR-TEXT2    = <N>-TEXT2.
      LS_CUR-TEXT3    = <N>-TEXT3.
      LS_CUR-TEXT4    = <N>-TEXT4.
      LS_CUR-TEXT5    = <N>-TEXT5.
      LS_CUR-DELETION = <N>-DELETION.
      LS_CUR-AEDAT    = SY-DATUM.
      LS_CUR-PSOTM    = SY-UZEIT.
      LS_CUR-AENAM    = SY-UNAME.
      LS_CUR-TERM2    = LV_TERM.
      UPDATE ZMAP_TYPE FROM LS_CUR.
      IF SY-SUBRC <> 0.
        LV_MSG = 'Gagal ubah ZMAP_TYPE'.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDIF.

  IF LV_MSG IS NOT INITIAL.
    <N>-ERR    = 'X'.
    <N>-REMARK = LV_MSG.
    CV_FIRST   = LV_MSG.
    CV_ERR     = 1.
    READ TABLE GT_MP_CTX INTO GS_MP_CTX
      WITH KEY TCODE = <N>-TCODE PROG = <N>-PROG.
    CLEAR GS_MP_GRP.
    GS_MP_GRP-ALL = 'X'.
  ENDIF.
ENDFORM.                    "MP_WRITE

* Warna sama dengan ZQM001A: hijau muda = baru, kuning = diubah,
* hijau = dipilih. Dipilih + belum disimpan: baris kuning/hijau muda,
* sel nama tetap hijau.
FORM MP_MARK USING PV_NEW TYPE C
                   PV_UPD TYPE C
                   PV_SEL TYPE C
                   PV_FIELD TYPE C
             CHANGING CV_COLOR TYPE C
                      CV_INFO TYPE C
                      CT_CELL TYPE LVC_T_SCOL.
  DATA LS_CELL TYPE LVC_S_SCOL.

  CLEAR: CV_COLOR, CV_INFO, CT_CELL.
  IF PV_NEW = 'X' AND PV_UPD = 'X'.
    CV_COLOR = 'C300'.
    CV_INFO  = 'Baru & Ubah'.
  ELSEIF PV_UPD = 'X'.
    CV_COLOR = 'C300'.
    CV_INFO  = 'Ubah (blm simpan)'.
  ELSEIF PV_NEW = 'X'.
    CV_COLOR = 'C500'.
    CV_INFO  = 'Baru (blm simpan)'.
  ENDIF.
  IF PV_SEL <> 'X'.
    RETURN.
  ENDIF.
  IF CV_COLOR IS INITIAL.
    CV_COLOR = 'C510'.
  ELSE.
    LS_CELL-FNAME     = PV_FIELD.
    LS_CELL-COLOR-COL = 5.
    LS_CELL-COLOR-INT = 1.
    APPEND LS_CELL TO CT_CELL.
  ENDIF.
ENDFORM.                    "MP_MARK

FORM MP_LEGEND.
  TYPES: BEGIN OF LTY_LEG,
           WARNA    TYPE C LENGTH 12,
           ARTI     TYPE C LENGTH 70,
           ROWCOLOR TYPE C LENGTH 4,
         END OF LTY_LEG.
  DATA: LT_LEG  TYPE STANDARD TABLE OF LTY_LEG,
        LS_LEG  TYPE LTY_LEG,
        LT_FC   TYPE LVC_T_FCAT,
        LS_FC   TYPE LVC_S_FCAT,
        LS_LAYO TYPE LVC_S_LAYO.

  DEFINE _MP_LG.
    LS_LEG-WARNA    = &1.
    LS_LEG-ARTI     = &2.
    LS_LEG-ROWCOLOR = &3.
    APPEND LS_LEG TO LT_LEG.
  END-OF-DEFINITION.
  _MP_LG 'Hijau muda' 'Baru, belum disimpan' 'C500'.
  _MP_LG 'Kuning'
         'Diubah, ditandai hapus, atau undelete, belum disimpan' 'C300'.
  _MP_LG 'Merah' 'Berstatus hapus' 'C600'.
  _MP_LG 'Merah tua' 'Error saat Simpan, lihat kolom Keterangan'
         'C610'.
  _MP_LG 'Hijau' 'T-code/Program atau Type/Option yang dipilih' 'C510'.

  LS_FC-FIELDNAME = 'WARNA'.
  LS_FC-COLTEXT   = 'Warna'.
  LS_FC-OUTPUTLEN = 12.
  APPEND LS_FC TO LT_FC.
  LS_FC-FIELDNAME = 'ARTI'.
  LS_FC-COLTEXT   = 'Arti'.
  LS_FC-OUTPUTLEN = 60.
  APPEND LS_FC TO LT_FC.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-NO_ROWMARK = 'X'.
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      I_CALLBACK_PROGRAM    = SY-REPID
      I_GRID_TITLE          = 'Legenda warna'
      IS_LAYOUT_LVC         = LS_LAYO
      IT_FIELDCAT_LVC       = LT_FC
      I_SCREEN_START_COLUMN = 10
      I_SCREEN_START_LINE   = 4
      I_SCREEN_END_COLUMN   = 95
      I_SCREEN_END_LINE     = 13
    TABLES
      T_OUTTAB              = LT_LEG
    EXCEPTIONS
      OTHERS                = 1.
ENDFORM.                    "MP_LEGEND

* Type/Option di baris kursor panel bawah, selain itu yang dipilih
FORM MP_GRP_SEL CHANGING CS_G TYPE TY_MP_GRP.
  DATA: LV_ROW TYPE I,
        LT_ROW TYPE LVC_T_ROW,
        LS_ROW TYPE LVC_S_ROW.

  CS_G = GS_MP_GRP.
  GO_MP_GRP->GET_SELECTED_ROWS( IMPORTING ET_INDEX_ROWS = LT_ROW ).
  READ TABLE LT_ROW INTO LS_ROW INDEX 1.
  IF SY-SUBRC = 0.
    LV_ROW = LS_ROW-INDEX.
  ELSE.
    GO_MP_GRP->GET_CURRENT_CELL( IMPORTING E_ROW = LV_ROW ).
  ENDIF.
  IF LV_ROW > 0.
    READ TABLE GT_MP_GRP INTO CS_G INDEX LV_ROW.
  ENDIF.
  IF CS_G-ALL = 'X'.
    CLEAR CS_G.
    CS_G-ALL = 'X'.
    MESSAGE 'Pilih satu Type/Option dulu, bukan (SEMUA)' TYPE 'S'
      DISPLAY LIKE 'W'.
  ENDIF.
ENDFORM.                    "MP_GRP_SEL

* Popup Type/Option, CV_OK = X bila diisi
FORM MP_GRP_POPUP USING PV_TITLE TYPE C
                  CHANGING CV_TYPE TYPE ZMAP_TYPE-TYPE
                           CV_OPT  TYPE ZMAP_TYPE-OPT
                           CV_OK   TYPE C.
  DATA: LT_F  TYPE STANDARD TABLE OF SVAL,
        LS_F  TYPE SVAL,
        LV_RC TYPE C LENGTH 1.

  CLEAR CV_OK.
  LS_F-TABNAME   = 'ZMAP_TYPE'.
  LS_F-FIELDNAME = 'TYPE'.
  LS_F-FIELDTEXT = 'Type'.
  LS_F-VALUE     = CV_TYPE.
  APPEND LS_F TO LT_F.
  LS_F-FIELDNAME = 'OPT'.
  LS_F-FIELDTEXT = 'Option'.
  LS_F-VALUE     = CV_OPT.
  APPEND LS_F TO LT_F.
  CALL FUNCTION 'POPUP_GET_VALUES'
    EXPORTING
      POPUP_TITLE = PV_TITLE
    IMPORTING
      RETURNCODE  = LV_RC
    TABLES
      FIELDS      = LT_F
    EXCEPTIONS
      OTHERS      = 1.
  IF SY-SUBRC <> 0 OR LV_RC = 'A'.
    RETURN.
  ENDIF.
  READ TABLE LT_F INTO LS_F WITH KEY FIELDNAME = 'TYPE'.
  CV_TYPE = LS_F-VALUE.
  READ TABLE LT_F INTO LS_F WITH KEY FIELDNAME = 'OPT'.
  CV_OPT = LS_F-VALUE.
  TRANSLATE: CV_TYPE TO UPPER CASE, CV_OPT TO UPPER CASE.
  IF CV_TYPE IS INITIAL.
    MESSAGE 'Type wajib diisi' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.
  CV_OK = 'X'.
ENDFORM.                    "MP_GRP_POPUP

FORM MP_GRP_ADD.
  DATA: LV_TYPE TYPE ZMAP_TYPE-TYPE,
        LV_OPT  TYPE ZMAP_TYPE-OPT,
        LV_OK   TYPE C LENGTH 1.

  PERFORM MP_SYNC.
  PERFORM MP_GRP_POPUP USING 'Type / Option baru'
                       CHANGING LV_TYPE LV_OPT LV_OK.
  IF LV_OK IS INITIAL.
    RETURN.
  ENDIF.
  CLEAR GS_MP_GRP.
  GS_MP_GRP-TYPE = LV_TYPE.
  GS_MP_GRP-OPT  = LV_OPT.
  PERFORM MP_ROW_ADD.
ENDFORM.                    "MP_GRP_ADD

FORM MP_GRP_EDIT.
  DATA: LS_G    TYPE TY_MP_GRP,
        LV_TYPE TYPE ZMAP_TYPE-TYPE,
        LV_OPT  TYPE ZMAP_TYPE-OPT,
        LV_OK   TYPE C LENGTH 1.

  PERFORM MP_SYNC.
  PERFORM MP_GRP_SEL CHANGING LS_G.
  IF LS_G-ALL = 'X'.
    RETURN.
  ENDIF.
  LV_TYPE = LS_G-TYPE.
  LV_OPT  = LS_G-OPT.
  PERFORM MP_GRP_POPUP USING 'Ganti nama Type / Option'
                       CHANGING LV_TYPE LV_OPT LV_OK.
  IF LV_OK IS INITIAL OR
     ( LV_TYPE = LS_G-TYPE AND LV_OPT = LS_G-OPT ).
    RETURN.
  ENDIF.
  PERFORM MP_GRP_RENAME USING LS_G-TYPE LS_G-OPT LV_TYPE LV_OPT.
  CLEAR GS_MP_GRP.
  GS_MP_GRP-TYPE = LV_TYPE.
  GS_MP_GRP-OPT  = LV_OPT.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
ENDFORM.                    "MP_GRP_EDIT

* Type/Option adalah kunci tabel: nama baru = baris baru,
* baris lama ditandai hapus supaya bisa di-undelete
FORM MP_GRP_RENAME USING PV_TYPE TYPE ZMAP_TYPE-TYPE
                         PV_OPT  TYPE ZMAP_TYPE-OPT
                         PV_NTYPE TYPE ZMAP_TYPE-TYPE
                         PV_NOPT  TYPE ZMAP_TYPE-OPT.
  DATA: LS_A TYPE ZMAP_TYPE,
        LS_R TYPE TY_MP_ROW,
        LS_N TYPE TY_MP_ROW.
  FIELD-SYMBOLS <N> TYPE TY_MP_ROW.

  LOOP AT GT_MP_NEW ASSIGNING <N>
    WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG
      AND TYPE = PV_TYPE AND OPT = PV_OPT.
    <N>-TYPE = PV_NTYPE.
    <N>-OPT  = PV_NOPT.
    CLEAR: <N>-ERR, <N>-REMARK.
  ENDLOOP.
  LOOP AT GT_MP_ALL INTO LS_A
    WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG
      AND TYPE = PV_TYPE AND OPT = PV_OPT.
    PERFORM MP_CURRENT USING LS_A CHANGING LS_R.
    IF LS_R-DELETION = 'X'.
      CONTINUE.
    ENDIF.
    CLEAR LS_N.
    ADD 1 TO GV_MP_ID.
    LS_N-NEWID = GV_MP_ID.
    LS_N-TCODE = LS_R-TCODE.
    LS_N-PROG  = LS_R-PROG.
    LS_N-TYPE  = PV_NTYPE.
    LS_N-OPT   = PV_NOPT.
    LS_N-VALUE = LS_R-VALUE.
    LS_N-TEXT1 = LS_R-TEXT1.
    LS_N-TEXT2 = LS_R-TEXT2.
    LS_N-TEXT3 = LS_R-TEXT3.
    LS_N-TEXT4 = LS_R-TEXT4.
    LS_N-TEXT5 = LS_R-TEXT5.
    APPEND LS_N TO GT_MP_NEW.
*   Baris lama: hapus saja, teksnya tetap nilai tersimpan
    CLEAR LS_R.
    MOVE-CORRESPONDING LS_A TO LS_R.
    LS_R-DELETION = 'X'.
    PERFORM MP_STAGE USING LS_R.
  ENDLOOP.
ENDFORM.                    "MP_GRP_RENAME

* Nilai baris saat ini = tersimpan + perubahan yang belum disimpan
FORM MP_CURRENT USING PS_A TYPE ZMAP_TYPE
                CHANGING CS_R TYPE TY_MP_ROW.
  READ TABLE GT_MP_UPD INTO CS_R
    WITH KEY TCODE = PS_A-TCODE PROG = PS_A-PROG TYPE = PS_A-TYPE
             OPT = PS_A-OPT VALUE = PS_A-VALUE.
  IF SY-SUBRC <> 0.
    CLEAR CS_R.
    MOVE-CORRESPONDING PS_A TO CS_R.
  ENDIF.
ENDFORM.                    "MP_CURRENT

FORM MP_GRP_ACTION USING PV_UCOMM TYPE SY-UCOMM.
  DATA: LS_G   TYPE TY_MP_GRP,
        LV_CNT TYPE I.

  PERFORM MP_SYNC.
  PERFORM MP_GRP_SEL CHANGING LS_G.
  IF LS_G-ALL = 'X'.
    RETURN.
  ENDIF.
  PERFORM MP_GRP_APPLY USING PV_UCOMM LS_G-TYPE LS_G-OPT
                       CHANGING LV_CNT.
  IF LV_CNT = 0.
    MESSAGE 'Tidak ada baris yang perlu diproses' TYPE 'S'
      DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  GS_MP_GRP = LS_G.
  PERFORM MP_BUILD.
  PERFORM MP_REFRESH.
ENDFORM.                    "MP_GRP_ACTION

* MG_DEL hapus, MG_UND undelete, MG_CAN batalkan satu Type/Option
FORM MP_GRP_APPLY USING PV_UCOMM TYPE SY-UCOMM
                        PV_TYPE TYPE ZMAP_TYPE-TYPE
                        PV_OPT  TYPE ZMAP_TYPE-OPT
                  CHANGING CV_CNT TYPE I.
  DATA: LS_A   TYPE ZMAP_TYPE,
        LS_R   TYPE TY_MP_ROW,
        LV_DEL TYPE C LENGTH 1,
        LV_N   TYPE I.

  LV_N = LINES( GT_MP_NEW ).
  IF PV_UCOMM <> 'MG_UND'.
    DELETE GT_MP_NEW
      WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG
        AND TYPE = PV_TYPE AND OPT = PV_OPT.
  ENDIF.
  CV_CNT = LV_N - LINES( GT_MP_NEW ).

  IF PV_UCOMM = 'MG_CAN'.
    LV_N = LINES( GT_MP_UPD ).
    DELETE GT_MP_UPD
      WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG
        AND TYPE = PV_TYPE AND OPT = PV_OPT.
    CV_CNT = CV_CNT + LV_N - LINES( GT_MP_UPD ).
    RETURN.
  ENDIF.

  IF PV_UCOMM = 'MG_DEL'.
    LV_DEL = 'X'.
  ENDIF.
  LOOP AT GT_MP_ALL INTO LS_A
    WHERE TCODE = GS_MP_CTX-TCODE AND PROG = GS_MP_CTX-PROG
      AND TYPE = PV_TYPE AND OPT = PV_OPT.
    PERFORM MP_CURRENT USING LS_A CHANGING LS_R.
    IF LS_R-DELETION <> LV_DEL.
      LS_R-DELETION = LV_DEL.
      PERFORM MP_STAGE USING LS_R.
      ADD 1 TO CV_CNT.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "MP_GRP_APPLY