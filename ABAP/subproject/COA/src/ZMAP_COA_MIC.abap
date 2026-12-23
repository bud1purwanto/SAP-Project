*&---------------------------------------------------------------------*
*& Report     :  ZMAP_COA_MIC (TCode ZQM001A - Mapping COA)            *
*& Appl. Area :  QM / MM                                               *
*& Created by :  J. Budi                                               *
*& Created on :  23 Mei 2022 (Updated for COA Mapping)                 *
*&---------------------------------------------------------------------*

REPORT  ZMAP_COA_MIC.

TABLES: ZMAP_COA, KNA1, SSCRFIELDS.

TYPE-POOLS: ICON, SLIS.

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
        INCLUDE STRUCTURE ZMAP_COA.
DATA: NAME1 LIKE KNA1-NAME1.
DATA: ATWTB LIKE CAWNT-ATWTB.
DATA: CREATED1 TYPE C LENGTH 50.
DATA: CREATED2 TYPE C LENGTH 50.
DATA: BOX(1).
DATA: REMARK(100).
DATA: LINE_COLOR TYPE C LENGTH 4.
DATA: CELLCOL TYPE LVC_T_SCOL.   "16/12/2026: warna sel (Upload Edit)
DATA: UE_REJ(1).                 "16/12/2026: X = ditolak saat preview
DATA: END OF ITAB.

DATA: IT_CHAR     TYPE STANDARD TABLE OF ZMAP_COA.
DATA: ITAB_TEMP   LIKE ITAB OCCURS 0 WITH HEADER LINE.

* >>> NEW CODE: Internal table untuk upload notepad
DATA: BEGIN OF IT_UPLOAD OCCURS 0,
        MATNR       TYPE ZMAP_COA-MATNR,
        MIC         TYPE ZMAP_COA-MIC,
        MIC_DESC    TYPE ZMAP_COA-MIC_DESC,
        LOWER_LIMIT TYPE ZMAP_COA-LOWER_LIMIT,
        UPPER_LIMIT TYPE ZMAP_COA-UPPER_LIMIT,
        UOM         TYPE ZMAP_COA-UOM,
        KUNNR       TYPE ZMAP_COA-KUNNR,
        METHOD      TYPE ZMAP_COA-METHOD,
        MAPPING     TYPE ZMAP_COA-MAPPING,
        SEQ_NO      TYPE ZMAP_COA-SEQ_NO,
      END OF IT_UPLOAD.
* <<< END OF NEW CODE

DATA: V_MSG       TYPE STRING,
      V_ANS(5)    TYPE C,
      V_ERR       TYPE C LENGTH 4 VALUE 'C600',
      V_OK        TYPE C LENGTH 4.


*======================================================================*
* MODE BARU - tipe & data
*======================================================================*
TYPES: BEGIN OF TY_NV_ALL.
        INCLUDE TYPE ZMAP_COA.
TYPES:   ROWID  TYPE I,
         NAME1  TYPE KNA1-NAME1,
         PANEL  TYPE C LENGTH 1,    " I = MIC umum, K = customer khusus
         STAT   TYPE C LENGTH 1,    " ' ' asli, N baru, U berubah
         ERR    TYPE C LENGTH 1,
         REMARK TYPE C LENGTH 100,
       END OF TY_NV_ALL.

TYPES: BEGIN OF TY_NV_V,
         ROWID       TYPE I,
         SEQ_NO      TYPE ZMAP_COA-SEQ_NO,
         KUNNR       TYPE ZMAP_COA-KUNNR,
         NAME1       TYPE KNA1-NAME1,
         MIC         TYPE ZMAP_COA-MIC,
         MIC_DESC    TYPE ZMAP_COA-MIC_DESC,
         LOWER_LIMIT TYPE ZMAP_COA-LOWER_LIMIT,
         UPPER_LIMIT TYPE ZMAP_COA-UPPER_LIMIT,
         UOM         TYPE ZMAP_COA-UOM,
         METHOD      TYPE ZMAP_COA-METHOD,
         MAPPING     TYPE ZMAP_COA-MAPPING,
         DELETION    TYPE ZMAP_COA-DELETION,
         STAT        TYPE C LENGTH 1,
         REMARK      TYPE C LENGTH 100,
         NOTE        TYPE C LENGTH 60,
         ROWCOLOR    TYPE C LENGTH 4,
         CELLSTYLE   TYPE LVC_T_STYL,
         CELLCOL     TYPE LVC_T_SCOL,
       END OF TY_NV_V.

TYPES: BEGIN OF TY_NV_MAT,
         MATNR    TYPE ZMAP_COA-MATNR,
         MAKTX    TYPE MAKT-MAKTX,
         N_MIC    TYPE I,
         N_CST    TYPE I,
         N_TOT    TYPE I,
         N_DEL    TYPE I,
         N_CHG    TYPE I,
         INFO     TYPE C LENGTH 20,
         ROWCOLOR TYPE C LENGTH 4,
       END OF TY_NV_MAT.

TYPES: TY_NV_T_V  TYPE STANDARD TABLE OF TY_NV_V WITH DEFAULT KEY,
       TY_NV_T_ID TYPE STANDARD TABLE OF I WITH DEFAULT KEY.

* Ringkasan 1 baris per customer (panel bawah); KUNNR kosong = baris UMUM
TYPES: BEGIN OF TY_NV_CSUM,
         KUNNR    TYPE ZMAP_COA-KUNNR,
         NAME1    TYPE KNA1-NAME1,
         N_PRT    TYPE I,
         N_DIFF   TYPE I,
         N_EXTRA  TYPE I,
         N_MISS   TYPE I,
         INFO     TYPE C LENGTH 16,
         ROWCOLOR TYPE C LENGTH 4,
         F_CHG    TYPE C LENGTH 1,
         F_NEW    TYPE C LENGTH 1,
         F_UPD    TYPE C LENGTH 1,
         F_ERR    TYPE C LENGTH 1,
         CELLCOL  TYPE LVC_T_SCOL,
       END OF TY_NV_CSUM.

TYPES: TY_NV_T_ALL TYPE STANDARD TABLE OF TY_NV_ALL WITH DEFAULT KEY,
       TY_NV_T_CS  TYPE STANDARD TABLE OF TY_NV_CSUM WITH DEFAULT KEY.

TYPES: BEGIN OF TY_NV_PICK_CST,
         SEL      TYPE C LENGTH 1,
         KUNNR    TYPE KNA1-KUNNR,
         NAME1    TYPE KNA1-NAME1,
         STRAS    TYPE KNA1-STRAS,
         ORT01    TYPE KNA1-ORT01,
         LAND1    TYPE KNA1-LAND1,
         ROWCOLOR TYPE C LENGTH 4,
       END OF TY_NV_PICK_CST.

TYPES: BEGIN OF TY_NV_PICK_MIC,
         SEL         TYPE C LENGTH 1,
         SEQ_NO      TYPE ZMAP_COA-SEQ_NO,
         MIC         TYPE ZMAP_COA-MIC,
         MIC_DESC    TYPE ZMAP_COA-MIC_DESC,
         LOWER_LIMIT TYPE ZMAP_COA-LOWER_LIMIT,
         UPPER_LIMIT TYPE ZMAP_COA-UPPER_LIMIT,
         UOM         TYPE ZMAP_COA-UOM,
         METHOD      TYPE ZMAP_COA-METHOD,
         MAPPING     TYPE ZMAP_COA-MAPPING,
         ROWCOLOR    TYPE C LENGTH 4,
       END OF TY_NV_PICK_MIC.

TYPES: BEGIN OF TY_NV_PICK_QPMK,
         SEL       TYPE C LENGTH 1,
         PRIO      TYPE N LENGTH 1,
         SUMBER    TYPE C LENGTH 16,
         MKMNR     TYPE QPMK-MKMNR,
         KURZTEXT  TYPE QPMT-KURZTEXT,
         REF_MATNR TYPE C LENGTH 24,
         UOM       TYPE ZMAP_COA-UOM,
         METHOD    TYPE ZMAP_COA-METHOD,
         MAPPING   TYPE ZMAP_COA-MAPPING,
         ZAEHLER   TYPE QPMK-ZAEHLER,
         SEQ_NO      TYPE ZMAP_COA-SEQ_NO,
         LOWER_LIMIT TYPE ZMAP_COA-LOWER_LIMIT,
         UPPER_LIMIT TYPE ZMAP_COA-UPPER_LIMIT,
         ROWCOLOR  TYPE C LENGTH 4,
       END OF TY_NV_PICK_QPMK.

TYPES: BEGIN OF TY_NV_PRV,
         STATUS      TYPE C LENGTH 13,
         SEQ_NO      TYPE ZMAP_COA-SEQ_NO,
         MIC         TYPE ZMAP_COA-MIC,
         MIC_DESC    TYPE ZMAP_COA-MIC_DESC,
         LOWER_LIMIT TYPE ZMAP_COA-LOWER_LIMIT,
         UPPER_LIMIT TYPE ZMAP_COA-UPPER_LIMIT,
         UOM         TYPE ZMAP_COA-UOM,
         METHOD      TYPE ZMAP_COA-METHOD,
         MAPPING     TYPE ZMAP_COA-MAPPING,
         NOTE        TYPE C LENGTH 60,
         ROWCOLOR    TYPE C LENGTH 4,
       END OF TY_NV_PRV.

* ACT: N=baru, U=ubah, S=sama, X=dilewati, E=error
TYPES: BEGIN OF TY_NV_UPL_PRV,
         SEL         TYPE C LENGTH 1,
         ACT         TYPE C LENGTH 1,
         AKSI        TYPE C LENGTH 9,
         MATNR       TYPE ZMAP_COA-MATNR,
         KUNNR       TYPE ZMAP_COA-KUNNR,
         NAME1       TYPE KNA1-NAME1,
         SEQ_NO      TYPE ZMAP_COA-SEQ_NO,
         MIC         TYPE ZMAP_COA-MIC,
         MIC_DESC    TYPE ZMAP_COA-MIC_DESC,
         LOWER_LIMIT TYPE ZMAP_COA-LOWER_LIMIT,
         UPPER_LIMIT TYPE ZMAP_COA-UPPER_LIMIT,
         UOM         TYPE ZMAP_COA-UOM,
         METHOD      TYPE ZMAP_COA-METHOD,
         MAPPING     TYPE ZMAP_COA-MAPPING,
         REMARK      TYPE C LENGTH 100,
         ROWID_TGT   TYPE I,
         ROWCOLOR    TYPE C LENGTH 4,
         CELLCOL     TYPE LVC_T_SCOL,
         CELLSTYLE   TYPE LVC_T_STYL,
       END OF TY_NV_UPL_PRV,
       TY_NV_T_UPL_PRV TYPE STANDARD TABLE OF TY_NV_UPL_PRV
                       WITH DEFAULT KEY.

TYPES: BEGIN OF TY_NV_F4HDR,
         POS   TYPE I,
         TITLE TYPE C LENGTH 20,
         LEN   TYPE I,
       END OF TY_NV_F4HDR,
       BEGIN OF TY_NV_F4PL,
         WERKS      TYPE MAPL-WERKS,
         PLNNR      TYPE PLMK-PLNNR,
         PLNAL      TYPE MAPL-PLNAL,
         PLNKN      TYPE PLMK-PLNKN,
         MERKNR     TYPE PLMK-MERKNR,
         ZAEHL      TYPE PLMK-ZAEHL,
         GUELTIGAB  TYPE PLMK-GUELTIGAB,
         LOEKZ      TYPE PLMK-LOEKZ,
         MKVERSION  TYPE PLMK-MKVERSION,
         STEUERKZ   TYPE PLMK-STEUERKZ,
         STELLEN    TYPE PLMK-STELLEN,
         TOLERANZUN TYPE PLMK-TOLERANZUN,
         TOLERANZOB TYPE PLMK-TOLERANZOB,
         MASSEINHSW TYPE PLMK-MASSEINHSW,
         KURZTEXT   TYPE PLMK-KURZTEXT,
       END OF TY_NV_F4PL,
       BEGIN OF TY_NV_F4QM,
         PRIO       TYPE N LENGTH 1,
         ZAEHLER    TYPE QPMK-ZAEHLER,
         MKMNR      TYPE QPMK-MKMNR,
         VERSION    TYPE QPMK-VERSION,
         GUELTIGAB  TYPE QPMK-GUELTIGAB,
         LOEKZ      TYPE QPMK-LOEKZ,
         STEUERKZ   TYPE QPMK-STEUERKZ,
         STELLEN    TYPE QPMK-STELLEN,
         MASSEINHSW TYPE QPMK-MASSEINHSW,
         TOLERANZUN TYPE QPMK-TOLERANZUN,
         TOLERANZOB TYPE QPMK-TOLERANZOB,
       END OF TY_NV_F4QM,
       TY_NV_T_F4PL TYPE STANDARD TABLE OF TY_NV_F4PL,
       TY_NV_T_F4QM TYPE STANDARD TABLE OF TY_NV_F4QM.

TYPES: BEGIN OF TY_NV_HISTORY,
         MATNR  TYPE ZMAP_COA-MATNR,
         MIC    TYPE ZMAP_COA-MIC,
         KUNNR  TYPE ZMAP_COA-KUNNR,
         BEFORE TYPE ZMAP_COA,
         AFTER  TYPE ZMAP_COA,
         IS_NEW TYPE C LENGTH 1,
       END OF TY_NV_HISTORY,
       TY_NV_T_HISTORY TYPE HASHED TABLE OF TY_NV_HISTORY
         WITH UNIQUE KEY MATNR MIC KUNNR,
       BEGIN OF TY_NV_REVIEW,
         MATNR TYPE ZMAP_COA-MATNR,
         CTX   TYPE C LENGTH 10,
         MIC   TYPE ZMAP_COA-MIC,
         AKSI  TYPE C LENGTH 18,
         FIELD TYPE C LENGTH 16,
         OLD   TYPE C LENGTH 43,
         NEW   TYPE C LENGTH 43,
         COLORS TYPE LVC_T_SCOL,
       END OF TY_NV_REVIEW,
       TY_NV_T_REVIEW TYPE STANDARD TABLE OF TY_NV_REVIEW,
       BEGIN OF TY_NV_RESTORE,
         ROWID  TYPE I,
         TARGET TYPE ZMAP_COA,
         REMOVE TYPE C LENGTH 1,
         DIRTY  TYPE C LENGTH 1,
       END OF TY_NV_RESTORE.

DATA: GT_NV_BASE TYPE HASHED TABLE OF ZMAP_COA
        WITH UNIQUE KEY MATNR MIC KUNNR,
      GT_NV_HISTORY TYPE TY_NV_T_HISTORY,
      GV_NV_REVIEW_OK TYPE C.

DATA: GT_NV_ALL   TYPE STANDARD TABLE OF TY_NV_ALL,
      GT_NV_MAT   TYPE STANDARD TABLE OF TY_NV_MAT,
      GT_NV_MIC   TYPE TY_NV_T_V,
      GT_NV_CSUM  TYPE TY_NV_T_CS,
      GT_NV_F4HDR TYPE STANDARD TABLE OF TY_NV_F4HDR,
      GV_NV_MAT   TYPE ZMAP_COA-MATNR,
      GV_NV_ROWID TYPE I,
      GV_NV_SELID TYPE I,
      GV_NV_DIRTY TYPE C LENGTH 1,
      GV_NV_RO    TYPE C LENGTH 1,
      GV_NV_LOCKED TYPE C LENGTH 1,
      GV_NV_LOCKBY TYPE SY-UNAME,
      GV_NV_CTX    TYPE ZMAP_COA-KUNNR,
      GV_NV_GCHG   TYPE C LENGTH 1,
      GV_NV_TBST   TYPE C LENGTH 1.

CLASS LCL_NV_HANDLER DEFINITION DEFERRED.

DATA: GO_NV_DOCK   TYPE REF TO CL_GUI_DOCKING_CONTAINER,
      GO_NV_SPL1   TYPE REF TO CL_GUI_SPLITTER_CONTAINER,
      GO_NV_SPL2   TYPE REF TO CL_GUI_SPLITTER_CONTAINER,
      GO_NV_GRID_M TYPE REF TO CL_GUI_ALV_GRID,
      GO_NV_GRID_I TYPE REF TO CL_GUI_ALV_GRID,
      GO_NV_GRID_K TYPE REF TO CL_GUI_ALV_GRID,
      GO_NV_HND    TYPE REF TO LCL_NV_HANDLER.

*----------------------------------------------------------------------*
* Pilihan mode (lama / baru)
*----------------------------------------------------------------------*
* Akses Panel Terpadu lewat menu Goto -> Panel Terpadu (status SEL1000)

SELECTION-SCREEN BEGIN OF BLOCK BLK0 WITH FRAME TITLE TEXT-001.



* 16/12/2026: menu dikelompokkan per kebutuhan + Upload Edit (no.24)
SELECTION-SCREEN COMMENT /1(40) C_ADD.
PARAMETERS : R_UPL RADIOBUTTON GROUP R_UP USER-COMMAND AC DEFAULT 'X' MODIF ID OLD, " >>> NEW CODE: Radiobutton Upload
             R_CRT RADIOBUTTON GROUP R_UP MODIF ID OLD.
SELECTION-SCREEN SKIP 1.
SELECTION-SCREEN COMMENT /1(40) C_CHG.
PARAMETERS : R_UPE RADIOBUTTON GROUP R_UP MODIF ID OLD,
             R_EDT RADIOBUTTON GROUP R_UP MODIF ID OLD.
SELECTION-SCREEN SKIP 1.
SELECTION-SCREEN COMMENT /1(40) C_DSP.
PARAMETERS : R_DSP RADIOBUTTON GROUP R_UP MODIF ID OLD.
SELECTION-SCREEN END OF BLOCK BLK0.

* >>> NEW CODE: Parameter untuk file upload
SELECTION-SCREEN BEGIN OF BLOCK BLK_UPL WITH FRAME TITLE TEXT-UPL.
PARAMETERS : P_FILE TYPE RLGRAP-FILENAME MODIF ID UPL.
SELECTION-SCREEN SKIP 1.
SELECTION-SCREEN PUSHBUTTON /33(35) TEMPL USER-COMMAND TEMPL MODIF ID UPL.
SELECTION-SCREEN END OF BLOCK BLK_UPL.
* <<< END OF NEW CODE

SELECTION-SCREEN BEGIN OF BLOCK BLK1 WITH FRAME TITLE TEXT-002.
SELECT-OPTIONS: P_MATNR FOR ZMAP_COA-MATNR  MODIF ID PRM.
SELECT-OPTIONS: P_MIC   FOR ZMAP_COA-MIC    MODIF ID PRM.
SELECT-OPTIONS: P_DESC  FOR ZMAP_COA-MIC_DESC MODIF ID PRM.
SELECT-OPTIONS: P_UOM   FOR ZMAP_COA-UOM    MODIF ID PRM.
SELECT-OPTIONS: P_KUNNR FOR ZMAP_COA-KUNNR  MODIF ID PRM.
SELECT-OPTIONS: P_METH  FOR ZMAP_COA-METHOD MODIF ID PRM.
SELECT-OPTIONS: P_MAP   FOR ZMAP_COA-MAPPING MODIF ID PRM.
SELECTION-SCREEN END OF BLOCK BLK1.

SELECTION-SCREEN BEGIN OF BLOCK BLK2 WITH FRAME TITLE TEXT-003.
PARAMETER: R_MATNR RADIOBUTTON GROUP RB DEFAULT 'X' MODIF ID PRM.
PARAMETER: R_MIC   RADIOBUTTON GROUP RB MODIF ID PRM.
PARAMETER: R_KUNNR RADIOBUTTON GROUP RB MODIF ID PRM.
SELECTION-SCREEN END OF BLOCK BLK2.

SELECTION-SCREEN BEGIN OF BLOCK BLK3 WITH FRAME TITLE TEXT-004.
PARAMETER: R_DEL AS CHECKBOX DEFAULT 'X' MODIF ID DEL.
SELECTION-SCREEN END OF BLOCK BLK3.

* Mode baru: layar maintenance (container ALV 3 panel)
SELECTION-SCREEN BEGIN OF SCREEN 9000 TITLE T9000.
SELECTION-SCREEN FUNCTION KEY 1.
SELECTION-SCREEN FUNCTION KEY 2.
SELECTION-SCREEN FUNCTION KEY 3.
SELECTION-SCREEN FUNCTION KEY 4.
SELECTION-SCREEN FUNCTION KEY 5.
SELECTION-SCREEN COMMENT /1(79) NVHINT.
SELECTION-SCREEN END OF SCREEN 9000.

* >>> NEW CODE: F4 Help untuk File Path
AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_FILE.
  CALL FUNCTION 'F4_FILENAME'
    EXPORTING
      PROGRAM_NAME  = SY-CPROG
      DYNPRO_NUMBER = SY-DYNNR
      FIELD_NAME    = 'P_FILE'
    IMPORTING
      FILE_NAME     = P_FILE.
* <<< END OF NEW CODE

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_MATNR-LOW.
  PERFORM F_HELP USING 'Material Help List' 'P_MATNR' 'MATNR'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_MIC-LOW.
  PERFORM F_HELP USING 'MIC Help List' 'P_MIC' 'MIC'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_DESC-LOW.
  PERFORM F_HELP USING 'MIC Description Help List' 'P_DESC' 'MIC_DESC'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_KUNNR-LOW.
  PERFORM F_HELP_KUNNR_SEL.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_METH-LOW.
  PERFORM F_HELP USING 'Method Help List' 'P_METH' 'METHOD'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_UOM-LOW.
  PERFORM F_HELP USING 'UOM Help List' 'P_UOM' 'UOM'.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_MAP-LOW.
  PERFORM F_HELP_MAPPING_SEL.

*----------------------------------------------------------------------*
* CLASS LCL_EVENT_RECEIVER DEFINITION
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
* CLASS LCL_EVENT_RECEIVER IMPLEMENTATION
*----------------------------------------------------------------------*
CLASS LCL_EVENT_RECEIVER IMPLEMENTATION.
  METHOD CATCH_F4.
    IF E_FIELDNAME EQ 'MATNR'.
      PERFORM F_HELP_MATNR USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ELSEIF E_FIELDNAME EQ 'MIC'.
      PERFORM F_HELP_MIC USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ELSEIF E_FIELDNAME EQ 'KUNNR'.
      PERFORM F_HELP_KUNNR USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ELSEIF E_FIELDNAME EQ 'METHOD'.
      PERFORM F_HELP_METHOD USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ELSEIF E_FIELDNAME EQ 'UOM'.
      PERFORM F_HELP_UOM USING ES_ROW_NO-ROW_ID E_FIELDVALUE.
    ENDIF.

    CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.
  ENDMETHOD.                    "CATCH_F4
ENDCLASS.                    "LCL_EVENT_RECEIVER IMPLEMENTATION

*----------------------------------------------------------------------*
* CLASS LCL_NV_HANDLER (mode baru)
*----------------------------------------------------------------------*
CLASS LCL_NV_HANDLER DEFINITION.
  PUBLIC SECTION.
    METHODS:
      ON_TOOLBAR FOR EVENT TOOLBAR OF CL_GUI_ALV_GRID
        IMPORTING E_OBJECT E_INTERACTIVE SENDER,
      ON_UCOMM FOR EVENT USER_COMMAND OF CL_GUI_ALV_GRID
        IMPORTING E_UCOMM SENDER,
      ON_HOTSPOT FOR EVENT HOTSPOT_CLICK OF CL_GUI_ALV_GRID
        IMPORTING E_ROW_ID,
      ON_HOTSPOT_K FOR EVENT HOTSPOT_CLICK OF CL_GUI_ALV_GRID
        IMPORTING E_ROW_ID,
      ON_DBLCLICK FOR EVENT DOUBLE_CLICK OF CL_GUI_ALV_GRID
        IMPORTING E_ROW,
      ON_CHANGED_FIN FOR EVENT DATA_CHANGED_FINISHED OF CL_GUI_ALV_GRID
        IMPORTING E_MODIFIED,
      ON_F4 FOR EVENT ONF4 OF CL_GUI_ALV_GRID
        IMPORTING E_FIELDNAME E_FIELDVALUE ES_ROW_NO
                  ER_EVENT_DATA ET_BAD_CELLS E_DISPLAY.
ENDCLASS.                    "LCL_NV_HANDLER DEFINITION

CLASS LCL_NV_HANDLER IMPLEMENTATION.
  METHOD ON_TOOLBAR.
    DATA LS_BTN TYPE STB_BUTTON.
    DEFINE _NV_BTN.
      CLEAR LS_BTN.
      LS_BTN-FUNCTION  = &1.
      LS_BTN-ICON      = &2.
      LS_BTN-TEXT      = &3.
      LS_BTN-QUICKINFO = &4.
      APPEND LS_BTN TO E_OBJECT->MT_TOOLBAR.
    END-OF-DEFINITION.
    CLEAR LS_BTN.
    LS_BTN-BUTN_TYPE = 3.
    APPEND LS_BTN TO E_OBJECT->MT_TOOLBAR.
    IF SENDER = GO_NV_GRID_M.
      IF GV_NV_RO <> 'X'.
        _NV_BTN 'M_ADD' ICON_CREATE      'Baru' 'Material baru'.
        _NV_BTN 'M_CPY' ICON_COPY_OBJECT 'Copy' 'Copy MIC material terpilih ke material lain'.
        _NV_BTN 'M_DEL' ICON_DELETE      ''     'Tandai hapus semua MIC material'.
      ENDIF.
    ELSEIF SENDER = GO_NV_GRID_I.
      IF GV_NV_RO <> 'X'.
        _NV_BTN 'I_ADD' ICON_INSERT_ROW     'Tambah MIC' 'Baris MIC baru (customer: bisa dari mapping umum)'.
        _NV_BTN 'I_UP'  ICON_PREVIOUS_VALUE 'Naik'       'Geser ke atas'.
        _NV_BTN 'I_DN'  ICON_NEXT_VALUE     'Turun'      'Geser ke bawah'.
        _NV_BTN 'I_DEL' ICON_DELETE_ROW     ''           'Tandai hapus'.
        _NV_BTN 'I_UND' ICON_SYSTEM_UNDO    'Undelete'   'Batal tandai hapus'.
        _NV_BTN 'I_REV' ICON_SYSTEM_UNDO 'Undo perubahan' 'Pulihkan perubahan MIC terpilih'.
        IF GV_NV_CTX IS NOT INITIAL.
          _NV_BTN 'I_SAME' ICON_REFRESH 'Samakan dgn umum' 'Salin nilai MIC umum ke baris terpilih'.
        ENDIF.
      ENDIF.
      IF GV_NV_CTX IS NOT INITIAL.
        _NV_BTN 'I_GEN' ICON_PREVIOUS_OBJECT 'Ke umum' 'Tampilkan MIC umum'.
      ENDIF.
      _NV_BTN 'I_AUD' ICON_DISPLAY 'Audit Mapping' 'Lihat audit mapping COA tersimpan'.
    ELSEIF SENDER = GO_NV_GRID_K.
      IF GV_NV_RO = 'X'.
        _NV_BTN 'K_PRV' ICON_DISPLAY     'Pratinjau' 'MIC yang akan tercetak di COA'.
      ELSE.
        _NV_BTN 'K_ADD' ICON_INSERT_ROW  'Tambah customer' 'Mapping khusus customer (salin dari MIC umum)'.
        _NV_BTN 'K_CPY' ICON_COPY_OBJECT 'Salin'     'Salin set MIC customer terpilih ke customer lain'.
        _NV_BTN 'K_PRV' ICON_DISPLAY     'Pratinjau' 'MIC yang akan tercetak di COA'.
        _NV_BTN 'K_DEL' ICON_DELETE_ROW  'Hapus customer' 'Tandai hapus semua MIC customer terpilih'.
        _NV_BTN 'K_UND' ICON_SYSTEM_UNDO 'Undelete'  'Batal tandai hapus semua MIC customer'.
      ENDIF.
    ENDIF.
  ENDMETHOD.                    "ON_TOOLBAR

  METHOD ON_UCOMM.
    PERFORM NV_UCOMM USING E_UCOMM.
  ENDMETHOD.                    "ON_UCOMM

  METHOD ON_HOTSPOT.
    PERFORM NV_PICK_MAT USING E_ROW_ID-INDEX.
  ENDMETHOD.                    "ON_HOTSPOT

  METHOD ON_HOTSPOT_K.
    PERFORM NV_PICK_CTX USING E_ROW_ID-INDEX.
  ENDMETHOD.                    "ON_HOTSPOT_K

  METHOD ON_DBLCLICK.
    PERFORM NV_PICK_MAT USING E_ROW-INDEX.
  ENDMETHOD.                    "ON_DBLCLICK

  METHOD ON_CHANGED_FIN.
    IF E_MODIFIED = 'X'.
      PERFORM NV_SYNC_VIEWS.
      PERFORM NV_REFRESH_MAT.
      PERFORM NV_REFRESH_CSUM.
      PERFORM NV_GEN_INFO.
    ENDIF.
  ENDMETHOD.                    "ON_CHANGED_FIN

  METHOD ON_F4.
    PERFORM NV_GRID_F4 USING E_FIELDNAME E_FIELDVALUE
                             ES_ROW_NO-ROW_ID E_DISPLAY
                             ER_EVENT_DATA.
  ENDMETHOD.                    "ON_F4
ENDCLASS.                    "LCL_NV_HANDLER IMPLEMENTATION

INITIALIZATION.
  MOVE 'Download Template' TO TEMPL.
  C_ADD = 'Tambah Data'.
  C_CHG = 'Ubah Data'.
  C_DSP = 'Lihat Data'.

* Back/Exit/Cancel di panel: kembali ke NV_MAIN (tanya simpan, lepas lock)
AT SELECTION-SCREEN ON EXIT-COMMAND.
  IF SY-DYNNR = '9000'.
    CLEAR: SSCRFIELDS-UCOMM, SY-UCOMM.
    SET SCREEN 0.
    LEAVE SCREEN.
  ENDIF.

AT SELECTION-SCREEN.
  IF SY-DYNNR = '9000'.
    IF SSCRFIELDS-UCOMM IS INITIAL.
      SSCRFIELDS-UCOMM = SY-UCOMM.
    ENDIF.
    CASE SSCRFIELDS-UCOMM.
      WHEN 'FC01'. PERFORM NV_SAVE.
      WHEN 'FC02'. PERFORM NV_RELOAD.
      WHEN 'FC03'. PERFORM NV_UPLOAD_MENU.
      WHEN 'FC04'. PERFORM NV_LEGEND.
      WHEN 'FC05'.
        CLEAR SSCRFIELDS-UCOMM.
        SET SCREEN 0.
        LEAVE SCREEN.
    ENDCASE.
    CLEAR SSCRFIELDS-UCOMM.
  ELSE.
    IF SY-UCOMM = 'NV_OPEN' OR SSCRFIELDS-UCOMM = 'NV_OPEN'.
      CLEAR SSCRFIELDS-UCOMM.
      PERFORM NV_MAIN.
    ENDIF.
    IF SY-UCOMM = 'TEMPL'.
      PERFORM DOWNLOAD_TEMPLATE.
    ENDIF.
  ENDIF.

AT SELECTION-SCREEN OUTPUT.
  IF SY-DYNNR = '9000'.
    PERFORM BTN_FILL USING ICON_SYSTEM_SAVE 'Simpan'
                     CHANGING SSCRFIELDS-FUNCTXT_01.
    PERFORM BTN_FILL USING ICON_REFRESH     'Muat ulang'
                     CHANGING SSCRFIELDS-FUNCTXT_02.
    PERFORM BTN_FILL USING ICON_IMPORT      'Upload'
                     CHANGING SSCRFIELDS-FUNCTXT_03.
    PERFORM BTN_FILL USING ICON_INFORMATION 'Legenda'
                     CHANGING SSCRFIELDS-FUNCTXT_04.
    PERFORM BTN_FILL USING ICON_LIST        'Mode Klasik'
                     CHANGING SSCRFIELDS-FUNCTXT_05.
    PERFORM NV_PBO_9000.
    RETURN.
  ENDIF.
  IF SY-DYNNR = '1000'.
    PERFORM SEL_PBO_1000.
  ENDIF.

* >>> NEW CODE: Hide/Show screen group based on radio button
  LOOP AT SCREEN.
    IF SCREEN-GROUP1 = 'UPL'.
      IF R_UPL = 'X' OR R_UPE = 'X'.
        SCREEN-INPUT = 1.
        SCREEN-ACTIVE = 1.
      ELSE.
        SCREEN-INPUT = 0.
        SCREEN-ACTIVE = 0.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.

    IF SCREEN-GROUP1 = 'PRM'.
      IF R_CRT = 'X' OR R_UPL = 'X' OR R_UPE = 'X'.
        SCREEN-INPUT = 0.
        SCREEN-ACTIVE = 0.
      ELSE.
        SCREEN-INPUT = 1.
        SCREEN-ACTIVE = 1.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.

    IF SCREEN-GROUP1 = 'DEL'.
      IF R_DSP EQ 'X'.
        SCREEN-INPUT = 1.
        SCREEN-ACTIVE = 1.
      ELSE.
        SCREEN-INPUT = 0.
        SCREEN-ACTIVE = 0.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.
* <<< END OF NEW CODE

START-OF-SELECTION.
  IF R_CRT = 'X'.
    DO 100 TIMES.
      APPEND ITAB.
    ENDDO.
* >>> NEW CODE: Logic eksekusi saat Upload dipilih
  ELSEIF R_UPL = 'X'.
    IF P_FILE IS INITIAL.
      MESSAGE 'Please select a file to upload!' TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.
    PERFORM F_UPLOAD_DATA.
    PERFORM F_CREATE_DATA. "Langsung run CREATE setelah upload
* <<< END OF NEW CODE
* 16/12/2026: Upload Edit -> preview dulu, simpan lewat Save (no.24)
  ELSEIF R_UPE = 'X'.
    IF P_FILE IS INITIAL.
      MESSAGE 'Please select a file to upload!' TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.
    PERFORM F_UPLOAD_DATA.
    IF ITAB[] IS INITIAL.
      MESSAGE 'Tidak ada baris data di file upload!' TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ENDIF.
    PERFORM F_UPLOAD_EDIT_PREVIEW.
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
* MODULE awal OUTPUT
*----------------------------------------------------------------------*
*----------------------------------------------------------------------*
* GUI status layar pilihan 1000 (menu Goto -> Panel Terpadu, tanpa FC01)
*----------------------------------------------------------------------*
FORM SEL_PBO_1000.
  DATA LT_EXCL TYPE STANDARD TABLE OF SY-UCOMM.
  APPEND 'FC01' TO LT_EXCL.
  APPEND 'FC02' TO LT_EXCL.
  APPEND 'FC03' TO LT_EXCL.
  APPEND 'FC04' TO LT_EXCL.
  APPEND 'FC05' TO LT_EXCL.
  CALL FUNCTION 'RS_SET_SELSCREEN_STATUS'
    EXPORTING
      P_STATUS  = 'SEL1000'
      P_PROGRAM = SY-REPID
    TABLES
      P_EXCLUDE = LT_EXCL.
ENDFORM.

*----------------------------------------------------------------------*
* Isi tombol function key via SMP_DYNTXT (ikon, label & quickinfo)
*----------------------------------------------------------------------*
FORM BTN_FILL USING    PV_ICON TYPE ANY
                       PV_TEXT TYPE ANY
              CHANGING PS_BTN  TYPE ANY.
  DATA LS_BTN TYPE SMP_DYNTXT.
  CLEAR LS_BTN.
  LS_BTN-ICON_ID   = PV_ICON.
  LS_BTN-ICON_TEXT = PV_TEXT.
  LS_BTN-TEXT      = PV_TEXT.
  LS_BTN-QUICKINFO = PV_TEXT.
  PS_BTN           = LS_BTN.
ENDFORM.

MODULE AWAL OUTPUT.
  IF SY-UCOMM = ''.
    PERFORM DISPLAY_ALV.
  ENDIF.
ENDMODULE.                    "awal OUTPUT

*&---------------------------------------------------------------------*
*&      Form  GET_DATA
*&---------------------------------------------------------------------*
FORM GET_DATA.
  CLEAR ITAB. REFRESH: ITAB.

  SELECT *
  INTO CORRESPONDING FIELDS OF TABLE ITAB
  FROM ZMAP_COA
  LEFT OUTER JOIN KNA1 ON KNA1~KUNNR EQ ZMAP_COA~KUNNR
 WHERE MATNR    IN P_MATNR
   AND MIC      IN P_MIC
   AND MIC_DESC IN P_DESC
   AND ZMAP_COA~KUNNR IN P_KUNNR
   AND METHOD   IN P_METH
   AND UOM      IN P_UOM
   AND MAPPING  IN P_MAP.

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

  IF R_MATNR EQ 'X'.
    SORT ITAB BY MATNR SEQ_NO MIC NAME1 METHOD MAPPING ASCENDING.
  ELSEIF R_MIC EQ 'X'.
    SORT ITAB BY MIC MATNR SEQ_NO NAME1 METHOD MAPPING ASCENDING.
  ELSEIF R_KUNNR EQ 'X'.
    SORT ITAB BY KUNNR MATNR SEQ_NO MIC METHOD MAPPING ASCENDING.
  ENDIF.

  ITAB_TEMP[] = ITAB[].

ENDFORM.                    "GET_DATA

*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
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
      IF R_UPE = 'X'.
        PERFORM UE_SAVE_SUMMARY.
      ENDIF.
      CALL METHOD GRID1->REFRESH_TABLE_DISPLAY.

    WHEN 'RELOAD'.
      IF R_UPE = 'X'.
        " 16/12/2026: Upload Edit -> baca ulang file & bandingkan lagi
        PERFORM F_UPLOAD_DATA.
        PERFORM F_UPLOAD_EDIT_PREVIEW.
      ELSE.
        PERFORM GET_DATA.
      ENDIF.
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
FORM F_CREATE_DATA.
* >>> NEW CODE: Pengecekan GRID1 IS BOUND untuk menghindari dump
* saat form dipanggil dari proses Upload (sebelum layar ALV dirender).
  IF GRID1 IS BOUND.
    CALL METHOD GRID1->CHECK_CHANGED_DATA.
  ENDIF.
* <<< END OF NEW CODE

  DATA: LV_MATNR TYPE MARA-MATNR,
        LV_KUNNR TYPE KNA1-KUNNR,
        LV_MIC   TYPE QPMK-MKMNR.  " <--- Variabel tambahan untuk cek MIC
  DATA: LV_KEY   TYPE STRING,      " 08/12/2026: kunci baris untuk pesan
        LV_KUNNR_OUT TYPE KNA1-KUNNR.
  DATA: LS_DB    TYPE ZMAP_COA.    " 16/12/2026: ITAB tidak flat (CELLCOL)

  LOOP AT ITAB.
    CLEAR: V_MSG, ITAB-REMARK, ITAB-DELETION.
    ITAB-LINE_COLOR = V_OK.
    PERFORM NORMALIZE_UOM CHANGING ITAB-UOM.

    "Check empty fill entirely
    IF ITAB-MATNR IS INITIAL AND ITAB-MIC IS INITIAL AND ITAB-MIC_DESC IS INITIAL AND ITAB-KUNNR IS INITIAL AND ITAB-METHOD IS INITIAL AND ITAB-UOM IS INITIAL AND ITAB-MAPPING IS INITIAL.
      CONTINUE.
    ENDIF.

    "Check empty fill mandatory
    IF ITAB-MATNR IS INITIAL.
      ITAB-REMARK = 'Please fill Material Number...!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    " -----------------------------------------------------------------
    " 1. VALIDASI MATERIAL (MARA)
    " -----------------------------------------------------------------
    IF ITAB-MATNR IS NOT INITIAL.
      CLEAR LV_MATNR.
      " >>> NEW CODE: Formatting leading zero untuk Material saat upload
      CALL FUNCTION 'CONVERSION_EXIT_MATN1_INPUT'
        EXPORTING
          INPUT        = ITAB-MATNR
        IMPORTING
          OUTPUT       = ITAB-MATNR
        EXCEPTIONS
          LENGTH_ERROR = 1
          OTHERS       = 2.
      " <<< END OF NEW CODE

      SELECT SINGLE MATNR INTO LV_MATNR FROM MARA WHERE MATNR EQ ITAB-MATNR.
      IF SY-SUBRC NE 0.
        CONCATENATE 'Material: ' ITAB-MATNR 'is not valid/found!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ENDIF.
    ENDIF.

    " -----------------------------------------------------------------
    " 2. VALIDASI MIC (Menyesuaikan dengan Material)
    " -----------------------------------------------------------------
    IF ITAB-MIC IS NOT INITIAL. " Jika kosong, validasi dilewati (aman)
      CLEAR LV_MIC.

      " 2a. Cek apakah MIC valid di Master Data (QPMK)
      " MIC harus ada di plant yang sama dengan material (MARC) & status released (LOEKZ = 2)
      SELECT SINGLE Q~MKMNR INTO LV_MIC
        FROM QPMK AS Q INNER JOIN MARC AS M ON M~WERKS EQ Q~ZAEHLER
        WHERE Q~MKMNR EQ ITAB-MIC
          AND Q~LOEKZ EQ '2'
          AND M~MATNR EQ ITAB-MATNR.
      IF SY-SUBRC NE 0.
        CONCATENATE 'MIC: ' ITAB-MIC 'is not valid in master data!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ENDIF.
    ENDIF.

    " -----------------------------------------------------------------
    " 3. VALIDASI CUSTOMER (KNA1)
    " -----------------------------------------------------------------
    IF ITAB-KUNNR IS NOT INITIAL.
      CLEAR LV_KUNNR.

      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          INPUT  = ITAB-KUNNR
        IMPORTING
          OUTPUT = ITAB-KUNNR.

      SELECT SINGLE KUNNR NAME1 INTO (LV_KUNNR, ITAB-NAME1)
        FROM KNA1
        WHERE KUNNR EQ ITAB-KUNNR.

      IF SY-SUBRC NE 0.
        CONCATENATE 'Customer Number:' ITAB-KUNNR 'is not valid/found!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ENDIF.

      MODIFY ITAB.
    ENDIF.

    "Check empty fill mapping
    IF ITAB-MAPPING IS INITIAL.
      ITAB-REMARK = 'Please fill the mapping value...!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    "Check valid mapping value
    CONDENSE ITAB-MAPPING.
    IF ITAB-MAPPING <> 'JR Base Film'
       AND ITAB-MAPPING <> 'JR Converting'
       AND ITAB-MAPPING <> 'SR Base Film'
       AND ITAB-MAPPING <> 'SR Converting'.
      ITAB-REMARK     = 'Mapping wajib: JR Base Film / JR Converting / SR Base Film / SR Converting'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    CONDENSE: ITAB-LOWER_LIMIT, ITAB-UPPER_LIMIT.
    IF ITAB-LOWER_LIMIT IS NOT INITIAL
       AND ( NOT ( ITAB-LOWER_LIMIT CO '0123456789., ' )
             OR NOT ( ITAB-LOWER_LIMIT CA '0123456789' ) ).
      ITAB-REMARK     = 'Lower Limit hanya boleh berisi angka, koma, atau titik!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    IF ITAB-UPPER_LIMIT IS NOT INITIAL
       AND ( NOT ( ITAB-UPPER_LIMIT CO '0123456789., ' )
             OR NOT ( ITAB-UPPER_LIMIT CA '0123456789' ) ).
      ITAB-REMARK     = 'Upper Limit hanya boleh berisi angka, koma, atau titik!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    " 09/12/2026: Lower Limit tidak boleh > Upper Limit (email Mugi 8 Des)
    PERFORM CHECK_LIMIT_ORDER USING ITAB-LOWER_LIMIT ITAB-UPPER_LIMIT
                              CHANGING V_MSG.
    IF V_MSG IS NOT INITIAL.
      ITAB-REMARK     = V_MSG.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    "Check data is exist (menghilangkan simbol @)
    SELECT SINGLE MATNR DELETION INTO (ITAB-MATNR, ITAB-DELETION)
      FROM ZMAP_COA
     WHERE MATNR   = ITAB-MATNR
       AND MIC     = ITAB-MIC
       AND KUNNR   = ITAB-KUNNR.

    IF SY-SUBRC EQ 0.
      " 08/12/2026: pesan menyebut kunci MATNR / customer / MIC
      CLEAR: LV_KEY, LV_KUNNR_OUT.
      IF ITAB-KUNNR IS INITIAL.
        CONCATENATE ITAB-MATNR '/ Umum /' ITAB-MIC INTO LV_KEY SEPARATED BY SPACE.
      ELSE.
        CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
          EXPORTING
            INPUT  = ITAB-KUNNR
          IMPORTING
            OUTPUT = LV_KUNNR_OUT.
        CONCATENATE ITAB-MATNR '/' LV_KUNNR_OUT '/' ITAB-MIC INTO LV_KEY SEPARATED BY SPACE.
      ENDIF.
      IF ITAB-DELETION EQ 'X'.
        CONCATENATE LV_KEY ': is mark for deletion, use Edit/Undelete...!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ELSE.
        CONCATENATE LV_KEY ': is exist, use Edit to change...!' INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK     = V_MSG.
        ITAB-LINE_COLOR = V_ERR.
        MODIFY ITAB.
        CONTINUE.
      ENDIF.
    ENDIF.

    ITAB-CPUDT = SY-DATUM.
    ITAB-CPUTM = SY-UZEIT.
    ITAB-USNAM = SY-UNAME.

    CLEAR ITAB-TERM1.
    CALL FUNCTION 'TERMINAL_ID_GET'
      EXPORTING
        USERNAME = SY-UNAME
      IMPORTING
        TERMINAL = ITAB-TERM1
      EXCEPTIONS
        MULTIPLE_TERMINAL_ID = 1
        NO_TERMINAL_FOUND    = 2
        OTHERS               = 3.

    CLEAR LS_DB.
    MOVE-CORRESPONDING ITAB TO LS_DB.
    INSERT ZMAP_COA FROM LS_DB.
    " 08/12/2026: cek hasil insert
    IF SY-SUBRC NE 0.
      CONCATENATE ITAB-MATNR ': Mapping' ITAB-MAPPING 'failed to save...!' INTO V_MSG SEPARATED BY SPACE.
      ITAB-REMARK     = V_MSG.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    CONCATENATE ITAB-MATNR ': Mapping' ITAB-MAPPING 'Successfully added...!' INTO V_MSG SEPARATED BY SPACE.

    ITAB-REMARK = V_MSG.
    MODIFY ITAB.

  ENDLOOP.

  COMMIT WORK AND WAIT.
  IF SY-SUBRC <> 0.
    MESSAGE 'Commit gagal!' TYPE 'E'.
  ENDIF.

ENDFORM.                    "F_CREATE_DATA

* >>> NEW CODE: Form Upload Data
*&---------------------------------------------------------------------*
*&      Form  F_UPLOAD_DATA
*&---------------------------------------------------------------------*
FORM F_UPLOAD_DATA.
  DATA: LV_FILENAME TYPE STRING.
  LV_FILENAME = P_FILE.

  CLEAR IT_UPLOAD[].

  " Upload file TXT/Notepad (Tab-delimited)
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      FILENAME            = LV_FILENAME
      FILETYPE            = 'ASC'
      HAS_FIELD_SEPARATOR = 'X'
    TABLES
      DATA_TAB            = IT_UPLOAD
    EXCEPTIONS
      FILE_OPEN_ERROR     = 1
      FILE_READ_ERROR     = 2
      OTHERS              = 17.

  IF SY-SUBRC <> 0.
    MESSAGE 'Error saat membaca file upload!' TYPE 'I' DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

  CLEAR ITAB[].
  LOOP AT IT_UPLOAD.
    IF IT_UPLOAD-MATNR IS INITIAL AND IT_UPLOAD-MIC IS INITIAL.
      CONTINUE.
    ENDIF.
    CLEAR ITAB.
    ITAB-MATNR       = IT_UPLOAD-MATNR.
    ITAB-MIC         = IT_UPLOAD-MIC.
    ITAB-MIC_DESC    = IT_UPLOAD-MIC_DESC.
    ITAB-LOWER_LIMIT = IT_UPLOAD-LOWER_LIMIT.
    ITAB-UPPER_LIMIT = IT_UPLOAD-UPPER_LIMIT.
    ITAB-UOM         = IT_UPLOAD-UOM.
    PERFORM NORMALIZE_UOM CHANGING ITAB-UOM.
    ITAB-KUNNR       = IT_UPLOAD-KUNNR.
    ITAB-METHOD      = IT_UPLOAD-METHOD.
    ITAB-MAPPING     = IT_UPLOAD-MAPPING.
    CONDENSE IT_UPLOAD-SEQ_NO.
    ITAB-SEQ_NO      = IT_UPLOAD-SEQ_NO.
    APPEND ITAB.
  ENDLOOP.
ENDFORM.                    "F_UPLOAD_DATA
* <<< END OF NEW CODE

*&---------------------------------------------------------------------*
*&      Form  F_UPLOAD_EDIT_PREVIEW
*&---------------------------------------------------------------------*
* 16/12/2026: Upload Edit (tracker no.24, Pak Mugi).
* File = template upload biasa. Tiap baris dicari di ZMAP_COA dengan
* kunci MATNR + MIC + KUNNR, lalu sel yang nilainya berubah diberi
* warna. Preview TIDAK menyimpan apa pun; simpan lewat tombol Save
* (F_CHANGE_DATA, validasi sama dengan Edit).
*----------------------------------------------------------------------*
FORM F_UPLOAD_EDIT_PREVIEW.
  TYPES: BEGIN OF LTY_KEY,
           MATNR TYPE ZMAP_COA-MATNR,
           MIC   TYPE ZMAP_COA-MIC,
           KUNNR TYPE ZMAP_COA-KUNNR,
           CNT   TYPE I,
         END OF LTY_KEY.
  DATA: LT_KEY   TYPE SORTED TABLE OF LTY_KEY
                 WITH UNIQUE KEY MATNR MIC KUNNR,
        LS_KEY   TYPE LTY_KEY,
        LS_OLD   TYPE ZMAP_COA,
        LS_NEW   TYPE ZMAP_COA,
        LV_KEY   TYPE STRING,
        LV_KOUT  TYPE KNA1-KUNNR,
        LV_CHG   TYPE STRING,
        LV_ERR   TYPE STRING,
        LV_TOT   TYPE I,
        LV_NCHG  TYPE I,
        LV_NSAME TYPE I,
        LV_NREJ  TYPE I,
        LV_C1(10) TYPE C,
        LV_C2(10) TYPE C,
        LV_C3(10) TYPE C,
        LV_C4(10) TYPE C.

  REFRESH ITAB_TEMP.

* 1. Normalisasi kunci + hitung kunci dobel di file
  LOOP AT ITAB.
    CLEAR: ITAB-REMARK, ITAB-UE_REJ, ITAB-CELLCOL.
    ITAB-LINE_COLOR = V_OK.
    CALL FUNCTION 'CONVERSION_EXIT_MATN1_INPUT'
      EXPORTING
        INPUT        = ITAB-MATNR
      IMPORTING
        OUTPUT       = ITAB-MATNR
      EXCEPTIONS
        LENGTH_ERROR = 1
        OTHERS       = 2.
    IF ITAB-KUNNR IS NOT INITIAL.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          INPUT  = ITAB-KUNNR
        IMPORTING
          OUTPUT = ITAB-KUNNR.
    ENDIF.
    CONDENSE: ITAB-MAPPING, ITAB-LOWER_LIMIT, ITAB-UPPER_LIMIT.
    MODIFY ITAB.

    CLEAR LS_KEY.
    LS_KEY-MATNR = ITAB-MATNR.
    LS_KEY-MIC   = ITAB-MIC.
    LS_KEY-KUNNR = ITAB-KUNNR.
    READ TABLE LT_KEY INTO LS_KEY
      WITH TABLE KEY MATNR = ITAB-MATNR MIC = ITAB-MIC KUNNR = ITAB-KUNNR.
    IF SY-SUBRC = 0.
      LS_KEY-CNT = LS_KEY-CNT + 1.
      MODIFY TABLE LT_KEY FROM LS_KEY.
    ELSE.
      LS_KEY-CNT = 1.
      INSERT LS_KEY INTO TABLE LT_KEY.
    ENDIF.
  ENDLOOP.

* 2. Bandingkan dengan data di ZMAP_COA
  LOOP AT ITAB.
    LV_TOT = LV_TOT + 1.
    CLEAR: LV_CHG, LV_ERR, LV_KEY, LV_KOUT, LS_OLD.

    IF ITAB-KUNNR IS INITIAL.
      CONCATENATE ITAB-MATNR '/ Umum /' ITAB-MIC INTO LV_KEY SEPARATED BY SPACE.
    ELSE.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
        EXPORTING
          INPUT  = ITAB-KUNNR
        IMPORTING
          OUTPUT = LV_KOUT.
      CONCATENATE ITAB-MATNR '/' LV_KOUT '/' ITAB-MIC INTO LV_KEY SEPARATED BY SPACE.
    ENDIF.

    READ TABLE LT_KEY INTO LS_KEY
      WITH TABLE KEY MATNR = ITAB-MATNR MIC = ITAB-MIC KUNNR = ITAB-KUNNR.
    IF LS_KEY-CNT > 1.
      CONCATENATE LV_KEY ': duplicate key in file, fix the file...!' INTO LV_ERR SEPARATED BY SPACE.
    ELSE.
      SELECT SINGLE * INTO LS_OLD FROM ZMAP_COA
       WHERE MATNR = ITAB-MATNR
         AND MIC   = ITAB-MIC
         AND KUNNR = ITAB-KUNNR.
      IF SY-SUBRC <> 0.
        CONCATENATE LV_KEY ': not found, use Upload New / Add New...!' INTO LV_ERR SEPARATED BY SPACE.
      ELSEIF LS_OLD-DELETION = 'X'.
        CONCATENATE LV_KEY ': is mark for deletion, Undelete first...!' INTO LV_ERR SEPARATED BY SPACE.
      ENDIF.
    ENDIF.

    IF LV_ERR IS NOT INITIAL.
      ITAB-UE_REJ = 'X'.
      ITAB-REMARK = LV_ERR.
      PERFORM UE_CELL_COLOR USING 'REMARK' 6 CHANGING ITAB-CELLCOL.
      LV_NREJ = LV_NREJ + 1.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

*   Nilai baru dari file disimpan dulu, lalu baris diisi data lama
*   (kolom admin, Created/Changed By, nama customer).
    MOVE-CORRESPONDING ITAB TO LS_NEW.
    MOVE-CORRESPONDING LS_OLD TO ITAB.
    ITAB-MIC_DESC    = LS_NEW-MIC_DESC.
    ITAB-LOWER_LIMIT = LS_NEW-LOWER_LIMIT.
    ITAB-UPPER_LIMIT = LS_NEW-UPPER_LIMIT.
    ITAB-UOM         = LS_NEW-UOM.
    ITAB-METHOD      = LS_NEW-METHOD.
    ITAB-MAPPING     = LS_NEW-MAPPING.
    ITAB-SEQ_NO      = LS_NEW-SEQ_NO.
    IF ITAB-KUNNR IS NOT INITIAL.
      SELECT SINGLE NAME1 INTO ITAB-NAME1 FROM KNA1 WHERE KUNNR = ITAB-KUNNR.
    ENDIF.
    CLEAR: ITAB-CREATED1, ITAB-CREATED2.
    IF ITAB-USNAM IS NOT INITIAL AND ITAB-TERM1 IS NOT INITIAL.
      CONCATENATE ITAB-USNAM '-' ITAB-TERM1 INTO ITAB-CREATED1.
    ELSE.
      ITAB-CREATED1 = ITAB-USNAM.
    ENDIF.
    IF ITAB-AENAM IS NOT INITIAL AND ITAB-TERM2 IS NOT INITIAL.
      CONCATENATE ITAB-AENAM '-' ITAB-TERM2 INTO ITAB-CREATED2.
    ELSE.
      ITAB-CREATED2 = ITAB-AENAM.
    ENDIF.

*   Nilai lama untuk pembanding F_CHANGE_DATA
    CLEAR ITAB_TEMP.
    ITAB_TEMP = ITAB.
    CLEAR ITAB_TEMP-CELLCOL.
    MOVE-CORRESPONDING LS_OLD TO ITAB_TEMP.
    APPEND ITAB_TEMP.

*   Tandai sel yang berubah
    PERFORM UE_COMPARE USING 'MIC_DESC'    'MIC Desc' LS_OLD-MIC_DESC    ITAB-MIC_DESC
                       CHANGING ITAB-CELLCOL LV_CHG.
    PERFORM UE_COMPARE USING 'LOWER_LIMIT' 'Lower'    LS_OLD-LOWER_LIMIT ITAB-LOWER_LIMIT
                       CHANGING ITAB-CELLCOL LV_CHG.
    PERFORM UE_COMPARE USING 'UPPER_LIMIT' 'Upper'    LS_OLD-UPPER_LIMIT ITAB-UPPER_LIMIT
                       CHANGING ITAB-CELLCOL LV_CHG.
    PERFORM UE_COMPARE USING 'UOM'         'UOM'      LS_OLD-UOM         ITAB-UOM
                       CHANGING ITAB-CELLCOL LV_CHG.
    PERFORM UE_COMPARE USING 'METHOD'      'Method'   LS_OLD-METHOD      ITAB-METHOD
                       CHANGING ITAB-CELLCOL LV_CHG.
    PERFORM UE_COMPARE USING 'MAPPING'     'Mapping'  LS_OLD-MAPPING     ITAB-MAPPING
                       CHANGING ITAB-CELLCOL LV_CHG.
    PERFORM UE_COMPARE USING 'SEQ_NO'      'Seq'      LS_OLD-SEQ_NO      ITAB-SEQ_NO
                       CHANGING ITAB-CELLCOL LV_CHG.

*   Validasi nilai (sama dengan Edit); baris tetap bisa dikoreksi di grid
    PERFORM UE_CHECK_VALUES CHANGING LV_ERR.

    IF LV_ERR IS NOT INITIAL.
      ITAB-REMARK = LV_ERR.
      PERFORM UE_CELL_COLOR USING 'REMARK' 6 CHANGING ITAB-CELLCOL.
      LV_NREJ = LV_NREJ + 1.
    ELSEIF LV_CHG IS INITIAL.
      ITAB-REMARK = 'No change'.
      LV_NSAME = LV_NSAME + 1.
    ELSE.
      CONCATENATE 'Akan diubah:' LV_CHG INTO ITAB-REMARK SEPARATED BY SPACE.
      LV_NCHG = LV_NCHG + 1.
    ENDIF.
    MODIFY ITAB.
  ENDLOOP.

  WRITE: LV_TOT   TO LV_C1 LEFT-JUSTIFIED,
         LV_NCHG  TO LV_C2 LEFT-JUSTIFIED,
         LV_NSAME TO LV_C3 LEFT-JUSTIFIED,
         LV_NREJ  TO LV_C4 LEFT-JUSTIFIED.
  CONCATENATE 'Preview:' LV_C1 'baris dibaca,' LV_C2 'berubah,' LV_C3
              'tidak berubah,' LV_C4 'ditolak. Cek lalu Save.'
              INTO V_MSG SEPARATED BY SPACE.
  IF LV_NREJ > 0.
    MESSAGE V_MSG TYPE 'S' DISPLAY LIKE 'W'.
  ELSE.
    MESSAGE V_MSG TYPE 'S'.
  ENDIF.
ENDFORM.                    " F_UPLOAD_EDIT_PREVIEW

*&---------------------------------------------------------------------*
*&      Form  UE_COMPARE : beri warna sel bila nilai lama <> baru
*&---------------------------------------------------------------------*
FORM UE_COMPARE USING    PV_FNAME TYPE C
                         PV_LABEL TYPE C
                         PV_OLD   TYPE ANY
                         PV_NEW   TYPE ANY
                CHANGING PT_COL   TYPE LVC_T_SCOL
                         CV_CHG   TYPE STRING.
  DATA: LV_O(40) TYPE C,
        LV_N(40) TYPE C,
        LV_T     TYPE STRING.

  CHECK PV_OLD <> PV_NEW.

  WRITE PV_OLD TO LV_O LEFT-JUSTIFIED.
  WRITE PV_NEW TO LV_N LEFT-JUSTIFIED.
  CONDENSE: LV_O, LV_N.
  IF LV_O IS INITIAL. LV_O = '(kosong)'. ENDIF.
  IF LV_N IS INITIAL. LV_N = '(kosong)'. ENDIF.
  CONCATENATE PV_LABEL LV_O '->' LV_N INTO LV_T SEPARATED BY SPACE.
  IF CV_CHG IS INITIAL.
    CV_CHG = LV_T.
  ELSE.
    CONCATENATE CV_CHG ';' INTO CV_CHG.
    CONCATENATE CV_CHG LV_T INTO CV_CHG SEPARATED BY SPACE.
  ENDIF.

  PERFORM UE_CELL_COLOR USING PV_FNAME 3 CHANGING PT_COL.
ENDFORM.                    " UE_COMPARE

*&---------------------------------------------------------------------*
*&      Form  UE_CELL_COLOR : 3 = kuning (berubah), 6 = merah (ditolak)
*&---------------------------------------------------------------------*
FORM UE_CELL_COLOR USING    PV_FNAME TYPE C
                            PV_COL   TYPE I
                   CHANGING PT_COL   TYPE LVC_T_SCOL.
  DATA LS_COL TYPE LVC_S_SCOL.
  LS_COL-FNAME     = PV_FNAME.
  LS_COL-COLOR-COL = PV_COL.
  LS_COL-COLOR-INT = 0.
  LS_COL-COLOR-INV = 0.
  APPEND LS_COL TO PT_COL.
ENDFORM.                    " UE_CELL_COLOR

*&---------------------------------------------------------------------*
*&      Form  UE_CHECK_VALUES : validasi nilai baris ITAB (sama dgn Edit)
*&---------------------------------------------------------------------*
FORM UE_CHECK_VALUES CHANGING CV_MSG TYPE STRING.
  DATA LV_MSG TYPE STRING.
  CLEAR CV_MSG.

  IF ITAB-MAPPING IS INITIAL.
    CV_MSG = 'Please fill the mapping value...!'.
    EXIT.
  ENDIF.

  IF ITAB-MAPPING <> 'JR Base Film'
     AND ITAB-MAPPING <> 'JR Converting'
     AND ITAB-MAPPING <> 'SR Base Film'
     AND ITAB-MAPPING <> 'SR Converting'.
    CV_MSG = 'Mapping wajib: JR Base Film / JR Converting / SR Base Film / SR Converting'.
    EXIT.
  ENDIF.

  IF ITAB-LOWER_LIMIT IS NOT INITIAL
     AND ( NOT ( ITAB-LOWER_LIMIT CO '0123456789., ' )
           OR NOT ( ITAB-LOWER_LIMIT CA '0123456789' ) ).
    CV_MSG = 'Lower Limit hanya boleh berisi angka, koma, atau titik!'.
    EXIT.
  ENDIF.

  IF ITAB-UPPER_LIMIT IS NOT INITIAL
     AND ( NOT ( ITAB-UPPER_LIMIT CO '0123456789., ' )
           OR NOT ( ITAB-UPPER_LIMIT CA '0123456789' ) ).
    CV_MSG = 'Upper Limit hanya boleh berisi angka, koma, atau titik!'.
    EXIT.
  ENDIF.

  PERFORM CHECK_LIMIT_ORDER USING ITAB-LOWER_LIMIT ITAB-UPPER_LIMIT
                            CHANGING LV_MSG.
  CV_MSG = LV_MSG.
ENDFORM.                    " UE_CHECK_VALUES

*&---------------------------------------------------------------------*
*&      Form  UE_SAVE_SUMMARY : ringkasan setelah Save (Upload Edit)
*&---------------------------------------------------------------------*
FORM UE_SAVE_SUMMARY.
  DATA: LV_OK  TYPE I,
        LV_REJ TYPE I,
        LV_C1(10) TYPE C,
        LV_C2(10) TYPE C.

  LOOP AT ITAB.
    IF ITAB-REMARK CS 'Successfully updated'.
      LV_OK = LV_OK + 1.
    ELSEIF ITAB-UE_REJ = 'X' OR ITAB-LINE_COLOR = V_ERR.
      LV_REJ = LV_REJ + 1.
    ENDIF.
  ENDLOOP.

  WRITE: LV_OK  TO LV_C1 LEFT-JUSTIFIED,
         LV_REJ TO LV_C2 LEFT-JUSTIFIED.
  CONCATENATE LV_C1 'baris tersimpan,' LV_C2 'ditolak.'
              INTO V_MSG SEPARATED BY SPACE.
  IF LV_REJ > 0.
    MESSAGE V_MSG TYPE 'S' DISPLAY LIKE 'W'.
  ELSE.
    MESSAGE V_MSG TYPE 'S'.
  ENDIF.
ENDFORM.                    " UE_SAVE_SUMMARY

*&---------------------------------------------------------------------*
*&      Form  NORMALIZE_UOM
*&---------------------------------------------------------------------*
FORM NORMALIZE_UOM CHANGING CV_UOM TYPE ANY.
  CHECK CV_UOM IS NOT INITIAL.
  " Normalisasi simbol micron (Greek mu, Latin micro, Greek capital Mu) -> 'u'
  REPLACE ALL OCCURRENCES OF 'μ' IN CV_UOM WITH 'u'.
  REPLACE ALL OCCURRENCES OF 'µ' IN CV_UOM WITH 'u'.
  REPLACE ALL OCCURRENCES OF 'Μ' IN CV_UOM WITH 'u'.
  " Normalisasi superscripts & simbol matematika ke standar ASCII
  REPLACE ALL OCCURRENCES OF '²' IN CV_UOM WITH '2'.
  REPLACE ALL OCCURRENCES OF '³' IN CV_UOM WITH '3'.
  REPLACE ALL OCCURRENCES OF '·' IN CV_UOM WITH '.'.
  REPLACE ALL OCCURRENCES OF '±' IN CV_UOM WITH '+/-'.
  " Rapikan variasi micron ('u', 'uM', 'UM', 'micron', 'Micron') -> 'um'
  IF CV_UOM = 'u' OR CV_UOM = 'uM' OR CV_UOM = 'UM' OR CV_UOM = 'micron' OR CV_UOM = 'Micron'.
    CV_UOM = 'um'.
  ENDIF.
ENDFORM.                    " NORMALIZE_UOM

*&---------------------------------------------------------------------*
*&      Form  CHECK_LIMIT_ORDER
*&---------------------------------------------------------------------*
* 09/12/2026: tolak baris bila Lower Limit > Upper Limit. Koma dibaca
* sebagai titik desimal (sama dengan PARSE_LIMIT_TO_RAW di ZQM002).
* Salah satu kosong / tidak bisa dibaca angka -> tidak dicek di sini.
*----------------------------------------------------------------------*
FORM CHECK_LIMIT_ORDER USING PV_LOW TYPE ZMAP_COA-LOWER_LIMIT
                             PV_UPP TYPE ZMAP_COA-UPPER_LIMIT
                       CHANGING CV_MSG TYPE STRING.
  DATA: LV_LOW  TYPE STRING,
        LV_UPP  TYPE STRING,
        LV_FLOW TYPE F,
        LV_FUPP TYPE F.

  CLEAR CV_MSG.
  LV_LOW = PV_LOW.
  LV_UPP = PV_UPP.
  CONDENSE LV_LOW NO-GAPS.
  CONDENSE LV_UPP NO-GAPS.
  IF LV_LOW IS INITIAL OR LV_UPP IS INITIAL.
    RETURN.
  ENDIF.
  REPLACE ALL OCCURRENCES OF ',' IN LV_LOW WITH '.'.
  REPLACE ALL OCCURRENCES OF ',' IN LV_UPP WITH '.'.
  TRY.
      LV_FLOW = LV_LOW.
      LV_FUPP = LV_UPP.
    CATCH CX_ROOT.
      RETURN.
  ENDTRY.

  IF LV_FLOW > LV_FUPP.
    CONCATENATE 'Lower Limit' PV_LOW 'is greater than Upper Limit' PV_UPP
      INTO CV_MSG SEPARATED BY SPACE.
    CONCATENATE CV_MSG '!' INTO CV_MSG.
  ENDIF.
ENDFORM.                    " CHECK_LIMIT_ORDER

*&---------------------------------------------------------------------*
*&      Form  F_CHANGE_DATA (Sisa kode ke bawah sama)
*&---------------------------------------------------------------------*
FORM F_CHANGE_DATA.
  CALL METHOD GRID1->CHECK_CHANGED_DATA.

  LOOP AT ITAB.
    " 16/12/2026: Upload Edit - baris ditolak saat preview tidak disimpan
    IF R_UPE = 'X' AND ITAB-UE_REJ = 'X'.
      CONTINUE.
    ENDIF.
    CLEAR: V_MSG, ITAB-REMARK.
    ITAB-LINE_COLOR = V_OK.
    PERFORM NORMALIZE_UOM CHANGING ITAB-UOM.

    "Check empty fill mapping
    IF ITAB-MAPPING IS INITIAL.
      ITAB-REMARK = 'Please fill the mapping value...!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    "Check valid mapping value
    CONDENSE ITAB-MAPPING.
    IF ITAB-MAPPING <> 'JR Base Film'
       AND ITAB-MAPPING <> 'JR Converting'
       AND ITAB-MAPPING <> 'SR Base Film'
       AND ITAB-MAPPING <> 'SR Converting'.
      ITAB-REMARK     = 'Mapping wajib: JR Base Film / JR Converting / SR Base Film / SR Converting'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    CONDENSE: ITAB-LOWER_LIMIT, ITAB-UPPER_LIMIT.
    IF ITAB-LOWER_LIMIT IS NOT INITIAL
       AND ( NOT ( ITAB-LOWER_LIMIT CO '0123456789., ' )
             OR NOT ( ITAB-LOWER_LIMIT CA '0123456789' ) ).
      ITAB-REMARK     = 'Lower Limit hanya boleh berisi angka, koma, atau titik!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    IF ITAB-UPPER_LIMIT IS NOT INITIAL
       AND ( NOT ( ITAB-UPPER_LIMIT CO '0123456789., ' )
             OR NOT ( ITAB-UPPER_LIMIT CA '0123456789' ) ).
      ITAB-REMARK     = 'Upper Limit hanya boleh berisi angka, koma, atau titik!'.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    " 09/12/2026: Lower Limit tidak boleh > Upper Limit (email Mugi 8 Des)
    PERFORM CHECK_LIMIT_ORDER USING ITAB-LOWER_LIMIT ITAB-UPPER_LIMIT
                              CHANGING V_MSG.
    IF V_MSG IS NOT INITIAL.
      ITAB-REMARK     = V_MSG.
      ITAB-LINE_COLOR = V_ERR.
      MODIFY ITAB.
      CONTINUE.
    ENDIF.

    READ TABLE ITAB_TEMP WITH KEY MATNR = ITAB-MATNR MIC = ITAB-MIC KUNNR = ITAB-KUNNR.

    IF SY-SUBRC EQ 0.
      IF ITAB_TEMP-MAPPING NE ITAB-MAPPING OR ITAB_TEMP-METHOD NE ITAB-METHOD OR ITAB_TEMP-UOM NE ITAB-UOM OR ITAB_TEMP-MIC_DESC NE ITAB-MIC_DESC
         OR ITAB_TEMP-LOWER_LIMIT NE ITAB-LOWER_LIMIT OR ITAB_TEMP-UPPER_LIMIT NE ITAB-UPPER_LIMIT OR ITAB_TEMP-SEQ_NO NE ITAB-SEQ_NO.
        " Ada perubahan -> lanjut ke UPDATE
      ELSE.
        CONCATENATE 'No update on Material' ITAB-MATNR 'and MIC' ITAB-MIC INTO V_MSG SEPARATED BY SPACE.
        ITAB-REMARK = V_MSG.
        MODIFY ITAB.
        CONTINUE.
      ENDIF.
    ELSE.
      CONTINUE.
    ENDIF.

    ITAB-AEDAT = SY-DATUM.
    ITAB-PSOTM = SY-UZEIT.
    ITAB-AENAM = SY-UNAME.

    CLEAR ITAB-TERM2.
    CALL FUNCTION 'TERMINAL_ID_GET'
      EXPORTING
        USERNAME = SY-UNAME
      IMPORTING
        TERMINAL = ITAB-TERM2
      EXCEPTIONS
        MULTIPLE_TERMINAL_ID = 1
        NO_TERMINAL_FOUND    = 2
        OTHERS               = 3.

    UPDATE ZMAP_COA
    SET
    MIC_DESC    = ITAB-MIC_DESC
    LOWER_LIMIT = ITAB-LOWER_LIMIT
    UPPER_LIMIT = ITAB-UPPER_LIMIT
    UOM         = ITAB-UOM
    METHOD      = ITAB-METHOD
    MAPPING     = ITAB-MAPPING
    SEQ_NO      = ITAB-SEQ_NO
    AEDAT       = ITAB-AEDAT
    PSOTM       = ITAB-PSOTM
    AENAM       = ITAB-AENAM
    TERM2       = ITAB-TERM2
    WHERE MATNR = ITAB-MATNR AND MIC = ITAB-MIC AND KUNNR = ITAB-KUNNR.

    IF ITAB_TEMP-MAPPING <> ITAB-MAPPING.
      CONCATENATE V_MSG 'Mapping' ITAB-MAPPING INTO V_MSG SEPARATED BY SPACE.
    ENDIF.

    CONCATENATE V_MSG 'Successfully updated on Material' ITAB-MATNR 'and MIC' ITAB-MIC '...!' INTO V_MSG SEPARATED BY SPACE.

    ITAB-REMARK = V_MSG.
    MODIFY ITAB.

  ENDLOOP.

  COMMIT WORK AND WAIT.
  IF SY-SUBRC <> 0.
    MESSAGE 'Commit gagal!' TYPE 'E'.
  ENDIF.

  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE ITAB_TEMP
    FROM ZMAP_COA
    LEFT OUTER JOIN KNA1 ON KNA1~KUNNR EQ ZMAP_COA~KUNNR
   WHERE MATNR    IN P_MATNR
     AND MIC      IN P_MIC
     AND MIC_DESC IN P_DESC
     AND ZMAP_COA~KUNNR IN P_KUNNR
     AND METHOD   IN P_METH
     AND UOM      IN P_UOM
     AND MAPPING  IN P_MAP.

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

    CLEAR ITAB-TERM2.
    CALL FUNCTION 'TERMINAL_ID_GET'
      EXPORTING
        USERNAME = SY-UNAME
      IMPORTING
        TERMINAL = ITAB-TERM2
      EXCEPTIONS
        MULTIPLE_TERMINAL_ID = 1
        NO_TERMINAL_FOUND    = 2
        OTHERS               = 3.

    UPDATE ZMAP_COA
    SET
    AEDAT    = ITAB-AEDAT
    PSOTM    = ITAB-PSOTM
    AENAM    = ITAB-AENAM
    TERM2    = ITAB-TERM2
    DELETION = ITAB-DELETION
    WHERE MATNR = ITAB-MATNR AND MIC = ITAB-MIC AND KUNNR = ITAB-KUNNR AND METHOD = ITAB-METHOD AND MAPPING = ITAB-MAPPING.

    CONCATENATE 'Material' ITAB-MATNR 'and MIC' ITAB-MIC ':' ITAB-MAPPING 'successfully deleted...!' INTO V_MSG SEPARATED BY SPACE.

    ITAB-REMARK = V_MSG.
    MODIFY ITAB.
  ENDLOOP.

  COMMIT WORK AND WAIT.
  IF SY-SUBRC <> 0.
    MESSAGE 'Commit gagal!' TYPE 'E'.
  ENDIF.

  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE ITAB_TEMP
    FROM ZMAP_COA
    LEFT OUTER JOIN KNA1 ON KNA1~KUNNR EQ ZMAP_COA~KUNNR
   WHERE MATNR    IN P_MATNR
     AND MIC      IN P_MIC
     AND MIC_DESC IN P_DESC
     AND ZMAP_COA~KUNNR IN P_KUNNR
     AND METHOD   IN P_METH
     AND UOM      IN P_UOM
     AND MAPPING  IN P_MAP.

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

    CLEAR ITAB-TERM2.
    CALL FUNCTION 'TERMINAL_ID_GET'
      EXPORTING
        USERNAME = SY-UNAME
      IMPORTING
        TERMINAL = ITAB-TERM2
      EXCEPTIONS
        MULTIPLE_TERMINAL_ID = 1
        NO_TERMINAL_FOUND    = 2
        OTHERS               = 3.

    UPDATE ZMAP_COA
    SET
    AEDAT    = ITAB-AEDAT
    PSOTM    = ITAB-PSOTM
    AENAM    = ITAB-AENAM
    TERM2    = ITAB-TERM2
    DELETION = ITAB-DELETION
    WHERE MATNR = ITAB-MATNR AND MIC = ITAB-MIC AND KUNNR = ITAB-KUNNR AND METHOD = ITAB-METHOD AND MAPPING = ITAB-MAPPING.

    CONCATENATE 'Material' ITAB-MATNR 'and MIC' ITAB-MIC ':' ITAB-MAPPING 'successfully undeletion flag...!' INTO V_MSG SEPARATED BY SPACE.

    ITAB-REMARK = V_MSG.
    MODIFY ITAB.
  ENDLOOP.

  COMMIT WORK AND WAIT.
  IF SY-SUBRC <> 0.
    MESSAGE 'Commit gagal!' TYPE 'E'.
  ENDIF.

  SELECT *
    INTO CORRESPONDING FIELDS OF TABLE ITAB_TEMP
    FROM ZMAP_COA
    LEFT OUTER JOIN KNA1 ON KNA1~KUNNR EQ ZMAP_COA~KUNNR
   WHERE MATNR    IN P_MATNR
     AND MIC      IN P_MIC
     AND MIC_DESC IN P_DESC
     AND ZMAP_COA~KUNNR IN P_KUNNR
     AND METHOD   IN P_METH
     AND UOM      IN P_UOM
     AND MAPPING  IN P_MAP.

  PERFORM GET_DATA.
ENDFORM.                    "F_UNDELETE_DATA

*&---------------------------------------------------------------------*
*&      Form  F_CLEAR_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM F_CLEAR_DATA.
  DELETE ITAB WHERE MATNR IS NOT INITIAL.
ENDFORM.                    "F_CLEAR_DATA

*&---------------------------------------------------------------------*
*&      Form  DISPLAY_ALV
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM DISPLAY_ALV.
  DATA: LT_EXCLUDE TYPE UI_FUNCTIONS.

  PERFORM PREPARE_LAYOUT CHANGING GS_LAYOUT .
  PERFORM PREPARE_FIELD_CATALOG CHANGING GT_FIELDCAT .
* >>> NEW CODE: Sesuaikan ekslusi toolbar ALV agar Upload mirip dengan Create
  IF R_CRT <> 'X' AND R_UPL <> 'X'.
    PERFORM EXCLUDE_TB_FUNCTIONS CHANGING LT_EXCLUDE .
  ENDIF.
* <<< END OF NEW CODE

  CREATE OBJECT GRID1
    EXPORTING
      I_PARENT = DIALOG_BOX.

  PERFORM SET_DROPDOWN.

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
ENDFORM.                    "DISPLAY_ALV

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
*&      Form  PREPARE_LAYOUT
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
  P_GS_LAYOUT-CTAB_FNAME  = 'CELLCOL'.   "16/12/2026: warna sel
  P_GS_LAYOUT-CWIDTH_OPT  = 'X'.
  GS_VARIANT-REPORT       = SY-REPID.
ENDFORM.                    " prepare_layout

*----------------------------------------------------------------------*
*  MODULE STATUS_0100 OUTPUT
*----------------------------------------------------------------------*
*
*----------------------------------------------------------------------*
MODULE STATUS_0100 OUTPUT.
* >>> NEW CODE: Sesuaikan PF-STATUS agar Upload pakai STATUS MAIN101 (Bisa edit/save)
  IF R_CRT = 'X' OR R_UPL = 'X'.
    SET TITLEBAR 'MAIN101'.
    SET PF-STATUS 'MAIN101'.
* <<< END OF NEW CODE
  ELSEIF R_EDT = 'X' OR R_UPE = 'X'.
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
  M_FIELDCAT-FIELDNAME  = 'MATNR'.
  M_FIELDCAT-OUTPUTLEN  = 18.
  M_FIELDCAT-REPTEXT    = 'Material Number'.
  M_FIELDCAT-FIX_COLUMN = 'X'.
  M_FIELDCAT-F4AVAILABL = 'X'.
* >>> NEW CODE: Buka akses Edit di ALV untuk R_UPL
  IF R_CRT = 'X' OR R_UPL = 'X'. M_FIELDCAT-EDIT = 'X'. ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'MIC'.
  M_FIELDCAT-OUTPUTLEN  = 12.
  M_FIELDCAT-REPTEXT    = 'Master Insp. Char'.
  M_FIELDCAT-FIX_COLUMN = 'X'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  IF R_CRT = 'X' OR R_UPL = 'X'. M_FIELDCAT-EDIT = 'X'. ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'MIC_DESC'.
  M_FIELDCAT-REF_TABLE  = 'ZMAP_COA'.
  M_FIELDCAT-REF_FIELD  = 'MIC_DESC'.
  M_FIELDCAT-OUTPUTLEN  = 40.
  M_FIELDCAT-REPTEXT    = 'MIC Description'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  IF R_CRT = 'X' OR R_EDT = 'X' OR R_UPL = 'X' OR R_UPE = 'X'.
    M_FIELDCAT-EDIT = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'LOWER_LIMIT'.
  M_FIELDCAT-OUTPUTLEN  = 20.
  M_FIELDCAT-REPTEXT    = 'Lower Limit'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  IF R_CRT = 'X' OR R_EDT = 'X' OR R_UPL = 'X' OR R_UPE = 'X'.
    M_FIELDCAT-EDIT = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'UPPER_LIMIT'.
  M_FIELDCAT-OUTPUTLEN  = 20.
  M_FIELDCAT-REPTEXT    = 'Upper Limit'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  IF R_CRT = 'X' OR R_EDT = 'X' OR R_UPL = 'X' OR R_UPE = 'X'.
    M_FIELDCAT-EDIT = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'UOM'.
  M_FIELDCAT-OUTPUTLEN  = 20.
  M_FIELDCAT-REPTEXT    = 'Unit of Measure'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  IF R_CRT = 'X' OR R_EDT = 'X' OR R_UPL = 'X' OR R_UPE = 'X'.
    M_FIELDCAT-EDIT = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'KUNNR'.
  M_FIELDCAT-OUTPUTLEN  = 15.
  M_FIELDCAT-REPTEXT    = 'Customer Number'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  IF R_CRT = 'X' OR R_UPL = 'X'. M_FIELDCAT-EDIT = 'X'. ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'NAME1'.
  M_FIELDCAT-OUTPUTLEN  = 30.
  M_FIELDCAT-REPTEXT    = 'Customer Name'.
  IF R_CRT <> 'X' AND R_UPL <> 'X'.
    APPEND M_FIELDCAT TO P_FCAT.
  ENDIF.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'METHOD'.
  M_FIELDCAT-OUTPUTLEN  = 43.
  M_FIELDCAT-REPTEXT    = 'Method Testing'.
  M_FIELDCAT-F4AVAILABL = 'X'.
  M_FIELDCAT-LOWERCASE  = 'X'.
  IF R_CRT = 'X' OR R_EDT = 'X' OR R_UPL = 'X' OR R_UPE = 'X'.
    M_FIELDCAT-EDIT = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'MAPPING'.
  M_FIELDCAT-OUTPUTLEN  = 43.
  M_FIELDCAT-REPTEXT    = 'Mapping for Get Insp.'.
  M_FIELDCAT-DRDN_HNDL  = 1.
  M_FIELDCAT-LOWERCASE  = 'X'.
  IF R_CRT = 'X' OR R_EDT = 'X' OR R_UPL = 'X' OR R_UPE = 'X'.
    M_FIELDCAT-EDIT = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.

  CLEAR M_FIELDCAT.
  M_FIELDCAT-COL_POS    = V_POS + 1.
  M_FIELDCAT-TABNAME    = 'ITAB'.
  M_FIELDCAT-FIELDNAME  = 'SEQ_NO'.
  M_FIELDCAT-OUTPUTLEN  = 6.
  M_FIELDCAT-REPTEXT    = 'Sequence'.
  M_FIELDCAT-COL_OPT    = 'X'.
  M_FIELDCAT-JUST       = 'C'.
  IF R_CRT = 'X' OR R_EDT = 'X' OR R_UPL = 'X' OR R_UPE = 'X'.
    M_FIELDCAT-EDIT = 'X'.
  ENDIF.
  APPEND M_FIELDCAT TO P_FCAT.
* <<< END OF NEW CODE

  IF R_DSP = 'X'.
    CLEAR M_FIELDCAT.
    M_FIELDCAT-COL_POS    = V_POS + 1.
    M_FIELDCAT-TABNAME    = 'ITAB'.
    M_FIELDCAT-FIELDNAME  = 'DELETION'.
    M_FIELDCAT-OUTPUTLEN  = 6.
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
*&      Form  EXCLUDE_TB_FUNCTIONS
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
ENDFORM.                                       " EXCLUDE_TB_FUNCTIONS

*&---------------------------------------------------------------------*
*&      Form  SET_DROPDOWN
*&---------------------------------------------------------------------*
FORM SET_DROPDOWN.
  DATA: LT_DROP TYPE LVC_T_DROP,
        LS_DROP TYPE LVC_S_DROP.

  CLEAR LS_DROP.
  LS_DROP-HANDLE = 1.
  LS_DROP-VALUE  = 'JR Base Film'.   APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'JR Converting'.  APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'SR Base Film'.   APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'SR Converting'.  APPEND LS_DROP TO LT_DROP.

  CALL METHOD GRID1->SET_DROP_DOWN_TABLE
    EXPORTING
      IT_DROP_DOWN = LT_DROP.
ENDFORM.                    "SET_DROPDOWN

*&---------------------------------------------------------------------*
*&      Form  GET_F4
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_F4.
  IT_S_F4-FIELDNAME  = 'MATNR'.
  IT_S_F4-REGISTER   = 'X'.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_S_F4-FIELDNAME  = 'MIC'.
  IT_S_F4-REGISTER   = 'X'.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_S_F4-FIELDNAME  = 'KUNNR'.
  IT_S_F4-REGISTER   = 'X'.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_S_F4-FIELDNAME  = 'METHOD'.
  IT_S_F4-REGISTER   = 'X'.
  APPEND IT_S_F4 TO WA_S_F4.

  IT_S_F4-FIELDNAME  = 'UOM'.
  IT_S_F4-REGISTER   = 'X'.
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
  DATA: IT_MAPPING LIKE ZMAP_COA OCCURS 0.

  SELECT * INTO CORRESPONDING FIELDS OF TABLE IT_MAPPING FROM ZMAP_COA.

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
*&      Form  F_HELP_MATNR
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ROW        text
*      -->VALUE      text
*----------------------------------------------------------------------*
FORM F_HELP_MATNR USING ROW VALUE.
  DATA: IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE.

  CALL FUNCTION 'F4IF_FIELD_VALUE_REQUEST'
    EXPORTING
      TABNAME    = 'MARA'
      FIELDNAME  = 'MATNR'
    TABLES
      RETURN_TAB = IT_RETURN[].

  IF SY-SUBRC = 0.
    READ TABLE IT_RETURN INDEX 1.
    IF SY-SUBRC EQ 0.
      READ TABLE ITAB INDEX ROW.
      IF SY-SUBRC EQ 0.
        ITAB-MATNR = IT_RETURN-FIELDVAL.
        MODIFY ITAB INDEX ROW.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.                    "F_HELP_MATNR

*&---------------------------------------------------------------------*
*&      Form  F_HELP_MIC
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ROW        text
*      -->VALUE      text
*----------------------------------------------------------------------*
FORM F_HELP_MIC USING ROW VALUE.
  DATA: IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE.

  CALL FUNCTION 'F4IF_FIELD_VALUE_REQUEST'
    EXPORTING
      TABNAME    = 'QPMK'
      FIELDNAME  = 'MKMNR'
    TABLES
      RETURN_TAB = IT_RETURN[].

  IF SY-SUBRC = 0.
    READ TABLE IT_RETURN INDEX 1.
    IF SY-SUBRC EQ 0.
      READ TABLE ITAB INDEX ROW.
      IF SY-SUBRC EQ 0.
        ITAB-MIC = IT_RETURN-FIELDVAL.
        MODIFY ITAB INDEX ROW.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.                    "F_HELP_MIC

*&---------------------------------------------------------------------*
*&      Form  F_HELP_KUNNR
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ROW        text
*      -->VALUE      text
*----------------------------------------------------------------------*
FORM F_HELP_KUNNR USING ROW VALUE.
  DATA: IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE.

  CALL FUNCTION 'F4IF_FIELD_VALUE_REQUEST'
    EXPORTING
      TABNAME    = 'KNA1'
      FIELDNAME  = 'KUNNR'
    TABLES
      RETURN_TAB = IT_RETURN[].

  IF SY-SUBRC = 0.
    READ TABLE IT_RETURN INDEX 1.
    IF SY-SUBRC EQ 0.
      READ TABLE ITAB INDEX ROW.
      IF SY-SUBRC EQ 0.
        ITAB-KUNNR = IT_RETURN-FIELDVAL.
        SELECT SINGLE NAME1 INTO ITAB-NAME1
          FROM KNA1
          WHERE KUNNR EQ ITAB-KUNNR.
        MODIFY ITAB INDEX ROW.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.                    "F_HELP_KUNNR

*&---------------------------------------------------------------------*
*&      Form  F_HELP_KUNNR_SEL
*&---------------------------------------------------------------------*
FORM F_HELP_KUNNR_SEL.
  DATA: IT_RETURN TYPE STANDARD TABLE OF DDSHRETVAL WITH HEADER LINE.

  CALL FUNCTION 'F4IF_FIELD_VALUE_REQUEST'
    EXPORTING
      TABNAME     = 'KNA1'
      FIELDNAME   = 'KUNNR'
      DYNPPROG    = SY-REPID
      DYNPNR      = SY-DYNNR
      DYNPROFIELD = 'P_KUNNR-LOW'
    TABLES
      RETURN_TAB  = IT_RETURN[].
ENDFORM.                    "F_HELP_KUNNR_SEL

*&---------------------------------------------------------------------*
*&      Form  F_HELP_METHOD
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->ROW        text
*      -->VALUE      text
*----------------------------------------------------------------------*
FORM F_HELP_METHOD USING ROW VALUE.
  PERFORM F_HELP USING 'Method Help List' '' 'METHOD'.
ENDFORM.                    "F_HELP_METHOD

*&---------------------------------------------------------------------*
*&      Form  F_HELP_UOM
*&---------------------------------------------------------------------*
FORM F_HELP_UOM USING ROW VALUE.
  PERFORM F_HELP USING 'UOM Help List' '' 'UOM'.
ENDFORM.                    "F_HELP_UOM


*&---------------------------------------------------------------------*
*&      Form  F_HELP_MAPPING_SEL
*&---------------------------------------------------------------------*
FORM F_HELP_MAPPING_SEL.
  DATA: BEGIN OF LT_MAP OCCURS 0,
          MAPPING TYPE ZMAP_COA-MAPPING,
        END OF LT_MAP.

  LT_MAP-MAPPING = 'JR Base Film'.   APPEND LT_MAP.
  LT_MAP-MAPPING = 'JR Converting'.  APPEND LT_MAP.
  LT_MAP-MAPPING = 'SR Base Film'.   APPEND LT_MAP.
  LT_MAP-MAPPING = 'SR Converting'.  APPEND LT_MAP.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD     = 'MAPPING'
      WINDOW_TITLE = 'Mapping Help List'
      VALUE_ORG    = 'S'
      DYNPPROG     = SY-REPID
      DYNPNR       = SY-DYNNR
      DYNPROFIELD  = 'P_MAP-LOW'
    TABLES
      VALUE_TAB    = LT_MAP
    EXCEPTIONS
      OTHERS       = 1.
ENDFORM.                    "F_HELP_MAPPING_SEL

*&---------------------------------------------------------------------*
*&      Form  DOWNLOAD_TEMPLATE
*&---------------------------------------------------------------------*
FORM DOWNLOAD_TEMPLATE.
  DATA: V_ERROR  TYPE CHAR128,
        LV_TCODE TYPE TCODE.

  " 01/12/2026: file template tetap ZQM001.xlsx walau dibuka dari
  " ZQM001A (nama file di server tidak berubah)
  LV_TCODE = 'ZQM001'.

  CALL FUNCTION 'ZBC_DOWNLOAD_TEMPLATE'
    EXPORTING
      TCODE  = LV_TCODE
      FORMAT = 'xlsx'
    IMPORTING
      ERROR  = V_ERROR.

  IF V_ERROR IS NOT INITIAL.
    MESSAGE V_ERROR TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.                    " DOWNLOAD_TEMPLATE

*======================================================================*
* MODE BARU (3 panel, gaya ZQM001B) - FORM
*======================================================================*

*&---------------------------------------------------------------------*
*&      Form  NV_MAIN
*&---------------------------------------------------------------------*
FORM NV_MAIN.
  DATA LV_ANS TYPE C LENGTH 1.

  T9000 = 'Mapping COA per Material'.
  CLEAR: GV_NV_CTX, GV_NV_TBST, GV_NV_GCHG.
  FREE GT_NV_HISTORY.
  PERFORM NV_LOCK.
  PERFORM NV_LOAD.

  DO.
    CALL SELECTION-SCREEN 9000.
    PERFORM NV_CHECK_GRIDS.
    IF GV_NV_DIRTY <> 'X' OR GV_NV_RO = 'X'.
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
        PERFORM NV_SAVE.
        IF GV_NV_DIRTY <> 'X'.
          EXIT.
        ENDIF.
      WHEN '2'.
        EXIT.
      WHEN OTHERS.
        " kembali ke layar maintenance
    ENDCASE.
  ENDDO.

  PERFORM NV_FREE.
  PERFORM NV_UNLOCK.
  FREE: GT_NV_BASE, GT_NV_HISTORY.
ENDFORM.                    "NV_MAIN

*&---------------------------------------------------------------------*
*&      Form  NV_LOCK / NV_UNLOCK
*&---------------------------------------------------------------------*
FORM NV_LOCK.
  CLEAR: GV_NV_RO, GV_NV_LOCKED, GV_NV_LOCKBY.
  CALL FUNCTION 'ENQUEUE_E_TABLE'
    EXPORTING
      MODE_RSTABLE   = 'E'
      TABNAME        = 'ZMAP_COA'
      _SCOPE         = '1'
    EXCEPTIONS
      FOREIGN_LOCK   = 1
      SYSTEM_FAILURE = 2
      OTHERS         = 3.
  IF SY-SUBRC <> 0.
    GV_NV_RO     = 'X'.
    GV_NV_LOCKBY = SY-MSGV1.
    RETURN.
  ENDIF.
  GV_NV_LOCKED = 'X'.
ENDFORM.                    "NV_LOCK

FORM NV_UNLOCK.
  IF GV_NV_LOCKED <> 'X'.
    RETURN.
  ENDIF.
  CALL FUNCTION 'DEQUEUE_E_TABLE'
    EXPORTING
      MODE_RSTABLE = 'E'
      TABNAME      = 'ZMAP_COA'
      _SCOPE       = '1'.
  CLEAR GV_NV_LOCKED.
ENDFORM.                    "NV_UNLOCK

*&---------------------------------------------------------------------*
*&      Form  NV_LOAD
*&---------------------------------------------------------------------*
FORM NV_LOAD.
  DATA: LT_DB  TYPE STANDARD TABLE OF ZMAP_COA,
        LS_DB  TYPE ZMAP_COA,
        LS_A   TYPE TY_NV_ALL,
        LS_M   TYPE TY_NV_MAT.

  SELECT * FROM ZMAP_COA INTO TABLE LT_DB
    .

  GT_NV_BASE = LT_DB.
  REFRESH: GT_NV_ALL, GT_NV_MAT.
  CLEAR GV_NV_ROWID.
  LOOP AT LT_DB INTO LS_DB.
    CLEAR LS_A.
    MOVE-CORRESPONDING LS_DB TO LS_A.
    ADD 1 TO GV_NV_ROWID.
    LS_A-ROWID = GV_NV_ROWID.
    IF LS_A-KUNNR IS INITIAL.
      LS_A-PANEL = 'I'.
    ELSE.
      LS_A-PANEL = 'K'.
    ENDIF.
    APPEND LS_A TO GT_NV_ALL.
  ENDLOOP.

  PERFORM NV_FILL_NAME1.

  LOOP AT GT_NV_ALL INTO LS_A.
    READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS
      WITH KEY MATNR = LS_A-MATNR.
    IF SY-SUBRC <> 0.
      CLEAR LS_M.
      LS_M-MATNR = LS_A-MATNR.
      APPEND LS_M TO GT_NV_MAT.
    ENDIF.
  ENDLOOP.
  PERFORM NV_FILL_MAKTX.
  SORT GT_NV_MAT BY MATNR.

  READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS
    WITH KEY MATNR = GV_NV_MAT.
  IF SY-SUBRC <> 0.
    CLEAR GV_NV_MAT.
    READ TABLE GT_NV_MAT INTO LS_M INDEX 1.
    IF SY-SUBRC = 0.
      GV_NV_MAT = LS_M-MATNR.
    ENDIF.
  ENDIF.

  CLEAR GV_NV_DIRTY.
  PERFORM NV_REFRESH_MAT.
  PERFORM NV_REFRESH_VIEWS.
ENDFORM.                    "NV_LOAD

*&---------------------------------------------------------------------*
*&      Form  NV_FILL_NAME1
*&---------------------------------------------------------------------*
FORM NV_FILL_NAME1.
  TYPES: BEGIN OF LTY_K,
           KUNNR TYPE KNA1-KUNNR,
           NAME1 TYPE KNA1-NAME1,
         END OF LTY_K.
  DATA: LT_KEY TYPE STANDARD TABLE OF LTY_K,
        LT_K   TYPE SORTED TABLE OF LTY_K WITH UNIQUE KEY KUNNR,
        LS_K   TYPE LTY_K.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE KUNNR IS NOT INITIAL.
    LS_K-KUNNR = <A>-KUNNR.
    APPEND LS_K TO LT_KEY.
  ENDLOOP.
  IF LT_KEY IS INITIAL.
    RETURN.
  ENDIF.
  SORT LT_KEY BY KUNNR.
  DELETE ADJACENT DUPLICATES FROM LT_KEY COMPARING KUNNR.
  SELECT KUNNR NAME1 FROM KNA1 INTO TABLE LT_K
    FOR ALL ENTRIES IN LT_KEY
    WHERE KUNNR = LT_KEY-KUNNR.
  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE KUNNR IS NOT INITIAL.
    READ TABLE LT_K INTO LS_K WITH TABLE KEY KUNNR = <A>-KUNNR.
    IF SY-SUBRC = 0.
      <A>-NAME1 = LS_K-NAME1.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "NV_FILL_NAME1

*&---------------------------------------------------------------------*
*&      Form  NV_FILL_MAKTX
*&---------------------------------------------------------------------*
FORM NV_FILL_MAKTX.
  TYPES: BEGIN OF LTY_T,
           MATNR TYPE MAKT-MATNR,
           MAKTX TYPE MAKT-MAKTX,
         END OF LTY_T.
  DATA: LT_T TYPE SORTED TABLE OF LTY_T WITH UNIQUE KEY MATNR,
        LS_T TYPE LTY_T.
  FIELD-SYMBOLS <M> TYPE TY_NV_MAT.

  IF GT_NV_MAT IS INITIAL.
    RETURN.
  ENDIF.
  SELECT MATNR MAKTX FROM MAKT INTO TABLE LT_T
    FOR ALL ENTRIES IN GT_NV_MAT
    WHERE MATNR = GT_NV_MAT-MATNR
      AND SPRAS = SY-LANGU.
  LOOP AT GT_NV_MAT ASSIGNING <M> WHERE MAKTX IS INITIAL.
    READ TABLE LT_T INTO LS_T WITH TABLE KEY MATNR = <M>-MATNR.
    IF SY-SUBRC = 0.
      <M>-MAKTX = LS_T-MAKTX.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "NV_FILL_MAKTX

*&---------------------------------------------------------------------*
*&      Form  NV_REFRESH_MAT : hitung jumlah & warna panel material
*&---------------------------------------------------------------------*
FORM NV_REFRESH_MAT.
  DATA: LS_STBL TYPE LVC_S_STBL,
        LT_ROWS TYPE TY_NV_T_ALL,
        LT_CS   TYPE TY_NV_T_CS,
        LV_HASC TYPE C LENGTH 1,
        LV_NNEW TYPE I,
        LV_NUPD TYPE I.
  FIELD-SYMBOLS: <M>  TYPE TY_NV_MAT,
                 <A>  TYPE TY_NV_ALL,
                 <CS> TYPE TY_NV_CSUM.

  LOOP AT GT_NV_MAT ASSIGNING <M>.
    CLEAR: <M>-N_MIC, <M>-N_CST, <M>-N_TOT, <M>-N_DEL, <M>-N_CHG,
           <M>-INFO, <M>-ROWCOLOR, LV_NNEW, LV_NUPD.
    REFRESH LT_ROWS.
    CLEAR LV_HASC.
    LOOP AT GT_NV_ALL ASSIGNING <A> WHERE MATNR = <M>-MATNR.
      APPEND <A> TO LT_ROWS.
      IF <A>-DELETION = 'X'.
        ADD 1 TO <M>-N_DEL.
      ELSE.
        ADD 1 TO <M>-N_TOT.
        IF <A>-KUNNR IS INITIAL.
          ADD 1 TO <M>-N_MIC.
        ENDIF.
      ENDIF.
      IF <A>-KUNNR IS NOT INITIAL.
        LV_HASC = 'X'.
      ENDIF.
      IF <A>-STAT <> SPACE.
        ADD 1 TO <M>-N_CHG.
        IF <A>-STAT = 'N'.
          ADD 1 TO LV_NNEW.
        ELSEIF <A>-STAT = 'U'.
          ADD 1 TO LV_NUPD.
        ENDIF.
      ENDIF.
    ENDLOOP.
*   N_CST = jumlah customer khusus aktif
    IF LV_HASC = 'X'.
      PERFORM NV_CALC_CSUM USING LT_ROWS CHANGING LT_CS.
      LOOP AT LT_CS ASSIGNING <CS> WHERE KUNNR IS NOT INITIAL.
        IF <CS>-N_PRT > 0.
          ADD 1 TO <M>-N_CST.
        ENDIF.
      ENDLOOP.
    ENDIF.
    IF <M>-N_CHG > 0.
      IF LV_NNEW > 0 AND LV_NUPD = 0.
        <M>-INFO     = 'Baru (blm simpan)'.
        <M>-ROWCOLOR = 'C500'.
      ELSEIF LV_NNEW = 0 AND LV_NUPD > 0.
        <M>-INFO     = 'Ubah (blm simpan)'.
        <M>-ROWCOLOR = 'C300'.
      ELSE.
        <M>-INFO     = 'Baru & Ubah'.
        <M>-ROWCOLOR = 'C300'.
      ENDIF.
    ENDIF.
    IF <M>-MATNR = GV_NV_MAT.
      <M>-ROWCOLOR = 'C510'.
    ENDIF.
  ENDLOOP.

  IF GO_NV_GRID_M IS BOUND.
    LS_STBL-ROW = 'X'.
    LS_STBL-COL = 'X'.
    GO_NV_GRID_M->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
  ENDIF.
ENDFORM.                    "NV_REFRESH_MAT

*&---------------------------------------------------------------------*
*&      Form  NV_BUILD_VIEWS : isi panel MIC & customer dari GT_NV_ALL
*&---------------------------------------------------------------------*
FORM NV_BUILD_VIEWS.
  DATA: LS_V    TYPE TY_NV_V,
        LS_STY  TYPE LVC_S_STYL,
        LS_A    TYPE TY_NV_ALL,
        LT_ROWS TYPE TY_NV_T_ALL,
        LT_G    TYPE TY_NV_T_ALL.

  REFRESH: GT_NV_MIC, GT_NV_CSUM.
* Pilihan customer yang sudah tidak punya baris -> kembali ke UMUM
  IF GV_NV_CTX IS NOT INITIAL.
    READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
      WITH KEY MATNR = GV_NV_MAT KUNNR = GV_NV_CTX.
    IF SY-SUBRC <> 0.
      CLEAR GV_NV_CTX.
    ENDIF.
  ENDIF.
  LOOP AT GT_NV_ALL INTO LS_A WHERE MATNR = GV_NV_MAT.
    APPEND LS_A TO LT_ROWS.
    IF LS_A-KUNNR IS INITIAL AND LS_A-DELETION <> 'X'.
      APPEND LS_A TO LT_G.
    ENDIF.
  ENDLOOP.
* Panel atas = MIC milik pilihan (UMUM atau satu customer)
  LOOP AT LT_ROWS INTO LS_A WHERE KUNNR = GV_NV_CTX.
    CLEAR LS_V.
    MOVE-CORRESPONDING LS_A TO LS_V.
    IF LS_A-ERR = 'X'.
      LS_V-ROWCOLOR = 'C610'.
    ELSEIF LS_A-DELETION = 'X'.
      LS_V-ROWCOLOR = 'C600'.
    ELSEIF LS_A-STAT = 'N'.
      LS_V-ROWCOLOR = 'C500'.
      IF LS_V-REMARK IS INITIAL.
        LS_V-REMARK = 'Baru (belum disimpan)'.
      ENDIF.
    ELSEIF LS_A-STAT = 'U'.
      LS_V-ROWCOLOR = 'C300'.
      IF LS_V-REMARK IS INITIAL.
        LS_V-REMARK = 'Ubah (belum disimpan)'.
      ENDIF.
    ENDIF.
*   Key (Customer, MIC) hanya bisa diisi di baris baru
    IF LS_A-STAT <> 'N'.
      LS_STY-FIELDNAME = 'KUNNR'.
      LS_STY-STYLE     = CL_GUI_ALV_GRID=>MC_STYLE_DISABLED.
      INSERT LS_STY INTO TABLE LS_V-CELLSTYLE.
      LS_STY-FIELDNAME = 'MIC'.
      INSERT LS_STY INTO TABLE LS_V-CELLSTYLE.
    ENDIF.
    IF GV_NV_CTX IS NOT INITIAL AND LS_A-DELETION <> 'X'.
      PERFORM NV_NOTE_ROW USING LS_A LT_G CHANGING LS_V-NOTE.
      PERFORM NV_CELLCOL_ROW USING LS_A LT_G CHANGING LS_V-CELLCOL.
    ENDIF.
    APPEND LS_V TO GT_NV_MIC.
  ENDLOOP.
  SORT GT_NV_MIC BY SEQ_NO MIC.
* Panel bawah = ringkasan per customer
  PERFORM NV_CALC_CSUM USING LT_ROWS CHANGING GT_NV_CSUM.
  PERFORM NV_MARK_CSUM.
ENDFORM.                    "NV_BUILD_VIEWS

*&---------------------------------------------------------------------*
*&      Form  NV_REFRESH_VIEWS
*&---------------------------------------------------------------------*
FORM NV_REFRESH_VIEWS.
  DATA: LS_STBL TYPE LVC_S_STBL,
        LS_V    TYPE TY_NV_V,
        LT_ROW  TYPE LVC_T_ROW,
        LS_ROW  TYPE LVC_S_ROW,
        LV_TB   TYPE C LENGTH 1.

  PERFORM NV_BUILD_VIEWS.
  IF GO_NV_GRID_I IS NOT BOUND.
    RETURN.
  ENDIF.
  LS_STBL-ROW = 'X'.
  LS_STBL-COL = 'X'.
  GO_NV_GRID_I->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
  GO_NV_GRID_K->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
* Toolbar panel atas berbeda untuk UMUM dan customer
  IF GV_NV_CTX IS INITIAL.
    CLEAR LV_TB.
  ELSE.
    LV_TB = 'X'.
  ENDIF.
  IF LV_TB <> GV_NV_TBST.
    GV_NV_TBST = LV_TB.
    GO_NV_GRID_I->SET_TOOLBAR_INTERACTIVE( ).
  ENDIF.

  IF GV_NV_SELID IS NOT INITIAL.
    READ TABLE GT_NV_MIC INTO LS_V WITH KEY ROWID = GV_NV_SELID.
    IF SY-SUBRC = 0.
      LS_ROW-INDEX = SY-TABIX.
      APPEND LS_ROW TO LT_ROW.
      GO_NV_GRID_I->SET_SELECTED_ROWS( IT_INDEX_ROWS = LT_ROW ).
      GO_NV_GRID_I->SET_CURRENT_CELL_VIA_ID( IS_ROW_ID = LS_ROW ).
    ENDIF.
    CLEAR GV_NV_SELID.
  ENDIF.
  PERFORM NV_SET_TITLES.
ENDFORM.                    "NV_REFRESH_VIEWS

*&---------------------------------------------------------------------*
*&      Form  NV_SET_TITLES
*&---------------------------------------------------------------------*
FORM NV_SET_TITLES.
  DATA: LV_T   TYPE LVC_TITLE,
        LV_MAT TYPE C LENGTH 40,
        LV_N   TYPE C LENGTH 10,
        LV_D   TYPE C LENGTH 10,
        LS_V   TYPE TY_NV_V,
        LS_CS  TYPE TY_NV_CSUM,
        LV_ACT TYPE I,
        LV_DEL TYPE I,
        LV_NC  TYPE I.

  IF GO_NV_GRID_I IS NOT BOUND.
    RETURN.
  ENDIF.
  PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_MAT.

  LOOP AT GT_NV_MIC INTO LS_V.
    IF LS_V-DELETION = 'X'. ADD 1 TO LV_DEL. ELSE. ADD 1 TO LV_ACT. ENDIF.
  ENDLOOP.
  LOOP AT GT_NV_CSUM INTO LS_CS WHERE KUNNR IS NOT INITIAL AND N_PRT > 0.
    ADD 1 TO LV_NC.
  ENDLOOP.

  IF GV_NV_CTX IS INITIAL.
    WRITE LV_ACT TO LV_N LEFT-JUSTIFIED.
    WRITE LV_DEL TO LV_D LEFT-JUSTIFIED.
    CONCATENATE 'MIC umum' LV_MAT '-' LV_N 'aktif,' LV_D 'hapus'
      INTO LV_T SEPARATED BY SPACE.
    IF LV_NC > 0.
      WRITE LV_NC TO LV_N LEFT-JUSTIFIED.
      CONCATENATE LV_T '|' LV_N 'cust khusus tdk ikut'
        INTO LV_T SEPARATED BY SPACE.
    ENDIF.
  ELSE.
    READ TABLE GT_NV_CSUM INTO LS_CS WITH KEY KUNNR = GV_NV_CTX.
    WRITE LS_CS-N_PRT  TO LV_N LEFT-JUSTIFIED.
    WRITE LS_CS-N_MISS TO LV_D LEFT-JUSTIFIED.
    CONCATENATE 'MIC' LS_CS-NAME1 '-' LV_MAT ':' LV_N 'dicetak,' LV_D
                'umum tdk ikut'
      INTO LV_T SEPARATED BY SPACE.
  ENDIF.
  GO_NV_GRID_I->SET_GRIDTITLE( LV_T ).

  IF LV_NC = 0.
    CONCATENATE 'Pemakai MIC -' LV_MAT ': belum ada customer khusus'
      INTO LV_T SEPARATED BY SPACE.
  ELSE.
    WRITE LV_NC TO LV_N LEFT-JUSTIFIED.
    CONCATENATE 'Pemakai MIC -' LV_MAT ':' LV_N
                'customer khusus (klik nama = ubah MIC-nya)'
      INTO LV_T SEPARATED BY SPACE.
  ENDIF.
  GO_NV_GRID_K->SET_GRIDTITLE( LV_T ).

  LV_ACT = LINES( GT_NV_MAT ).
  WRITE LV_ACT TO LV_N LEFT-JUSTIFIED.
  CONCATENATE 'Material (' LV_N ')' INTO LV_T SEPARATED BY SPACE.
  GO_NV_GRID_M->SET_GRIDTITLE( LV_T ).
ENDFORM.                    "NV_SET_TITLES

*&---------------------------------------------------------------------*
*&      Form  NV_MAT_OUT
*&---------------------------------------------------------------------*
FORM NV_MAT_OUT USING PV_MAT TYPE ZMAP_COA-MATNR
                CHANGING CV_OUT TYPE C.
  CLEAR CV_OUT.
  CALL FUNCTION 'CONVERSION_EXIT_MATN1_OUTPUT'
    EXPORTING
      INPUT  = PV_MAT
    IMPORTING
      OUTPUT = CV_OUT
    EXCEPTIONS
      OTHERS = 1.
  IF SY-SUBRC <> 0.
    CV_OUT = PV_MAT.
  ENDIF.
ENDFORM.                    "NV_MAT_OUT

*&---------------------------------------------------------------------*
*&      Form  NV_CHECK_GRIDS : ambil input grid lalu salin ke GT_NV_ALL
*&---------------------------------------------------------------------*
FORM NV_CHECK_GRIDS.
  IF GO_NV_GRID_I IS BOUND.
    GO_NV_GRID_I->CHECK_CHANGED_DATA( ).
  ENDIF.
  PERFORM NV_SYNC_VIEWS.
ENDFORM.                    "NV_CHECK_GRIDS

*&---------------------------------------------------------------------*
*&      Form  NV_SYNC_VIEWS
*&---------------------------------------------------------------------*
FORM NV_SYNC_VIEWS.
  DATA LS_V TYPE TY_NV_V.
  LOOP AT GT_NV_MIC INTO LS_V.
    PERFORM NV_SYNC_ROW USING LS_V.
  ENDLOOP.
ENDFORM.                    "NV_SYNC_VIEWS

*&---------------------------------------------------------------------*
*&      Form  NV_SYNC_ROW
*&---------------------------------------------------------------------*
FORM NV_SYNC_ROW USING PS_V TYPE TY_NV_V.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = PS_V-ROWID.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  IF <A>-SEQ_NO      = PS_V-SEQ_NO
     AND <A>-MIC_DESC    = PS_V-MIC_DESC
     AND <A>-LOWER_LIMIT = PS_V-LOWER_LIMIT
     AND <A>-UPPER_LIMIT = PS_V-UPPER_LIMIT
     AND <A>-UOM         = PS_V-UOM
     AND <A>-METHOD      = PS_V-METHOD
     AND <A>-MAPPING     = PS_V-MAPPING
     AND <A>-MIC         = PS_V-MIC
     AND <A>-KUNNR       = PS_V-KUNNR.
    RETURN.
  ENDIF.
  <A>-SEQ_NO      = PS_V-SEQ_NO.
  <A>-MIC_DESC    = PS_V-MIC_DESC.
  <A>-LOWER_LIMIT = PS_V-LOWER_LIMIT.
  <A>-UPPER_LIMIT = PS_V-UPPER_LIMIT.
  <A>-UOM         = PS_V-UOM.
  <A>-METHOD      = PS_V-METHOD.
  <A>-MAPPING     = PS_V-MAPPING.
  IF <A>-STAT = 'N'.
    <A>-MIC   = PS_V-MIC.
    <A>-KUNNR = PS_V-KUNNR.
  ELSE.
    <A>-STAT = 'U'.
  ENDIF.
  CLEAR: <A>-ERR, <A>-REMARK.
  GV_NV_DIRTY = 'X'.
  IF <A>-KUNNR IS INITIAL.
    GV_NV_GCHG = 'X'.
  ENDIF.
ENDFORM.                    "NV_SYNC_ROW

*&---------------------------------------------------------------------*
*&      Form  NV_PICK_MAT
*&---------------------------------------------------------------------*
FORM NV_PICK_MAT USING PV_IDX.
  DATA LS_M TYPE TY_NV_MAT.
  PERFORM NV_CHECK_GRIDS.
  READ TABLE GT_NV_MAT INTO LS_M INDEX PV_IDX.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  GV_NV_MAT = LS_M-MATNR.
  CLEAR GV_NV_CTX.
  PERFORM NV_REFRESH_MAT.
  PERFORM NV_REFRESH_VIEWS.
ENDFORM.                    "NV_PICK_MAT

*&---------------------------------------------------------------------*
*&      Form  NV_UCOMM : tombol toolbar ketiga grid
*&---------------------------------------------------------------------*
FORM NV_UCOMM USING PV_UCOMM TYPE SY-UCOMM.
  IF PV_UCOMM = 'I_AUD'.
    PERFORM NV_MIC_AUDIT.
    RETURN.
  ENDIF.
  PERFORM NV_CHECK_GRIDS.
  CASE PV_UCOMM.
    WHEN 'M_ADD'. PERFORM NV_MAT_ADD USING SPACE.
    WHEN 'M_CPY'. PERFORM NV_MAT_ADD USING 'X'.
    WHEN 'M_DEL'. PERFORM NV_MAT_DEL.
    WHEN 'I_ADD'. PERFORM NV_MIC_ADD.
    WHEN 'I_UP'.  PERFORM NV_MOVE USING -1.
    WHEN 'I_DN'.  PERFORM NV_MOVE USING 1.
    WHEN 'I_DEL'. PERFORM NV_ROW_DEL USING GO_NV_GRID_I GT_NV_MIC 'X'.
    WHEN 'I_UND'. PERFORM NV_ROW_DEL USING GO_NV_GRID_I GT_NV_MIC SPACE.
    WHEN 'I_REV'. PERFORM NV_RESTORE_SELECTED.
    WHEN 'I_GEN'. CLEAR GV_NV_CTX.
    WHEN 'I_SAME'. PERFORM NV_SAME_GEN.
    WHEN 'K_LEG'. PERFORM NV_LEGEND.
    WHEN 'K_ADD'. PERFORM NV_CST_ADD.
    WHEN 'K_CPY'. PERFORM NV_CST_COPY.
    WHEN 'K_PRV'. PERFORM NV_PREVIEW.
    WHEN 'K_DEL'. PERFORM NV_CST_DEL USING 'X'.
    WHEN 'K_UND'. PERFORM NV_CST_DEL USING SPACE.
  ENDCASE.
  PERFORM NV_REFRESH_MAT.
  PERFORM NV_REFRESH_VIEWS.
  PERFORM NV_GEN_INFO.
ENDFORM.                    "NV_UCOMM

*&---------------------------------------------------------------------*
*&      Form  NV_GET_SEL : ROWID baris terpilih di grid
*&---------------------------------------------------------------------*
FORM NV_GET_SEL USING PO_GRID TYPE REF TO CL_GUI_ALV_GRID
                      PT_VIEW TYPE TY_NV_T_V
                CHANGING PT_ID TYPE TY_NV_T_ID.
  DATA: LT_ROW     TYPE LVC_T_ROW,
        LS_ROW     TYPE LVC_S_ROW,
        LS_V       TYPE TY_NV_V,
        LV_CUR_ROW TYPE I.

  REFRESH PT_ID.
  PO_GRID->GET_SELECTED_ROWS( IMPORTING ET_INDEX_ROWS = LT_ROW ).
  IF LT_ROW IS INITIAL.
    PO_GRID->GET_CURRENT_CELL( IMPORTING E_ROW = LV_CUR_ROW ).
    IF LV_CUR_ROW > 0.
      CLEAR LS_ROW.
      LS_ROW-INDEX = LV_CUR_ROW.
      APPEND LS_ROW TO LT_ROW.
    ENDIF.
  ENDIF.
  LOOP AT LT_ROW INTO LS_ROW WHERE ROWTYPE IS INITIAL.
    READ TABLE PT_VIEW INTO LS_V INDEX LS_ROW-INDEX.
    IF SY-SUBRC = 0.
      APPEND LS_V-ROWID TO PT_ID.
    ENDIF.
  ENDLOOP.
  IF PT_ID IS INITIAL.
    MESSAGE 'Pilih baris dulu' TYPE 'S' DISPLAY LIKE 'W'.
  ENDIF.
ENDFORM.                    "NV_GET_SEL

*&---------------------------------------------------------------------*
*&      Form  NV_MIC_AUDIT
*&---------------------------------------------------------------------*
FORM NV_MIC_AUDIT.
  DATA: LT_ID TYPE TY_NV_T_ID,
        LV_ID TYPE I,
        LS_DB TYPE ZMAP_COA,
        LV_MATNR TYPE ZMAP_COA-MATNR,
        LV_KUNNR TYPE ZMAP_COA-KUNNR,
        LV_TITLE TYPE LVC_TITLE,
        LT_FCAT TYPE LVC_T_FCAT,
        LS_LAYOUT TYPE LVC_S_LAYO,
        BEGIN OF LS_AUDIT,
          ACTION TYPE C LENGTH 16,
          ON_DATE TYPE C LENGTH 10,
          AT_TIME TYPE C LENGTH 8,
          BY_USER TYPE SY-UNAME,
          TERMINAL TYPE ZMAP_COA-TERM1,
        END OF LS_AUDIT,
        LT_AUDIT LIKE STANDARD TABLE OF LS_AUDIT.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  PERFORM NV_GET_SEL USING GO_NV_GRID_I GT_NV_MIC CHANGING LT_ID.
  IF LT_ID IS INITIAL.
    RETURN.
  ENDIF.
  IF LINES( LT_ID ) <> 1.
    MESSAGE 'Pilih satu baris MIC untuk melihat audit mapping.'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  READ TABLE LT_ID INTO LV_ID INDEX 1.
  READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = LV_ID.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  IF <A>-STAT = 'N'.
    MESSAGE 'Audit mapping tersedia setelah baris baru disimpan.'
      TYPE 'S' DISPLAY LIKE 'I'.
    RETURN.
  ENDIF.

  SELECT SINGLE CPUDT CPUTM USNAM TERM1 AEDAT PSOTM AENAM TERM2
    FROM ZMAP_COA INTO CORRESPONDING FIELDS OF LS_DB
    WHERE MATNR = <A>-MATNR AND MIC = <A>-MIC
      AND KUNNR = <A>-KUNNR.
  IF SY-SUBRC <> 0.
    MESSAGE 'Baris MIC tidak ditemukan di SAP. Muat ulang data.'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  WRITE <A>-MATNR TO LV_MATNR.
  WRITE <A>-KUNNR TO LV_KUNNR.
  IF LV_KUNNR IS INITIAL.
    LV_KUNNR = 'Umum'.
  ENDIF.
  CONCATENATE 'Audit Mapping COA' LV_MATNR '/' <A>-MIC '/' LV_KUNNR
    INTO LV_TITLE SEPARATED BY SPACE.

  LS_AUDIT-ACTION = 'Dibuat'.
  PERFORM NV_AUDIT_VALUE USING LS_DB-CPUDT LS_DB-CPUTM
                               LS_DB-USNAM LS_DB-TERM1
                        CHANGING LS_AUDIT-ON_DATE LS_AUDIT-AT_TIME
                                 LS_AUDIT-BY_USER LS_AUDIT-TERMINAL.
  APPEND LS_AUDIT TO LT_AUDIT.
  LS_AUDIT-ACTION = 'Terakhir diubah'.
  PERFORM NV_AUDIT_VALUE USING LS_DB-AEDAT LS_DB-PSOTM
                               LS_DB-AENAM LS_DB-TERM2
                        CHANGING LS_AUDIT-ON_DATE LS_AUDIT-AT_TIME
                                 LS_AUDIT-BY_USER LS_AUDIT-TERMINAL.
  APPEND LS_AUDIT TO LT_AUDIT.

  PERFORM NV_FC USING 'ACTION'   'Aktivitas' 16 CHANGING LT_FCAT.
  PERFORM NV_FC USING 'ON_DATE'  'Tanggal'   10 CHANGING LT_FCAT.
  PERFORM NV_FC USING 'AT_TIME'  'Jam'        8 CHANGING LT_FCAT.
  PERFORM NV_FC USING 'BY_USER'  'User'      12 CHANGING LT_FCAT.
  PERFORM NV_FC USING 'TERMINAL' 'Terminal'  36 CHANGING LT_FCAT.
  LS_LAYOUT-NO_ROWMARK = 'X'.
  LS_LAYOUT-ZEBRA = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      I_CALLBACK_PROGRAM    = SY-REPID
      I_GRID_TITLE          = LV_TITLE
      IS_LAYOUT_LVC         = LS_LAYOUT
      IT_FIELDCAT_LVC       = LT_FCAT
      I_SCREEN_START_COLUMN = 4
      I_SCREEN_START_LINE   = 4
      I_SCREEN_END_COLUMN   = 102
      I_SCREEN_END_LINE     = 12
    TABLES
      T_OUTTAB              = LT_AUDIT
    EXCEPTIONS
      OTHERS                = 1.
  IF SY-SUBRC <> 0.
    MESSAGE 'Tampilan audit mapping tidak dapat dibuka.'
      TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.                    "NV_MIC_AUDIT

FORM NV_AUDIT_VALUE USING PV_DATE TYPE D
                          PV_TIME TYPE T
                          PV_USER TYPE SY-UNAME
                          PV_TERM TYPE ZMAP_COA-TERM1
                 CHANGING CV_DATE TYPE C
                          CV_TIME TYPE C
                          CV_USER TYPE SY-UNAME
                          CV_TERM TYPE ZMAP_COA-TERM1.
  CV_DATE = '-'.
  CV_TIME = '-'.
  CV_USER = '-'.
  CV_TERM = '-'.
  IF PV_DATE IS NOT INITIAL.
    WRITE PV_DATE TO CV_DATE.
  ENDIF.
  IF PV_DATE IS NOT INITIAL OR PV_TIME IS NOT INITIAL.
    WRITE PV_TIME TO CV_TIME.
  ENDIF.
  IF PV_USER IS NOT INITIAL.
    CV_USER = PV_USER.
  ENDIF.
  IF PV_TERM IS NOT INITIAL.
    CV_TERM = PV_TERM.
  ENDIF.
ENDFORM.                    "NV_AUDIT_VALUE

*&---------------------------------------------------------------------*
*&      Form  NV_MAT_ADD : popup rekomendasi material SR / copy MIC
*&---------------------------------------------------------------------*
FORM NV_MAT_ADD USING PV_COPY TYPE C.
  TYPES: BEGIN OF LTY_PICK_MAT,
           SEL      TYPE C LENGTH 1,
           PRIO     TYPE N LENGTH 1,
           SUMBER   TYPE C LENGTH 16,
           MATNR    TYPE MARA-MATNR,
           MAKTX    TYPE MAKT-MAKTX,
           MATKL    TYPE MARA-MATKL,
           WGBEZ    TYPE T023T-WGBEZ,
           ROWCOLOR TYPE C LENGTH 4,
         END OF LTY_PICK_MAT,
         BEGIN OF LTY_MAKT,
           MATNR TYPE MAKT-MATNR,
           MAKTX TYPE MAKT-MAKTX,
         END OF LTY_MAKT,
         BEGIN OF LTY_MATKEY,
           MATNR TYPE MARA-MATNR,
         END OF LTY_MATKEY.
  DATA: LT_PICK  TYPE STANDARD TABLE OF LTY_PICK_MAT,
        LS_PICK  TYPE LTY_PICK_MAT,
        LT_SEL   TYPE STANDARD TABLE OF LTY_PICK_MAT,
        LT_MAKT  TYPE STANDARD TABLE OF LTY_MAKT,
        LS_MAKT  TYPE LTY_MAKT,
        LT_MAPL  TYPE STANDARD TABLE OF LTY_MATKEY,
        LT_EXIST TYPE STANDARD TABLE OF LTY_MATKEY,
        LT_FC    TYPE LVC_T_FCAT,
        LS_FC    TYPE LVC_S_FCAT,
        LV_OK    TYPE C LENGTH 1,
        LV_TITLE TYPE LVC_TITLE,
        LV_OUT   TYPE C LENGTH 40,
        LV_MAT   TYPE ZMAP_COA-MATNR,
        LV_SRC   TYPE ZMAP_COA-MATNR,
        LV_FIRST TYPE ZMAP_COA-MATNR,
        LS_M     TYPE TY_NV_MAT,
        LS_A     TYPE TY_NV_ALL,
        LT_NEW   TYPE STANDARD TABLE OF TY_NV_ALL,
        LT_DB    TYPE STANDARD TABLE OF ZMAP_COA,
        LS_DB    TYPE ZMAP_COA,
        LV_DBEX  TYPE C LENGTH 1,
        LV_CNT   TYPE I,
        LV_SKIP  TYPE I,
        LV_N1    TYPE C LENGTH 10,
        LV_N2    TYPE C LENGTH 10,
        LV_MSG   TYPE C LENGTH 140.
  FIELD-SYMBOLS <P> TYPE LTY_PICK_MAT.

  IF PV_COPY = 'X'.
    IF GV_NV_MAT IS INITIAL.
      MESSAGE 'Pilih material sumber dulu' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_OUT.
    CONDENSE LV_OUT.
    CONCATENATE 'Copy MIC' LV_OUT 'ke Material SR (Hijau=Insp.Plan)'
      INTO LV_TITLE SEPARATED BY SPACE.
  ELSE.
    LV_TITLE = 'Pilih Material SR (Hijau = Inspection Plan)'.
  ENDIF.

* Ambil material Slitt Roll (SR*) aktif sesuai grup SR-* (T023T)
  SELECT M~MATNR M~MATKL T~WGBEZ
    FROM MARA AS M
    INNER JOIN T023T AS T
      ON T~MATKL = M~MATKL
     AND T~SPRAS = 'E'
    INTO CORRESPONDING FIELDS OF TABLE LT_PICK
    WHERE M~MATNR LIKE 'SR%'
      AND M~LVORM = SPACE
      AND T~WGBEZ LIKE 'SR-%'.
  IF LT_PICK IS INITIAL.
    MESSAGE 'Tidak ada material Slitt Roll (SR*) aktif di MARA'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  SORT LT_PICK BY MATNR.
  DELETE ADJACENT DUPLICATES FROM LT_PICK COMPARING MATNR.

* Deskripsi material (MAKT) dan Inspection Plan aktif (MAPL PLNTY=Q)
  IF LT_PICK IS NOT INITIAL.
    SELECT MATNR MAKTX
      FROM MAKT
      INTO TABLE LT_MAKT
      FOR ALL ENTRIES IN LT_PICK
      WHERE MATNR = LT_PICK-MATNR
        AND SPRAS = 'E'.
    SORT LT_MAKT BY MATNR.

    SELECT MATNR
      FROM MAPL
      INTO TABLE LT_MAPL
      FOR ALL ENTRIES IN LT_PICK
      WHERE MATNR = LT_PICK-MATNR
        AND PLNTY = 'Q'
        AND LOEKZ = SPACE.
    SORT LT_MAPL BY MATNR.
    DELETE ADJACENT DUPLICATES FROM LT_MAPL COMPARING MATNR.
  ENDIF.

* Material yang sudah punya mapping di ZMAP_COA
  SELECT MATNR
    FROM ZMAP_COA
    INTO TABLE LT_EXIST.
  SORT LT_EXIST BY MATNR.
  DELETE ADJACENT DUPLICATES FROM LT_EXIST COMPARING MATNR.

* Beri rekomendasi & saring material yang tidak relevan
  LOOP AT LT_PICK ASSIGNING <P>.
    CLEAR LS_MAKT.
    READ TABLE LT_MAKT INTO LS_MAKT
      WITH KEY MATNR = <P>-MATNR BINARY SEARCH.
    IF SY-SUBRC = 0.
      <P>-MAKTX = LS_MAKT-MAKTX.
    ENDIF.

    CLEAR LV_DBEX.
    READ TABLE LT_EXIST TRANSPORTING NO FIELDS
      WITH KEY MATNR = <P>-MATNR BINARY SEARCH.
    IF SY-SUBRC = 0.
      LV_DBEX = 'X'.
    ENDIF.

    IF PV_COPY = 'X'.
      IF <P>-MATNR = GV_NV_MAT OR LV_DBEX = 'X'.
        <P>-PRIO = '9'.
        CONTINUE.
      ENDIF.
      READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
        WITH KEY MATNR = <P>-MATNR.
      IF SY-SUBRC = 0.
        <P>-PRIO = '9'.
        CONTINUE.
      ENDIF.
    ELSE.
      READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS
        WITH KEY MATNR = <P>-MATNR.
      IF SY-SUBRC = 0.
        <P>-PRIO = '9'.
        CONTINUE.
      ENDIF.
    ENDIF.

    IF LV_DBEX = 'X'.
      <P>-PRIO     = '3'.
      <P>-SUMBER   = 'Ada di ZMAP_COA'.
      <P>-ROWCOLOR = 'C300'.
    ELSE.
      READ TABLE LT_MAPL TRANSPORTING NO FIELDS
        WITH KEY MATNR = <P>-MATNR BINARY SEARCH.
      IF SY-SUBRC = 0.
        <P>-PRIO     = '1'.
        <P>-SUMBER   = 'Inspection Plan'.
        <P>-ROWCOLOR = 'C500'.
      ELSE.
        <P>-PRIO     = '2'.
        <P>-SUMBER   = 'Master MARA'.
        <P>-ROWCOLOR = SPACE.
      ENDIF.
    ENDIF.
  ENDLOOP.
  DELETE LT_PICK WHERE PRIO = '9'.
  SORT LT_PICK BY PRIO MATNR.

  IF LT_PICK IS INITIAL.
    IF PV_COPY = 'X'.
      MESSAGE 'Semua material Slitt Roll (SR*) sudah punya mapping'
        TYPE 'S' DISPLAY LIKE 'W'.
    ELSE.
      MESSAGE 'Semua material Slitt Roll (SR*) sudah ada di daftar'
        TYPE 'S' DISPLAY LIKE 'W'.
    ENDIF.
    RETURN.
  ENDIF.

  DEFINE _NV_PFM.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-OUTPUTLEN = &3.
    APPEND LS_FC TO LT_FC.
  END-OF-DEFINITION.

  REFRESH LT_FC.
  _NV_PFM 'SEL'    'Pilih'              5.
  _NV_PFM 'SUMBER' 'Rekomendasi'       16.
  _NV_PFM 'MATNR'  'Material'          14.
  _NV_PFM 'MAKTX'  'Deskripsi Material' 38.
  _NV_PFM 'MATKL'  'Mat. Group'        10.
  _NV_PFM 'WGBEZ'  'Nama Group'        22.

  PERFORM NV_POPUP_GRID_PICK USING LV_TITLE LT_FC
                             CHANGING LT_PICK LV_OK.
  IF LV_OK IS INITIAL.
    RETURN.
  ENDIF.

  LOOP AT LT_PICK INTO LS_PICK WHERE SEL = 'X'.
    APPEND LS_PICK TO LT_SEL.
  ENDLOOP.
  IF LT_SEL IS INITIAL.
    MESSAGE 'Tidak ada material yang dicentang'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  LV_SRC = GV_NV_MAT.
  LOOP AT LT_SEL INTO LS_PICK.
    LV_MAT = LS_PICK-MATNR.
    IF LV_FIRST IS INITIAL.
      LV_FIRST = LV_MAT.
    ENDIF.

*   Material sudah ada (di layar atau di DB tapi tersaring filter)
    READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS
      WITH KEY MATNR = LV_MAT.
    IF SY-SUBRC <> 0.
      REFRESH LT_DB.
      SELECT * FROM ZMAP_COA INTO TABLE LT_DB
        WHERE MATNR = LV_MAT.
      LOOP AT LT_DB INTO LS_DB.
        CLEAR LS_A.
        MOVE-CORRESPONDING LS_DB TO LS_A.
        ADD 1 TO GV_NV_ROWID.
        LS_A-ROWID = GV_NV_ROWID.
        IF LS_A-KUNNR IS INITIAL.
          LS_A-PANEL = 'I'.
        ELSE.
          LS_A-PANEL = 'K'.
        ENDIF.
        APPEND LS_A TO GT_NV_ALL.
      ENDLOOP.
      IF LT_DB IS NOT INITIAL.
        PERFORM NV_FILL_NAME1.
      ENDIF.
      CLEAR LS_M.
      LS_M-MATNR = LV_MAT.
      LS_M-MAKTX = LS_PICK-MAKTX.
      APPEND LS_M TO GT_NV_MAT.
    ENDIF.

    IF PV_COPY = 'X'.
      READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
        WITH KEY MATNR = LV_MAT.
      IF SY-SUBRC = 0.
        ADD 1 TO LV_SKIP.
        CONTINUE.
      ENDIF.
      LOOP AT GT_NV_ALL INTO LS_A
        WHERE MATNR = LV_SRC AND DELETION <> 'X'.
        LS_A-MATNR = LV_MAT.
        ADD 1 TO GV_NV_ROWID.
        LS_A-ROWID = GV_NV_ROWID.
        LS_A-STAT  = 'N'.
        CLEAR: LS_A-CPUDT, LS_A-CPUTM, LS_A-USNAM, LS_A-TERM1,
               LS_A-AEDAT, LS_A-PSOTM, LS_A-AENAM, LS_A-TERM2,
               LS_A-ERR, LS_A-REMARK.
        APPEND LS_A TO LT_NEW.
      ENDLOOP.
      ADD 1 TO LV_CNT.
    ELSE.
      ADD 1 TO LV_CNT.
    ENDIF.
  ENDLOOP.

  PERFORM NV_FILL_MAKTX.
  SORT GT_NV_MAT BY MATNR.
  IF LT_NEW IS NOT INITIAL.
    APPEND LINES OF LT_NEW TO GT_NV_ALL.
    GV_NV_DIRTY = 'X'.
  ENDIF.
  IF LV_FIRST IS NOT INITIAL.
    GV_NV_MAT = LV_FIRST.
    CLEAR GV_NV_CTX.
  ENDIF.

  WRITE LV_CNT TO LV_N1 LEFT-JUSTIFIED.
  IF PV_COPY = 'X'.
    IF LV_SKIP > 0.
      WRITE LV_SKIP TO LV_N2 LEFT-JUSTIFIED.
      CONCATENATE LV_N1 'material di-copy,' LV_N2
                  'dilewati (sudah punya mapping).'
        INTO LV_MSG SEPARATED BY SPACE.
    ELSE.
      CONCATENATE LV_N1
                  'material tujuan diisi salinan MIC. Cek lalu Simpan.'
        INTO LV_MSG SEPARATED BY SPACE.
    ENDIF.
    MESSAGE LV_MSG TYPE 'S'.
  ELSEIF LV_CNT > 1.
    CONCATENATE LV_N1 'material SR ditambahkan ke daftar.'
      INTO LV_MSG SEPARATED BY SPACE.
    MESSAGE LV_MSG TYPE 'S'.
  ENDIF.
ENDFORM.                    "NV_MAT_ADD

*&---------------------------------------------------------------------*
*&      Form  NV_MAT_DEL : tandai hapus semua baris material terpilih
*&---------------------------------------------------------------------*
FORM NV_MAT_DEL.
  DATA: LV_ANS TYPE C LENGTH 1,
        LV_OUT TYPE C LENGTH 40,
        LV_Q   TYPE C LENGTH 200.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  IF GV_NV_MAT IS INITIAL.
    RETURN.
  ENDIF.
  PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_OUT.
  CONCATENATE 'Tandai hapus semua MIC & customer khusus material'
              LV_OUT '? (berlaku setelah Simpan)'
    INTO LV_Q SEPARATED BY SPACE.
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      TITLEBAR              = 'Hapus material'
      TEXT_QUESTION         = LV_Q
      TEXT_BUTTON_1         = 'Hapus'
      TEXT_BUTTON_2         = 'Batal'
      DEFAULT_BUTTON        = '2'
      DISPLAY_CANCEL_BUTTON = SPACE
    IMPORTING
      ANSWER                = LV_ANS
    EXCEPTIONS
      OTHERS                = 1.
  IF LV_ANS <> '1'.
    RETURN.
  ENDIF.
  DELETE GT_NV_ALL WHERE MATNR = GV_NV_MAT AND STAT = 'N'.
  LOOP AT GT_NV_ALL ASSIGNING <A>
    WHERE MATNR = GV_NV_MAT AND DELETION <> 'X'.
    <A>-DELETION = 'X'.
    <A>-STAT     = 'U'.
  ENDLOOP.
  GV_NV_DIRTY = 'X'.
ENDFORM.                    "NV_MAT_DEL

*&---------------------------------------------------------------------*
*&      Form  NV_ROW_ADD : baris kosong di panel MIC (I) / customer (K)
*&---------------------------------------------------------------------*
FORM NV_ROW_ADD USING PV_PANEL TYPE C.
  DATA: LS_A   TYPE TY_NV_ALL,
        LV_MAX TYPE ZMAP_COA-SEQ_NO.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  IF GV_NV_MAT IS INITIAL.
    MESSAGE 'Pilih atau buat material dulu' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  CLEAR LS_A.
  LS_A-MATNR = GV_NV_MAT.
  LS_A-PANEL = PV_PANEL.
  LS_A-STAT  = 'N'.
  ADD 1 TO GV_NV_ROWID.
  LS_A-ROWID = GV_NV_ROWID.
  IF PV_PANEL = 'I'.
    LV_MAX = 0.
    LOOP AT GT_NV_ALL ASSIGNING <A>
      WHERE MATNR = GV_NV_MAT AND PANEL = 'I'.
      IF <A>-SEQ_NO > LV_MAX.
        LV_MAX = <A>-SEQ_NO.
      ENDIF.
    ENDLOOP.
    LS_A-SEQ_NO = LV_MAX + 1.
  ENDIF.
  APPEND LS_A TO GT_NV_ALL.
  GV_NV_DIRTY = 'X'.
ENDFORM.                    "NV_ROW_ADD

*&---------------------------------------------------------------------*
*&      Form  NV_MIC_ADD : popup pilih MIC QPMK valid (gaya ZQM001B)
*&---------------------------------------------------------------------*
FORM NV_MIC_ADD.
  TYPES: BEGIN OF LTY_PLMK,
           VERWMERKM  TYPE PLMK-VERWMERKM,
           MASSEINHSW TYPE PLMK-MASSEINHSW,
         END OF LTY_PLMK,
         BEGIN OF LTY_ASIS,
           MATNR     TYPE ZMAP_COA-MATNR,
           MIC       TYPE ZMAP_COA-MIC,
           MIC_DESC  TYPE ZMAP_COA-MIC_DESC,
           UOM       TYPE ZMAP_COA-UOM,
           METHOD    TYPE ZMAP_COA-METHOD,
           MAPPING   TYPE ZMAP_COA-MAPPING,
           REF_MATNR TYPE C LENGTH 24,
         END OF LTY_ASIS,
         BEGIN OF LTY_PM_ALL,
           VERWMERKM TYPE PLMK-VERWMERKM,
           MATNR     TYPE MAPL-MATNR,
         END OF LTY_PM_ALL,
         BEGIN OF LTY_PM_REF,
           VERWMERKM TYPE PLMK-VERWMERKM,
           REF_MATNR TYPE C LENGTH 24,
         END OF LTY_PM_REF.
  DATA: LT_QPMK  TYPE STANDARD TABLE OF TY_NV_PICK_QPMK,
        LS_QPMK  TYPE TY_NV_PICK_QPMK,
        LT_SEL   TYPE STANDARD TABLE OF TY_NV_PICK_QPMK,
        LT_PLMK  TYPE SORTED TABLE OF LTY_PLMK WITH NON-UNIQUE KEY VERWMERKM,
        LS_PLMK  TYPE LTY_PLMK,
        LT_ASIS  TYPE STANDARD TABLE OF LTY_ASIS,
        LS_ASIS  TYPE LTY_ASIS,
        LT_REF   TYPE SORTED TABLE OF LTY_ASIS WITH UNIQUE KEY MIC,
        LS_REF   TYPE LTY_ASIS,
        LT_PM_ALL TYPE STANDARD TABLE OF LTY_PM_ALL,
        LS_PM_ALL TYPE LTY_PM_ALL,
        LT_PM_REF TYPE SORTED TABLE OF LTY_PM_REF WITH UNIQUE KEY VERWMERKM,
        LS_PM_REF TYPE LTY_PM_REF,
        LV_VALM  TYPE C LENGTH 1,
        LV_EXM   TYPE C LENGTH 1,
        LV_MOUT  TYPE C LENGTH 18,
        LV_LEN   TYPE I,
        LT_FC    TYPE LVC_T_FCAT,
        LS_FC    TYPE LVC_S_FCAT,
        LV_OK    TYPE C LENGTH 1,
        LV_MAT   TYPE C LENGTH 40,
        LV_TITLE TYPE LVC_TITLE,
        LV_MAX   TYPE ZMAP_COA-SEQ_NO,
        LS_A     TYPE TY_NV_ALL,
        LV_ADD   TYPE I,
        LV_N     TYPE C LENGTH 10,
        LV_MSG   TYPE C LENGTH 120,
        LS_CS    TYPE TY_NV_CSUM,
        LT_NEWID TYPE TY_NV_T_ID,
        LV_USED  TYPE C LENGTH 1,
        LV_NR    TYPE I,
        LV_NK    TYPE I,
        LV_N2    TYPE C LENGTH 10,
        LV_N3    TYPE C LENGTH 10.
  FIELD-SYMBOLS: <A> TYPE TY_NV_ALL,
                 <Q> TYPE TY_NV_PICK_QPMK,
                 <R> TYPE LTY_ASIS,
                 <P> TYPE LTY_PM_REF.

  IF GV_NV_MAT IS INITIAL.
    MESSAGE 'Pilih atau buat material dulu' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  SELECT DISTINCT Q~MKMNR T~KURZTEXT Q~ZAEHLER
    FROM QPMK AS Q
    INNER JOIN MARC AS M ON M~WERKS = Q~ZAEHLER
    LEFT OUTER JOIN QPMT AS T
      ON T~ZAEHLER = Q~ZAEHLER
     AND T~MKMNR   = Q~MKMNR
     AND T~VERSION = Q~VERSION
     AND T~SPRACHE = SY-LANGU
    INTO CORRESPONDING FIELDS OF TABLE LT_QPMK
    WHERE Q~LOEKZ = '2'
      AND M~MATNR = GV_NV_MAT.
  SORT LT_QPMK BY MKMNR ZAEHLER.
  DELETE ADJACENT DUPLICATES FROM LT_QPMK COMPARING MKMNR.

* MIC yang sudah ada di set pilihan (UMUM atau customer) tidak ditawarkan lagi
  LOOP AT GT_NV_ALL ASSIGNING <A>
    WHERE MATNR = GV_NV_MAT AND KUNNR = GV_NV_CTX.
    DELETE LT_QPMK WHERE MKMNR = <A>-MIC.
  ENDLOOP.

  IF LT_QPMK IS INITIAL AND GV_NV_CTX IS INITIAL.
    MESSAGE 'Semua MIC valid untuk material ini sudah ada (atau belum ada di QPMK)'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

* Prioritas 1: Inspection Plan aktif material (MAPL + PLMK)
  SELECT DISTINCT K~VERWMERKM K~MASSEINHSW
    FROM MAPL AS M
    INNER JOIN PLMK AS K
      ON K~PLNTY = M~PLNTY AND K~PLNNR = M~PLNNR
    INTO TABLE LT_PLMK
    WHERE M~MATNR = GV_NV_MAT
      AND M~LOEKZ = SPACE
      AND K~LOEKZ = SPACE.

* Prioritas 2: Data mapping as-is dari ZMAP_COA aktif
  SELECT MATNR MIC MIC_DESC UOM METHOD MAPPING
    FROM ZMAP_COA
    INTO CORRESPONDING FIELDS OF TABLE LT_ASIS
    WHERE DELETION <> 'X'.
  SORT LT_ASIS BY MIC MATNR.
  LOOP AT LT_ASIS INTO LS_ASIS.
    CLEAR LV_VALM.
    IF LS_ASIS-MAPPING = 'JR Base Film'
       OR LS_ASIS-MAPPING = 'JR Converting'
       OR LS_ASIS-MAPPING = 'SR Base Film'
       OR LS_ASIS-MAPPING = 'SR Converting'.
      LV_VALM = 'X'.
    ENDIF.
    PERFORM NV_MAT_OUT USING LS_ASIS-MATNR CHANGING LV_MOUT.
    CONDENSE LV_MOUT.
    READ TABLE LT_REF ASSIGNING <R> WITH TABLE KEY MIC = LS_ASIS-MIC.
    IF SY-SUBRC <> 0.
      IF LV_VALM IS INITIAL.
        CLEAR LS_ASIS-MAPPING.
      ENDIF.
      LS_ASIS-REF_MATNR = LV_MOUT.
      INSERT LS_ASIS INTO TABLE LT_REF.
    ELSE.
      CLEAR LV_EXM.
      IF <R>-MAPPING IS NOT INITIAL.
        LV_EXM = 'X'.
      ENDIF.
      IF <R>-MIC_DESC IS INITIAL AND LS_ASIS-MIC_DESC IS NOT INITIAL.
        <R>-MIC_DESC = LS_ASIS-MIC_DESC.
      ENDIF.
      IF <R>-UOM IS INITIAL AND LS_ASIS-UOM IS NOT INITIAL.
        <R>-UOM = LS_ASIS-UOM.
      ENDIF.
      IF <R>-METHOD IS INITIAL AND LS_ASIS-METHOD IS NOT INITIAL.
        <R>-METHOD = LS_ASIS-METHOD.
      ENDIF.
      IF LV_EXM IS INITIAL AND LV_VALM = 'X'.
        <R>-MAPPING = LS_ASIS-MAPPING.
      ENDIF.
      IF LV_MOUT IS NOT INITIAL AND <R>-REF_MATNR NS LV_MOUT.
        LV_LEN = STRLEN( <R>-REF_MATNR ) + 2 + STRLEN( LV_MOUT ).
        IF LV_LEN <= 24.
          CONCATENATE <R>-REF_MATNR ',' LV_MOUT INTO <R>-REF_MATNR
            SEPARATED BY SPACE.
        ELSEIF <R>-REF_MATNR NS '...' AND STRLEN( <R>-REF_MATNR ) <= 21.
          CONCATENATE <R>-REF_MATNR '...' INTO <R>-REF_MATNR.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDLOOP.

* Fallback Material dari Inspection Plan global (MAPL + PLMK)
  SELECT DISTINCT K~VERWMERKM M~MATNR
    FROM MAPL AS M
    INNER JOIN PLMK AS K
      ON K~PLNTY = M~PLNTY AND K~PLNNR = M~PLNNR
    INTO TABLE LT_PM_ALL
    WHERE M~LOEKZ = SPACE
      AND K~LOEKZ = SPACE
      AND K~VERWMERKM <> SPACE.
  SORT LT_PM_ALL BY VERWMERKM MATNR.
  LOOP AT LT_PM_ALL INTO LS_PM_ALL.
    LV_MOUT = LS_PM_ALL-MATNR.
    SHIFT LV_MOUT LEFT DELETING LEADING '0'.
    CONDENSE LV_MOUT.
    IF LV_MOUT IS INITIAL.
      CONTINUE.
    ENDIF.
    READ TABLE LT_PM_REF ASSIGNING <P>
      WITH TABLE KEY VERWMERKM = LS_PM_ALL-VERWMERKM.
    IF SY-SUBRC <> 0.
      CLEAR LS_PM_REF.
      LS_PM_REF-VERWMERKM = LS_PM_ALL-VERWMERKM.
      LS_PM_REF-REF_MATNR = LV_MOUT.
      INSERT LS_PM_REF INTO TABLE LT_PM_REF.
    ELSEIF <P>-REF_MATNR NS LV_MOUT.
      LV_LEN = STRLEN( <P>-REF_MATNR ) + 2 + STRLEN( LV_MOUT ).
      IF LV_LEN <= 24.
        CONCATENATE <P>-REF_MATNR ',' LV_MOUT INTO <P>-REF_MATNR
          SEPARATED BY SPACE.
      ELSEIF <P>-REF_MATNR NS '...' AND STRLEN( <P>-REF_MATNR ) <= 21.
        CONCATENATE <P>-REF_MATNR '...' INTO <P>-REF_MATNR.
      ENDIF.
    ENDIF.
  ENDLOOP.

* Beri label rekomendasi & highlight warna
  LOOP AT LT_QPMK ASSIGNING <Q>.
    <Q>-PRIO     = '2'.
    <Q>-SUMBER   = 'Master QPMK'.
    <Q>-ROWCOLOR = SPACE.

    READ TABLE LT_REF INTO LS_REF WITH TABLE KEY MIC = <Q>-MKMNR.
    IF SY-SUBRC = 0.
      IF <Q>-KURZTEXT IS INITIAL AND LS_REF-MIC_DESC IS NOT INITIAL.
        <Q>-KURZTEXT = LS_REF-MIC_DESC.
      ENDIF.
      <Q>-REF_MATNR = LS_REF-REF_MATNR.
      <Q>-UOM       = LS_REF-UOM.
      <Q>-METHOD    = LS_REF-METHOD.
      <Q>-MAPPING   = LS_REF-MAPPING.
    ENDIF.

    IF <Q>-REF_MATNR IS INITIAL.
      READ TABLE LT_PM_REF INTO LS_PM_REF
        WITH TABLE KEY VERWMERKM = <Q>-MKMNR.
      IF SY-SUBRC = 0.
        <Q>-REF_MATNR = LS_PM_REF-REF_MATNR.
      ENDIF.
    ENDIF.

    READ TABLE LT_PLMK INTO LS_PLMK WITH TABLE KEY VERWMERKM = <Q>-MKMNR.
    IF SY-SUBRC = 0.
      IF <Q>-UOM IS INITIAL AND LS_PLMK-MASSEINHSW IS NOT INITIAL.
        <Q>-UOM = LS_PLMK-MASSEINHSW.
      ENDIF.
      <Q>-PRIO     = '1'.
      <Q>-SUMBER   = 'Inspection Plan'.
      <Q>-ROWCOLOR = 'C500'.
    ENDIF.
  ENDLOOP.
* Sumber paling atas untuk customer: MIC umum aktif yang belum ada di set customer
  IF GV_NV_CTX IS NOT INITIAL.
    READ TABLE GT_NV_CSUM INTO LS_CS WITH KEY KUNNR = GV_NV_CTX.
    LOOP AT GT_NV_ALL INTO LS_A
      WHERE MATNR = GV_NV_MAT AND KUNNR = SPACE AND DELETION <> 'X'.
      READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
        WITH KEY MATNR = GV_NV_MAT MIC = LS_A-MIC KUNNR = GV_NV_CTX.
      IF SY-SUBRC = 0.
        CONTINUE.
      ENDIF.
      DELETE LT_QPMK WHERE MKMNR = LS_A-MIC.
      CLEAR LS_QPMK.
      LS_QPMK-PRIO        = '0'.
      LS_QPMK-SUMBER      = 'Mapping umum'.
      LS_QPMK-MKMNR       = LS_A-MIC.
      LS_QPMK-KURZTEXT    = LS_A-MIC_DESC.
      LS_QPMK-REF_MATNR   = 'MIC umum'.
      LS_QPMK-UOM         = LS_A-UOM.
      LS_QPMK-METHOD      = LS_A-METHOD.
      LS_QPMK-MAPPING     = LS_A-MAPPING.
      LS_QPMK-SEQ_NO      = LS_A-SEQ_NO.
      LS_QPMK-LOWER_LIMIT = LS_A-LOWER_LIMIT.
      LS_QPMK-UPPER_LIMIT = LS_A-UPPER_LIMIT.
      LS_QPMK-ROWCOLOR    = 'C410'.
      APPEND LS_QPMK TO LT_QPMK.
    ENDLOOP.
  ENDIF.
  SORT LT_QPMK BY PRIO MKMNR.
  IF LT_QPMK IS INITIAL.
    MESSAGE 'Semua MIC valid untuk pilihan ini sudah ada (atau belum ada di QPMK)'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  DEFINE _NV_PFQ.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-OUTPUTLEN = &3.
    APPEND LS_FC TO LT_FC.
  END-OF-DEFINITION.

  REFRESH LT_FC.
  _NV_PFQ 'SEL'       'Pilih'           5.
  _NV_PFQ 'SUMBER'    'Rekomendasi'    15.
  _NV_PFQ 'MKMNR'     'MIC'             9.
  _NV_PFQ 'KURZTEXT'  'Deskripsi MIC'  28.
  _NV_PFQ 'REF_MATNR' 'Material'       18.
  _NV_PFQ 'UOM'       'UoM'             8.
  _NV_PFQ 'METHOD'    'Method'         14.
  _NV_PFQ 'MAPPING'   'Mapping'        14.
  IF GV_NV_CTX IS NOT INITIAL.
    _NV_PFQ 'LOWER_LIMIT' 'Lower'       10.
    _NV_PFQ 'UPPER_LIMIT' 'Upper'       10.
  ENDIF.
  _NV_PFQ 'ZAEHLER'   'Plant'           5.

  PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_MAT.
  IF GV_NV_CTX IS INITIAL.
    CONCATENATE 'Pilih MIC' LV_MAT '(Hijau = Inspection Plan)'
      INTO LV_TITLE SEPARATED BY SPACE.
  ELSE.
    CONCATENATE 'Tambah MIC' LS_CS-NAME1 LV_MAT '(Biru=umum, Hijau=Insp.Plan)'
      INTO LV_TITLE SEPARATED BY SPACE.
  ENDIF.
  PERFORM NV_POPUP_GRID_PICK USING LV_TITLE LT_FC
                             CHANGING LT_QPMK LV_OK.
  IF LV_OK IS INITIAL.
    RETURN.
  ENDIF.

  LOOP AT LT_QPMK INTO LS_QPMK WHERE SEL = 'X'.
    APPEND LS_QPMK TO LT_SEL.
  ENDLOOP.
  IF LT_SEL IS INITIAL.
    MESSAGE 'Tidak ada MIC yang dicentang' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  LV_MAX = 0.
  LOOP AT GT_NV_ALL ASSIGNING <A>
    WHERE MATNR = GV_NV_MAT AND KUNNR = GV_NV_CTX.
    IF <A>-SEQ_NO > LV_MAX.
      LV_MAX = <A>-SEQ_NO.
    ENDIF.
  ENDLOOP.

  LOOP AT LT_SEL INTO LS_QPMK.
    CLEAR LS_A.
    LS_A-MATNR = GV_NV_MAT.
    IF GV_NV_CTX IS INITIAL.
      LS_A-PANEL = 'I'.
    ELSE.
      LS_A-PANEL = 'K'.
      LS_A-KUNNR = GV_NV_CTX.
      LS_A-NAME1 = LS_CS-NAME1.
    ENDIF.
    LS_A-STAT = 'N'.
    ADD 1 TO GV_NV_ROWID.
    LS_A-ROWID    = GV_NV_ROWID.
    LS_A-MIC      = LS_QPMK-MKMNR.
    LS_A-MIC_DESC = LS_QPMK-KURZTEXT.
    LS_A-UOM      = LS_QPMK-UOM.
    LS_A-METHOD   = LS_QPMK-METHOD.
    LS_A-MAPPING  = LS_QPMK-MAPPING.
    IF LS_QPMK-PRIO = '0'.
*     Dari mapping umum: nilai Lower/Upper ikut, urutan ikut umum bila masih kosong
      LS_A-LOWER_LIMIT = LS_QPMK-LOWER_LIMIT.
      LS_A-UPPER_LIMIT = LS_QPMK-UPPER_LIMIT.
      CLEAR LV_USED.
      READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
        WITH KEY MATNR = GV_NV_MAT KUNNR = GV_NV_CTX
                 SEQ_NO = LS_QPMK-SEQ_NO DELETION = SPACE.
      IF SY-SUBRC = 0.
        LV_USED = 'X'.
      ENDIF.
      IF LV_USED IS INITIAL AND LS_QPMK-SEQ_NO > 0.
        LS_A-SEQ_NO = LS_QPMK-SEQ_NO.
        IF LS_A-SEQ_NO > LV_MAX.
          LV_MAX = LS_A-SEQ_NO.
        ENDIF.
      ELSE.
        LV_MAX = LV_MAX + 1.
        LS_A-SEQ_NO = LV_MAX.
      ENDIF.
    ELSE.
      LV_MAX = LV_MAX + 1.
      LS_A-SEQ_NO = LV_MAX.
    ENDIF.
    APPEND LS_A TO GT_NV_ALL.
    APPEND LS_A-ROWID TO LT_NEWID.
    GV_NV_SELID = LS_A-ROWID.
    ADD 1 TO LV_ADD.
  ENDLOOP.

  IF LV_ADD > 0.
    GV_NV_DIRTY = 'X'.
*   MIC baru di UMUM: tawarkan ke customer khusus (customer berdiri sendiri)
    IF GV_NV_CTX IS INITIAL.
      PERFORM NV_MIC_TO_CUST USING LT_NEWID CHANGING LV_NR LV_NK.
    ENDIF.
    WRITE LV_ADD TO LV_N LEFT-JUSTIFIED.
    IF LV_NR > 0.
      WRITE LV_NR TO LV_N2 LEFT-JUSTIFIED.
      WRITE LV_NK TO LV_N3 LEFT-JUSTIFIED.
      CONCATENATE LV_N 'MIC ditambah ke umum dan' LV_N2 'baris ke' LV_N3
                  'customer khusus. Lengkapi Limit lalu Simpan.'
        INTO LV_MSG SEPARATED BY SPACE.
    ELSE.
      CONCATENATE LV_N 'MIC ditambah. Lengkapi Limit/UoM/Method/Mapping lalu klik Simpan.'
        INTO LV_MSG SEPARATED BY SPACE.
    ENDIF.
    MESSAGE LV_MSG TYPE 'S'.
  ENDIF.
ENDFORM.                    "NV_MIC_ADD

*&---------------------------------------------------------------------*
*&      Form  NV_CST_ADD : popup pilih customer & MIC (gaya ZQM001B)
*&---------------------------------------------------------------------*
FORM NV_CST_ADD.
  DATA: LT_KNA1     TYPE STANDARD TABLE OF TY_NV_PICK_CST,
        LS_KNA1     TYPE TY_NV_PICK_CST,
        LT_CST_PICK TYPE STANDARD TABLE OF TY_NV_PICK_CST,
        LT_MIC_PICK TYPE STANDARD TABLE OF TY_NV_PICK_MIC,
        LS_MIC_PICK TYPE TY_NV_PICK_MIC,
        LT_SEL_MIC  TYPE STANDARD TABLE OF TY_NV_PICK_MIC,
        LT_FC       TYPE LVC_T_FCAT,
        LS_FC       TYPE LVC_S_FCAT,
        LV_OK       TYPE C LENGTH 1,
        LV_MAT      TYPE C LENGTH 40,
        LV_TITLE    TYPE LVC_TITLE,
        LS_A        TYPE TY_NV_ALL,
        LV_ADD      TYPE I,
        LV_SKIP     TYPE I,
        LV_N1       TYPE C LENGTH 10,
        LV_N2       TYPE C LENGTH 10,
        LV_NOPRT    TYPE C LENGTH 60,
        LV_MSG      TYPE C LENGTH 200.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  IF GV_NV_MAT IS INITIAL.
    MESSAGE 'Pilih atau buat material dulu' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  SELECT KUNNR NAME1 STRAS ORT01 LAND1
    FROM KNA1
    INTO CORRESPONDING FIELDS OF TABLE LT_KNA1
    WHERE LOEVM = SPACE.
  SORT LT_KNA1 BY NAME1 KUNNR.
  IF LT_KNA1 IS INITIAL.
    MESSAGE 'Tidak ada data customer aktif di KNA1' TYPE 'S'
      DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  DEFINE _NV_PFC.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-OUTPUTLEN = &3.
    APPEND LS_FC TO LT_FC.
  END-OF-DEFINITION.

  REFRESH LT_FC.
  _NV_PFC 'SEL'   'Pilih'     5.
  _NV_PFC 'KUNNR' 'Customer' 11.
  _NV_PFC 'NAME1' 'Nama'     35.
  _NV_PFC 'STRAS' 'Alamat'   35.
  _NV_PFC 'ORT01' 'Kota'     20.
  _NV_PFC 'LAND1' 'Negara'    6.

  PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_MAT.
  CONCATENATE 'Pilih customer untuk mapping khusus' LV_MAT
    INTO LV_TITLE SEPARATED BY SPACE.
  PERFORM NV_POPUP_GRID_PICK USING LV_TITLE LT_FC
                             CHANGING LT_KNA1 LV_OK.
  IF LV_OK IS INITIAL.
    RETURN.
  ENDIF.

  LOOP AT LT_KNA1 INTO LS_KNA1 WHERE SEL = 'X'.
    APPEND LS_KNA1 TO LT_CST_PICK.
  ENDLOOP.
  IF LT_CST_PICK IS INITIAL.
    MESSAGE 'Tidak ada customer yang dicentang' TYPE 'S'
      DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

* Kumpulkan MIC umum aktif milik material GV_NV_MAT
  REFRESH LT_MIC_PICK.
  LOOP AT GT_NV_ALL ASSIGNING <A>
    WHERE MATNR = GV_NV_MAT AND PANEL = 'I' AND DELETION <> 'X'.
    CLEAR LS_MIC_PICK.
    MOVE-CORRESPONDING <A> TO LS_MIC_PICK.
    LS_MIC_PICK-SEL = 'X'.
    APPEND LS_MIC_PICK TO LT_MIC_PICK.
  ENDLOOP.
  SORT LT_MIC_PICK BY SEQ_NO MIC.

  IF LT_MIC_PICK IS NOT INITIAL.
    REFRESH LT_FC.
    _NV_PFC 'SEL'         'Pilih'          5.
    _NV_PFC 'SEQ_NO'      'Urut'           4.
    _NV_PFC 'MIC'         'MIC'           10.
    _NV_PFC 'MIC_DESC'    'Deskripsi MIC' 30.
    _NV_PFC 'LOWER_LIMIT' 'Lower'         10.
    _NV_PFC 'UPPER_LIMIT' 'Upper'         10.
    _NV_PFC 'UOM'         'UoM'           10.
    _NV_PFC 'METHOD'      'Method'        16.
    _NV_PFC 'MAPPING'     'Mapping'       14.

    CONCATENATE 'MIC dicetak utk customer, hapus centang yg tdk dicetak:'
                GV_NV_MAT
      INTO LV_TITLE SEPARATED BY SPACE.
    PERFORM NV_POPUP_GRID_PICK USING LV_TITLE LT_FC
                               CHANGING LT_MIC_PICK LV_OK.
    IF LV_OK IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT LT_MIC_PICK INTO LS_MIC_PICK WHERE SEL = 'X'.
      APPEND LS_MIC_PICK TO LT_SEL_MIC.
    ENDLOOP.
    IF LT_SEL_MIC IS INITIAL.
      MESSAGE 'Tidak ada MIC yang dicentang' TYPE 'S'
        DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.

*   Daftar MIC umum yang tidak dicentang (tidak ikut tercetak)
    LOOP AT LT_MIC_PICK INTO LS_MIC_PICK WHERE SEL <> 'X'.
      IF LV_NOPRT IS INITIAL.
        LV_NOPRT = LS_MIC_PICK-MIC.
      ELSE.
        CONCATENATE LV_NOPRT LS_MIC_PICK-MIC INTO LV_NOPRT SEPARATED BY ','.
      ENDIF.
    ENDLOOP.
    LOOP AT LT_CST_PICK INTO LS_KNA1.
      LOOP AT LT_SEL_MIC INTO LS_MIC_PICK.
        READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
          WITH KEY MATNR = GV_NV_MAT
                   MIC   = LS_MIC_PICK-MIC
                   KUNNR = LS_KNA1-KUNNR.
        IF SY-SUBRC = 0.
          ADD 1 TO LV_SKIP.
          CONTINUE.
        ENDIF.
        CLEAR LS_A.
        LS_A-MATNR       = GV_NV_MAT.
        LS_A-PANEL       = 'K'.
        LS_A-STAT        = 'N'.
        ADD 1 TO GV_NV_ROWID.
        LS_A-ROWID       = GV_NV_ROWID.
        LS_A-KUNNR       = LS_KNA1-KUNNR.
        LS_A-NAME1       = LS_KNA1-NAME1.
        LS_A-MIC         = LS_MIC_PICK-MIC.
        LS_A-SEQ_NO      = LS_MIC_PICK-SEQ_NO.
        LS_A-MIC_DESC    = LS_MIC_PICK-MIC_DESC.
        LS_A-LOWER_LIMIT = LS_MIC_PICK-LOWER_LIMIT.
        LS_A-UPPER_LIMIT = LS_MIC_PICK-UPPER_LIMIT.
        LS_A-UOM         = LS_MIC_PICK-UOM.
        LS_A-METHOD      = LS_MIC_PICK-METHOD.
        LS_A-MAPPING     = LS_MIC_PICK-MAPPING.
        APPEND LS_A TO GT_NV_ALL.
        ADD 1 TO LV_ADD.
      ENDLOOP.
    ENDLOOP.
  ELSE.
    LOOP AT LT_CST_PICK INTO LS_KNA1.
      CLEAR LS_A.
      LS_A-MATNR = GV_NV_MAT.
      LS_A-PANEL = 'K'.
      LS_A-STAT  = 'N'.
      ADD 1 TO GV_NV_ROWID.
      LS_A-ROWID = GV_NV_ROWID.
      LS_A-KUNNR = LS_KNA1-KUNNR.
      LS_A-NAME1 = LS_KNA1-NAME1.
      APPEND LS_A TO GT_NV_ALL.
      ADD 1 TO LV_ADD.
    ENDLOOP.
  ENDIF.

  IF LV_ADD > 0.
    GV_NV_DIRTY = 'X'.
  ENDIF.
  WRITE LV_ADD  TO LV_N1 LEFT-JUSTIFIED.
  WRITE LV_SKIP TO LV_N2 LEFT-JUSTIFIED.
  IF LV_ADD > 0.
    READ TABLE LT_CST_PICK INTO LS_KNA1 INDEX 1.
    IF SY-SUBRC = 0.
      GV_NV_CTX = LS_KNA1-KUNNR.
    ENDIF.
  ENDIF.
  IF LV_SKIP > 0.
    CONCATENATE LV_N1 'baris customer ditambah,' LV_N2
                'dilewati (sudah ada).'
      INTO LV_MSG SEPARATED BY SPACE.
  ELSE.
    CONCATENATE LV_N1 'baris customer ditambah. Cek lalu klik Simpan.'
      INTO LV_MSG SEPARATED BY SPACE.
  ENDIF.
  IF LV_NOPRT IS NOT INITIAL.
    CONCATENATE LV_MSG 'Tidak dicetak:' LV_NOPRT
      INTO LV_MSG SEPARATED BY SPACE.
  ENDIF.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "NV_CST_ADD

*&---------------------------------------------------------------------*
*&      Form  NV_POPUP_GRID_PICK : popup ALV Grid checkbox SEL (gaya ZQM001B)
*&---------------------------------------------------------------------*
FORM NV_POPUP_GRID_PICK USING    PV_TITLE TYPE LVC_TITLE
                                 PT_FC    TYPE LVC_T_FCAT
                        CHANGING PT_DATA  TYPE STANDARD TABLE
                                 PV_OK    TYPE C.
  DATA: LT_FC   TYPE LVC_T_FCAT,
        LS_LAYO TYPE LVC_S_LAYO,
        LS_GLAY TYPE LVC_S_GLAY,
        LS_EXIT TYPE SLIS_EXIT_BY_USER.
  FIELD-SYMBOLS <FC> TYPE LVC_S_FCAT.

  CLEAR PV_OK.
  LT_FC = PT_FC.
  LOOP AT LT_FC ASSIGNING <FC>.
    IF <FC>-FIELDNAME = 'SEL'.
      <FC>-CHECKBOX = 'X'.
      <FC>-EDIT     = 'X'.
    ENDIF.
  ENDLOOP.
  LS_LAYO-ZEBRA      = 'X'.
  LS_LAYO-GRID_TITLE = PV_TITLE.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-NO_ROWMARK = 'X'.
  LS_LAYO-CWIDTH_OPT = 'X'.
  LS_GLAY-EDT_CLL_CB = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      I_CALLBACK_PROGRAM     = SY-REPID
      I_GRID_TITLE           = PV_TITLE
      I_GRID_SETTINGS        = LS_GLAY
      IS_LAYOUT_LVC          = LS_LAYO
      IT_FIELDCAT_LVC        = LT_FC
      I_SCREEN_START_COLUMN  = 5
      I_SCREEN_START_LINE    = 2
      I_SCREEN_END_COLUMN    = 128
      I_SCREEN_END_LINE      = 24
    IMPORTING
      ES_EXIT_CAUSED_BY_USER = LS_EXIT
    TABLES
      T_OUTTAB               = PT_DATA
    EXCEPTIONS
      OTHERS                 = 1.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  IF LS_EXIT-CANCEL = 'X' OR LS_EXIT-EXIT = 'X' OR LS_EXIT-BACK = 'X'.
    RETURN.
  ENDIF.
  PV_OK = 'X'.
ENDFORM.                    "NV_POPUP_GRID_PICK

*&---------------------------------------------------------------------*
*&      Form  NV_ROW_DEL : PV_DEL = X tandai hapus, SPACE = undelete
*&---------------------------------------------------------------------*
FORM NV_ROW_DEL USING PO_GRID TYPE REF TO CL_GUI_ALV_GRID
                      PT_VIEW TYPE TY_NV_T_V
                      PV_DEL  TYPE C.
  DATA: LT_ID TYPE TY_NV_T_ID,
        LV_ID TYPE I.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  PERFORM NV_GET_SEL USING PO_GRID PT_VIEW CHANGING LT_ID.
  LOOP AT LT_ID INTO LV_ID.
    READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = LV_ID.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    IF <A>-KUNNR IS INITIAL.
      GV_NV_GCHG = 'X'.
    ENDIF.
    IF PV_DEL = 'X'.
      IF <A>-STAT = 'N'.
        DELETE GT_NV_ALL WHERE ROWID = LV_ID.
        GV_NV_DIRTY = 'X'.
      ELSEIF <A>-DELETION <> 'X'.
        <A>-DELETION = 'X'.
        <A>-STAT     = 'U'.
        GV_NV_DIRTY  = 'X'.
      ENDIF.
    ELSEIF <A>-DELETION = 'X'.
      CLEAR <A>-DELETION.
      <A>-STAT    = 'U'.
      GV_NV_DIRTY = 'X'.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "NV_ROW_DEL

*&---------------------------------------------------------------------*
*&      Form  NV_MOVE : geser urutan (SEQ_NO) MIC umum
*&---------------------------------------------------------------------*
FORM NV_MOVE USING PV_DIR TYPE I.
  DATA: LT_ID   TYPE TY_NV_T_ID,
        LT_ORD  TYPE TY_NV_T_ID,
        LV_ID   TYPE I,
        LV_NB   TYPE I,
        LV_POS  TYPE I,
        LV_NPOS TYPE I,
        LV_SEQ  TYPE ZMAP_COA-SEQ_NO,
        LV_I    TYPE I,
        LS_V    TYPE TY_NV_V.
  FIELD-SYMBOLS: <A> TYPE TY_NV_ALL,
                 <B> TYPE TY_NV_ALL.

  PERFORM NV_GET_SEL USING GO_NV_GRID_I GT_NV_MIC CHANGING LT_ID.
  IF LINES( LT_ID ) <> 1.
    IF LT_ID IS NOT INITIAL.
      MESSAGE 'Pilih satu baris saja untuk digeser' TYPE 'S'
        DISPLAY LIKE 'W'.
    ENDIF.
    RETURN.
  ENDIF.
  READ TABLE LT_ID INTO LV_ID INDEX 1.

* Urutan tampil MIC aktif (yang ditandai hapus tidak ikut)
  LOOP AT GT_NV_MIC INTO LS_V WHERE DELETION <> 'X'.
    APPEND LS_V-ROWID TO LT_ORD.
    IF LS_V-ROWID = LV_ID.
      LV_POS = LINES( LT_ORD ).
    ENDIF.
  ENDLOOP.
  IF LV_POS = 0.
    RETURN.
  ENDIF.
  LV_NPOS = LV_POS + PV_DIR.
  IF LV_NPOS < 1 OR LV_NPOS > LINES( LT_ORD ).
    RETURN.
  ENDIF.
  READ TABLE LT_ORD INTO LV_NB INDEX LV_NPOS.

  READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = LV_ID.
  READ TABLE GT_NV_ALL ASSIGNING <B> WITH KEY ROWID = LV_NB.
  IF <A>-SEQ_NO <> <B>-SEQ_NO.
*   Tukar nilai urutan dua baris
    LV_SEQ      = <A>-SEQ_NO.
    <A>-SEQ_NO  = <B>-SEQ_NO.
    <B>-SEQ_NO  = LV_SEQ.
    IF <A>-STAT = SPACE. <A>-STAT = 'U'. ENDIF.
    IF <B>-STAT = SPACE. <B>-STAT = 'U'. ENDIF.
  ELSE.
*   Urutan kembar: nomori ulang 1..n sesuai urutan baru
    DELETE LT_ORD INDEX LV_POS.
    INSERT LV_ID INTO LT_ORD INDEX LV_NPOS.
    LOOP AT LT_ORD INTO LV_NB.
      LV_I = SY-TABIX.
      READ TABLE GT_NV_ALL ASSIGNING <B> WITH KEY ROWID = LV_NB.
      IF <B>-SEQ_NO <> LV_I.
        <B>-SEQ_NO = LV_I.
        IF <B>-STAT = SPACE. <B>-STAT = 'U'. ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.
  GV_NV_SELID = LV_ID.
  GV_NV_DIRTY = 'X'.
  IF <A>-KUNNR IS INITIAL.
    GV_NV_GCHG = 'X'.
  ENDIF.
ENDFORM.                    "NV_MOVE

*&---------------------------------------------------------------------*
*&      Form  NV_VALIDATE : aturan sama dengan mode lama
*&---------------------------------------------------------------------*
FORM NV_VALIDATE CHANGING PS_A TYPE TY_NV_ALL.
  DATA: LV_MATNR TYPE MARA-MATNR,
        LV_KUNNR TYPE KNA1-KUNNR,
        LV_MIC   TYPE QPMK-MKMNR,
        LV_DEL   TYPE ZMAP_COA-DELETION,
        LV_MAPPING TYPE ZMAP_COA-MAPPING,
        LV_LIMIT_MSG TYPE STRING.

  CLEAR: PS_A-ERR, PS_A-REMARK.
  PERFORM NORMALIZE_UOM CHANGING PS_A-UOM.

  IF PS_A-STAT = 'N'.
    SELECT SINGLE MATNR INTO LV_MATNR FROM MARA
      WHERE MATNR = PS_A-MATNR.
    IF SY-SUBRC <> 0.
      PS_A-ERR = 'X'.
      CONCATENATE 'Material:' PS_A-MATNR 'is not valid/found!'
        INTO PS_A-REMARK SEPARATED BY SPACE.
      RETURN.
    ENDIF.

    IF PS_A-MIC IS NOT INITIAL.
      SELECT SINGLE Q~MKMNR INTO LV_MIC
        FROM QPMK AS Q INNER JOIN MARC AS M ON M~WERKS EQ Q~ZAEHLER
        WHERE Q~MKMNR EQ PS_A-MIC
          AND Q~LOEKZ EQ '2'
          AND M~MATNR EQ PS_A-MATNR.
      IF SY-SUBRC <> 0.
        PS_A-ERR = 'X'.
        CONCATENATE 'MIC:' PS_A-MIC 'is not valid in master data!'
          INTO PS_A-REMARK SEPARATED BY SPACE.
        RETURN.
      ENDIF.
    ENDIF.

    IF PS_A-PANEL = 'K'.
      IF PS_A-KUNNR IS INITIAL.
        PS_A-ERR = 'X'.
        PS_A-REMARK = 'Isi Customer untuk mapping khusus customer'.
        RETURN.
      ENDIF.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          INPUT  = PS_A-KUNNR
        IMPORTING
          OUTPUT = PS_A-KUNNR.
      SELECT SINGLE KUNNR NAME1 INTO (LV_KUNNR, PS_A-NAME1)
        FROM KNA1 WHERE KUNNR = PS_A-KUNNR.
      IF SY-SUBRC <> 0.
        PS_A-ERR = 'X'.
        CONCATENATE 'Customer Number:' PS_A-KUNNR 'is not valid/found!'
          INTO PS_A-REMARK SEPARATED BY SPACE.
        RETURN.
      ENDIF.
    ENDIF.

    SELECT SINGLE DELETION INTO LV_DEL FROM ZMAP_COA
      WHERE MATNR = PS_A-MATNR
        AND MIC   = PS_A-MIC
        AND KUNNR = PS_A-KUNNR.
    IF SY-SUBRC = 0.
      PS_A-ERR = 'X'.
      IF LV_DEL = 'X'.
        PS_A-REMARK = 'Sudah ada di ZMAP_COA tapi ditandai hapus, pakai Undelete'.
      ELSE.
        PS_A-REMARK = 'Sudah ada di ZMAP_COA (Material + MIC + Customer)'.
      ENDIF.
      RETURN.
    ENDIF.
  ENDIF.

  CONDENSE PS_A-MAPPING.
  IF PS_A-MAPPING IS INITIAL.
    PS_A-ERR = 'X'.
    PS_A-REMARK = 'Please fill the mapping value...!'.
    RETURN.
  ENDIF.

* SAP GUI can return the selected mapping in uppercase.
  LV_MAPPING = PS_A-MAPPING.
  TRANSLATE LV_MAPPING TO UPPER CASE.
  CASE LV_MAPPING.
    WHEN 'JR BASE FILM'.
      PS_A-MAPPING = 'JR Base Film'.
    WHEN 'JR CONVERTING'.
      PS_A-MAPPING = 'JR Converting'.
    WHEN 'SR BASE FILM'.
      PS_A-MAPPING = 'SR Base Film'.
    WHEN 'SR CONVERTING'.
      PS_A-MAPPING = 'SR Converting'.
    WHEN OTHERS.
      PS_A-ERR = 'X'.
      PS_A-REMARK = 'Mapping wajib: JR Base Film / JR Converting / SR Base Film / SR Converting'.
      RETURN.
  ENDCASE.

  CONDENSE: PS_A-LOWER_LIMIT, PS_A-UPPER_LIMIT.
  IF PS_A-LOWER_LIMIT IS NOT INITIAL
     AND ( NOT ( PS_A-LOWER_LIMIT CO '0123456789., ' )
           OR NOT ( PS_A-LOWER_LIMIT CA '0123456789' ) ).
    PS_A-ERR = 'X'.
    PS_A-REMARK = 'Lower Limit hanya boleh berisi angka, koma, atau titik!'.
    RETURN.
  ENDIF.
  IF PS_A-UPPER_LIMIT IS NOT INITIAL
     AND ( NOT ( PS_A-UPPER_LIMIT CO '0123456789., ' )
           OR NOT ( PS_A-UPPER_LIMIT CA '0123456789' ) ).
    PS_A-ERR = 'X'.
    PS_A-REMARK = 'Upper Limit hanya boleh berisi angka, koma, atau titik!'.
    RETURN.
  ENDIF.

  PERFORM CHECK_LIMIT_ORDER USING PS_A-LOWER_LIMIT PS_A-UPPER_LIMIT
                            CHANGING LV_LIMIT_MSG.
  IF LV_LIMIT_MSG IS NOT INITIAL.
    PS_A-ERR = 'X'.
    PS_A-REMARK = LV_LIMIT_MSG.
  ENDIF.
ENDFORM.                    "NV_VALIDATE

*&---------------------------------------------------------------------*
*&      Form  NV_SAVE : validasi semua, lalu tulis sekaligus (all or nothing)
*&---------------------------------------------------------------------*
FORM NV_SAVE.
  DATA: LV_ERR  TYPE I,
        LV_CNT  TYPE I,
        LV_CNEW TYPE I,
        LV_CUPD TYPE I,
        LV_N    TYPE C LENGTH 10,
        LV_NN   TYPE C LENGTH 12,
        LV_NU   TYPE C LENGTH 10,
        LV_MSG  TYPE C LENGTH 120,
        LV_TERM TYPE ZMAP_COA-TERM1,
        LS_DB   TYPE ZMAP_COA,
        LS_CURRENT TYPE ZMAP_COA,
        LS_HISTORY TYPE TY_NV_HISTORY,
        LT_HISTORY TYPE TY_NV_T_HISTORY,
        LV_OK      TYPE C.
  FIELD-SYMBOLS <BASE> TYPE ZMAP_COA.
  FIELD-SYMBOLS: <A> TYPE TY_NV_ALL,
                 <B> TYPE TY_NV_ALL.

  IF GV_NV_RO = 'X'.
    RETURN.
  ENDIF.
  PERFORM NV_CHECK_GRIDS.
  IF GV_NV_DIRTY <> 'X'.
    MESSAGE 'Tidak ada perubahan' TYPE 'S'.
    RETURN.
  ENDIF.

* Baris baru yang dibiarkan kosong dibuang (sama seperti mode lama)
  DELETE GT_NV_ALL WHERE STAT = 'N'
                     AND MIC IS INITIAL AND MIC_DESC IS INITIAL
                     AND KUNNR IS INITIAL AND METHOD IS INITIAL
                     AND UOM IS INITIAL AND MAPPING IS INITIAL
                     AND LOWER_LIMIT IS INITIAL
                     AND UPPER_LIMIT IS INITIAL.

  READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS WITH KEY STAT = 'N'.
  IF SY-SUBRC <> 0.
    READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS WITH KEY STAT = 'U'.
    IF SY-SUBRC <> 0.
      CLEAR GV_NV_DIRTY.
      PERFORM NV_REFRESH_MAT.
      PERFORM NV_REFRESH_VIEWS.
      MESSAGE 'Baris kosong dibersihkan, tidak ada data disimpan' TYPE 'S'.
      RETURN.
    ENDIF.
  ENDIF.

  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE STAT <> SPACE.
    IF <A>-STAT = 'U'.
      READ TABLE GT_NV_BASE ASSIGNING <BASE>
        WITH TABLE KEY MATNR = <A>-MATNR MIC = <A>-MIC
                       KUNNR = <A>-KUNNR.
      IF SY-SUBRC = 0.
        CLEAR LS_DB.
        MOVE-CORRESPONDING <A> TO LS_DB.
        IF LS_DB = <BASE>.
          CLEAR: <A>-STAT, <A>-ERR, <A>-REMARK.
          CONTINUE.
        ENDIF.
      ENDIF.
    ENDIF.
    ADD 1 TO LV_CNT.
    IF <A>-STAT = 'U' AND <A>-DELETION = 'X'.
      CLEAR: <A>-ERR, <A>-REMARK.
      CONTINUE.
    ENDIF.
    PERFORM NV_VALIDATE CHANGING <A>.
    IF <A>-ERR = 'X'.
      ADD 1 TO LV_ERR.
    ENDIF.
  ENDLOOP.
  IF LV_CNT = 0.
    CLEAR GV_NV_DIRTY.
    PERFORM NV_REFRESH_MAT.
    PERFORM NV_REFRESH_VIEWS.
    MESSAGE 'Tidak ada perubahan untuk disimpan' TYPE 'S'.
    RETURN.
  ENDIF.
  CLEAR LV_CNT.

* Key kembar di antara baris baru
  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE STAT = 'N' AND ERR <> 'X'.
    LOOP AT GT_NV_ALL ASSIGNING <B>
      WHERE MATNR = <A>-MATNR AND MIC = <A>-MIC
        AND KUNNR = <A>-KUNNR AND ROWID <> <A>-ROWID.
      <A>-ERR = 'X'.
      <A>-REMARK = 'Kembar: Material + MIC + Customer sudah ada di layar'.
      ADD 1 TO LV_ERR.
      EXIT.
    ENDLOOP.
  ENDLOOP.

  IF LV_ERR > 0.
    PERFORM NV_REFRESH_MAT.
    PERFORM NV_REFRESH_VIEWS.
    WRITE LV_ERR TO LV_N LEFT-JUSTIFIED.
    CONCATENATE LV_N 'baris error, belum ada yang disimpan. Lihat kolom Remark'
                '(material berwarna kuning).'
      INTO LV_MSG SEPARATED BY SPACE.
    MESSAGE LV_MSG TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  PERFORM NV_REVIEW_SAVE CHANGING LV_OK.
  IF LV_OK IS INITIAL.
    RETURN.
  ENDIF.

  CALL FUNCTION 'TERMINAL_ID_GET'
    EXPORTING
      USERNAME             = SY-UNAME
    IMPORTING
      TERMINAL             = LV_TERM
    EXCEPTIONS
      MULTIPLE_TERMINAL_ID = 1
      NO_TERMINAL_FOUND    = 2
      OTHERS               = 3.

  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE STAT <> SPACE.
    CLEAR LS_DB.
    MOVE-CORRESPONDING <A> TO LS_DB.
    CLEAR LS_HISTORY.
    MOVE-CORRESPONDING LS_DB TO LS_HISTORY.
    IF <A>-STAT = 'N'.
      LS_HISTORY-IS_NEW = 'X'.
      LS_DB-CPUDT = SY-DATUM.
      LS_DB-CPUTM = SY-UZEIT.
      LS_DB-USNAM = SY-UNAME.
      LS_DB-TERM1 = LV_TERM.
      INSERT ZMAP_COA FROM LS_DB.
    ELSE.
      READ TABLE GT_NV_BASE ASSIGNING <BASE>
        WITH TABLE KEY MATNR = LS_DB-MATNR MIC = LS_DB-MIC
                       KUNNR = LS_DB-KUNNR.
      IF SY-SUBRC <> 0.
        ROLLBACK WORK.
        MESSAGE 'Baseline MIC tidak ditemukan. Muat ulang data.'
          TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
      ENDIF.
      SELECT SINGLE FOR UPDATE * FROM ZMAP_COA INTO LS_CURRENT
        WHERE MATNR = LS_DB-MATNR AND MIC = LS_DB-MIC
          AND KUNNR = LS_DB-KUNNR.
      IF SY-SUBRC <> 0 OR LS_CURRENT <> <BASE>.
        ROLLBACK WORK.
        <A>-ERR = 'X'.
        <A>-REMARK = 'Data sudah berubah di SAP. Muat ulang sebelum edit.'.
        PERFORM NV_REFRESH_MAT.
        PERFORM NV_REFRESH_VIEWS.
        MESSAGE 'Konflik data. Tidak ada perubahan yang tersimpan.'
          TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
      ENDIF.
      LS_HISTORY-BEFORE = LS_CURRENT.
      LS_DB-AEDAT = SY-DATUM.
      LS_DB-PSOTM = SY-UZEIT.
      LS_DB-AENAM = SY-UNAME.
      LS_DB-TERM2 = LV_TERM.
      UPDATE ZMAP_COA FROM LS_DB.
    ENDIF.
    IF SY-SUBRC <> 0.
      ROLLBACK WORK.
      <A>-ERR = 'X'.
      <A>-REMARK = 'Gagal tulis ke ZMAP_COA, semua perubahan dibatalkan'.
      PERFORM NV_REFRESH_MAT.
      PERFORM NV_REFRESH_VIEWS.
      MESSAGE 'Gagal simpan, tidak ada data yang berubah' TYPE 'S'
        DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.
    LS_HISTORY-AFTER = LS_DB.
    INSERT LS_HISTORY INTO TABLE LT_HISTORY.
    IF <A>-STAT = 'N'.
      ADD 1 TO LV_CNEW.
    ELSE.
      ADD 1 TO LV_CUPD.
    ENDIF.
    ADD 1 TO LV_CNT.
  ENDLOOP.

  COMMIT WORK AND WAIT.
  LOOP AT LT_HISTORY INTO LS_HISTORY.
    MODIFY TABLE GT_NV_HISTORY FROM LS_HISTORY.
    IF SY-SUBRC <> 0.
      INSERT LS_HISTORY INTO TABLE GT_NV_HISTORY.
    ENDIF.
  ENDLOOP.
  PERFORM NV_LOAD.
  WRITE LV_CNT  TO LV_N  LEFT-JUSTIFIED.
  WRITE LV_CNEW TO LV_NN LEFT-JUSTIFIED.
  WRITE LV_CUPD TO LV_NU LEFT-JUSTIFIED.
  CONCATENATE '(' LV_NN INTO LV_NN.
  CONCATENATE LV_N 'baris tersimpan ke ZMAP_COA' LV_NN 'baru,'
              LV_NU 'diubah)' INTO LV_MSG SEPARATED BY SPACE.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "NV_SAVE

*&---------------------------------------------------------------------*
*&      Form  NV_REVIEW_SAVE
*&---------------------------------------------------------------------*
FORM NV_REVIEW_SAVE CHANGING CV_OK TYPE C.
  DATA: LS_NOW TYPE ZMAP_COA,
        LS_OLD TYPE ZMAP_COA,
        LV_ACTION TYPE TY_NV_REVIEW-AKSI,
        LV_MATNR TYPE ZMAP_COA-MATNR,
        LV_KUNNR TYPE ZMAP_COA-KUNNR,
        LV_MULTI TYPE C,
        LV_BEFORE TYPE I,
        LV_AFTER TYPE I,
        LT_REVIEW TYPE TY_NV_T_REVIEW.
  FIELD-SYMBOLS: <A> TYPE TY_NV_ALL,
                 <BASE> TYPE ZMAP_COA.

  CV_OK = 'X'.
  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE STAT <> SPACE.
    IF LV_MATNR IS INITIAL.
      LV_MATNR = <A>-MATNR.
      LV_KUNNR = <A>-KUNNR.
    ELSEIF LV_MATNR <> <A>-MATNR OR LV_KUNNR <> <A>-KUNNR.
      LV_MULTI = 'X'.
      EXIT.
    ENDIF.
  ENDLOOP.

  IF LV_MULTI IS INITIAL.
    CHECK LV_KUNNR IS NOT INITIAL.
    LOOP AT GT_NV_BASE TRANSPORTING NO FIELDS
      WHERE MATNR = LV_MATNR AND KUNNR = LV_KUNNR AND DELETION <> 'X'.
      ADD 1 TO LV_BEFORE.
    ENDLOOP.
    LOOP AT GT_NV_ALL TRANSPORTING NO FIELDS
      WHERE MATNR = LV_MATNR AND KUNNR = LV_KUNNR AND DELETION <> 'X'.
      ADD 1 TO LV_AFTER.
    ENDLOOP.
    CHECK ( LV_BEFORE = 0 AND LV_AFTER > 0 )
       OR ( LV_BEFORE > 0 AND LV_AFTER = 0 ).
  ENDIF.

  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE STAT <> SPACE.
    CLEAR: LS_OLD, LS_NOW.
    MOVE-CORRESPONDING <A> TO LS_NOW.
    IF <A>-STAT = 'N'.
      LV_ACTION = 'Tambah'.
    ELSE.
      READ TABLE GT_NV_BASE ASSIGNING <BASE>
        WITH TABLE KEY MATNR = <A>-MATNR MIC = <A>-MIC
                       KUNNR = <A>-KUNNR.
      IF SY-SUBRC <> 0.
        CLEAR CV_OK.
        MESSAGE 'Baseline MIC tidak ditemukan. Muat ulang data.'
          TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
      ENDIF.
      LS_OLD = <BASE>.
      LV_ACTION = 'Ubah'.
      IF LS_NOW-DELETION = 'X' AND LS_OLD-DELETION <> 'X'.
        LV_ACTION = 'Tandai hapus'.
      ELSEIF LS_NOW-DELETION <> 'X' AND LS_OLD-DELETION = 'X'.
        LV_ACTION = 'Aktifkan'.
      ENDIF.
    ENDIF.
    PERFORM NV_REVIEW_DIFF USING LS_OLD LS_NOW LV_ACTION
                           CHANGING LT_REVIEW.
  ENDLOOP.
  CHECK LT_REVIEW IS NOT INITIAL.
  PERFORM NV_REVIEW_POPUP USING
    'Ringkasan Simpan - Centang hijau untuk simpan'
    CHANGING LT_REVIEW CV_OK.
ENDFORM.                    "NV_REVIEW_SAVE

*&---------------------------------------------------------------------*
*&      Form  NV_RESTORE_SELECTED
*&---------------------------------------------------------------------*
FORM NV_RESTORE_SELECTED.
  DATA: LT_ID TYPE TY_NV_T_ID,
        LV_ID TYPE I,
        LT_RESTORE TYPE STANDARD TABLE OF TY_NV_RESTORE,
        LS_RESTORE TYPE TY_NV_RESTORE,
        LT_REVIEW TYPE TY_NV_T_REVIEW,
        LS_NOW TYPE ZMAP_COA,
        LS_DB TYPE ZMAP_COA,
        LV_ACTION TYPE TY_NV_REVIEW-AKSI,
        LV_OK TYPE C.
  FIELD-SYMBOLS: <A> TYPE TY_NV_ALL,
                 <BASE> TYPE ZMAP_COA,
                 <HIST> TYPE TY_NV_HISTORY.

  CHECK GV_NV_RO IS INITIAL.
  PERFORM NV_GET_SEL USING GO_NV_GRID_I GT_NV_MIC CHANGING LT_ID.
  SORT LT_ID.
  DELETE ADJACENT DUPLICATES FROM LT_ID.
  LOOP AT LT_ID INTO LV_ID.
    READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = LV_ID.
    IF SY-SUBRC <> 0.
      RETURN.
    ENDIF.
    CLEAR: LS_RESTORE, LS_NOW.
    LS_RESTORE-ROWID = LV_ID.
    MOVE-CORRESPONDING <A> TO LS_NOW.
    IF <A>-STAT = 'N'.
      LS_RESTORE-REMOVE = 'X'.
      LS_RESTORE-TARGET = LS_NOW.
      LV_ACTION = 'Buang baris baru'.
    ELSE.
      READ TABLE GT_NV_BASE ASSIGNING <BASE>
        WITH TABLE KEY MATNR = <A>-MATNR MIC = <A>-MIC
                       KUNNR = <A>-KUNNR.
      IF SY-SUBRC <> 0.
        MESSAGE 'Baseline MIC tidak ditemukan. Muat ulang data.'
          TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
      ENDIF.
      IF <A>-STAT = 'U' AND LS_NOW <> <BASE>.
        LS_RESTORE-TARGET = <BASE>.
        LV_ACTION = 'Batal edit'.
      ELSE.
        READ TABLE GT_NV_HISTORY ASSIGNING <HIST>
          WITH TABLE KEY MATNR = <A>-MATNR MIC = <A>-MIC
                         KUNNR = <A>-KUNNR.
        IF SY-SUBRC <> 0.
          CONTINUE.
        ENDIF.
        SELECT SINGLE * FROM ZMAP_COA INTO LS_DB
          WHERE MATNR = <A>-MATNR AND MIC = <A>-MIC
            AND KUNNR = <A>-KUNNR.
        IF SY-SUBRC <> 0 OR LS_DB <> <HIST>-AFTER OR LS_DB <> <BASE>.
          MESSAGE 'MIC sudah berubah di SAP. Undo dibatalkan.'
            TYPE 'S' DISPLAY LIKE 'E'.
          RETURN.
        ENDIF.
        LS_RESTORE-DIRTY = 'X'.
        IF <HIST>-IS_NEW = 'X'.
          LS_RESTORE-TARGET = <BASE>.
          LS_RESTORE-TARGET-DELETION = 'X'.
          LV_ACTION = 'Tandai hapus'.
        ELSE.
          LS_RESTORE-TARGET = <HIST>-BEFORE.
          LS_RESTORE-TARGET-AEDAT = <BASE>-AEDAT.
          LS_RESTORE-TARGET-PSOTM = <BASE>-PSOTM.
          LS_RESTORE-TARGET-AENAM = <BASE>-AENAM.
          LS_RESTORE-TARGET-TERM2 = <BASE>-TERM2.
          LV_ACTION = 'Pulihkan'.
        ENDIF.
      ENDIF.
    ENDIF.
    PERFORM NV_REVIEW_DIFF USING LS_NOW LS_RESTORE-TARGET LV_ACTION
                           CHANGING LT_REVIEW.
    APPEND LS_RESTORE TO LT_RESTORE.
  ENDLOOP.

  IF LT_RESTORE IS INITIAL.
    MESSAGE 'Tidak ada perubahan yang dapat dipulihkan pada pilihan.'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  PERFORM NV_REVIEW_POPUP USING
    'Konfirmasi Undo - Centang hijau untuk pulihkan di layar'
    CHANGING LT_REVIEW LV_OK.
  CHECK LV_OK = 'X'.

  LOOP AT LT_RESTORE INTO LS_RESTORE.
    IF LS_RESTORE-REMOVE = 'X'.
      DELETE GT_NV_ALL WHERE ROWID = LS_RESTORE-ROWID.
    ELSE.
      READ TABLE GT_NV_ALL ASSIGNING <A>
        WITH KEY ROWID = LS_RESTORE-ROWID.
      IF SY-SUBRC = 0.
        MOVE-CORRESPONDING LS_RESTORE-TARGET TO <A>.
        CLEAR: <A>-STAT, <A>-ERR, <A>-REMARK.
        IF LS_RESTORE-DIRTY = 'X'.
          <A>-STAT = 'U'.
        ENDIF.
      ENDIF.
    ENDIF.
    IF LS_RESTORE-TARGET-KUNNR IS INITIAL.
      GV_NV_GCHG = 'X'.
    ENDIF.
  ENDLOOP.

  CLEAR GV_NV_DIRTY.
  LOOP AT GT_NV_ALL TRANSPORTING NO FIELDS WHERE STAT <> SPACE.
    GV_NV_DIRTY = 'X'.
    EXIT.
  ENDLOOP.
  MESSAGE 'Undo diterapkan di layar. Klik Simpan untuk menyimpan edit.'
    TYPE 'S'.
ENDFORM.                    "NV_RESTORE_SELECTED

*&---------------------------------------------------------------------*
*&      Form  NV_REVIEW_DIFF
*&---------------------------------------------------------------------*
FORM NV_REVIEW_DIFF USING PS_OLD TYPE ZMAP_COA
                          PS_NOW TYPE ZMAP_COA
                          PV_ACTION TYPE TY_NV_REVIEW-AKSI
                 CHANGING CT_REVIEW TYPE TY_NV_T_REVIEW.
  DATA: LS_REVIEW TYPE TY_NV_REVIEW,
        LT_COMPONENTS TYPE STANDARD TABLE OF STRING,
        LV_COMPONENT TYPE STRING,
        LV_LABEL TYPE TY_NV_REVIEW-FIELD,
        LV_START TYPE I.
  FIELD-SYMBOLS: <OLD> TYPE ANY,
                 <NEW> TYPE ANY.

  MOVE-CORRESPONDING PS_NOW TO LS_REVIEW.
  LS_REVIEW-CTX = PS_NOW-KUNNR.
  IF LS_REVIEW-CTX IS INITIAL.
    LS_REVIEW-CTX = 'Umum'.
  ENDIF.
  LS_REVIEW-AKSI = PV_ACTION.
  LV_START = LINES( CT_REVIEW ).

  SPLIT
  'SEQ_NO MIC_DESC LOWER_LIMIT UPPER_LIMIT UOM METHOD MAPPING DELETION'
    AT SPACE INTO TABLE LT_COMPONENTS.
  LOOP AT LT_COMPONENTS INTO LV_COMPONENT.
    ASSIGN COMPONENT LV_COMPONENT OF STRUCTURE PS_OLD TO <OLD>.
    CHECK SY-SUBRC = 0.
    ASSIGN COMPONENT LV_COMPONENT OF STRUCTURE PS_NOW TO <NEW>.
    CHECK SY-SUBRC = 0.
    IF <OLD> = <NEW>.
      CONTINUE.
    ENDIF.
    CASE LV_COMPONENT.
      WHEN 'SEQ_NO'.      LV_LABEL = 'Urut'.
      WHEN 'MIC_DESC'.    LV_LABEL = 'Deskripsi MIC'.
      WHEN 'LOWER_LIMIT'. LV_LABEL = 'Lower'.
      WHEN 'UPPER_LIMIT'. LV_LABEL = 'Upper'.
      WHEN 'UOM'.         LV_LABEL = 'UoM'.
      WHEN 'METHOD'.      LV_LABEL = 'Method'.
      WHEN 'MAPPING'.     LV_LABEL = 'Mapping'.
      WHEN 'DELETION'.    LV_LABEL = 'Status'.
    ENDCASE.
    LS_REVIEW-FIELD = LV_LABEL.
    WRITE <OLD> TO LS_REVIEW-OLD LEFT-JUSTIFIED.
    WRITE <NEW> TO LS_REVIEW-NEW LEFT-JUSTIFIED.
    IF LV_COMPONENT = 'DELETION'.
      IF <OLD> = 'X'.
        LS_REVIEW-OLD = 'Hapus'.
        LS_REVIEW-NEW = 'Aktif'.
      ELSE.
        LS_REVIEW-OLD = 'Aktif'.
        LS_REVIEW-NEW = 'Hapus'.
      ENDIF.
    ENDIF.
    REFRESH LS_REVIEW-COLORS.
    PERFORM NV_ADD_COL USING 'NEW' 7 CHANGING LS_REVIEW-COLORS.
    APPEND LS_REVIEW TO CT_REVIEW.
  ENDLOOP.
  IF LINES( CT_REVIEW ) = LV_START.
    LS_REVIEW-FIELD = 'Baris MIC'.
    APPEND LS_REVIEW TO CT_REVIEW.
  ENDIF.
ENDFORM.                    "NV_REVIEW_DIFF

*&---------------------------------------------------------------------*
*&      Form  NV_REVIEW_POPUP
*&---------------------------------------------------------------------*
FORM NV_REVIEW_POPUP USING PV_TITLE TYPE LVC_TITLE
                  CHANGING CT_REVIEW TYPE TY_NV_T_REVIEW
                           CV_OK TYPE C.
  DATA: LT_FC TYPE LVC_T_FCAT,
        LS_LAYOUT TYPE LVC_S_LAYO,
        LS_EXIT TYPE SLIS_EXIT_BY_USER.

  CLEAR: CV_OK, GV_NV_REVIEW_OK.
  SORT CT_REVIEW STABLE BY MATNR CTX MIC.
  PERFORM NV_FC USING 'MATNR' 'Material' 18 CHANGING LT_FC.
  PERFORM NV_FC USING 'CTX'   'Customer' 10 CHANGING LT_FC.
  PERFORM NV_FC USING 'MIC'   'MIC' 9 CHANGING LT_FC.
  PERFORM NV_FC USING 'AKSI'  'Aksi' 18 CHANGING LT_FC.
  PERFORM NV_FC USING 'FIELD' 'Kolom' 14 CHANGING LT_FC.
  PERFORM NV_FC USING 'OLD'   'Sebelum' 20 CHANGING LT_FC.
  PERFORM NV_FC USING 'NEW'   'Sesudah' 20 CHANGING LT_FC.
  LS_LAYOUT-NO_ROWMARK = 'X'.
  LS_LAYOUT-CTAB_FNAME = 'COLORS'.
  LS_LAYOUT-CWIDTH_OPT = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      I_CALLBACK_PROGRAM     = SY-REPID
      I_CALLBACK_USER_COMMAND = 'NV_REVIEW_COMMAND'
      I_GRID_TITLE           = PV_TITLE
      IS_LAYOUT_LVC          = LS_LAYOUT
      IT_FIELDCAT_LVC        = LT_FC
      I_SCREEN_START_COLUMN  = 2
      I_SCREEN_START_LINE    = 2
      I_SCREEN_END_COLUMN    = 132
      I_SCREEN_END_LINE      = 24
    IMPORTING
      ES_EXIT_CAUSED_BY_USER = LS_EXIT
    TABLES
      T_OUTTAB               = CT_REVIEW
    EXCEPTIONS
      OTHERS                 = 1.
  IF SY-SUBRC <> 0 OR LS_EXIT-CANCEL = 'X' OR LS_EXIT-EXIT = 'X'
     OR LS_EXIT-BACK = 'X'.
    RETURN.
  ENDIF.

  CV_OK = GV_NV_REVIEW_OK.
ENDFORM.                    "NV_REVIEW_POPUP

FORM NV_REVIEW_COMMAND USING PV_UCOMM TYPE SY-UCOMM
                             PS_SEL TYPE SLIS_SELFIELD.
  IF PV_UCOMM = '&ONT'.
    GV_NV_REVIEW_OK = 'X'.
  ENDIF.
ENDFORM.                    "NV_REVIEW_COMMAND

*&---------------------------------------------------------------------*
*&      Form  NV_RELOAD
*&---------------------------------------------------------------------*
FORM NV_RELOAD.
  DATA LV_ANS TYPE C LENGTH 1.
  PERFORM NV_CHECK_GRIDS.
  IF GV_NV_DIRTY = 'X'.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Muat ulang'
        TEXT_QUESTION         = 'Perubahan yang belum disimpan akan dibuang. Lanjut?'
        TEXT_BUTTON_1         = 'Ya'
        TEXT_BUTTON_2         = 'Tidak'
        DEFAULT_BUTTON        = '2'
        DISPLAY_CANCEL_BUTTON = SPACE
      IMPORTING
        ANSWER                = LV_ANS
      EXCEPTIONS
        OTHERS                = 1.
    IF LV_ANS <> '1'.
      RETURN.
    ENDIF.
  ENDIF.
  PERFORM NV_LOAD.
ENDFORM.                    "NV_RELOAD

*&---------------------------------------------------------------------*
*&      Form  NV_UPLOAD : upload file -> preview popup -> buffer
*&---------------------------------------------------------------------*
FORM NV_UPLOAD.
  DATA: LT_FILE    TYPE FILETABLE,
        LS_FILE    TYPE FILE_TABLE,
        LV_RC      TYPE I,
        LV_UACT    TYPE I,
        LV_FNAME   TYPE STRING,
        LT_PRV     TYPE TY_NV_T_UPL_PRV,
        LS_PRV     TYPE TY_NV_UPL_PRV,
        LS_A       TYPE TY_NV_ALL,
        LS_M       TYPE TY_NV_MAT,
        LV_NNEW    TYPE I,
        LV_NUPD    TYPE I,
        LV_NSAME   TYPE I,
        LV_NSKIP   TYPE I,
        LV_NERR    TYPE I,
        LV_OK      TYPE C LENGTH 1,
        LV_ADD     TYPE I,
        LV_UPD     TYPE I,
        LV_SKIP    TYPE I,
        LV_N1      TYPE C LENGTH 10,
        LV_N2      TYPE C LENGTH 10,
        LV_N3      TYPE C LENGTH 10,
        LV_MSG     TYPE C LENGTH 120,
        LV_FIRST   TYPE ZMAP_COA-MATNR,
        LV_FIRST_K TYPE ZMAP_COA-KUNNR,
        LV_HAS_F   TYPE C LENGTH 1.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  PERFORM NV_CHECK_GRIDS.
  CL_GUI_FRONTEND_SERVICES=>FILE_OPEN_DIALOG(
    EXPORTING  WINDOW_TITLE = 'Upload Mapping COA (txt tab-delimited)'
    CHANGING   FILE_TABLE   = LT_FILE
               RC           = LV_RC
               USER_ACTION  = LV_UACT
    EXCEPTIONS OTHERS       = 1 ).
  IF SY-SUBRC <> 0
     OR LV_UACT <> CL_GUI_FRONTEND_SERVICES=>ACTION_OK.
    RETURN.
  ENDIF.
  READ TABLE LT_FILE INTO LS_FILE INDEX 1.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  LV_FNAME = LS_FILE-FILENAME.

  CLEAR IT_UPLOAD[].
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      FILENAME            = LV_FNAME
      FILETYPE            = 'ASC'
      HAS_FIELD_SEPARATOR = 'X'
    TABLES
      DATA_TAB            = IT_UPLOAD
    EXCEPTIONS
      OTHERS              = 17.
  IF SY-SUBRC <> 0.
    MESSAGE 'Error saat membaca file upload!' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  PERFORM NV_UPL_BUILD_PRV CHANGING LT_PRV LV_NNEW LV_NUPD
                                    LV_NSAME LV_NSKIP LV_NERR.
  IF LT_PRV IS INITIAL.
    MESSAGE '0 baris ditambah, 0 diubah, 0 dilewati.' TYPE 'S'.
    RETURN.
  ENDIF.

  PERFORM NV_UPL_PREVIEW_POPUP USING LV_NNEW LV_NUPD
                                     LV_NSAME LV_NSKIP LV_NERR
                            CHANGING LT_PRV LV_OK.
  IF LV_OK <> 'X'.
    MESSAGE 'Upload dibatalkan.' TYPE 'S'.
    RETURN.
  ENDIF.

  LOOP AT LT_PRV INTO LS_PRV
    WHERE SEL = 'X' AND ( ACT = 'N' OR ACT = 'U' ).
    IF LV_HAS_F <> 'X'.
      LV_FIRST   = LS_PRV-MATNR.
      LV_FIRST_K = LS_PRV-KUNNR.
      LV_HAS_F   = 'X'.
    ENDIF.

    IF LS_PRV-ACT = 'N'.
      CLEAR LS_A.
      LS_A-MATNR       = LS_PRV-MATNR.
      LS_A-MIC         = LS_PRV-MIC.
      LS_A-KUNNR       = LS_PRV-KUNNR.
      LS_A-NAME1       = LS_PRV-NAME1.
      LS_A-MIC_DESC    = LS_PRV-MIC_DESC.
      LS_A-LOWER_LIMIT = LS_PRV-LOWER_LIMIT.
      LS_A-UPPER_LIMIT = LS_PRV-UPPER_LIMIT.
      LS_A-UOM         = LS_PRV-UOM.
      LS_A-METHOD      = LS_PRV-METHOD.
      LS_A-MAPPING     = LS_PRV-MAPPING.
      LS_A-SEQ_NO      = LS_PRV-SEQ_NO.
      LS_A-STAT        = 'N'.
      LS_A-REMARK      = 'Baru (upload)'.
      IF LS_A-KUNNR IS INITIAL.
        LS_A-PANEL = 'I'.
      ELSE.
        LS_A-PANEL = 'K'.
      ENDIF.
      ADD 1 TO GV_NV_ROWID.
      LS_A-ROWID = GV_NV_ROWID.
      APPEND LS_A TO GT_NV_ALL.
      ADD 1 TO LV_ADD.

      READ TABLE GT_NV_MAT TRANSPORTING NO FIELDS
        WITH KEY MATNR = LS_A-MATNR.
      IF SY-SUBRC <> 0.
        CLEAR LS_M.
        LS_M-MATNR = LS_A-MATNR.
        APPEND LS_M TO GT_NV_MAT.
      ENDIF.
    ELSEIF LS_PRV-ACT = 'U'.
      READ TABLE GT_NV_ALL ASSIGNING <A>
        WITH KEY ROWID = LS_PRV-ROWID_TGT.
      IF SY-SUBRC <> 0.
        READ TABLE GT_NV_ALL ASSIGNING <A>
          WITH KEY MATNR = LS_PRV-MATNR
                   MIC   = LS_PRV-MIC
                   KUNNR = LS_PRV-KUNNR.
      ENDIF.
      IF SY-SUBRC = 0.
        <A>-MIC_DESC    = LS_PRV-MIC_DESC.
        <A>-LOWER_LIMIT = LS_PRV-LOWER_LIMIT.
        <A>-UPPER_LIMIT = LS_PRV-UPPER_LIMIT.
        <A>-UOM         = LS_PRV-UOM.
        <A>-METHOD      = LS_PRV-METHOD.
        <A>-MAPPING     = LS_PRV-MAPPING.
        <A>-SEQ_NO      = LS_PRV-SEQ_NO.
        IF <A>-STAT <> 'N'.
          <A>-STAT = 'U'.
        ENDIF.
        <A>-REMARK = LS_PRV-REMARK.
        CLEAR <A>-ERR.
        ADD 1 TO LV_UPD.
      ENDIF.
    ENDIF.
  ENDLOOP.

  IF LV_ADD = 0 AND LV_UPD = 0.
    MESSAGE 'Tidak ada baris baru atau diubah yang dipilih.' TYPE 'S'.
    RETURN.
  ENDIF.

  PERFORM NV_FILL_MAKTX.
  PERFORM NV_FILL_NAME1.
  SORT GT_NV_MAT BY MATNR.
  GV_NV_MAT   = LV_FIRST.
  GV_NV_CTX   = LV_FIRST_K.
  GV_NV_DIRTY = 'X'.
  PERFORM NV_REFRESH_MAT.
  PERFORM NV_REFRESH_VIEWS.

  LV_SKIP = LINES( LT_PRV ) - LV_ADD - LV_UPD.
  WRITE LV_ADD  TO LV_N1 LEFT-JUSTIFIED.
  WRITE LV_UPD  TO LV_N2 LEFT-JUSTIFIED.
  WRITE LV_SKIP TO LV_N3 LEFT-JUSTIFIED.
  CONCATENATE LV_N1 'baris baru,' LV_N2 'diubah masuk layar ('
              LV_N3 'dilewati/error). Cek lalu klik Simpan.'
    INTO LV_MSG SEPARATED BY SPACE.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "NV_UPLOAD

*&---------------------------------------------------------------------*
*&      Form  NV_UPL_DIFF : catat beda 1 kolom & warnai sel oranye
*&---------------------------------------------------------------------*
FORM NV_UPL_DIFF USING    PV_FNAME TYPE C
                          PV_LABEL TYPE C
                          PV_OLD   TYPE ANY
                          PV_NEW   TYPE ANY
                 CHANGING CT_COL   TYPE LVC_T_SCOL
                          CV_CHG   TYPE STRING.
  DATA: LV_O(45) TYPE C,
        LV_N(45) TYPE C,
        LV_T     TYPE STRING.

  CHECK PV_OLD <> PV_NEW.

  IF PV_OLD IS INITIAL.
    LV_O = '(kosong)'.
  ELSE.
    WRITE PV_OLD TO LV_O LEFT-JUSTIFIED.
    CONDENSE LV_O.
  ENDIF.
  IF PV_NEW IS INITIAL.
    LV_N = '(kosong)'.
  ELSE.
    WRITE PV_NEW TO LV_N LEFT-JUSTIFIED.
    CONDENSE LV_N.
  ENDIF.
  CONCATENATE PV_LABEL LV_O '->' LV_N INTO LV_T SEPARATED BY SPACE.
  IF CV_CHG IS INITIAL.
    CV_CHG = LV_T.
  ELSE.
    CONCATENATE CV_CHG ';' INTO CV_CHG.
    CONCATENATE CV_CHG LV_T INTO CV_CHG SEPARATED BY SPACE.
  ENDIF.
  PERFORM NV_ADD_COL USING PV_FNAME 7 CHANGING CT_COL.
ENDFORM.                    "NV_UPL_DIFF

*&---------------------------------------------------------------------*
*&      Form  NV_UPL_BUILD_PRV : analisa baris upload (Baru/Ubah/dll)
*&---------------------------------------------------------------------*
FORM NV_UPL_BUILD_PRV CHANGING PT_PRV   TYPE TY_NV_T_UPL_PRV
                               CV_NNEW  TYPE I
                               CV_NUPD  TYPE I
                               CV_NSAME TYPE I
                               CV_NSKIP TYPE I
                               CV_NERR  TYPE I.
  TYPES: BEGIN OF LTY_FKEY,
           MATNR TYPE ZMAP_COA-MATNR,
           MIC   TYPE ZMAP_COA-MIC,
           KUNNR TYPE ZMAP_COA-KUNNR,
           CNT   TYPE I,
         END OF LTY_FKEY.
  DATA: LT_CAND TYPE TY_NV_T_ALL,
        LT_FKEY TYPE SORTED TABLE OF LTY_FKEY
                WITH UNIQUE KEY MATNR MIC KUNNR,
        LS_FKEY TYPE LTY_FKEY,
        LS_CAND TYPE TY_NV_ALL,
        LS_OLD  TYPE TY_NV_ALL,
        LS_PRV  TYPE TY_NV_UPL_PRV,
        LS_STY  TYPE LVC_S_STYL,
        LV_SEQC TYPE STRING,
        LV_SEQI TYPE I,
        LV_CHG  TYPE STRING.
  FIELD-SYMBOLS <FK> TYPE LTY_FKEY.

  REFRESH PT_PRV.
  CLEAR: CV_NNEW, CV_NUPD, CV_NSAME, CV_NSKIP, CV_NERR.

* Pass 1: normalisasi nilai & hitung frekuensi kunci dalam file
  LOOP AT IT_UPLOAD.
    IF IT_UPLOAD-MATNR IS INITIAL AND IT_UPLOAD-MIC IS INITIAL.
      CONTINUE.
    ENDIF.
    CLEAR LS_CAND.
    LS_CAND-MATNR = IT_UPLOAD-MATNR.
    CONDENSE LS_CAND-MATNR.
    TRANSLATE LS_CAND-MATNR TO UPPER CASE.
    IF LS_CAND-MATNR IS NOT INITIAL.
      CALL FUNCTION 'CONVERSION_EXIT_MATN1_INPUT'
        EXPORTING
          INPUT        = LS_CAND-MATNR
        IMPORTING
          OUTPUT       = LS_CAND-MATNR
        EXCEPTIONS
          LENGTH_ERROR = 1
          OTHERS       = 2.
    ENDIF.

    LS_CAND-MIC = IT_UPLOAD-MIC.
    CONDENSE LS_CAND-MIC.
    TRANSLATE LS_CAND-MIC TO UPPER CASE.

    LS_CAND-KUNNR = IT_UPLOAD-KUNNR.
    CONDENSE LS_CAND-KUNNR.
    IF LS_CAND-KUNNR IS NOT INITIAL.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          INPUT  = LS_CAND-KUNNR
        IMPORTING
          OUTPUT = LS_CAND-KUNNR.
    ENDIF.

    LV_SEQC = IT_UPLOAD-SEQ_NO.
    CONDENSE LV_SEQC NO-GAPS.
    IF LV_SEQC IS NOT INITIAL AND LV_SEQC CO '0123456789'
       AND STRLEN( LV_SEQC ) <= 3.
      LV_SEQI = LV_SEQC.
      LS_CAND-SEQ_NO = LV_SEQI.
    ELSE.
      CLEAR LS_CAND-SEQ_NO.
    ENDIF.

    LS_CAND-MIC_DESC    = IT_UPLOAD-MIC_DESC.
    LS_CAND-LOWER_LIMIT = IT_UPLOAD-LOWER_LIMIT.
    LS_CAND-UPPER_LIMIT = IT_UPLOAD-UPPER_LIMIT.
    LS_CAND-UOM         = IT_UPLOAD-UOM.
    PERFORM NORMALIZE_UOM CHANGING LS_CAND-UOM.
    LS_CAND-METHOD      = IT_UPLOAD-METHOD.
    LS_CAND-MAPPING     = IT_UPLOAD-MAPPING.
    CONDENSE: LS_CAND-LOWER_LIMIT, LS_CAND-UPPER_LIMIT,
              LS_CAND-MAPPING.
    APPEND LS_CAND TO LT_CAND.

    READ TABLE LT_FKEY ASSIGNING <FK>
      WITH TABLE KEY MATNR = LS_CAND-MATNR
                     MIC   = LS_CAND-MIC
                     KUNNR = LS_CAND-KUNNR.
    IF SY-SUBRC = 0.
      ADD 1 TO <FK>-CNT.
    ELSE.
      CLEAR LS_FKEY.
      LS_FKEY-MATNR = LS_CAND-MATNR.
      LS_FKEY-MIC   = LS_CAND-MIC.
      LS_FKEY-KUNNR = LS_CAND-KUNNR.
      LS_FKEY-CNT   = 1.
      INSERT LS_FKEY INTO TABLE LT_FKEY.
    ENDIF.
  ENDLOOP.

* Pass 2: klasifikasikan Baru / Ubah / Sama / Dilewati / Error
  LOOP AT LT_CAND INTO LS_CAND.
    CLEAR: LS_PRV, LV_CHG, LS_OLD.
    MOVE-CORRESPONDING LS_CAND TO LS_PRV.

    READ TABLE LT_FKEY INTO LS_FKEY
      WITH TABLE KEY MATNR = LS_CAND-MATNR
                     MIC   = LS_CAND-MIC
                     KUNNR = LS_CAND-KUNNR.
    IF LS_FKEY-CNT > 1.
      LS_PRV-ACT      = 'X'.
      LS_PRV-AKSI     = 'DILEWATI'.
      LS_PRV-ROWCOLOR = 'C600'.
      LS_PRV-REMARK   = 'Kunci kembar di file, perbaiki file'.
      ADD 1 TO CV_NSKIP.
    ELSE.
      READ TABLE GT_NV_ALL INTO LS_OLD
        WITH KEY MATNR = LS_CAND-MATNR
                 MIC   = LS_CAND-MIC
                 KUNNR = LS_CAND-KUNNR.
      IF SY-SUBRC = 0.
        IF LS_OLD-DELETION = 'X'.
          LS_PRV-ACT      = 'X'.
          LS_PRV-AKSI     = 'DILEWATI'.
          LS_PRV-ROWCOLOR = 'C600'.
          LS_PRV-REMARK   = 'Sudah ditandai hapus, Undelete dulu'.
          ADD 1 TO CV_NSKIP.
        ELSE.
          LS_CAND-STAT = 'U'.
          PERFORM NV_VALIDATE CHANGING LS_CAND.
          LS_PRV-UOM         = LS_CAND-UOM.
          LS_PRV-MAPPING     = LS_CAND-MAPPING.
          LS_PRV-LOWER_LIMIT = LS_CAND-LOWER_LIMIT.
          LS_PRV-UPPER_LIMIT = LS_CAND-UPPER_LIMIT.
          LS_PRV-NAME1       = LS_OLD-NAME1.
          IF LS_CAND-ERR = 'X'.
            LS_PRV-ACT      = 'E'.
            LS_PRV-AKSI     = 'ERROR'.
            LS_PRV-ROWCOLOR = 'C610'.
            LS_PRV-REMARK   = LS_CAND-REMARK.
            ADD 1 TO CV_NERR.
          ELSE.
            PERFORM NV_UPL_DIFF USING 'MIC_DESC' 'Desc'
                                      LS_OLD-MIC_DESC LS_CAND-MIC_DESC
                             CHANGING LS_PRV-CELLCOL LV_CHG.
            PERFORM NV_UPL_DIFF USING 'LOWER_LIMIT' 'Lower'
                                      LS_OLD-LOWER_LIMIT
                                      LS_CAND-LOWER_LIMIT
                             CHANGING LS_PRV-CELLCOL LV_CHG.
            PERFORM NV_UPL_DIFF USING 'UPPER_LIMIT' 'Upper'
                                      LS_OLD-UPPER_LIMIT
                                      LS_CAND-UPPER_LIMIT
                             CHANGING LS_PRV-CELLCOL LV_CHG.
            PERFORM NV_UPL_DIFF USING 'UOM' 'UoM'
                                      LS_OLD-UOM LS_CAND-UOM
                             CHANGING LS_PRV-CELLCOL LV_CHG.
            PERFORM NV_UPL_DIFF USING 'METHOD' 'Method'
                                      LS_OLD-METHOD LS_CAND-METHOD
                             CHANGING LS_PRV-CELLCOL LV_CHG.
            PERFORM NV_UPL_DIFF USING 'MAPPING' 'Mapping'
                                      LS_OLD-MAPPING LS_CAND-MAPPING
                             CHANGING LS_PRV-CELLCOL LV_CHG.
            PERFORM NV_UPL_DIFF USING 'SEQ_NO' 'Urut'
                                      LS_OLD-SEQ_NO LS_CAND-SEQ_NO
                             CHANGING LS_PRV-CELLCOL LV_CHG.
            IF LV_CHG IS INITIAL.
              LS_PRV-ACT      = 'S'.
              LS_PRV-AKSI     = 'SAMA'.
              LS_PRV-REMARK   = 'Tidak berubah (dilewati)'.
              ADD 1 TO CV_NSAME.
            ELSE.
              LS_PRV-SEL       = 'X'.
              LS_PRV-ACT       = 'U'.
              LS_PRV-AKSI      = 'UBAH'.
              LS_PRV-ROWCOLOR  = 'C300'.
              LS_PRV-ROWID_TGT = LS_OLD-ROWID.
              CONCATENATE 'Ubah:' LV_CHG
                INTO LS_PRV-REMARK SEPARATED BY SPACE.
              ADD 1 TO CV_NUPD.
            ENDIF.
          ENDIF.
        ENDIF.
      ELSE.
        LS_CAND-STAT = 'N'.
        IF LS_CAND-KUNNR IS INITIAL.
          LS_CAND-PANEL = 'I'.
        ELSE.
          LS_CAND-PANEL = 'K'.
        ENDIF.
        IF LS_CAND-MATNR IS INITIAL.
          LS_CAND-ERR    = 'X'.
          LS_CAND-REMARK = 'Material wajib diisi!'.
        ELSE.
          PERFORM NV_VALIDATE CHANGING LS_CAND.
        ENDIF.
        LS_PRV-UOM         = LS_CAND-UOM.
        LS_PRV-MAPPING     = LS_CAND-MAPPING.
        LS_PRV-LOWER_LIMIT = LS_CAND-LOWER_LIMIT.
        LS_PRV-UPPER_LIMIT = LS_CAND-UPPER_LIMIT.
        LS_PRV-NAME1       = LS_CAND-NAME1.
        IF LS_CAND-ERR = 'X'.
          LS_PRV-ACT      = 'E'.
          LS_PRV-AKSI     = 'ERROR'.
          LS_PRV-ROWCOLOR = 'C610'.
          LS_PRV-REMARK   = LS_CAND-REMARK.
          ADD 1 TO CV_NERR.
        ELSE.
          LS_PRV-SEL      = 'X'.
          LS_PRV-ACT      = 'N'.
          LS_PRV-AKSI     = 'BARU'.
          LS_PRV-ROWCOLOR = 'C500'.
          LS_PRV-REMARK   = 'Tambah baru'.
          ADD 1 TO CV_NNEW.
        ENDIF.
      ENDIF.
    ENDIF.

    IF LS_PRV-ACT <> 'N' AND LS_PRV-ACT <> 'U'.
      CLEAR LS_STY.
      LS_STY-FIELDNAME = 'SEL'.
      LS_STY-STYLE     = CL_GUI_ALV_GRID=>MC_STYLE_DISABLED.
      INSERT LS_STY INTO TABLE LS_PRV-CELLSTYLE.
    ENDIF.
    APPEND LS_PRV TO PT_PRV.
  ENDLOOP.
ENDFORM.                    "NV_UPL_BUILD_PRV

*&---------------------------------------------------------------------*
*&      Form  NV_UPL_PREVIEW_POPUP : popup ALV preview sebelum buffer
*&---------------------------------------------------------------------*
FORM NV_UPL_PREVIEW_POPUP USING    PV_NNEW  TYPE I
                                   PV_NUPD  TYPE I
                                   PV_NSAME TYPE I
                                   PV_NSKIP TYPE I
                                   PV_NERR  TYPE I
                          CHANGING PT_PRV   TYPE TY_NV_T_UPL_PRV
                                   CV_OK    TYPE C.
  DATA: LT_FC    TYPE LVC_T_FCAT,
        LS_LAYO  TYPE LVC_S_LAYO,
        LS_GLAY  TYPE LVC_S_GLAY,
        LS_EXIT  TYPE SLIS_EXIT_BY_USER,
        LV_TITLE TYPE LVC_TITLE,
        LV_TOT   TYPE I,
        LV_REJ   TYPE I,
        LV_C1    TYPE C LENGTH 8,
        LV_C2    TYPE C LENGTH 8,
        LV_C3    TYPE C LENGTH 8,
        LV_C4    TYPE C LENGTH 8,
        LV_C5    TYPE C LENGTH 8.
  FIELD-SYMBOLS <FC> TYPE LVC_S_FCAT.

  CLEAR CV_OK.
  PERFORM NV_FC USING 'SEL'         'Pilih'        5 CHANGING LT_FC.
  PERFORM NV_FC USING 'AKSI'        'Aksi'         9 CHANGING LT_FC.
  PERFORM NV_FC USING 'MATNR'       'Material'    12 CHANGING LT_FC.
  PERFORM NV_FC USING 'KUNNR'       'Customer'    10 CHANGING LT_FC.
  PERFORM NV_FC USING 'SEQ_NO'      'Urut'         4 CHANGING LT_FC.
  PERFORM NV_FC USING 'MIC'         'MIC'          9 CHANGING LT_FC.
  PERFORM NV_FC USING 'MIC_DESC'    'Deskripsi MIC' 22 CHANGING LT_FC.
  PERFORM NV_FC USING 'LOWER_LIMIT' 'Lower'        8 CHANGING LT_FC.
  PERFORM NV_FC USING 'UPPER_LIMIT' 'Upper'        8 CHANGING LT_FC.
  PERFORM NV_FC USING 'UOM'         'UoM'          6 CHANGING LT_FC.
  PERFORM NV_FC USING 'METHOD'      'Method'      12 CHANGING LT_FC.
  PERFORM NV_FC USING 'MAPPING'     'Mapping'     13 CHANGING LT_FC.
  PERFORM NV_FC USING 'REMARK'      'Keterangan / Perubahan' 50
             CHANGING LT_FC.

  LOOP AT LT_FC ASSIGNING <FC>.
    CASE <FC>-FIELDNAME.
      WHEN 'SEL'.
        <FC>-CHECKBOX = 'X'.
        <FC>-EDIT     = 'X'.
      WHEN 'MATNR'.
        <FC>-REF_TABLE = 'MARA'.
        <FC>-REF_FIELD = 'MATNR'.
      WHEN 'KUNNR'.
        <FC>-REF_TABLE = 'KNA1'.
        <FC>-REF_FIELD = 'KUNNR'.
      WHEN 'SEQ_NO'.
        <FC>-JUST = 'C'.
    ENDCASE.
  ENDLOOP.

  LV_TOT = LINES( PT_PRV ).
  LV_REJ = PV_NSKIP + PV_NERR.
  WRITE: LV_TOT   TO LV_C1 LEFT-JUSTIFIED,
         PV_NNEW  TO LV_C2 LEFT-JUSTIFIED,
         PV_NUPD  TO LV_C3 LEFT-JUSTIFIED,
         PV_NSAME TO LV_C4 LEFT-JUSTIFIED,
         LV_REJ   TO LV_C5 LEFT-JUSTIFIED.
  CONCATENATE '(' LV_C2 INTO LV_C2.
  CONCATENATE 'Preview Upload:' LV_C1 'brs' LV_C2 'Baru,' LV_C3 'Ubah,'
              LV_C4 'Sama,' LV_C5 'Tolak)'
    INTO LV_TITLE SEPARATED BY SPACE.

  LS_LAYO-ZEBRA      = 'X'.
  LS_LAYO-GRID_TITLE = LV_TITLE.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-CTAB_FNAME = 'CELLCOL'.
  LS_LAYO-STYLEFNAME = 'CELLSTYLE'.
  LS_LAYO-NO_ROWMARK = 'X'.
  LS_LAYO-CWIDTH_OPT = 'X'.
  LS_GLAY-EDT_CLL_CB = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      I_CALLBACK_PROGRAM     = SY-REPID
      I_GRID_TITLE           = LV_TITLE
      I_GRID_SETTINGS        = LS_GLAY
      IS_LAYOUT_LVC          = LS_LAYO
      IT_FIELDCAT_LVC        = LT_FC
      I_SCREEN_START_COLUMN  = 2
      I_SCREEN_START_LINE    = 2
      I_SCREEN_END_COLUMN    = 136
      I_SCREEN_END_LINE      = 24
    IMPORTING
      ES_EXIT_CAUSED_BY_USER = LS_EXIT
    TABLES
      T_OUTTAB               = PT_PRV
    EXCEPTIONS
      OTHERS                 = 1.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  IF LS_EXIT-CANCEL = 'X' OR LS_EXIT-EXIT = 'X' OR LS_EXIT-BACK = 'X'.
    RETURN.
  ENDIF.
  CV_OK = 'X'.
ENDFORM.                    "NV_UPL_PREVIEW_POPUP

*&---------------------------------------------------------------------*
*&      Form  NV_PBO_9000
*&---------------------------------------------------------------------*
FORM NV_PBO_9000.
  DATA LT_EXCL TYPE STANDARD TABLE OF SY-UCOMM.

  APPEND 'ONLI' TO LT_EXCL.
  APPEND 'PRIN' TO LT_EXCL.
  APPEND 'SPOS' TO LT_EXCL.
  APPEND 'GET'  TO LT_EXCL.
  APPEND 'VDEL' TO LT_EXCL.
  APPEND 'VSHO' TO LT_EXCL.
  APPEND 'LVUV' TO LT_EXCL.
  IF GV_NV_RO = 'X'.
    APPEND 'FC01' TO LT_EXCL.
    APPEND 'FC03' TO LT_EXCL.
  ENDIF.
  CALL FUNCTION 'RS_SET_SELSCREEN_STATUS'
    EXPORTING
      P_STATUS  = '%_00'
      P_PROGRAM = 'RSSYSTDB'
    TABLES
      P_EXCLUDE = LT_EXCL.

  IF GV_NV_RO = 'X'.
    CONCATENATE 'Mode tampilan: ZMAP_COA sedang diedit oleh' GV_NV_LOCKBY
      INTO NVHINT SEPARATED BY SPACE.
  ELSE.
    NVHINT = 'Klik customer (bawah) utk ubah MIC-nya. Customer cetak MIC miliknya saja.'.
  ENDIF.

  IF GO_NV_DOCK IS INITIAL.
    PERFORM NV_CREATE_CONTROLS.
  ENDIF.
ENDFORM.                    "NV_PBO_9000

*&---------------------------------------------------------------------*
*&      Form  NV_CREATE_CONTROLS
*&---------------------------------------------------------------------*
FORM NV_CREATE_CONTROLS.
  DATA: LO_C_LEFT  TYPE REF TO CL_GUI_CONTAINER,
        LO_C_RIGHT TYPE REF TO CL_GUI_CONTAINER,
        LO_C_TOP   TYPE REF TO CL_GUI_CONTAINER,
        LO_C_BOT   TYPE REF TO CL_GUI_CONTAINER,
        LT_FCAT    TYPE LVC_T_FCAT,
        LS_LAYO    TYPE LVC_S_LAYO,
        LS_LAYK    TYPE LVC_S_LAYO,
        LT_EXCL    TYPE UI_FUNCTIONS,
        LT_DROP    TYPE LVC_T_DROP,
        LS_DROP    TYPE LVC_S_DROP,
        LT_F4      TYPE LVC_T_F4,
        LS_F4      TYPE LVC_S_F4.

  CREATE OBJECT GO_NV_DOCK
    EXPORTING
      REPID = SY-REPID
      DYNNR = '9000'
      SIDE  = CL_GUI_DOCKING_CONTAINER=>DOCK_AT_BOTTOM
      RATIO = 92
    EXCEPTIONS
      OTHERS = 1.
  IF SY-SUBRC <> 0.
    MESSAGE 'Container tidak bisa dibuat' TYPE 'E'.
  ENDIF.

  CREATE OBJECT GO_NV_SPL1
    EXPORTING
      PARENT  = GO_NV_DOCK
      ROWS    = 1
      COLUMNS = 2.
  GO_NV_SPL1->SET_COLUMN_WIDTH( ID = 1 WIDTH = 30 ).
  LO_C_LEFT  = GO_NV_SPL1->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  LO_C_RIGHT = GO_NV_SPL1->GET_CONTAINER( ROW = 1 COLUMN = 2 ).

  CREATE OBJECT GO_NV_SPL2
    EXPORTING
      PARENT  = LO_C_RIGHT
      ROWS    = 2
      COLUMNS = 1.
  GO_NV_SPL2->SET_ROW_HEIGHT( ID = 1 HEIGHT = 60 ).
  LO_C_TOP = GO_NV_SPL2->GET_CONTAINER( ROW = 1 COLUMN = 1 ).
  LO_C_BOT = GO_NV_SPL2->GET_CONTAINER( ROW = 2 COLUMN = 1 ).

  CREATE OBJECT GO_NV_HND.
  PERFORM NV_TB_EXCL CHANGING LT_EXCL.

  CLEAR LS_DROP.
  LS_DROP-HANDLE = 1.
  LS_DROP-VALUE  = 'JR Base Film'.   APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'JR Converting'.  APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'SR Base Film'.   APPEND LS_DROP TO LT_DROP.
  LS_DROP-VALUE  = 'SR Converting'.  APPEND LS_DROP TO LT_DROP.

*-- Grid Material
  CREATE OBJECT GO_NV_GRID_M EXPORTING I_PARENT = LO_C_LEFT.
  PERFORM NV_FCAT_MAT CHANGING LT_FCAT.
  CLEAR LS_LAYO.
  LS_LAYO-GRID_TITLE = 'Material'.
  LS_LAYO-CWIDTH_OPT = 'X'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-SEL_MODE   = 'B'.
  LS_LAYO-NO_ROWMARK = 'X'.
  SET HANDLER GO_NV_HND->ON_TOOLBAR  FOR GO_NV_GRID_M.
  SET HANDLER GO_NV_HND->ON_UCOMM    FOR GO_NV_GRID_M.
  SET HANDLER GO_NV_HND->ON_HOTSPOT  FOR GO_NV_GRID_M.
  SET HANDLER GO_NV_HND->ON_DBLCLICK FOR GO_NV_GRID_M.
  GO_NV_GRID_M->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_NV_MAT
              IT_FIELDCATALOG      = LT_FCAT ).
  GO_NV_GRID_M->SET_TOOLBAR_INTERACTIVE( ).

*-- Grid MIC umum (KUNNR kosong)
  CREATE OBJECT GO_NV_GRID_I EXPORTING I_PARENT = LO_C_TOP.
  PERFORM NV_FCAT_ROW USING 'I' CHANGING LT_FCAT.
  CLEAR LS_LAYO.
  LS_LAYO-SEL_MODE   = 'A'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-STYLEFNAME = 'CELLSTYLE'.
  LS_LAYO-CTAB_FNAME = 'CELLCOL'.
  GO_NV_GRID_I->SET_DROP_DOWN_TABLE( IT_DROP_DOWN = LT_DROP ).
  SET HANDLER GO_NV_HND->ON_TOOLBAR     FOR GO_NV_GRID_I.
  SET HANDLER GO_NV_HND->ON_UCOMM       FOR GO_NV_GRID_I.
  SET HANDLER GO_NV_HND->ON_CHANGED_FIN FOR GO_NV_GRID_I.
  SET HANDLER GO_NV_HND->ON_F4          FOR GO_NV_GRID_I.
  GO_NV_GRID_I->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYO
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_NV_MIC
              IT_FIELDCATALOG      = LT_FCAT ).
  DEFINE _NV_RF4.
    CLEAR LS_F4.
    LS_F4-FIELDNAME  = &1.
    LS_F4-REGISTER   = 'X'.
    LS_F4-GETBEFORE  = 'X'.
    LS_F4-CHNGEAFTER = 'X'.
    INSERT LS_F4 INTO TABLE LT_F4.
  END-OF-DEFINITION.
  REFRESH LT_F4.
  _NV_RF4 'MIC_DESC'.
  _NV_RF4 'LOWER_LIMIT'.
  _NV_RF4 'UPPER_LIMIT'.
  _NV_RF4 'UOM'.
  _NV_RF4 'METHOD'.
  GO_NV_GRID_I->REGISTER_F4_FOR_FIELDS( IT_F4 = LT_F4 ).
  GO_NV_GRID_I->REGISTER_EDIT_EVENT(
    I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_MODIFIED ).
  GO_NV_GRID_I->REGISTER_EDIT_EVENT(
    I_EVENT_ID = CL_GUI_ALV_GRID=>MC_EVT_ENTER ).
  GO_NV_GRID_I->SET_TOOLBAR_INTERACTIVE( ).

*-- Grid ringkasan customer (tidak bisa diedit, klik nama = pilih customer)
  CREATE OBJECT GO_NV_GRID_K EXPORTING I_PARENT = LO_C_BOT.
  PERFORM NV_FCAT_CSUM CHANGING LT_FCAT.
  CLEAR LS_LAYK.
  LS_LAYK-SEL_MODE   = 'A'.
  LS_LAYK-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYK-NO_ROWMARK = 'X'.
  LS_LAYK-CTAB_FNAME = 'CELLCOL'.
  SET HANDLER GO_NV_HND->ON_TOOLBAR   FOR GO_NV_GRID_K.
  SET HANDLER GO_NV_HND->ON_UCOMM     FOR GO_NV_GRID_K.
  SET HANDLER GO_NV_HND->ON_HOTSPOT_K FOR GO_NV_GRID_K.
  GO_NV_GRID_K->SET_TABLE_FOR_FIRST_DISPLAY(
    EXPORTING IS_LAYOUT            = LS_LAYK
              IT_TOOLBAR_EXCLUDING = LT_EXCL
    CHANGING  IT_OUTTAB            = GT_NV_CSUM
              IT_FIELDCATALOG      = LT_FCAT ).
  GO_NV_GRID_K->SET_TOOLBAR_INTERACTIVE( ).

  IF GV_NV_RO = 'X'.
    GO_NV_GRID_I->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 0 ).
  ELSE.
    GO_NV_GRID_I->SET_READY_FOR_INPUT( I_READY_FOR_INPUT = 1 ).
  ENDIF.

  PERFORM NV_SET_TITLES.
ENDFORM.                    "NV_CREATE_CONTROLS

*&---------------------------------------------------------------------*
*&      Form  NV_TB_EXCL
*&---------------------------------------------------------------------*
FORM NV_TB_EXCL CHANGING PT_EXCL TYPE UI_FUNCTIONS.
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
  APPEND CL_GUI_ALV_GRID=>MC_FC_SORT              TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SORT_ASC          TO PT_EXCL.
  APPEND CL_GUI_ALV_GRID=>MC_FC_SORT_DSC          TO PT_EXCL.
ENDFORM.                    "NV_TB_EXCL

*&---------------------------------------------------------------------*
*&      Form  NV_FCAT_MAT
*&---------------------------------------------------------------------*
FORM NV_FCAT_MAT CHANGING PT_FCAT TYPE LVC_T_FCAT.
  DATA LS_FC TYPE LVC_S_FCAT.
  REFRESH PT_FCAT.
  DEFINE _NV_FC.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-SCRTEXT_M = &2.
    LS_FC-OUTPUTLEN = &3.
    APPEND LS_FC TO PT_FCAT.
  END-OF-DEFINITION.
  _NV_FC 'MATNR' 'Material'      7.
  _NV_FC 'MAKTX' 'Deskripsi'    12.
  _NV_FC 'N_MIC' 'MIC General'  11.
  _NV_FC 'N_CST' 'Customer'      8.
  _NV_FC 'N_TOT' 'Total MIC'     9.
  _NV_FC 'N_DEL' 'Hapus'         4.
  _NV_FC 'INFO'  'Keterangan'   12.
  LOOP AT PT_FCAT INTO LS_FC.
    CASE LS_FC-FIELDNAME.
      WHEN 'MATNR'.
        LS_FC-HOTSPOT    = 'X'.
        LS_FC-CONVEXIT   = 'MATN1'.
        LS_FC-FIX_COLUMN = 'X'.
      WHEN 'MAKTX'.
        LS_FC-FIX_COLUMN = 'X'.
      WHEN OTHERS.
        CONTINUE.
    ENDCASE.
    MODIFY PT_FCAT FROM LS_FC.
  ENDLOOP.
ENDFORM.                    "NV_FCAT_MAT

*&---------------------------------------------------------------------*
*&      Form  NV_FCAT_ROW : PV_PANEL I = MIC umum, K = customer khusus
*&---------------------------------------------------------------------*
FORM NV_FCAT_ROW USING PV_PANEL TYPE C
                 CHANGING PT_FCAT TYPE LVC_T_FCAT.
  DATA LS_FC TYPE LVC_S_FCAT.
  REFRESH PT_FCAT.
* &1 field, &2 judul, &3 panjang, &4 edit, &5 ref tabel, &6 ref field
  DEFINE _NV_FR.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-SCRTEXT_M = &2.
    LS_FC-OUTPUTLEN = &3.
    LS_FC-EDIT      = &4.
    LS_FC-REF_TABLE = &5.
    LS_FC-REF_FIELD = &6.
    LS_FC-LOWERCASE = 'X'.
    APPEND LS_FC TO PT_FCAT.
  END-OF-DEFINITION.

  IF PV_PANEL = 'K'.
    _NV_FR 'KUNNR' 'Customer'  10 'X' 'KNA1' 'KUNNR'.
    _NV_FR 'NAME1' 'Nama'      25 ' ' ''     ''.
    _NV_FR 'MIC'   'MIC'        8 'X' 'QPMK' 'MKMNR'.
    _NV_FR 'SEQ_NO' 'Urut'      4 'X' 'ZMAP_COA' 'SEQ_NO'.
  ELSE.
    _NV_FR 'SEQ_NO' 'Urut'      4 'X' 'ZMAP_COA' 'SEQ_NO'.
    _NV_FR 'MIC'   'MIC'        9 'X' 'QPMK' 'MKMNR'.
  ENDIF.
  _NV_FR 'MIC_DESC'    'Deskripsi MIC' 27 'X' 'ZMAP_COA' 'MIC_DESC'.
  _NV_FR 'LOWER_LIMIT' 'Lower'          9 'X' 'ZMAP_COA' 'LOWER_LIMIT'.
  _NV_FR 'UPPER_LIMIT' 'Upper'          9 'X' 'ZMAP_COA' 'UPPER_LIMIT'.
  _NV_FR 'UOM'         'UoM'            8 'X' 'ZMAP_COA' 'UOM'.
  _NV_FR 'METHOD'      'Method'        13 'X' 'ZMAP_COA' 'METHOD'.
  _NV_FR 'MAPPING'     'Mapping'       14 'X' 'ZMAP_COA' 'MAPPING'.
  _NV_FR 'NOTE'        'Catatan'       30 ' ' ''         ''.
  _NV_FR 'DELETION'    'Del'            3 ' ' ''         ''.
  _NV_FR 'REMARK'      'Remark'        30 ' ' ''         ''.

  LOOP AT PT_FCAT INTO LS_FC.
    CASE LS_FC-FIELDNAME.
      WHEN 'MAPPING'.
        LS_FC-DRDN_HNDL = 1.
      WHEN 'MIC_DESC' OR 'LOWER_LIMIT' OR 'UPPER_LIMIT'
        OR 'UOM' OR 'METHOD'.
        IF PV_PANEL = 'I'.
          LS_FC-F4AVAILABL = 'X'.
        ENDIF.
      WHEN 'SEQ_NO' OR 'DELETION'.
        LS_FC-JUST = 'C'.
      WHEN 'NAME1'.
        IF PV_PANEL = 'K'.
          LS_FC-HOTSPOT = 'X'.
        ENDIF.
      WHEN 'KUNNR' OR 'MIC'.
        CLEAR LS_FC-LOWERCASE.
    ENDCASE.
    IF PV_PANEL = 'I'
       AND ( LS_FC-FIELDNAME = 'SEQ_NO'
          OR LS_FC-FIELDNAME = 'MIC'
          OR LS_FC-FIELDNAME = 'MIC_DESC' ).
      LS_FC-FIX_COLUMN = 'X'.
    ENDIF.
    MODIFY PT_FCAT FROM LS_FC.
  ENDLOOP.
ENDFORM.                    "NV_FCAT_ROW

*&---------------------------------------------------------------------*
*&      Form  NV_FREE
*&---------------------------------------------------------------------*
FORM NV_FREE.
  IF GO_NV_GRID_M IS BOUND. GO_NV_GRID_M->FREE( ). ENDIF.
  IF GO_NV_GRID_I IS BOUND. GO_NV_GRID_I->FREE( ). ENDIF.
  IF GO_NV_GRID_K IS BOUND. GO_NV_GRID_K->FREE( ). ENDIF.
  IF GO_NV_SPL2   IS BOUND. GO_NV_SPL2->FREE( ).   ENDIF.
  IF GO_NV_SPL1   IS BOUND. GO_NV_SPL1->FREE( ).   ENDIF.
  IF GO_NV_DOCK   IS BOUND. GO_NV_DOCK->FREE( ).   ENDIF.
  CLEAR: GO_NV_GRID_M, GO_NV_GRID_I, GO_NV_GRID_K,
         GO_NV_SPL1, GO_NV_SPL2, GO_NV_DOCK, GO_NV_HND.
  CLEAR GV_NV_TBST.
  CL_GUI_CFW=>FLUSH( ).
ENDFORM.                    "NV_FREE

*&---------------------------------------------------------------------*
*&      Form  NV_FC : tambah satu kolom ke field catalog popup
*&---------------------------------------------------------------------*
FORM NV_FC USING    PV_FIELD TYPE ANY
                    PV_TEXT  TYPE ANY
                    PV_LEN   TYPE I
           CHANGING PT_FC    TYPE LVC_T_FCAT.
  DATA LS_FC TYPE LVC_S_FCAT.
  CLEAR LS_FC.
  LS_FC-FIELDNAME = PV_FIELD.
  LS_FC-COLTEXT   = PV_TEXT.
  LS_FC-OUTPUTLEN = PV_LEN.
  APPEND LS_FC TO PT_FC.
ENDFORM.                    "NV_FC

*&---------------------------------------------------------------------*
*&      Form  NV_PICK_CTX : klik customer di panel bawah -> pilih konteks
*&---------------------------------------------------------------------*
FORM NV_PICK_CTX USING PV_INDEX.
  DATA LS_CS TYPE TY_NV_CSUM.
  READ TABLE GT_NV_CSUM INTO LS_CS INDEX PV_INDEX.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  PERFORM NV_CHECK_GRIDS.
  GV_NV_CTX = LS_CS-KUNNR.
  PERFORM NV_REFRESH_VIEWS.
ENDFORM.                    "NV_PICK_CTX

*&---------------------------------------------------------------------*
*&      Form  NV_PICK_CUST : popup pilih customer (KNA1)
*&      PV_EXCL = customer yang tidak ditampilkan (boleh kosong)
*&---------------------------------------------------------------------*
FORM NV_PICK_CUST USING    PV_TITLE TYPE LVC_TITLE
                           PV_EXCL  TYPE ZMAP_COA-KUNNR
                  CHANGING PT_PICK  TYPE STANDARD TABLE
                           PV_OK    TYPE C.
  DATA: LT_KNA1 TYPE STANDARD TABLE OF TY_NV_PICK_CST,
        LT_FC   TYPE LVC_T_FCAT.

  CLEAR PV_OK.
  REFRESH PT_PICK.
  SELECT KUNNR NAME1 STRAS ORT01 LAND1
    FROM KNA1
    INTO CORRESPONDING FIELDS OF TABLE LT_KNA1
    WHERE LOEVM = SPACE.
  IF PV_EXCL IS NOT INITIAL.
    DELETE LT_KNA1 WHERE KUNNR = PV_EXCL.
  ENDIF.
  SORT LT_KNA1 BY NAME1 KUNNR.
  IF LT_KNA1 IS INITIAL.
    MESSAGE 'Tidak ada data customer aktif di KNA1' TYPE 'S'
      DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  PERFORM NV_FC USING 'SEL'   'Pilih'     5 CHANGING LT_FC.
  PERFORM NV_FC USING 'KUNNR' 'Customer' 11 CHANGING LT_FC.
  PERFORM NV_FC USING 'NAME1' 'Nama'     35 CHANGING LT_FC.
  PERFORM NV_FC USING 'STRAS' 'Alamat'   35 CHANGING LT_FC.
  PERFORM NV_FC USING 'ORT01' 'Kota'     20 CHANGING LT_FC.
  PERFORM NV_FC USING 'LAND1' 'Negara'    6 CHANGING LT_FC.
  PERFORM NV_POPUP_GRID_PICK USING PV_TITLE LT_FC
                             CHANGING LT_KNA1 PV_OK.
  IF PV_OK IS INITIAL.
    RETURN.
  ENDIF.
  DELETE LT_KNA1 WHERE SEL <> 'X'.
  PT_PICK = LT_KNA1.
ENDFORM.                    "NV_PICK_CUST

*&---------------------------------------------------------------------*
*&      Form  NV_CST_COPY (E) : salin set MIC satu customer ke customer lain
*&---------------------------------------------------------------------*
FORM NV_CST_COPY.
  DATA: LT_ID    TYPE TY_NV_T_ID,
        LV_ID    TYPE I,
        LV_SRC   TYPE ZMAP_COA-KUNNR,
        LV_ERR   TYPE C LENGTH 1,
        LT_SRC   TYPE STANDARD TABLE OF TY_NV_ALL,
        LS_SRC   TYPE TY_NV_ALL,
        LT_PICK  TYPE STANDARD TABLE OF TY_NV_PICK_CST,
        LS_PICK  TYPE TY_NV_PICK_CST,
        LV_OK    TYPE C LENGTH 1,
        LS_A     TYPE TY_NV_ALL,
        LV_ADD   TYPE I,
        LV_SKIP  TYPE I,
        LV_EXTRA TYPE I,
        LV_WARN  TYPE C LENGTH 100,
        LV_N1    TYPE C LENGTH 10,
        LV_N2    TYPE C LENGTH 10,
        LV_TITLE TYPE LVC_TITLE,
        LV_MSG   TYPE C LENGTH 200.
  FIELD-SYMBOLS: <A> TYPE TY_NV_ALL,
                 <X> TYPE TY_NV_ALL.

  IF GV_NV_MAT IS INITIAL.
    MESSAGE 'Pilih atau buat material dulu' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
* Sumber = customer yang sedang dipilih di panel bawah
  IF GV_NV_CTX IS INITIAL.
    MESSAGE 'Pilih customer dulu (klik nama customer di panel bawah)'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  LV_SRC = GV_NV_CTX.
* Sumber = seluruh baris aktif customer itu di material ini
  LOOP AT GT_NV_ALL INTO LS_SRC
    WHERE MATNR = GV_NV_MAT AND PANEL = 'K' AND KUNNR = LV_SRC
      AND DELETION <> 'X'.
    APPEND LS_SRC TO LT_SRC.
  ENDLOOP.
  IF LT_SRC IS INITIAL.
    MESSAGE 'Customer sumber tidak punya baris aktif' TYPE 'S'
      DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  CONCATENATE 'Salin MIC customer' LV_SRC 'ke customer:'
    INTO LV_TITLE SEPARATED BY SPACE.
  PERFORM NV_PICK_CUST USING LV_TITLE LV_SRC
                       CHANGING LT_PICK LV_OK.
  IF LV_OK IS INITIAL.
    RETURN.
  ENDIF.
  IF LT_PICK IS INITIAL.
    MESSAGE 'Tidak ada customer tujuan yang dicentang' TYPE 'S'
      DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  LOOP AT LT_PICK INTO LS_PICK.
    LOOP AT LT_SRC INTO LS_SRC.
      READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
        WITH KEY MATNR = GV_NV_MAT
                 MIC   = LS_SRC-MIC
                 KUNNR = LS_PICK-KUNNR.
      IF SY-SUBRC = 0.
        ADD 1 TO LV_SKIP.
        CONTINUE.
      ENDIF.
      CLEAR LS_A.
      MOVE-CORRESPONDING LS_SRC TO LS_A.
      LS_A-KUNNR = LS_PICK-KUNNR.
      LS_A-NAME1 = LS_PICK-NAME1.
      CLEAR: LS_A-DELETION, LS_A-ERR, LS_A-REMARK.
      LS_A-PANEL = 'K'.
      LS_A-STAT  = 'N'.
      ADD 1 TO GV_NV_ROWID.
      LS_A-ROWID = GV_NV_ROWID.
      APPEND LS_A TO GT_NV_ALL.
      ADD 1 TO LV_ADD.
    ENDLOOP.
*   Peringatan: customer tujuan punya MIC lain di luar salinan
    LOOP AT GT_NV_ALL ASSIGNING <X>
      WHERE MATNR = GV_NV_MAT AND PANEL = 'K'
        AND KUNNR = LS_PICK-KUNNR AND DELETION <> 'X'.
      READ TABLE LT_SRC TRANSPORTING NO FIELDS WITH KEY MIC = <X>-MIC.
      IF SY-SUBRC <> 0.
        ADD 1 TO LV_EXTRA.
        IF LV_WARN IS INITIAL.
          LV_WARN = LS_PICK-KUNNR.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

  IF LV_ADD > 0.
    GV_NV_DIRTY = 'X'.
  ENDIF.
  WRITE LV_ADD  TO LV_N1 LEFT-JUSTIFIED.
  WRITE LV_SKIP TO LV_N2 LEFT-JUSTIFIED.
  CONCATENATE LV_N1 'baris disalin,' LV_N2 'dilewati (sudah ada).'
    INTO LV_MSG SEPARATED BY SPACE.
  IF LV_EXTRA > 0.
    CONCATENATE LV_MSG 'Perhatian: customer' LV_WARN
                'masih punya MIC lain di luar salinan, cek Pratinjau.'
      INTO LV_MSG SEPARATED BY SPACE.
  ELSE.
    CONCATENATE LV_MSG 'Cek lalu klik Simpan.'
      INTO LV_MSG SEPARATED BY SPACE.
  ENDIF.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "NV_CST_COPY

*&---------------------------------------------------------------------*
*&      Form  NV_ADD_WORD : tambah kata ke daftar dipisah koma
*&---------------------------------------------------------------------*
FORM NV_ADD_WORD USING    PV_WORD TYPE ANY
                 CHANGING CV_STR  TYPE ANY.
  IF CV_STR IS INITIAL.
    CV_STR = PV_WORD.
  ELSE.
    CONCATENATE CV_STR PV_WORD INTO CV_STR SEPARATED BY ','.
  ENDIF.
ENDFORM.                    "NV_ADD_WORD

*&---------------------------------------------------------------------*
*&      Form  NV_PREVIEW (D) : MIC yang akan tercetak untuk customer
*&---------------------------------------------------------------------*
FORM NV_PREVIEW.
  IF GV_NV_MAT IS INITIAL.
    MESSAGE 'Pilih atau buat material dulu' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
* Pilihan aktif: customer terpilih, atau mapping umum bila (UMUM)
  PERFORM NV_PREVIEW_ONE USING GV_NV_CTX.
ENDFORM.                    "NV_PREVIEW

*&---------------------------------------------------------------------*
*&      Form  NV_PREVIEW_ONE : satu popup pratinjau (PV_KUNNR kosong = umum)
*&      Aturan = ZQM002: customer punya baris aktif -> hanya baris itu
*&---------------------------------------------------------------------*
FORM NV_PREVIEW_ONE USING PV_KUNNR TYPE ZMAP_COA-KUNNR.
  DATA: LT_GEN   TYPE STANDARD TABLE OF TY_NV_ALL,
        LT_CUS   TYPE STANDARD TABLE OF TY_NV_ALL,
        LT_SRC   TYPE STANDARD TABLE OF TY_NV_ALL,
        LS_C     TYPE TY_NV_ALL,
        LS_G     TYPE TY_NV_ALL,
        LT_PRV   TYPE STANDARD TABLE OF TY_NV_PRV,
        LS_PRV   TYPE TY_NV_PRV,
        LV_MODE  TYPE C LENGTH 1,
        LV_NAME  TYPE KNA1-NAME1,
        LV_FLD   TYPE C LENGTH 60,
        LV_MAT   TYPE C LENGTH 40,
        LV_TITLE TYPE LVC_TITLE,
        LT_FC    TYPE LVC_T_FCAT,
        LS_LAYO  TYPE LVC_S_LAYO,
        LS_EXIT  TYPE SLIS_EXIT_BY_USER.

  PERFORM NV_MAT_OUT USING GV_NV_MAT CHANGING LV_MAT.

  LOOP AT GT_NV_ALL INTO LS_G
    WHERE MATNR = GV_NV_MAT AND PANEL = 'I' AND DELETION <> 'X'.
    APPEND LS_G TO LT_GEN.
  ENDLOOP.
  SORT LT_GEN BY SEQ_NO MIC.
  IF PV_KUNNR IS NOT INITIAL.
    LOOP AT GT_NV_ALL INTO LS_C
      WHERE MATNR = GV_NV_MAT AND PANEL = 'K' AND KUNNR = PV_KUNNR
        AND DELETION <> 'X'.
      APPEND LS_C TO LT_CUS.
      IF LV_NAME IS INITIAL.
        LV_NAME = LS_C-NAME1.
      ENDIF.
    ENDLOOP.
    SORT LT_CUS BY SEQ_NO MIC.
  ENDIF.

  IF LT_CUS IS NOT INITIAL.
    LV_MODE = 'C'.
    LT_SRC  = LT_CUS.
    CONCATENATE 'Pratinjau' LV_MAT '-' PV_KUNNR '(mapping khusus)'
      INTO LV_TITLE SEPARATED BY SPACE.
  ELSE.
    LV_MODE = 'G'.
    LT_SRC  = LT_GEN.
    IF PV_KUNNR IS INITIAL.
      CONCATENATE 'Pratinjau' LV_MAT '- mapping umum'
        INTO LV_TITLE SEPARATED BY SPACE.
    ELSE.
      CONCATENATE 'Pratinjau' LV_MAT '-' PV_KUNNR '(kembali ke umum)'
        INTO LV_TITLE SEPARATED BY SPACE.
    ENDIF.
  ENDIF.

* Baris yang dicetak
  LOOP AT LT_SRC INTO LS_C.
    CLEAR: LS_PRV, LV_FLD.
    LS_PRV-STATUS      = 'Dicetak'.
    LS_PRV-SEQ_NO      = LS_C-SEQ_NO.
    LS_PRV-MIC         = LS_C-MIC.
    LS_PRV-MIC_DESC    = LS_C-MIC_DESC.
    LS_PRV-LOWER_LIMIT = LS_C-LOWER_LIMIT.
    LS_PRV-UPPER_LIMIT = LS_C-UPPER_LIMIT.
    LS_PRV-UOM         = LS_C-UOM.
    LS_PRV-METHOD      = LS_C-METHOD.
    LS_PRV-MAPPING     = LS_C-MAPPING.
    IF LV_MODE = 'C'.
      READ TABLE LT_GEN INTO LS_G WITH KEY MIC = LS_C-MIC.
      IF SY-SUBRC = 0.
        IF LS_C-LOWER_LIMIT <> LS_G-LOWER_LIMIT.
          PERFORM NV_ADD_WORD USING 'Lower' CHANGING LV_FLD.
        ENDIF.
        IF LS_C-UPPER_LIMIT <> LS_G-UPPER_LIMIT.
          PERFORM NV_ADD_WORD USING 'Upper' CHANGING LV_FLD.
        ENDIF.
        IF LS_C-UOM <> LS_G-UOM.
          PERFORM NV_ADD_WORD USING 'UoM' CHANGING LV_FLD.
        ENDIF.
        IF LS_C-METHOD <> LS_G-METHOD.
          PERFORM NV_ADD_WORD USING 'Method' CHANGING LV_FLD.
        ENDIF.
        IF LS_C-MAPPING <> LS_G-MAPPING.
          PERFORM NV_ADD_WORD USING 'Mapping' CHANGING LV_FLD.
        ENDIF.
        IF LV_FLD IS NOT INITIAL.
          CONCATENATE 'Beda dari umum:' LV_FLD
            INTO LS_PRV-NOTE SEPARATED BY SPACE.
        ENDIF.
      ELSE.
        LS_PRV-NOTE = 'MIC ini tidak ada di mapping umum'.
      ENDIF.
    ENDIF.
    IF LS_C-STAT <> SPACE.
      IF LS_PRV-NOTE IS INITIAL.
        LS_PRV-NOTE = 'Belum disimpan'.
      ELSE.
        CONCATENATE LS_PRV-NOTE '| Belum disimpan'
          INTO LS_PRV-NOTE SEPARATED BY SPACE.
      ENDIF.
    ENDIF.
    APPEND LS_PRV TO LT_PRV.
  ENDLOOP.

* MIC umum yang tidak ikut tercetak (hanya bila customer punya mapping khusus)
  IF LV_MODE = 'C'.
    LOOP AT LT_GEN INTO LS_G.
      READ TABLE LT_CUS TRANSPORTING NO FIELDS WITH KEY MIC = LS_G-MIC.
      IF SY-SUBRC <> 0.
        CLEAR LS_PRV.
        LS_PRV-STATUS      = 'Tidak dicetak'.
        LS_PRV-SEQ_NO      = LS_G-SEQ_NO.
        LS_PRV-MIC         = LS_G-MIC.
        LS_PRV-MIC_DESC    = LS_G-MIC_DESC.
        LS_PRV-LOWER_LIMIT = LS_G-LOWER_LIMIT.
        LS_PRV-UPPER_LIMIT = LS_G-UPPER_LIMIT.
        LS_PRV-UOM         = LS_G-UOM.
        LS_PRV-METHOD      = LS_G-METHOD.
        LS_PRV-MAPPING     = LS_G-MAPPING.
        LS_PRV-NOTE        = 'Hanya di mapping umum, tidak ikut customer ini'.
        LS_PRV-ROWCOLOR    = 'C100'.
        APPEND LS_PRV TO LT_PRV.
      ENDIF.
    ENDLOOP.
  ENDIF.

  IF LT_PRV IS INITIAL.
    MESSAGE 'Tidak ada MIC aktif untuk dicetak' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  PERFORM NV_FC USING 'STATUS'      'Status'        13 CHANGING LT_FC.
  PERFORM NV_FC USING 'SEQ_NO'      'Urut'           4 CHANGING LT_FC.
  PERFORM NV_FC USING 'MIC'         'MIC'           10 CHANGING LT_FC.
  PERFORM NV_FC USING 'MIC_DESC'    'Deskripsi MIC' 28 CHANGING LT_FC.
  PERFORM NV_FC USING 'LOWER_LIMIT' 'Lower'         10 CHANGING LT_FC.
  PERFORM NV_FC USING 'UPPER_LIMIT' 'Upper'         10 CHANGING LT_FC.
  PERFORM NV_FC USING 'UOM'         'UoM'           10 CHANGING LT_FC.
  PERFORM NV_FC USING 'METHOD'      'Method'        16 CHANGING LT_FC.
  PERFORM NV_FC USING 'MAPPING'     'Mapping'       14 CHANGING LT_FC.
  PERFORM NV_FC USING 'NOTE'        'Catatan'       44 CHANGING LT_FC.

  LS_LAYO-ZEBRA      = 'X'.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-NO_ROWMARK = 'X'.
  LS_LAYO-CWIDTH_OPT = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      I_CALLBACK_PROGRAM     = SY-REPID
      I_GRID_TITLE           = LV_TITLE
      IS_LAYOUT_LVC          = LS_LAYO
      IT_FIELDCAT_LVC        = LT_FC
      I_SCREEN_START_COLUMN  = 5
      I_SCREEN_START_LINE    = 2
      I_SCREEN_END_COLUMN    = 128
      I_SCREEN_END_LINE      = 24
    IMPORTING
      ES_EXIT_CAUSED_BY_USER = LS_EXIT
    TABLES
      T_OUTTAB               = LT_PRV
    EXCEPTIONS
      OTHERS                 = 1.
ENDFORM.                    "NV_PREVIEW_ONE

*&---------------------------------------------------------------------*
*&      Form  NV_CMP_GEN : kolom yang beda antara baris customer & umum
*&---------------------------------------------------------------------*
FORM NV_CMP_GEN USING    PS_C   TYPE TY_NV_ALL
                         PS_G   TYPE TY_NV_ALL
                CHANGING CV_FLD TYPE ANY.
  CLEAR CV_FLD.
  IF PS_C-LOWER_LIMIT <> PS_G-LOWER_LIMIT.
    PERFORM NV_ADD_WORD USING 'Lower' CHANGING CV_FLD.
  ENDIF.
  IF PS_C-UPPER_LIMIT <> PS_G-UPPER_LIMIT.
    PERFORM NV_ADD_WORD USING 'Upper' CHANGING CV_FLD.
  ENDIF.
  IF PS_C-UOM <> PS_G-UOM.
    PERFORM NV_ADD_WORD USING 'UoM' CHANGING CV_FLD.
  ENDIF.
  IF PS_C-METHOD <> PS_G-METHOD.
    PERFORM NV_ADD_WORD USING 'Method' CHANGING CV_FLD.
  ENDIF.
  IF PS_C-MAPPING <> PS_G-MAPPING.
    PERFORM NV_ADD_WORD USING 'Mapping' CHANGING CV_FLD.
  ENDIF.
ENDFORM.                    "NV_CMP_GEN

*&---------------------------------------------------------------------*
*&      Form  NV_NOTE_ROW : catatan baris customer dibanding MIC umum
*&---------------------------------------------------------------------*
FORM NV_NOTE_ROW USING    PS_A    TYPE TY_NV_ALL
                          PT_G    TYPE TY_NV_T_ALL
                 CHANGING CV_NOTE TYPE ANY.
  DATA: LS_G   TYPE TY_NV_ALL,
        LV_FLD TYPE C LENGTH 60.
  CLEAR CV_NOTE.
  READ TABLE PT_G INTO LS_G WITH KEY MIC = PS_A-MIC.
  IF SY-SUBRC <> 0.
    CV_NOTE = 'Tambahan (tdk ada di umum)'.
  ELSE.
    PERFORM NV_CMP_GEN USING PS_A LS_G CHANGING LV_FLD.
    IF LV_FLD IS NOT INITIAL.
      CONCATENATE 'Beda dari umum:' LV_FLD INTO CV_NOTE SEPARATED BY SPACE.
    ENDIF.
  ENDIF.
ENDFORM.                    "NV_NOTE_ROW

*&---------------------------------------------------------------------*
*&      Form  NV_CALC_CSUM : ringkasan per customer dari baris 1 material
*&---------------------------------------------------------------------*
FORM NV_CALC_CSUM USING    PT_ROWS TYPE TY_NV_T_ALL
                  CHANGING PT_CS   TYPE TY_NV_T_CS.
  DATA: LT_G    TYPE TY_NV_T_ALL,
        LT_C    TYPE TY_NV_T_ALL,
        LS_A    TYPE TY_NV_ALL,
        LS_G    TYPE TY_NV_ALL,
        LS_CS   TYPE TY_NV_CSUM,
        LV_FLD  TYPE C LENGTH 60,
        LV_PREV TYPE ZMAP_COA-KUNNR,
        LV_IDX  TYPE I,
        LV_NG   TYPE I,
        LV_MAT  TYPE I.
  FIELD-SYMBOLS <CS> TYPE TY_NV_CSUM.

  REFRESH PT_CS.
* Baris UMUM
  CLEAR LS_CS.
  LS_CS-NAME1 = '(UMUM) Customer lain'.
  LOOP AT PT_ROWS INTO LS_A WHERE KUNNR IS INITIAL.
    IF LS_A-DELETION <> 'X'.
      APPEND LS_A TO LT_G.
    ENDIF.
    IF LS_A-STAT <> SPACE.
      LS_CS-F_CHG = 'X'.
      IF LS_A-STAT = 'N'.
        LS_CS-F_NEW = 'X'.
      ELSEIF LS_A-STAT = 'U'.
        LS_CS-F_UPD = 'X'.
      ENDIF.
    ENDIF.
  ENDLOOP.
  LV_NG = LINES( LT_G ).
  LS_CS-N_PRT = LV_NG.
  IF LS_CS-F_CHG = 'X'.
    IF LS_CS-F_NEW = 'X' AND LS_CS-F_UPD = SPACE.
      LS_CS-INFO     = 'Baru (blm smp)'.
      LS_CS-ROWCOLOR = 'C500'.
    ELSEIF LS_CS-F_NEW = SPACE AND LS_CS-F_UPD = 'X'.
      LS_CS-INFO     = 'Ubah (blm smp)'.
      LS_CS-ROWCOLOR = 'C300'.
    ELSE.
      LS_CS-INFO     = 'Baru & Ubah'.
      LS_CS-ROWCOLOR = 'C300'.
    ENDIF.
  ENDIF.
  APPEND LS_CS TO PT_CS.

* Customer khusus
  LOOP AT PT_ROWS INTO LS_A WHERE KUNNR IS NOT INITIAL.
    APPEND LS_A TO LT_C.
  ENDLOOP.
  SORT LT_C BY KUNNR SEQ_NO MIC.
  LV_PREV = '?'.
  LOOP AT LT_C INTO LS_A.
    IF LS_A-KUNNR <> LV_PREV.
      LV_PREV = LS_A-KUNNR.
      CLEAR LS_CS.
      LS_CS-KUNNR = LS_A-KUNNR.
      LS_CS-NAME1 = LS_A-NAME1.
      APPEND LS_CS TO PT_CS.
      LV_IDX = LINES( PT_CS ).
    ENDIF.
    READ TABLE PT_CS ASSIGNING <CS> INDEX LV_IDX.
    IF <CS>-NAME1 IS INITIAL AND LS_A-NAME1 IS NOT INITIAL.
      <CS>-NAME1 = LS_A-NAME1.
    ENDIF.
    IF LS_A-STAT <> SPACE.
      <CS>-F_CHG = 'X'.
      IF LS_A-STAT = 'N'.
        <CS>-F_NEW = 'X'.
      ELSEIF LS_A-STAT = 'U'.
        <CS>-F_UPD = 'X'.
      ENDIF.
    ENDIF.
    IF LS_A-ERR = 'X'.
      <CS>-F_ERR = 'X'.
    ENDIF.
    IF LS_A-DELETION <> 'X'.
      ADD 1 TO <CS>-N_PRT.
      READ TABLE LT_G INTO LS_G WITH KEY MIC = LS_A-MIC.
      IF SY-SUBRC = 0.
        PERFORM NV_CMP_GEN USING LS_A LS_G CHANGING LV_FLD.
        IF LV_FLD IS NOT INITIAL.
          ADD 1 TO <CS>-N_DIFF.
        ENDIF.
      ELSE.
        ADD 1 TO <CS>-N_EXTRA.
      ENDIF.
    ENDIF.
  ENDLOOP.

  LOOP AT PT_CS ASSIGNING <CS> WHERE KUNNR IS NOT INITIAL.
    IF <CS>-N_PRT = 0.
      <CS>-INFO     = 'Kembali ke umum'.
      <CS>-ROWCOLOR = 'C600'.
    ELSE.
      LV_MAT = <CS>-N_PRT - <CS>-N_EXTRA.
      <CS>-N_MISS = LV_NG - LV_MAT.
      IF <CS>-N_MISS < 0.
        <CS>-N_MISS = 0.
      ENDIF.
      IF <CS>-N_DIFF > 0.
        PERFORM NV_ADD_COL USING 'N_DIFF' 7 CHANGING <CS>-CELLCOL.
      ENDIF.
      IF <CS>-N_MISS > 0.
        PERFORM NV_ADD_COL USING 'N_MISS' 7 CHANGING <CS>-CELLCOL.
      ENDIF.
      IF <CS>-F_ERR = 'X'.
        <CS>-INFO     = 'Error'.
        <CS>-ROWCOLOR = 'C610'.
      ELSEIF <CS>-F_CHG = 'X'.
        IF <CS>-F_NEW = 'X' AND <CS>-F_UPD = SPACE.
          <CS>-INFO     = 'Baru (blm smp)'.
          <CS>-ROWCOLOR = 'C500'.
        ELSEIF <CS>-F_NEW = SPACE AND <CS>-F_UPD = 'X'.
          <CS>-INFO     = 'Ubah (blm smp)'.
          <CS>-ROWCOLOR = 'C300'.
        ELSE.
          <CS>-INFO     = 'Baru & Ubah'.
          <CS>-ROWCOLOR = 'C300'.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDLOOP.
  SORT PT_CS BY KUNNR.
ENDFORM.                    "NV_CALC_CSUM

*&---------------------------------------------------------------------*
*&      Form  NV_MARK_CSUM : warna baris customer yang sedang dipilih
*&---------------------------------------------------------------------*
FORM NV_MARK_CSUM.
  FIELD-SYMBOLS <CS> TYPE TY_NV_CSUM.
  LOOP AT GT_NV_CSUM ASSIGNING <CS> WHERE KUNNR = GV_NV_CTX.
    <CS>-ROWCOLOR = 'C510'.
  ENDLOOP.
ENDFORM.                    "NV_MARK_CSUM

*&---------------------------------------------------------------------*
*&      Form  NV_REFRESH_CSUM : hitung ulang panel bawah (tanpa sentuh panel atas)
*&---------------------------------------------------------------------*
FORM NV_REFRESH_CSUM.
  DATA: LT_ROWS TYPE TY_NV_T_ALL,
        LS_STBL TYPE LVC_S_STBL.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  IF GO_NV_GRID_K IS NOT BOUND.
    RETURN.
  ENDIF.
  LOOP AT GT_NV_ALL ASSIGNING <A> WHERE MATNR = GV_NV_MAT.
    APPEND <A> TO LT_ROWS.
  ENDLOOP.
  PERFORM NV_CALC_CSUM USING LT_ROWS CHANGING GT_NV_CSUM.
  PERFORM NV_MARK_CSUM.
  LS_STBL-ROW = 'X'.
  LS_STBL-COL = 'X'.
  GO_NV_GRID_K->REFRESH_TABLE_DISPLAY( IS_STABLE = LS_STBL ).
  PERFORM NV_SET_TITLES.
ENDFORM.                    "NV_REFRESH_CSUM

*&---------------------------------------------------------------------*
*&      Form  NV_FCAT_CSUM : kolom panel ringkasan customer
*&---------------------------------------------------------------------*
FORM NV_FCAT_CSUM CHANGING PT_FCAT TYPE LVC_T_FCAT.
  DATA LS_FC TYPE LVC_S_FCAT.
  REFRESH PT_FCAT.
  DEFINE _NV_FK.
    CLEAR LS_FC.
    LS_FC-FIELDNAME = &1.
    LS_FC-COLTEXT   = &2.
    LS_FC-SCRTEXT_M = &2.
    LS_FC-OUTPUTLEN = &3.
    LS_FC-NO_ZERO   = &4.
    LS_FC-HOTSPOT   = &5.
    APPEND LS_FC TO PT_FCAT.
  END-OF-DEFINITION.
  _NV_FK 'KUNNR'   'Customer'         10 ' ' 'X'.
  _NV_FK 'NAME1'   'Nama'             30 ' ' 'X'.
  _NV_FK 'N_PRT'   'Dicetak'           8 ' ' ' '.
  _NV_FK 'N_DIFF'  'Beda nilai'       10 'X' ' '.
  _NV_FK 'N_EXTRA' 'Tambahan'          9 'X' ' '.
  _NV_FK 'N_MISS'  'Umum tdk dicetak' 17 'X' ' '.
  _NV_FK 'INFO'    'Status'           16 ' ' ' '.
ENDFORM.                    "NV_FCAT_CSUM

*&---------------------------------------------------------------------*
*&      Form  NV_GEN_INFO : info bila MIC umum berubah padahal ada customer khusus
*&---------------------------------------------------------------------*
FORM NV_GEN_INFO.
  DATA: LS_CS   TYPE TY_NV_CSUM,
        LV_N    TYPE I,
        LV_NS   TYPE C LENGTH 10,
        LV_LIST TYPE C LENGTH 100,
        LV_MSG  TYPE C LENGTH 200.

  IF GV_NV_GCHG <> 'X'.
    RETURN.
  ENDIF.
  CLEAR GV_NV_GCHG.
  IF GV_NV_CTX IS NOT INITIAL.
    RETURN.
  ENDIF.
  LOOP AT GT_NV_CSUM INTO LS_CS WHERE KUNNR IS NOT INITIAL AND N_PRT > 0.
    ADD 1 TO LV_N.
    IF LV_N <= 2.
      PERFORM NV_ADD_WORD USING LS_CS-NAME1 CHANGING LV_LIST.
    ENDIF.
  ENDLOOP.
  IF LV_N = 0.
    RETURN.
  ENDIF.
  IF LV_N > 2.
    CONCATENATE LV_LIST ',...' INTO LV_LIST.
  ENDIF.
  CONCATENATE LV_LIST '.' INTO LV_LIST.
  WRITE LV_N TO LV_NS LEFT-JUSTIFIED.
  CONCATENATE 'Perubahan MIC umum tdk berlaku utk' LV_NS 'customer khusus:'
              LV_LIST 'Pakai Samakan dgn umum bila perlu.'
    INTO LV_MSG SEPARATED BY SPACE.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "NV_GEN_INFO

*&---------------------------------------------------------------------*
*&      Form  NV_CST_DEL : tandai hapus / undelete semua MIC customer terpilih
*&---------------------------------------------------------------------*
FORM NV_CST_DEL USING PV_DEL TYPE C.
  DATA: LV_ANS TYPE C LENGTH 1,
        LV_Q   TYPE C LENGTH 200.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  IF GV_NV_CTX IS INITIAL.
    MESSAGE 'Pilih customer dulu (klik nama customer di panel bawah)'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  IF PV_DEL = 'X'.
    CONCATENATE 'Tandai hapus semua MIC customer' GV_NV_CTX
                '? COA customer ini kembali memakai MIC umum (berlaku setelah Simpan)'
      INTO LV_Q SEPARATED BY SPACE.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Hapus customer'
        TEXT_QUESTION         = LV_Q
        TEXT_BUTTON_1         = 'Hapus'
        TEXT_BUTTON_2         = 'Batal'
        DEFAULT_BUTTON        = '2'
        DISPLAY_CANCEL_BUTTON = SPACE
      IMPORTING
        ANSWER                = LV_ANS
      EXCEPTIONS
        OTHERS                = 1.
    IF LV_ANS <> '1'.
      RETURN.
    ENDIF.
    DELETE GT_NV_ALL WHERE MATNR = GV_NV_MAT AND KUNNR = GV_NV_CTX
                       AND STAT = 'N'.
    LOOP AT GT_NV_ALL ASSIGNING <A>
      WHERE MATNR = GV_NV_MAT AND KUNNR = GV_NV_CTX AND DELETION <> 'X'.
      <A>-DELETION = 'X'.
      <A>-STAT     = 'U'.
    ENDLOOP.
  ELSE.
    LOOP AT GT_NV_ALL ASSIGNING <A>
      WHERE MATNR = GV_NV_MAT AND KUNNR = GV_NV_CTX AND DELETION = 'X'.
      CLEAR <A>-DELETION.
      <A>-STAT = 'U'.
    ENDLOOP.
  ENDIF.
  GV_NV_DIRTY = 'X'.
ENDFORM.                    "NV_CST_DEL

*&---------------------------------------------------------------------*
*&      Form  NV_SAME_GEN : samakan baris customer terpilih dgn MIC umum
*&---------------------------------------------------------------------*
FORM NV_SAME_GEN.
  DATA: LT_ID   TYPE TY_NV_T_ID,
        LT_DO   TYPE TY_NV_T_ID,
        LV_ID   TYPE I,
        LS_G    TYPE TY_NV_ALL,
        LV_FLD  TYPE C LENGTH 60,
        LV_OK   TYPE I,
        LV_SKIP TYPE I,
        LV_ANS  TYPE C LENGTH 1,
        LV_Q    TYPE C LENGTH 200,
        LV_N1   TYPE C LENGTH 10,
        LV_N2   TYPE C LENGTH 10,
        LV_MSG  TYPE C LENGTH 200.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  IF GV_NV_CTX IS INITIAL.
    MESSAGE 'Pilih customer dulu (klik nama customer di panel bawah)'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  PERFORM NV_GET_SEL USING GO_NV_GRID_I GT_NV_MIC CHANGING LT_ID.
  IF LT_ID IS INITIAL.
    RETURN.
  ENDIF.
  LOOP AT LT_ID INTO LV_ID.
    READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = LV_ID.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    READ TABLE GT_NV_ALL INTO LS_G
      WITH KEY MATNR = GV_NV_MAT MIC = <A>-MIC KUNNR = SPACE.
    IF SY-SUBRC <> 0 OR LS_G-DELETION = 'X'.
      ADD 1 TO LV_SKIP.
      CONTINUE.
    ENDIF.
    PERFORM NV_CMP_GEN USING <A> LS_G CHANGING LV_FLD.
    IF LV_FLD IS INITIAL.
      ADD 1 TO LV_SKIP.
      CONTINUE.
    ENDIF.
    APPEND LV_ID TO LT_DO.
    ADD 1 TO LV_OK.
  ENDLOOP.
  IF LV_OK = 0.
    MESSAGE 'Baris terpilih sudah sama dgn umum atau tidak ada di MIC umum'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.
  WRITE LV_OK TO LV_N1 LEFT-JUSTIFIED.
  CONCATENATE 'Timpa nilai' LV_N1
              'baris customer dengan nilai MIC umum (Lower, Upper, UoM, Method, Mapping)?'
    INTO LV_Q SEPARATED BY SPACE.
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      TITLEBAR              = 'Samakan dengan umum'
      TEXT_QUESTION         = LV_Q
      TEXT_BUTTON_1         = 'Ya'
      TEXT_BUTTON_2         = 'Batal'
      DEFAULT_BUTTON        = '2'
      DISPLAY_CANCEL_BUTTON = SPACE
    IMPORTING
      ANSWER                = LV_ANS
    EXCEPTIONS
      OTHERS                = 1.
  IF LV_ANS <> '1'.
    RETURN.
  ENDIF.
  LOOP AT LT_DO INTO LV_ID.
    READ TABLE GT_NV_ALL ASSIGNING <A> WITH KEY ROWID = LV_ID.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    READ TABLE GT_NV_ALL INTO LS_G
      WITH KEY MATNR = GV_NV_MAT MIC = <A>-MIC KUNNR = SPACE.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    <A>-MIC_DESC    = LS_G-MIC_DESC.
    <A>-LOWER_LIMIT = LS_G-LOWER_LIMIT.
    <A>-UPPER_LIMIT = LS_G-UPPER_LIMIT.
    <A>-UOM         = LS_G-UOM.
    <A>-METHOD      = LS_G-METHOD.
    <A>-MAPPING     = LS_G-MAPPING.
    IF <A>-STAT = SPACE.
      <A>-STAT = 'U'.
    ENDIF.
    CLEAR: <A>-ERR, <A>-REMARK.
  ENDLOOP.
  GV_NV_DIRTY = 'X'.
  WRITE LV_SKIP TO LV_N2 LEFT-JUSTIFIED.
  CONCATENATE LV_N1 'baris disamakan dgn umum,' LV_N2
              'dilewati. Cek lalu klik Simpan.'
    INTO LV_MSG SEPARATED BY SPACE.
  MESSAGE LV_MSG TYPE 'S'.
ENDFORM.                    "NV_SAME_GEN

*&---------------------------------------------------------------------*
*&      Form  NV_MIC_TO_CUST : tawarkan MIC umum baru ke customer khusus
*&---------------------------------------------------------------------*
FORM NV_MIC_TO_CUST USING    PT_NEWID TYPE TY_NV_T_ID
                    CHANGING PV_NR    TYPE I
                             PV_NK    TYPE I.
  DATA: LT_PICK  TYPE STANDARD TABLE OF TY_NV_PICK_CST,
        LS_PICK  TYPE TY_NV_PICK_CST,
        LS_CS    TYPE TY_NV_CSUM,
        LT_FC    TYPE LVC_T_FCAT,
        LV_OK    TYPE C LENGTH 1,
        LV_ID    TYPE I,
        LS_G     TYPE TY_NV_ALL,
        LS_A     TYPE TY_NV_ALL,
        LV_MAX   TYPE ZMAP_COA-SEQ_NO,
        LV_CUST  TYPE I,
        LV_TITLE TYPE LVC_TITLE.
  FIELD-SYMBOLS <A> TYPE TY_NV_ALL.

  CLEAR: PV_NR, PV_NK.
  LOOP AT GT_NV_CSUM INTO LS_CS WHERE KUNNR IS NOT INITIAL AND N_PRT > 0.
    CLEAR LS_PICK.
    LS_PICK-SEL   = 'X'.
    LS_PICK-KUNNR = LS_CS-KUNNR.
    LS_PICK-NAME1 = LS_CS-NAME1.
    APPEND LS_PICK TO LT_PICK.
  ENDLOOP.
  IF LT_PICK IS INITIAL.
    RETURN.
  ENDIF.
  PERFORM NV_FC USING 'SEL'   'Pilih'     5 CHANGING LT_FC.
  PERFORM NV_FC USING 'KUNNR' 'Customer' 11 CHANGING LT_FC.
  PERFORM NV_FC USING 'NAME1' 'Nama'     40 CHANGING LT_FC.
  LV_TITLE = 'MIC baru tdk tercetak utk customer khusus ini, hapus centang yg tdk perlu'.
  PERFORM NV_POPUP_GRID_PICK USING LV_TITLE LT_FC
                             CHANGING LT_PICK LV_OK.
  IF LV_OK IS INITIAL.
    RETURN.
  ENDIF.

  LOOP AT LT_PICK INTO LS_PICK WHERE SEL = 'X'.
    LV_MAX = 0.
    LOOP AT GT_NV_ALL ASSIGNING <A>
      WHERE MATNR = GV_NV_MAT AND KUNNR = LS_PICK-KUNNR.
      IF <A>-SEQ_NO > LV_MAX.
        LV_MAX = <A>-SEQ_NO.
      ENDIF.
    ENDLOOP.
    CLEAR LV_CUST.
    LOOP AT PT_NEWID INTO LV_ID.
      READ TABLE GT_NV_ALL INTO LS_G WITH KEY ROWID = LV_ID.
      IF SY-SUBRC <> 0.
        CONTINUE.
      ENDIF.
      READ TABLE GT_NV_ALL TRANSPORTING NO FIELDS
        WITH KEY MATNR = GV_NV_MAT MIC = LS_G-MIC KUNNR = LS_PICK-KUNNR.
      IF SY-SUBRC = 0.
        CONTINUE.
      ENDIF.
      CLEAR LS_A.
      MOVE-CORRESPONDING LS_G TO LS_A.
      LS_A-KUNNR = LS_PICK-KUNNR.
      LS_A-NAME1 = LS_PICK-NAME1.
      LS_A-PANEL = 'K'.
      LS_A-STAT  = 'N'.
      CLEAR: LS_A-DELETION, LS_A-ERR, LS_A-REMARK,
             LS_A-CPUDT, LS_A-CPUTM, LS_A-USNAM, LS_A-TERM1,
             LS_A-AEDAT, LS_A-PSOTM, LS_A-AENAM, LS_A-TERM2.
      ADD 1 TO GV_NV_ROWID.
      LS_A-ROWID = GV_NV_ROWID.
      LV_MAX = LV_MAX + 1.
      LS_A-SEQ_NO = LV_MAX.
      APPEND LS_A TO GT_NV_ALL.
      ADD 1 TO PV_NR.
      ADD 1 TO LV_CUST.
    ENDLOOP.
    IF LV_CUST > 0.
      ADD 1 TO PV_NK.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "NV_MIC_TO_CUST

*&---------------------------------------------------------------------*
*&      Form  NV_ADD_COL : warnai satu sel (7 = oranye, 4 = biru-hijau)
*&---------------------------------------------------------------------*
FORM NV_ADD_COL USING    PV_FNAME TYPE ANY
                         PV_COL   TYPE I
                CHANGING CT_COL   TYPE LVC_T_SCOL.
  DATA LS_COL TYPE LVC_S_SCOL.
  LS_COL-FNAME     = PV_FNAME.
  LS_COL-COLOR-COL = PV_COL.
  LS_COL-COLOR-INT = 1.
  LS_COL-COLOR-INV = 0.
  APPEND LS_COL TO CT_COL.
ENDFORM.                    "NV_ADD_COL

*&---------------------------------------------------------------------*
*&      Form  NV_CELLCOL_ROW : sel beda dari umum = oranye, tambahan = biru-hijau
*&---------------------------------------------------------------------*
FORM NV_CELLCOL_ROW USING    PS_A   TYPE TY_NV_ALL
                             PT_G   TYPE TY_NV_T_ALL
                    CHANGING CT_COL TYPE LVC_T_SCOL.
  DATA LS_G TYPE TY_NV_ALL.
  REFRESH CT_COL.
  READ TABLE PT_G INTO LS_G WITH KEY MIC = PS_A-MIC.
  IF SY-SUBRC <> 0.
    PERFORM NV_ADD_COL USING 'MIC'  4 CHANGING CT_COL.
    PERFORM NV_ADD_COL USING 'NOTE' 4 CHANGING CT_COL.
    RETURN.
  ENDIF.
  IF PS_A-LOWER_LIMIT <> LS_G-LOWER_LIMIT.
    PERFORM NV_ADD_COL USING 'LOWER_LIMIT' 7 CHANGING CT_COL.
  ENDIF.
  IF PS_A-UPPER_LIMIT <> LS_G-UPPER_LIMIT.
    PERFORM NV_ADD_COL USING 'UPPER_LIMIT' 7 CHANGING CT_COL.
  ENDIF.
  IF PS_A-UOM <> LS_G-UOM.
    PERFORM NV_ADD_COL USING 'UOM' 7 CHANGING CT_COL.
  ENDIF.
  IF PS_A-METHOD <> LS_G-METHOD.
    PERFORM NV_ADD_COL USING 'METHOD' 7 CHANGING CT_COL.
  ENDIF.
  IF PS_A-MAPPING <> LS_G-MAPPING.
    PERFORM NV_ADD_COL USING 'MAPPING' 7 CHANGING CT_COL.
  ENDIF.
ENDFORM.                    "NV_CELLCOL_ROW

*&---------------------------------------------------------------------*
*&      Form  NV_LEGEND : popup arti warna
*&---------------------------------------------------------------------*
FORM NV_LEGEND.
  TYPES: BEGIN OF LTY_LEG,
           WARNA    TYPE C LENGTH 12,
           ARTI     TYPE C LENGTH 80,
           ROWCOLOR TYPE C LENGTH 4,
         END OF LTY_LEG.
  DATA: LT_LEG  TYPE STANDARD TABLE OF LTY_LEG,
        LS_LEG  TYPE LTY_LEG,
        LT_FC   TYPE LVC_T_FCAT,
        LS_LAYO TYPE LVC_S_LAYO,
        LS_EXIT TYPE SLIS_EXIT_BY_USER.

  DEFINE _NV_LG.
    CLEAR LS_LEG.
    LS_LEG-WARNA    = &1.
    LS_LEG-ARTI     = &2.
    LS_LEG-ROWCOLOR = &3.
    APPEND LS_LEG TO LT_LEG.
  END-OF-DEFINITION.
  _NV_LG 'Hijau muda' 'Baris baru, belum disimpan (tambah / INSERT)'
         'C500'.
  _NV_LG 'Kuning'
         'Baris diubah, belum disimpan (update / campuran baru & ubah)'
         'C300'.
  _NV_LG 'Merah'      'Ditandai hapus / customer kembali memakai MIC umum'        'C600'.
  _NV_LG 'Merah tua'  'Error validasi, lihat kolom Remark'                        'C610'.
  _NV_LG 'Hijau'      'Material atau customer yang sedang dipilih'                'C510'.
  _NV_LG 'Oranye'     'Sel nilai beda dari MIC umum / angka Beda nilai, Umum tdk dicetak > 0' 'C710'.
  _NV_LG 'Biru-hijau' 'MIC tambahan: tidak ada di mapping umum'                   'C410'.

  PERFORM NV_FC USING 'WARNA' 'Warna'      12 CHANGING LT_FC.
  PERFORM NV_FC USING 'ARTI'  'Arti'       80 CHANGING LT_FC.
  LS_LAYO-INFO_FNAME = 'ROWCOLOR'.
  LS_LAYO-NO_ROWMARK = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY_LVC'
    EXPORTING
      I_CALLBACK_PROGRAM     = SY-REPID
      I_GRID_TITLE           = 'Legenda warna'
      IS_LAYOUT_LVC          = LS_LAYO
      IT_FIELDCAT_LVC        = LT_FC
      I_SCREEN_START_COLUMN  = 10
      I_SCREEN_START_LINE    = 4
      I_SCREEN_END_COLUMN    = 115
      I_SCREEN_END_LINE      = 15
    IMPORTING
      ES_EXIT_CAUSED_BY_USER = LS_EXIT
    TABLES
      T_OUTTAB               = LT_LEG
    EXCEPTIONS
      OTHERS                 = 1.
ENDFORM.                    "NV_LEGEND

*&---------------------------------------------------------------------*
*&      Form  NV_UPLOAD_MENU : tombol Upload = upload file / download template
*&---------------------------------------------------------------------*
FORM NV_UPLOAD_MENU.
  DATA LV_ANS TYPE C LENGTH 1.
  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      TITLEBAR              = 'Upload'
      TEXT_QUESTION         = 'Pilih: upload file mapping atau download template Excel-nya.'
      TEXT_BUTTON_1         = 'Upload file'
      ICON_BUTTON_1         = 'ICON_IMPORT'
      TEXT_BUTTON_2         = 'Download tmpl'
      ICON_BUTTON_2         = 'ICON_EXPORT'
      DEFAULT_BUTTON        = '1'
      DISPLAY_CANCEL_BUTTON = 'X'
    IMPORTING
      ANSWER                = LV_ANS
    EXCEPTIONS
      OTHERS                = 1.
  CHECK SY-SUBRC = 0.
  CASE LV_ANS.
    WHEN '1'. PERFORM NV_UPLOAD.
    WHEN '2'. PERFORM DOWNLOAD_TEMPLATE.
  ENDCASE.
ENDFORM.                    "NV_UPLOAD_MENU

*&---------------------------------------------------------------------*
*&      Form  NV_F4_ADD_HDR : daftar judul & lebar kolom popup F4
*&---------------------------------------------------------------------*
FORM NV_F4_ADD_HDR USING PV_POS   TYPE I
                         PV_TITLE TYPE C
                         PV_LEN   TYPE I.
  DATA LS_HDR TYPE TY_NV_F4HDR.
  CLEAR LS_HDR.
  LS_HDR-POS   = PV_POS.
  LS_HDR-TITLE = PV_TITLE.
  LS_HDR-LEN   = PV_LEN.
  APPEND LS_HDR TO GT_NV_F4HDR.
ENDFORM.                    "NV_F4_ADD_HDR

*&---------------------------------------------------------------------*
*&      Form  NV_F4_CB : set judul, lebar & lowercase kolom popup F4
*&---------------------------------------------------------------------*
FORM NV_F4_CB TABLES   PT_REC  TYPE STANDARD TABLE
              CHANGING CS_SHLP TYPE SHLP_DESCR
                       CS_CTRL TYPE DDSHF4CTRL.
  DATA LS_HDR TYPE TY_NV_F4HDR.
  FIELD-SYMBOLS <DF> TYPE DFIES.
  LOOP AT CS_SHLP-FIELDDESCR ASSIGNING <DF>.
    READ TABLE GT_NV_F4HDR INTO LS_HDR
      WITH KEY POS = <DF>-POSITION.
    IF SY-SUBRC = 0.
      <DF>-SCRTEXT_S = LS_HDR-TITLE.
      <DF>-SCRTEXT_M = LS_HDR-TITLE.
      <DF>-SCRTEXT_L = LS_HDR-TITLE.
      <DF>-REPTEXT   = LS_HDR-TITLE.
      <DF>-FIELDTEXT = LS_HDR-TITLE.
      <DF>-OUTPUTLEN = LS_HDR-LEN.
    ENDIF.
    <DF>-LOWERCASE = 'X'.
  ENDLOOP.
ENDFORM.                    "NV_F4_CB

*&---------------------------------------------------------------------*
*&      Form  NV_F4_FMT_TOL : format toleransi FLTP sesuai STELLEN
*&---------------------------------------------------------------------*
FORM NV_F4_FMT_TOL USING    PV_VAL TYPE F
                            PV_DEC TYPE I
                            PV_ACT TYPE C
                   CHANGING CV_OUT TYPE C.
  DATA LV_DEC TYPE I.
  CLEAR CV_OUT.
  IF PV_ACT <> 'X'.
    RETURN.
  ENDIF.
  LV_DEC = PV_DEC.
  IF LV_DEC < 0.
    LV_DEC = 0.
  ELSEIF LV_DEC > 6.
    LV_DEC = 6.
  ENDIF.
  WRITE PV_VAL TO CV_OUT EXPONENT 0 DECIMALS LV_DEC.
  CONDENSE CV_OUT.
ENDFORM.                    "NV_F4_FMT_TOL

*&---------------------------------------------------------------------*
*&      Form  NV_F4_GET_PLMK : ambil Inspection Plan aktif material+MIC
*&---------------------------------------------------------------------*
FORM NV_F4_GET_PLMK USING    PV_MAT TYPE ZMAP_COA-MATNR
                             PV_MIC TYPE ZMAP_COA-MIC
                    CHANGING PT_PL  TYPE TY_NV_T_F4PL.
  REFRESH PT_PL.
  CHECK PV_MAT IS NOT INITIAL AND PV_MIC IS NOT INITIAL.

  SELECT M~WERKS M~PLNNR M~PLNAL K~PLNKN K~MERKNR K~ZAEHL
         K~GUELTIGAB K~LOEKZ K~MKVERSION K~STEUERKZ K~STELLEN
         K~TOLERANZUN K~TOLERANZOB K~MASSEINHSW K~KURZTEXT
    FROM MAPL AS M
    INNER JOIN PLAS AS A
      ON A~PLNTY = M~PLNTY
     AND A~PLNNR = M~PLNNR
     AND A~PLNAL = M~PLNAL
    INNER JOIN PLMK AS K
      ON K~PLNTY = A~PLNTY
     AND K~PLNNR = A~PLNNR
     AND K~PLNKN = A~PLNKN
    INTO CORRESPONDING FIELDS OF TABLE PT_PL
    WHERE M~MATNR     = PV_MAT
      AND M~PLNTY     = 'Q'
      AND M~LOEKZ     = SPACE
      AND A~LOEKZ     = SPACE
      AND K~VERWMERKM = PV_MIC
      AND K~GUELTIGAB <= SY-DATUM.
  SORT PT_PL BY WERKS PLNNR PLNAL PLNKN MERKNR
                GUELTIGAB DESCENDING ZAEHL DESCENDING.
  DELETE ADJACENT DUPLICATES FROM PT_PL
    COMPARING WERKS PLNNR PLNAL PLNKN MERKNR.
  DELETE PT_PL WHERE LOEKZ <> SPACE.
ENDFORM.                    "NV_F4_GET_PLMK

*&---------------------------------------------------------------------*
*&      Form  NV_F4_GET_QPMK : ambil master QPMK aktif terbaru per plant
*&---------------------------------------------------------------------*
FORM NV_F4_GET_QPMK USING    PV_MAT TYPE ZMAP_COA-MATNR
                             PV_MIC TYPE ZMAP_COA-MIC
                    CHANGING PT_QM  TYPE TY_NV_T_F4QM.
  TYPES: BEGIN OF LTY_W,
           WERKS TYPE MARC-WERKS,
         END OF LTY_W.
  DATA: LT_W   TYPE SORTED TABLE OF LTY_W WITH UNIQUE KEY WERKS,
        LT_ALL TYPE TY_NV_T_F4QM,
        LT_REL TYPE TY_NV_T_F4QM,
        LS_QM  TYPE TY_NV_F4QM.
  FIELD-SYMBOLS <Q> TYPE TY_NV_F4QM.

  REFRESH PT_QM.
  CHECK PV_MIC IS NOT INITIAL.

  IF PV_MAT IS NOT INITIAL.
    SELECT WERKS FROM MARC INTO TABLE LT_W WHERE MATNR = PV_MAT.
  ENDIF.

  SELECT ZAEHLER MKMNR VERSION GUELTIGAB LOEKZ STEUERKZ STELLEN
         MASSEINHSW TOLERANZUN TOLERANZOB
    FROM QPMK
    INTO CORRESPONDING FIELDS OF TABLE LT_ALL
    WHERE MKMNR     = PV_MIC
      AND GUELTIGAB <= SY-DATUM.
  IF LT_ALL IS INITIAL.
    RETURN.
  ENDIF.

  LOOP AT LT_ALL INTO LS_QM WHERE LOEKZ = '2'.
    APPEND LS_QM TO LT_REL.
  ENDLOOP.
  IF LT_REL IS NOT INITIAL.
    LT_ALL = LT_REL.
  ELSE.
    DELETE LT_ALL WHERE LOEKZ = '4'.
  ENDIF.
  IF LT_ALL IS INITIAL.
    RETURN.
  ENDIF.

  SORT LT_ALL BY ZAEHLER GUELTIGAB DESCENDING VERSION DESCENDING.
  DELETE ADJACENT DUPLICATES FROM LT_ALL COMPARING ZAEHLER.

  LOOP AT LT_ALL ASSIGNING <Q>.
    READ TABLE LT_W TRANSPORTING NO FIELDS
      WITH TABLE KEY WERKS = <Q>-ZAEHLER.
    IF SY-SUBRC = 0.
      <Q>-PRIO = '0'.
    ELSE.
      <Q>-PRIO = '1'.
    ENDIF.
  ENDLOOP.
  SORT LT_ALL BY PRIO ZAEHLER.
  PT_QM = LT_ALL.
ENDFORM.                    "NV_F4_GET_QPMK

*&---------------------------------------------------------------------*
*&      Form  NV_GRID_F4 : handler F4 per kolom dan baris MIC di grid
*&---------------------------------------------------------------------*
FORM NV_GRID_F4 USING PV_FIELD  TYPE LVC_FNAME
                        PV_FVAL   TYPE LVC_VALUE
                        PV_ROW    TYPE I
                        PV_DISP   TYPE C
                        PO_EVDATA TYPE REF TO CL_ALV_EVENT_DATA.
  DATA: LS_V    TYPE TY_NV_V,
        LV_VAL  TYPE TEXT50,
        LV_OK   TYPE C LENGTH 1,
        LS_MODI TYPE LVC_S_MODI.
  FIELD-SYMBOLS <LT_MODI> TYPE LVC_T_MODI.

  PO_EVDATA->M_EVENT_HANDLED = 'X'.
  IF PV_ROW <= 0.
    RETURN.
  ENDIF.
  READ TABLE GT_NV_MIC INTO LS_V INDEX PV_ROW.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.
  IF LS_V-MIC IS INITIAL.
    MESSAGE 'Isi kode MIC dulu sebelum memakai Value Help'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  CASE PV_FIELD.
    WHEN 'LOWER_LIMIT' OR 'UPPER_LIMIT'.
      PERFORM NV_F4_LIMIT USING GV_NV_MAT LS_V-MIC PV_FIELD PV_DISP
                          CHANGING LV_VAL LV_OK.
    WHEN 'UOM'.
      PERFORM NV_F4_UOM USING GV_NV_MAT LS_V-MIC PV_DISP
                        CHANGING LV_VAL LV_OK.
    WHEN 'MIC_DESC'.
      PERFORM NV_F4_DESC USING GV_NV_MAT LS_V-MIC PV_DISP
                         CHANGING LV_VAL LV_OK.
    WHEN 'METHOD'.
      PERFORM NV_F4_METHOD USING GV_NV_MAT LS_V-MIC PV_DISP
                           CHANGING LV_VAL LV_OK.
    WHEN OTHERS.
      RETURN.
  ENDCASE.

  IF PV_DISP IS INITIAL AND LV_OK = 'X'.
    IF PV_FIELD = 'UOM'.
      PERFORM NORMALIZE_UOM CHANGING LV_VAL.
    ENDIF.
    IF PO_EVDATA->M_DATA IS NOT BOUND.
      CREATE DATA PO_EVDATA->M_DATA TYPE LVC_T_MODI.
    ENDIF.
    ASSIGN PO_EVDATA->M_DATA->* TO <LT_MODI>.
    IF <LT_MODI> IS ASSIGNED.
      CLEAR LS_MODI.
      LS_MODI-ROW_ID    = PV_ROW.
      LS_MODI-FIELDNAME = PV_FIELD.
      LS_MODI-VALUE     = LV_VAL.
      APPEND LS_MODI TO <LT_MODI>.
    ENDIF.
  ENDIF.
ENDFORM.                    "NV_GRID_F4

*&---------------------------------------------------------------------*
*&      Form  NV_F4_LIMIT : F4 Lower / Upper (Plan -> QPMK -> ZMAP)
*&---------------------------------------------------------------------*
FORM NV_F4_LIMIT USING    PV_MAT   TYPE ZMAP_COA-MATNR
                          PV_MIC   TYPE ZMAP_COA-MIC
                          PV_FIELD TYPE LVC_FNAME
                          PV_DISP  TYPE C
                 CHANGING CV_VAL   TYPE C
                          CV_OK    TYPE C.
  TYPES: BEGIN OF LTY_F4_LIM,
           SUMBER TYPE TEXT20,
           WERKS  TYPE WERKS_D,
           LOWER  TYPE TEXT20,
           UPPER  TYPE TEXT20,
           INFO   TYPE TEXT40,
         END OF LTY_F4_LIM,
         BEGIN OF LTY_ZC,
           MATNR       TYPE ZMAP_COA-MATNR,
           LOWER_LIMIT TYPE ZMAP_COA-LOWER_LIMIT,
           UPPER_LIMIT TYPE ZMAP_COA-UPPER_LIMIT,
         END OF LTY_ZC.
  DATA: LT_LIM  TYPE STANDARD TABLE OF LTY_F4_LIM,
        LS_LIM  TYPE LTY_F4_LIM,
        LT_PL   TYPE TY_NV_T_F4PL,
        LS_PL   TYPE TY_NV_F4PL,
        LT_QM   TYPE TY_NV_T_F4QM,
        LS_QM   TYPE TY_NV_F4QM,
        LT_ZC   TYPE STANDARD TABLE OF LTY_ZC,
        LS_ZC   TYPE LTY_ZC,
        LS_A    TYPE TY_NV_ALL,
        LS_STEU TYPE QMKST,
        LV_DEC  TYPE I,
        LV_VER  TYPE C LENGTH 8,
        LV_DAT  TYPE C LENGTH 10,
        LV_MOUT TYPE C LENGTH 18,
        LV_RET  TYPE DFIES-FIELDNAME,
        LV_TTL  TYPE C LENGTH 60,
        LT_RET  TYPE STANDARD TABLE OF DDSHRETVAL,
        LS_RET  TYPE DDSHRETVAL.

  CLEAR: CV_VAL, CV_OK.

* 1. Mapping umum (saat edit customer)
  IF GV_NV_CTX IS NOT INITIAL.
    READ TABLE GT_NV_ALL INTO LS_A
      WITH KEY MATNR = PV_MAT MIC = PV_MIC KUNNR = SPACE.
    IF SY-SUBRC = 0 AND LS_A-DELETION <> 'X'.
      CLEAR LS_LIM.
      LS_LIM-SUMBER = 'Mapping umum'.
      LS_LIM-LOWER  = LS_A-LOWER_LIMIT.
      LS_LIM-UPPER  = LS_A-UPPER_LIMIT.
      LS_LIM-INFO   = 'Nilai mapping umum'.
      CONDENSE: LS_LIM-LOWER, LS_LIM-UPPER.
      IF ( PV_FIELD = 'LOWER_LIMIT' AND LS_LIM-LOWER IS NOT INITIAL )
         OR ( PV_FIELD = 'UPPER_LIMIT'
              AND LS_LIM-UPPER IS NOT INITIAL ).
        APPEND LS_LIM TO LT_LIM.
      ENDIF.
    ENDIF.
  ENDIF.

* 2. Inspection Plan material (PLMK)
  PERFORM NV_F4_GET_PLMK USING PV_MAT PV_MIC CHANGING LT_PL.
  LOOP AT LT_PL INTO LS_PL.
    LS_STEU = LS_PL-STEUERKZ.
    LV_DEC  = LS_PL-STELLEN.
    CLEAR LS_LIM.
    LS_LIM-SUMBER = 'Inspection Plan'.
    LS_LIM-WERKS  = LS_PL-WERKS.
    PERFORM NV_F4_FMT_TOL USING LS_PL-TOLERANZUN LV_DEC
                                LS_STEU-TOLERUNTEN
                          CHANGING LS_LIM-LOWER.
    PERFORM NV_F4_FMT_TOL USING LS_PL-TOLERANZOB LV_DEC
                                LS_STEU-TOLEROBEN
                          CHANGING LS_LIM-UPPER.
    IF ( PV_FIELD = 'LOWER_LIMIT' AND LS_LIM-LOWER IS INITIAL )
       OR ( PV_FIELD = 'UPPER_LIMIT' AND LS_LIM-UPPER IS INITIAL ).
      CONTINUE.
    ENDIF.
    READ TABLE LT_LIM TRANSPORTING NO FIELDS
      WITH KEY SUMBER = LS_LIM-SUMBER
               LOWER  = LS_LIM-LOWER
               UPPER  = LS_LIM-UPPER.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    LV_VER = LS_PL-MKVERSION.
    SHIFT LV_VER LEFT DELETING LEADING '0'.
    CONCATENATE LS_PL-PLNNR '/' LS_PL-PLNAL INTO LS_LIM-INFO.
    CONCATENATE 'Plan' LS_LIM-INFO INTO LS_LIM-INFO SEPARATED BY SPACE.
    IF LV_VER IS NOT INITIAL.
      CONCATENATE LS_LIM-INFO 'v' INTO LS_LIM-INFO SEPARATED BY SPACE.
      CONCATENATE LS_LIM-INFO LV_VER INTO LS_LIM-INFO.
    ENDIF.
    APPEND LS_LIM TO LT_LIM.
  ENDLOOP.

* 3. Master QPMK terbaru
  PERFORM NV_F4_GET_QPMK USING PV_MAT PV_MIC CHANGING LT_QM.
  LOOP AT LT_QM INTO LS_QM.
    LS_STEU = LS_QM-STEUERKZ.
    LV_DEC  = LS_QM-STELLEN.
    CLEAR LS_LIM.
    LS_LIM-SUMBER = 'Master QPMK'.
    LS_LIM-WERKS  = LS_QM-ZAEHLER.
    PERFORM NV_F4_FMT_TOL USING LS_QM-TOLERANZUN LV_DEC
                                LS_STEU-TOLERUNTEN
                          CHANGING LS_LIM-LOWER.
    PERFORM NV_F4_FMT_TOL USING LS_QM-TOLERANZOB LV_DEC
                                LS_STEU-TOLEROBEN
                          CHANGING LS_LIM-UPPER.
    IF ( PV_FIELD = 'LOWER_LIMIT' AND LS_LIM-LOWER IS INITIAL )
       OR ( PV_FIELD = 'UPPER_LIMIT' AND LS_LIM-UPPER IS INITIAL ).
      CONTINUE.
    ENDIF.
    READ TABLE LT_LIM TRANSPORTING NO FIELDS
      WITH KEY SUMBER = LS_LIM-SUMBER
               LOWER  = LS_LIM-LOWER
               UPPER  = LS_LIM-UPPER.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    LV_VER = LS_QM-VERSION.
    SHIFT LV_VER LEFT DELETING LEADING '0'.
    CONCATENATE LS_QM-GUELTIGAB+6(2) '.' LS_QM-GUELTIGAB+4(2) '.'
                LS_QM-GUELTIGAB(4) INTO LV_DAT.
    CONCATENATE 'Valid' LV_DAT INTO LS_LIM-INFO SEPARATED BY SPACE.
    IF LV_VER IS NOT INITIAL.
      CONCATENATE LS_LIM-INFO 'v' INTO LS_LIM-INFO SEPARATED BY SPACE.
      CONCATENATE LS_LIM-INFO LV_VER INTO LS_LIM-INFO.
    ENDIF.
    APPEND LS_LIM TO LT_LIM.
  ENDLOOP.

* 4. Nilai existing di ZMAP_COA untuk MIC yang sama
  SELECT MATNR LOWER_LIMIT UPPER_LIMIT
    FROM ZMAP_COA
    INTO TABLE LT_ZC
    WHERE MIC      = PV_MIC
      AND DELETION <> 'X'.
  SORT LT_ZC BY LOWER_LIMIT UPPER_LIMIT MATNR.
  LOOP AT LT_ZC INTO LS_ZC.
    CLEAR LS_LIM.
    LS_LIM-SUMBER = 'ZMAP_COA'.
    LS_LIM-LOWER  = LS_ZC-LOWER_LIMIT.
    LS_LIM-UPPER  = LS_ZC-UPPER_LIMIT.
    CONDENSE: LS_LIM-LOWER, LS_LIM-UPPER.
    IF ( PV_FIELD = 'LOWER_LIMIT' AND LS_LIM-LOWER IS INITIAL )
       OR ( PV_FIELD = 'UPPER_LIMIT' AND LS_LIM-UPPER IS INITIAL ).
      CONTINUE.
    ENDIF.
    READ TABLE LT_LIM TRANSPORTING NO FIELDS
      WITH KEY LOWER = LS_LIM-LOWER UPPER = LS_LIM-UPPER.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    PERFORM NV_MAT_OUT USING LS_ZC-MATNR CHANGING LV_MOUT.
    CONDENSE LV_MOUT.
    CONCATENATE 'Dipakai di' LV_MOUT
      INTO LS_LIM-INFO SEPARATED BY SPACE.
    APPEND LS_LIM TO LT_LIM.
  ENDLOOP.

  IF LT_LIM IS INITIAL.
    MESSAGE 'Tidak ada data limit default untuk MIC ini'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  REFRESH GT_NV_F4HDR.
  PERFORM NV_F4_ADD_HDR USING 1 'Sumber'     16.
  PERFORM NV_F4_ADD_HDR USING 2 'Plant'       6.
  PERFORM NV_F4_ADD_HDR USING 3 'Lower'      12.
  PERFORM NV_F4_ADD_HDR USING 4 'Upper'      12.
  PERFORM NV_F4_ADD_HDR USING 5 'Keterangan' 34.

  IF PV_FIELD = 'UPPER_LIMIT'.
    LV_RET = 'UPPER'.
    CONCATENATE 'Pilih Upper Limit -' PV_MIC
      INTO LV_TTL SEPARATED BY SPACE.
  ELSE.
    LV_RET = 'LOWER'.
    CONCATENATE 'Pilih Lower Limit -' PV_MIC
      INTO LV_TTL SEPARATED BY SPACE.
  ENDIF.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD         = LV_RET
      WINDOW_TITLE     = LV_TTL
      VALUE_ORG        = 'S'
      DISPLAY          = PV_DISP
      CALLBACK_PROGRAM = SY-REPID
      CALLBACK_FORM    = 'NV_F4_CB'
    TABLES
      VALUE_TAB        = LT_LIM
      RETURN_TAB       = LT_RET
    EXCEPTIONS
      OTHERS           = 1.
  IF SY-SUBRC = 0.
    READ TABLE LT_RET INTO LS_RET INDEX 1.
    IF SY-SUBRC = 0.
      CV_VAL = LS_RET-FIELDVAL.
      CV_OK  = 'X'.
    ENDIF.
  ENDIF.
ENDFORM.                    "NV_F4_LIMIT

*&---------------------------------------------------------------------*
*&      Form  NV_F4_UOM : F4 UoM (Umum -> ZMAP MIC -> Plan/QPMK -> COA)
*&---------------------------------------------------------------------*
FORM NV_F4_UOM USING    PV_MAT  TYPE ZMAP_COA-MATNR
                        PV_MIC  TYPE ZMAP_COA-MIC
                        PV_DISP TYPE C
               CHANGING CV_VAL  TYPE C
                        CV_OK   TYPE C.
  TYPES: BEGIN OF LTY_F4_UOM,
           SUMBER TYPE TEXT20,
           UOM    TYPE TEXT20,
           INFO   TYPE TEXT40,
         END OF LTY_F4_UOM,
         BEGIN OF LTY_ZU,
           MATNR TYPE ZMAP_COA-MATNR,
           UOM   TYPE ZMAP_COA-UOM,
         END OF LTY_ZU,
         BEGIN OF LTY_UK,
           MSEHI TYPE T006A-MSEHI,
         END OF LTY_UK,
         BEGIN OF LTY_T6,
           MSEHI TYPE T006A-MSEHI,
           MSEHT TYPE T006A-MSEHT,
           MSEHL TYPE T006A-MSEHL,
         END OF LTY_T6.
  DATA: LT_UOM  TYPE STANDARD TABLE OF LTY_F4_UOM,
        LS_UOM  TYPE LTY_F4_UOM,
        LT_ZU   TYPE STANDARD TABLE OF LTY_ZU,
        LS_ZU   TYPE LTY_ZU,
        LT_ALLU TYPE STANDARD TABLE OF ZMAP_COA-UOM,
        LT_PL   TYPE TY_NV_T_F4PL,
        LS_PL   TYPE TY_NV_F4PL,
        LT_QM   TYPE TY_NV_T_F4QM,
        LS_QM   TYPE TY_NV_F4QM,
        LT_UK   TYPE STANDARD TABLE OF LTY_UK,
        LS_UK   TYPE LTY_UK,
        LT_T6   TYPE SORTED TABLE OF LTY_T6 WITH UNIQUE KEY MSEHI,
        LS_T6   TYPE LTY_T6,
        LS_A    TYPE TY_NV_ALL,
        LV_U    TYPE TEXT20,
        LV_U2   TYPE TEXT20,
        LV_MOUT TYPE C LENGTH 18,
        LV_TTL  TYPE C LENGTH 60,
        LT_RET  TYPE STANDARD TABLE OF DDSHRETVAL,
        LS_RET  TYPE DDSHRETVAL.

  CLEAR: CV_VAL, CV_OK.

* 1. Mapping umum (saat edit customer)
  IF GV_NV_CTX IS NOT INITIAL.
    READ TABLE GT_NV_ALL INTO LS_A
      WITH KEY MATNR = PV_MAT MIC = PV_MIC KUNNR = SPACE.
    IF SY-SUBRC = 0 AND LS_A-DELETION <> 'X'.
      LV_U = LS_A-UOM.
      PERFORM NORMALIZE_UOM CHANGING LV_U.
      CONDENSE LV_U.
      IF LV_U IS NOT INITIAL.
        CLEAR LS_UOM.
        LS_UOM-SUMBER = 'Mapping umum'.
        LS_UOM-UOM    = LV_U.
        LS_UOM-INFO   = 'Nilai mapping umum'.
        APPEND LS_UOM TO LT_UOM.
      ENDIF.
    ENDIF.
  ENDIF.

* 2. ZMAP_COA existing untuk MIC sama (format cetak COA)
  SELECT MATNR UOM
    FROM ZMAP_COA
    INTO TABLE LT_ZU
    WHERE MIC      = PV_MIC
      AND DELETION <> 'X'.
  SORT LT_ZU BY UOM MATNR.
  LOOP AT LT_ZU INTO LS_ZU.
    LV_U = LS_ZU-UOM.
    PERFORM NORMALIZE_UOM CHANGING LV_U.
    CONDENSE LV_U.
    IF LV_U IS INITIAL.
      CONTINUE.
    ENDIF.
    READ TABLE LT_UOM TRANSPORTING NO FIELDS WITH KEY UOM = LV_U.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    PERFORM NV_MAT_OUT USING LS_ZU-MATNR CHANGING LV_MOUT.
    CONDENSE LV_MOUT.
    CLEAR LS_UOM.
    LS_UOM-SUMBER = 'ZMAP_COA MIC'.
    LS_UOM-UOM    = LV_U.
    CONCATENATE 'Dipakai di' LV_MOUT
      INTO LS_UOM-INFO SEPARATED BY SPACE.
    APPEND LS_UOM TO LT_UOM.
  ENDLOOP.

* 3. SAP Plan (PLMK) / Master QPMK + teks T006A
  PERFORM NV_F4_GET_PLMK USING PV_MAT PV_MIC CHANGING LT_PL.
  LOOP AT LT_PL INTO LS_PL WHERE MASSEINHSW IS NOT INITIAL.
    LS_UK-MSEHI = LS_PL-MASSEINHSW.
    APPEND LS_UK TO LT_UK.
  ENDLOOP.
  PERFORM NV_F4_GET_QPMK USING PV_MAT PV_MIC CHANGING LT_QM.
  LOOP AT LT_QM INTO LS_QM WHERE MASSEINHSW IS NOT INITIAL.
    LS_UK-MSEHI = LS_QM-MASSEINHSW.
    APPEND LS_UK TO LT_UK.
  ENDLOOP.
  SORT LT_UK BY MSEHI.
  DELETE ADJACENT DUPLICATES FROM LT_UK COMPARING MSEHI.
  IF LT_UK IS NOT INITIAL.
    SELECT MSEHI MSEHT MSEHL
      FROM T006A
      INTO TABLE LT_T6
      FOR ALL ENTRIES IN LT_UK
      WHERE SPRAS = 'E'
        AND MSEHI = LT_UK-MSEHI.
  ENDIF.
  LOOP AT LT_UK INTO LS_UK.
    CLEAR LS_T6.
    READ TABLE LT_T6 INTO LS_T6 WITH TABLE KEY MSEHI = LS_UK-MSEHI.
    IF SY-SUBRC = 0 AND LS_T6-MSEHT IS NOT INITIAL.
      LV_U = LS_T6-MSEHT.
      PERFORM NORMALIZE_UOM CHANGING LV_U.
      CONDENSE LV_U.
      READ TABLE LT_UOM TRANSPORTING NO FIELDS WITH KEY UOM = LV_U.
      IF SY-SUBRC <> 0.
        CLEAR LS_UOM.
        LS_UOM-SUMBER = 'SAP Plan/QPMK'.
        LS_UOM-UOM    = LV_U.
        CONCATENATE 'Kode' LS_UK-MSEHI ':' LS_T6-MSEHL
          INTO LS_UOM-INFO SEPARATED BY SPACE.
        APPEND LS_UOM TO LT_UOM.
      ENDIF.
    ENDIF.
    LV_U2 = LS_UK-MSEHI.
    PERFORM NORMALIZE_UOM CHANGING LV_U2.
    CONDENSE LV_U2.
    READ TABLE LT_UOM TRANSPORTING NO FIELDS WITH KEY UOM = LV_U2.
    IF SY-SUBRC <> 0 AND LV_U2 IS NOT INITIAL.
      CLEAR LS_UOM.
      LS_UOM-SUMBER = 'Kode SAP UoM'.
      LS_UOM-UOM    = LV_U2.
      IF LS_T6-MSEHL IS NOT INITIAL.
        CONCATENATE 'T006A:' LS_T6-MSEHL
          INTO LS_UOM-INFO SEPARATED BY SPACE.
      ELSE.
        LS_UOM-INFO = 'Unit dari PLMK/QPMK'.
      ENDIF.
      APPEND LS_UOM TO LT_UOM.
    ENDIF.
  ENDLOOP.

* 4. Daftar UoM COA lainnya
  SELECT UOM FROM ZMAP_COA INTO TABLE LT_ALLU WHERE DELETION <> 'X'.
  SORT LT_ALLU.
  DELETE ADJACENT DUPLICATES FROM LT_ALLU.
  LOOP AT LT_ALLU INTO LV_U.
    PERFORM NORMALIZE_UOM CHANGING LV_U.
    CONDENSE LV_U.
    IF LV_U IS INITIAL.
      CONTINUE.
    ENDIF.
    READ TABLE LT_UOM TRANSPORTING NO FIELDS WITH KEY UOM = LV_U.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    CLEAR LS_UOM.
    LS_UOM-SUMBER = 'Daftar UoM COA'.
    LS_UOM-UOM    = LV_U.
    LS_UOM-INFO   = 'UoM lain di ZMAP_COA'.
    APPEND LS_UOM TO LT_UOM.
  ENDLOOP.

  IF LT_UOM IS INITIAL.
    MESSAGE 'Tidak ada rekomendasi UoM untuk MIC ini'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  REFRESH GT_NV_F4HDR.
  PERFORM NV_F4_ADD_HDR USING 1 'Sumber'     16.
  PERFORM NV_F4_ADD_HDR USING 2 'UoM'        18.
  PERFORM NV_F4_ADD_HDR USING 3 'Keterangan' 34.
  CONCATENATE 'Pilih UoM -' PV_MIC INTO LV_TTL SEPARATED BY SPACE.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD         = 'UOM'
      WINDOW_TITLE     = LV_TTL
      VALUE_ORG        = 'S'
      DISPLAY          = PV_DISP
      CALLBACK_PROGRAM = SY-REPID
      CALLBACK_FORM    = 'NV_F4_CB'
    TABLES
      VALUE_TAB        = LT_UOM
      RETURN_TAB       = LT_RET
    EXCEPTIONS
      OTHERS           = 1.
  IF SY-SUBRC = 0.
    READ TABLE LT_RET INTO LS_RET INDEX 1.
    IF SY-SUBRC = 0.
      CV_VAL = LS_RET-FIELDVAL.
      CV_OK  = 'X'.
    ENDIF.
  ENDIF.
ENDFORM.                    "NV_F4_UOM

*&---------------------------------------------------------------------*
*&      Form  NV_F4_DESC : F4 Deskripsi MIC (Plan -> QPMT -> ZMAP)
*&---------------------------------------------------------------------*
FORM NV_F4_DESC USING    PV_MAT  TYPE ZMAP_COA-MATNR
                         PV_MIC  TYPE ZMAP_COA-MIC
                         PV_DISP TYPE C
                CHANGING CV_VAL  TYPE C
                         CV_OK   TYPE C.
  TYPES: BEGIN OF LTY_F4_TXT,
           SUMBER TYPE TEXT20,
           VAL    TYPE TEXT50,
           INFO   TYPE TEXT40,
         END OF LTY_F4_TXT,
         BEGIN OF LTY_QT,
           ZAEHLER  TYPE QPMT-ZAEHLER,
           MKMNR    TYPE QPMT-MKMNR,
           VERSION  TYPE QPMT-VERSION,
           SPRACHE  TYPE QPMT-SPRACHE,
           KURZTEXT TYPE QPMT-KURZTEXT,
         END OF LTY_QT,
         BEGIN OF LTY_ZD,
           MATNR    TYPE ZMAP_COA-MATNR,
           MIC_DESC TYPE ZMAP_COA-MIC_DESC,
         END OF LTY_ZD.
  DATA: LT_TXT  TYPE STANDARD TABLE OF LTY_F4_TXT,
        LS_TXT  TYPE LTY_F4_TXT,
        LT_PL   TYPE TY_NV_T_F4PL,
        LS_PL   TYPE TY_NV_F4PL,
        LT_QM   TYPE TY_NV_T_F4QM,
        LS_QM   TYPE TY_NV_F4QM,
        LT_QT   TYPE STANDARD TABLE OF LTY_QT,
        LS_QT   TYPE LTY_QT,
        LT_ZD   TYPE STANDARD TABLE OF LTY_ZD,
        LS_ZD   TYPE LTY_ZD,
        LS_A    TYPE TY_NV_ALL,
        LV_MOUT TYPE C LENGTH 18,
        LV_TTL  TYPE C LENGTH 60,
        LT_RET  TYPE STANDARD TABLE OF DDSHRETVAL,
        LS_RET  TYPE DDSHRETVAL.

  CLEAR: CV_VAL, CV_OK.

* 1. Mapping umum (saat edit customer)
  IF GV_NV_CTX IS NOT INITIAL.
    READ TABLE GT_NV_ALL INTO LS_A
      WITH KEY MATNR = PV_MAT MIC = PV_MIC KUNNR = SPACE.
    IF SY-SUBRC = 0 AND LS_A-DELETION <> 'X'
       AND LS_A-MIC_DESC IS NOT INITIAL.
      CLEAR LS_TXT.
      LS_TXT-SUMBER = 'Mapping umum'.
      LS_TXT-VAL    = LS_A-MIC_DESC.
      LS_TXT-INFO   = 'Deskripsi mapping umum'.
      APPEND LS_TXT TO LT_TXT.
    ENDIF.
  ENDIF.

* 2. Inspection Plan (PLMK-KURZTEXT)
  PERFORM NV_F4_GET_PLMK USING PV_MAT PV_MIC CHANGING LT_PL.
  LOOP AT LT_PL INTO LS_PL WHERE KURZTEXT IS NOT INITIAL.
    READ TABLE LT_TXT TRANSPORTING NO FIELDS
      WITH KEY VAL = LS_PL-KURZTEXT.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    CLEAR LS_TXT.
    LS_TXT-SUMBER = 'Inspection Plan'.
    LS_TXT-VAL    = LS_PL-KURZTEXT.
    CONCATENATE 'Plan' LS_PL-PLNNR 'Plant' LS_PL-WERKS
      INTO LS_TXT-INFO SEPARATED BY SPACE.
    APPEND LS_TXT TO LT_TXT.
  ENDLOOP.

* 3. Master QPMT (dari QPMK aktif terbaru)
  PERFORM NV_F4_GET_QPMK USING PV_MAT PV_MIC CHANGING LT_QM.
  IF LT_QM IS NOT INITIAL.
    SELECT ZAEHLER MKMNR VERSION SPRACHE KURZTEXT
      FROM QPMT
      INTO TABLE LT_QT
      FOR ALL ENTRIES IN LT_QM
      WHERE ZAEHLER = LT_QM-ZAEHLER
        AND MKMNR   = LT_QM-MKMNR
        AND VERSION = LT_QM-VERSION.
  ENDIF.
  LOOP AT LT_QM INTO LS_QM.
    CLEAR LS_QT.
    READ TABLE LT_QT INTO LS_QT
      WITH KEY ZAEHLER = LS_QM-ZAEHLER
               MKMNR   = LS_QM-MKMNR
               VERSION = LS_QM-VERSION
               SPRACHE = SY-LANGU.
    IF SY-SUBRC <> 0.
      READ TABLE LT_QT INTO LS_QT
        WITH KEY ZAEHLER = LS_QM-ZAEHLER
                 MKMNR   = LS_QM-MKMNR
                 VERSION = LS_QM-VERSION
                 SPRACHE = 'E'.
    ENDIF.
    IF SY-SUBRC <> 0.
      READ TABLE LT_QT INTO LS_QT
        WITH KEY ZAEHLER = LS_QM-ZAEHLER
                 MKMNR   = LS_QM-MKMNR
                 VERSION = LS_QM-VERSION.
    ENDIF.
    IF SY-SUBRC <> 0 OR LS_QT-KURZTEXT IS INITIAL.
      CONTINUE.
    ENDIF.
    READ TABLE LT_TXT TRANSPORTING NO FIELDS
      WITH KEY VAL = LS_QT-KURZTEXT.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    CLEAR LS_TXT.
    LS_TXT-SUMBER = 'Master QPMT'.
    LS_TXT-VAL    = LS_QT-KURZTEXT.
    CONCATENATE 'Plant' LS_QM-ZAEHLER 'v' LS_QM-VERSION
      INTO LS_TXT-INFO SEPARATED BY SPACE.
    APPEND LS_TXT TO LT_TXT.
  ENDLOOP.

* 4. ZMAP_COA existing untuk MIC sama
  SELECT MATNR MIC_DESC
    FROM ZMAP_COA
    INTO TABLE LT_ZD
    WHERE MIC      = PV_MIC
      AND DELETION <> 'X'.
  SORT LT_ZD BY MIC_DESC MATNR.
  LOOP AT LT_ZD INTO LS_ZD WHERE MIC_DESC IS NOT INITIAL.
    READ TABLE LT_TXT TRANSPORTING NO FIELDS
      WITH KEY VAL = LS_ZD-MIC_DESC.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    PERFORM NV_MAT_OUT USING LS_ZD-MATNR CHANGING LV_MOUT.
    CONDENSE LV_MOUT.
    CLEAR LS_TXT.
    LS_TXT-SUMBER = 'ZMAP_COA MIC'.
    LS_TXT-VAL    = LS_ZD-MIC_DESC.
    CONCATENATE 'Dipakai di' LV_MOUT
      INTO LS_TXT-INFO SEPARATED BY SPACE.
    APPEND LS_TXT TO LT_TXT.
  ENDLOOP.

  IF LT_TXT IS INITIAL.
    MESSAGE 'Tidak ada data deskripsi untuk MIC ini'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  REFRESH GT_NV_F4HDR.
  PERFORM NV_F4_ADD_HDR USING 1 'Sumber'        16.
  PERFORM NV_F4_ADD_HDR USING 2 'Deskripsi MIC' 40.
  PERFORM NV_F4_ADD_HDR USING 3 'Keterangan'    30.
  CONCATENATE 'Pilih Deskripsi MIC -' PV_MIC
    INTO LV_TTL SEPARATED BY SPACE.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD         = 'VAL'
      WINDOW_TITLE     = LV_TTL
      VALUE_ORG        = 'S'
      DISPLAY          = PV_DISP
      CALLBACK_PROGRAM = SY-REPID
      CALLBACK_FORM    = 'NV_F4_CB'
    TABLES
      VALUE_TAB        = LT_TXT
      RETURN_TAB       = LT_RET
    EXCEPTIONS
      OTHERS           = 1.
  IF SY-SUBRC = 0.
    READ TABLE LT_RET INTO LS_RET INDEX 1.
    IF SY-SUBRC = 0.
      CV_VAL = LS_RET-FIELDVAL.
      CV_OK  = 'X'.
    ENDIF.
  ENDIF.
ENDFORM.                    "NV_F4_DESC

*&---------------------------------------------------------------------*
*&      Form  NV_F4_METHOD : F4 Method (Umum -> ZMAP MIC -> Lainnya)
*&---------------------------------------------------------------------*
FORM NV_F4_METHOD USING    PV_MAT  TYPE ZMAP_COA-MATNR
                           PV_MIC  TYPE ZMAP_COA-MIC
                           PV_DISP TYPE C
                  CHANGING CV_VAL  TYPE C
                           CV_OK   TYPE C.
  TYPES: BEGIN OF LTY_F4_MTH,
           SUMBER TYPE TEXT20,
           VAL    TYPE TEXT50,
           INFO   TYPE TEXT40,
         END OF LTY_F4_MTH,
         BEGIN OF LTY_ZM,
           MATNR  TYPE ZMAP_COA-MATNR,
           METHOD TYPE ZMAP_COA-METHOD,
         END OF LTY_ZM.
  DATA: LT_MTH  TYPE STANDARD TABLE OF LTY_F4_MTH,
        LS_MTH  TYPE LTY_F4_MTH,
        LT_ZM   TYPE STANDARD TABLE OF LTY_ZM,
        LS_ZM   TYPE LTY_ZM,
        LT_ALLM TYPE STANDARD TABLE OF ZMAP_COA-METHOD,
        LV_MTH  TYPE ZMAP_COA-METHOD,
        LS_A    TYPE TY_NV_ALL,
        LV_MOUT TYPE C LENGTH 18,
        LV_TTL  TYPE C LENGTH 60,
        LT_RET  TYPE STANDARD TABLE OF DDSHRETVAL,
        LS_RET  TYPE DDSHRETVAL.

  CLEAR: CV_VAL, CV_OK.

* 1. Mapping umum (saat edit customer)
  IF GV_NV_CTX IS NOT INITIAL.
    READ TABLE GT_NV_ALL INTO LS_A
      WITH KEY MATNR = PV_MAT MIC = PV_MIC KUNNR = SPACE.
    IF SY-SUBRC = 0 AND LS_A-DELETION <> 'X'
       AND LS_A-METHOD IS NOT INITIAL.
      CLEAR LS_MTH.
      LS_MTH-SUMBER = 'Mapping umum'.
      LS_MTH-VAL    = LS_A-METHOD.
      LS_MTH-INFO   = 'Method mapping umum'.
      APPEND LS_MTH TO LT_MTH.
    ENDIF.
  ENDIF.

* 2. ZMAP_COA untuk MIC sama
  SELECT MATNR METHOD
    FROM ZMAP_COA
    INTO TABLE LT_ZM
    WHERE MIC      = PV_MIC
      AND DELETION <> 'X'.
  SORT LT_ZM BY METHOD MATNR.
  LOOP AT LT_ZM INTO LS_ZM WHERE METHOD IS NOT INITIAL.
    READ TABLE LT_MTH TRANSPORTING NO FIELDS
      WITH KEY VAL = LS_ZM-METHOD.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    PERFORM NV_MAT_OUT USING LS_ZM-MATNR CHANGING LV_MOUT.
    CONDENSE LV_MOUT.
    CLEAR LS_MTH.
    LS_MTH-SUMBER = 'ZMAP_COA MIC'.
    LS_MTH-VAL    = LS_ZM-METHOD.
    CONCATENATE 'Dipakai di' LV_MOUT
      INTO LS_MTH-INFO SEPARATED BY SPACE.
    APPEND LS_MTH TO LT_MTH.
  ENDLOOP.

* 3. Semua Method unik lainnya di ZMAP_COA
  SELECT METHOD FROM ZMAP_COA INTO TABLE LT_ALLM WHERE DELETION <> 'X'.
  SORT LT_ALLM.
  DELETE ADJACENT DUPLICATES FROM LT_ALLM.
  LOOP AT LT_ALLM INTO LV_MTH WHERE TABLE_LINE IS NOT INITIAL.
    READ TABLE LT_MTH TRANSPORTING NO FIELDS WITH KEY VAL = LV_MTH.
    IF SY-SUBRC = 0.
      CONTINUE.
    ENDIF.
    CLEAR LS_MTH.
    LS_MTH-SUMBER = 'Daftar Method'.
    LS_MTH-VAL    = LV_MTH.
    LS_MTH-INFO   = 'Method lain di ZMAP_COA'.
    APPEND LS_MTH TO LT_MTH.
  ENDLOOP.

  IF LT_MTH IS INITIAL.
    MESSAGE 'Tidak ada data Method di ZMAP_COA'
      TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  REFRESH GT_NV_F4HDR.
  PERFORM NV_F4_ADD_HDR USING 1 'Sumber'     16.
  PERFORM NV_F4_ADD_HDR USING 2 'Method'     43.
  PERFORM NV_F4_ADD_HDR USING 3 'Keterangan' 30.
  CONCATENATE 'Pilih Method -' PV_MIC INTO LV_TTL SEPARATED BY SPACE.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD         = 'VAL'
      WINDOW_TITLE     = LV_TTL
      VALUE_ORG        = 'S'
      DISPLAY          = PV_DISP
      CALLBACK_PROGRAM = SY-REPID
      CALLBACK_FORM    = 'NV_F4_CB'
    TABLES
      VALUE_TAB        = LT_MTH
      RETURN_TAB       = LT_RET
    EXCEPTIONS
      OTHERS           = 1.
  IF SY-SUBRC = 0.
    READ TABLE LT_RET INTO LS_RET INDEX 1.
    IF SY-SUBRC = 0.
      CV_VAL = LS_RET-FIELDVAL.
      CV_OK  = 'X'.
    ENDIF.
  ENDIF.
ENDFORM.                    "NV_F4_METHOD
