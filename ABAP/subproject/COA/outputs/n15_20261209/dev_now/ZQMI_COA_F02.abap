*&---------------------------------------------------------------------*
*&  Include           ZQMI_COA_F02
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE STATUS_0100 OUTPUT.
  SET PF-STATUS 'PF0100'.
  SET TITLEBAR 'T0100'.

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
         HTYPE  LIKE  DD01V-DATATYPE,
         LV_PRODUCT_MATNR TYPE MCH1-MATNR,
         LV_PRODUCT_CHARG TYPE MCH1-CHARG,
         LV_PRODUCT_WERKS TYPE MCHA-WERKS,
         LV_CUOBJ_BM TYPE MCH1-CUOBJ_BM,
         LV_KLART TYPE AUSP-KLART,
         LV_ATINN_ALIAS TYPE CABN-ATINN,
         LV_ATWRT TYPE AUSP-ATWRT,
         LV_PRODUCT_COAMAT TYPE MARA-MATNR,
         LV_PRODUCT_PATH TYPE C LENGTH 7.
  CASE SY-UCOMM.
    WHEN 'BACK'.
      LEAVE TO SCREEN 0.
    WHEN 'XPORT'.
      PERFORM DOWNLOAD.
    WHEN 'SELALL'.
      PERFORM SELALL.
    WHEN 'DESALL'.
      PERFORM DESALL.
    WHEN 'GRPCHK'.
      PERFORM TOGGLE_DO_ITEM_CHECK.
    WHEN 'SELMAP'.
      PERFORM SELMAPPING.
    WHEN 'SAVE'.
      PERFORM SAVE_ADD_INFO.
    WHEN 'EXEC'.
      READ TABLE IT_DATA WITH KEY CHK = 'X'.
      IF SY-SUBRC = 0.
        LOOP AT IT_DATA WHERE CHK EQ 'X'.
          IF IT_DATA-CMICMIT <> IT_DATA-SAVED_CMICMIT.
            MESSAGE 'Harap Save perubahan nilai (Preview) terlebih dahulu!' TYPE 'E'.
          ENDIF.
        ENDLOOP.
      ENDIF.

      CLEAR:CSTAT, TBATCH, IT_DETAIL, T_DETAIL1, IT_DETAIL1, T_DETAIL,IT_WIDTH,WIDTH,CLENG,HTYPE,CMIT.
      REFRESH: TBATCH, IT_DETAIL, T_DETAIL1, IT_DETAIL1, T_DETAIL,IT_WIDTH.
      DATA: LV_EX_TOT TYPE I,
            LV_EX_IDX TYPE I.
      CLEAR: PRODUCT, LV_PRODUCT_MATNR, LV_PRODUCT_CHARG,
             LV_PRODUCT_WERKS, LV_CUOBJ_BM, LV_KLART,
             LV_ATINN_ALIAS, LV_ATWRT,
             LV_PRODUCT_COAMAT, LV_PRODUCT_PATH,
             LV_EX_TOT, LV_EX_IDX.
      LOOP AT IT_DATA WHERE CHK EQ 'X'.
        LV_EX_TOT = LV_EX_TOT + 1.
      ENDLOOP.

      LOOP AT IT_DATA WHERE CHK EQ 'X'.
        LV_EX_IDX = LV_EX_IDX + 1.
        PERFORM SET_INDICATOR USING LV_EX_IDX LV_EX_TOT 1 3 'Preparing COA Detail...'.
        CLEAR : MAX, IT_DETAIL.
        VBELN = IT_DATA-VBELN.
        LV_PRODUCT_MATNR = IT_DATA-MATNR.
        LV_PRODUCT_COAMAT = IT_DATA-COA_MAT.
        LV_PRODUCT_PATH = IT_DATA-COA_PATH.
        LV_PRODUCT_CHARG = IT_DATA-CHARG.
        LV_PRODUCT_WERKS = IT_DATA-WERKS.
        IT_DETAIL-MIC = IT_DATA-MIC.
        IT_DETAIL-NUM = IT_DATA-NUM.
        IT_DETAIL-NUMMIC = IT_DATA-NUMMIC.
        IT_DETAIL-MICDES = IT_DATA-MICDES.
        IT_DETAIL-RANGE_FLAG = IT_DATA-RANGE_FLAG.
        IT_DETAIL-UOM = IT_DATA-UOM.
        IT_DETAIL-METHOD = IT_DATA-METHOD.
        SELECT MAX( VERSION ) INTO MAX
          FROM QPMK
          WHERE MKMNR = IT_DATA-MIC
          AND WERKS = IT_DATA-WERKS.

        IT_DETAIL-MICMIN = IT_DATA-MICMIN.
        IT_DETAIL-MICMAX = IT_DATA-MICMAX.
        IT_DETAIL-RAW_MICMIN = IT_DATA-RAW_MICMIN.
        IT_DETAIL-RAW_MICMAX = IT_DATA-RAW_MICMAX.
        IT_DETAIL-CMICMIT = IT_DATA-CMICMIT.
        IT_DETAIL-CHK = IT_DATA-CHK.
        IT_DETAIL-LOT_ST = IT_DATA-LOT_ST.     " 09/12/2026 (no.15)
        IT_DETAIL-LOT_MAP = IT_DATA-LOT_MAP.
        IT_DETAIL-MANUAL = IT_DATA-MANUAL.
        CONDENSE: IT_DETAIL-MICMIN, IT_DETAIL-MICMAX, IT_DETAIL-CMICMIT.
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
        " 08/12/2026: Width dari semua roll DO (lihat GET_DO_WIDTH),
        " bukan hanya batch baris MIC.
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

      " Teks ZZCODE sudah tersedia di detail batch.
      READ TABLE TBATCH WITH KEY ATNAM = 'ZZCODE'.
      IF SY-SUBRC = 0.
        PRODUCT = TBATCH-ATWTB.
      ENDIF.

      " 08/12/2026: Width = semua ZZWIDTH roll di DO untuk material COA
      " yang dicetak (alias maupun as-is), urut angka, tanpa batas 40.
      PERFORM GET_DO_WIDTH USING VBELN.

      " Kumpulkan semua alias unik dari batch-batch yang dipilih (IT_LOT / IT_DATA)
      DATA: BEGIN OF LT_SEL_ALIASES OCCURS 0,
              ALIAS TYPE C LENGTH 40,
            END OF LT_SEL_ALIASES.
      DATA: LT_DIST_BATCHES LIKE TABLE OF IT_DATA WITH HEADER LINE,
            LV_AL_CUOBJ TYPE INOB-CUOBJ,
            LV_AL_KLART TYPE AUSP-KLART,
            LV_AL_ATWRT TYPE AUSP-ATWRT,
            LV_AL_PROD_STR TYPE STRING.

      CLEAR: LT_SEL_ALIASES, LT_DIST_BATCHES, LV_AL_PROD_STR.
      REFRESH: LT_SEL_ALIASES, LT_DIST_BATCHES.

      SELECT SINGLE ATINN INTO LV_ATINN_ALIAS FROM CABN
        WHERE ATNAM = 'ZZALIAS'.

      IF LV_ATINN_ALIAS IS NOT INITIAL.
        IF IT_LOT[] IS NOT INITIAL.
          LT_DIST_BATCHES[] = IT_LOT[].
        ELSE.
          LT_DIST_BATCHES[] = IT_DATA[].
        ENDIF.
        SORT LT_DIST_BATCHES BY MATNR CHARG.
        DELETE ADJACENT DUPLICATES FROM LT_DIST_BATCHES COMPARING MATNR CHARG.

        " Alias COA: alias header dari semua roll material COA yang sama
        DESCRIBE TABLE LT_DIST_BATCHES LINES LV_EX_TOT.
        LOOP AT LT_DIST_BATCHES WHERE COA_MAT = LV_PRODUCT_COAMAT.
          LV_EX_IDX = SY-TABIX.
          PERFORM SET_INDICATOR USING LV_EX_IDX LV_EX_TOT 2 3 'Reading Batch Alias...'.
          CLEAR: LV_AL_CUOBJ, LV_AL_ATWRT.
          SELECT SINGLE CUOBJ_BM INTO LV_AL_CUOBJ FROM MCH1
            WHERE MATNR = LT_DIST_BATCHES-MATNR
              AND CHARG = LT_DIST_BATCHES-CHARG.

          IF LV_AL_CUOBJ IS NOT INITIAL.
            SELECT SINGLE ATWRT INTO LV_AL_ATWRT FROM AUSP
              WHERE OBJEK = LV_AL_CUOBJ
                AND ATINN = LV_ATINN_ALIAS
                AND KLART = '023'
                AND MAFID = 'O'
                AND ATWRT <> SPACE.
            IF SY-SUBRC = 0 AND LV_AL_ATWRT IS NOT INITIAL.
              LT_SEL_ALIASES-ALIAS = LV_AL_ATWRT.
              COLLECT LT_SEL_ALIASES.
            ENDIF.
          ENDIF.
        ENDLOOP.

        " Gabungkan seluruh alias unik dengan koma (contoh: HSP-18, HSS-18)
        LOOP AT LT_SEL_ALIASES.
          IF LV_AL_PROD_STR IS INITIAL.
            LV_AL_PROD_STR = LT_SEL_ALIASES-ALIAS.
          ELSE.
            CONCATENATE LV_AL_PROD_STR LT_SEL_ALIASES-ALIAS INTO LV_AL_PROD_STR SEPARATED BY ', '.
          ENDIF.
        ENDLOOP.

        IF LV_AL_PROD_STR IS NOT INITIAL.
          PRODUCT = LV_AL_PROD_STR.
        ENDIF.
      ENDIF.
      " IT_WIDTH sudah unik dan urut angka (GET_DO_WIDTH).
      LOOP AT IT_WIDTH.
        CLENG = CLENG + IT_WIDTH-CLENG + 1.
        IF CLENG > 255.
          EXIT.
        ENDIF.
        IF WIDTH IS INITIAL.
          WIDTH = IT_WIDTH-WIDTH.
        ELSE.
          CONCATENATE WIDTH ';' INTO WIDTH.
          CONCATENATE WIDTH IT_WIDTH-WIDTH INTO WIDTH
            SEPARATED BY SPACE.
        ENDIF.
      ENDLOOP.
      CLEAR : NTGEW, QUANT.
      SELECT SINGLE KNA1~NAME1 NTGEW INTO (NAME1,QUANT)
        FROM KNA1
        JOIN LIKP ON LIKP~KUNAG = KNA1~KUNNR
        WHERE LIKP~VBELN = VBELN.
      CONDENSE NAME1.
      NTGEW = QUANT.
      IF IT_DATA[] IS INITIAL.
        MESSAGE 'Tidak ada data yang dipilih!' TYPE 'I'.
      ELSE.
        T_DETAIL[] = IT_DATA[].
        DELETE T_DETAIL WHERE CHK NE 'X'.
        T_DETAIL1[] = T_DETAIL[].
        SORT T_DETAIL BY VBELN ASCENDING.
        DELETE ADJACENT DUPLICATES FROM T_DETAIL COMPARING VBELN.
        " Alias COA: 1 kelompok alias = 1 material COA
        SORT T_DETAIL1 BY COA_MAT ASCENDING.
        DELETE ADJACENT DUPLICATES FROM T_DETAIL1 COMPARING COA_MAT.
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
          " 09/12/2026 (no.15): status tanpa hasil lot dari baris lain
          LOOP AT IT_DETAIL WHERE LOT_ST IS INITIAL OR MANUAL = 'X'.
            LOOP AT IT_DETAIL1 WHERE MIC = IT_DETAIL-MIC
                                 AND LOT_ST <> SPACE
                                 AND MANUAL = SPACE.
              IT_DETAIL-LOT_ST = IT_DETAIL1-LOT_ST.
              IT_DETAIL-LOT_MAP = IT_DETAIL1-LOT_MAP.
              CLEAR IT_DETAIL-MANUAL.
              MODIFY IT_DETAIL TRANSPORTING LOT_ST LOT_MAP MANUAL.
              EXIT.
            ENDLOOP.
          ENDLOOP.
          DELETE IT_DETAIL2 WHERE CMICMIT EQ ''.
          DELETE IT_DETAIL2 WHERE CMICMIT EQ '0.00'.
          DELETE IT_DETAIL2 WHERE CMICMIT IS INITIAL.
          SORT IT_DETAIL2 BY MIC TYPE ASCENDING.
          DELETE ADJACENT DUPLICATES FROM IT_DETAIL2 COMPARING MIC TYPE.
          DESCRIBE TABLE IT_DETAIL LINES LV_EX_TOT.
          LOOP AT IT_DETAIL.
            LV_EX_IDX = SY-TABIX.
            PERFORM SET_INDICATOR USING LV_EX_IDX LV_EX_TOT 3 3 'Formatting and Validating COA...'.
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
              IF CTR > 1.
                MICMITV = MICMIT / CTR.
                PERFORM MICFMT USING IT_DETAIL-MIC LV_PRODUCT_WERKS
                        CHANGING GV_DEC GV_UOM.
                WRITE MICMITV TO IT_DETAIL-CMICMIT EXPONENT 0 DECIMALS GV_DEC LEFT-JUSTIFIED.
                CONDENSE IT_DETAIL-CMICMIT.
                MODIFY IT_DETAIL.
              ENDIF.
            ENDLOOP.
            LOOP AT IT_DETAIL.
              PERFORM SET_COA_RANGE_FLAG
                USING IT_DETAIL-TYPE IT_DETAIL-MICMIN
                      IT_DETAIL-MICMAX IT_DETAIL-RAW_MICMIN
                      IT_DETAIL-RAW_MICMAX IT_DETAIL-CMICMIT
                CHANGING IT_DETAIL-RANGE_FLAG.
              MODIFY IT_DETAIL TRANSPORTING RANGE_FLAG.
            ENDLOOP.
            SHIFT VBELN LEFT DELETING LEADING '0'.
            SORT IT_DETAIL BY NUMMIC NUM ASCENDING MIC ASCENDING.
            " 03/12/2026 (QA manager): validasi sama dgn Print screen
            " 0200, data tidak valid tidak boleh masuk screen 0200.
            DATA: LV_EXEC_EMPTY TYPE C,
                  LV_EXEC_RANGE TYPE C.
            PERFORM CHECK_DETAIL_PRINT
              CHANGING LV_EXEC_EMPTY LV_EXEC_RANGE.
            IF GV_LOT_MSG IS NOT INITIAL.
              MESSAGE GV_LOT_MSG TYPE 'I' DISPLAY LIKE 'E'.
            ELSEIF LV_EXEC_EMPTY = 'X'.
              MESSAGE 'Ada hasil MIC yang belum di-record, COA tidak bisa dicetak. Silakan hubungi Tim QA.' TYPE 'I' DISPLAY LIKE 'E'.
            ELSEIF LV_EXEC_RANGE = 'X'.
              MESSAGE 'Ada value MIC di luar Lower/Upper Limit. Ubah value & Save sebelum Print, atau hubungi Tim QA.' TYPE 'I' DISPLAY LIKE 'E'.
            ELSE.
              CALL SCREEN 0200.
            ENDIF.
          ELSE.
            MESSAGE 'Nilai MIC tercampur kualitatif dan kuantitatif. Silakan hubungi Tim QA.' TYPE 'I'.
          ENDIF.
        ENDIF.
      ENDIF.
  ENDCASE.
  CLEAR SY-UCOMM.
ENDMODULE.                 " USER_COMMAND_0100  INPUT

FORM SET_COA_RANGE_FLAG
  USING P_TYPE TYPE C
        P_MIN LIKE IT_DATA-MICMIN
        P_MAX LIKE IT_DATA-MICMAX
        P_RAW_MIN TYPE F
        P_RAW_MAX TYPE F
        P_VALUE LIKE IT_DATA-CMICMIT
  CHANGING P_FLAG TYPE C.
  DATA: LV_CHK_STR TYPE C LENGTH 17,
        LV_CHK_VAL TYPE QAMR-MITTELWERT.

  CLEAR P_FLAG.
  IF P_TYPE = 'Y' OR
     ( P_MIN IS INITIAL AND P_MAX IS INITIAL ).
    RETURN.
  ENDIF.
  LV_CHK_STR = P_VALUE.
  REPLACE ALL OCCURRENCES OF ',' IN LV_CHK_STR WITH '.'.
  CONDENSE LV_CHK_STR NO-GAPS.
  TRY.
      LV_CHK_VAL = LV_CHK_STR.
    CATCH CX_ROOT.
      RETURN.
  ENDTRY.
  IF ( P_MIN IS NOT INITIAL AND
       LV_CHK_VAL < P_RAW_MIN ) OR
     ( P_MAX IS NOT INITIAL AND
       LV_CHK_VAL > P_RAW_MAX ).
    P_FLAG = 'X'.
  ENDIF.
ENDFORM.

FORM TOGGLE_DO_ITEM_CHECK.
  DATA: LV_ROW TYPE I,
        LV_INDEX TYPE I,
        LV_VBELN TYPE LIPS-VBELN,
        LV_COAMAT TYPE MARA-MATNR,
        LV_CHK TYPE C.

  GET CURSOR LINE LV_ROW.
  IF SY-SUBRC <> 0 OR LV_ROW < 1.
    RETURN.
  ENDIF.
  LV_INDEX = TCERTI-TOP_LINE + LV_ROW - 1.
  READ TABLE IT_DATA INDEX LV_INDEX.
  IF SY-SUBRC <> 0.
    RETURN.
  ENDIF.

  LV_VBELN = IT_DATA-VBELN.
  " 08/12/2026: centang massal per DO + material COA (1 material bisa
  " tersebar di beberapa item DO, baris MIC-nya satu kelompok COA)
  LV_COAMAT = IT_DATA-COA_MAT.
  LV_CHK = IT_DATA-CHK.
  LOOP AT IT_DATA WHERE VBELN = LV_VBELN
                    AND COA_MAT = LV_COAMAT.
    IT_DATA-CHK = LV_CHK.
    MODIFY IT_DATA TRANSPORTING CHK.
  ENDLOOP.
ENDFORM.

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
  CONDENSE IT_DATA-CMICMIT.
  PERFORM SET_COA_RANGE_FLAG
    USING IT_DATA-TYPE IT_DATA-MICMIN IT_DATA-MICMAX
          IT_DATA-RAW_MICMIN IT_DATA-RAW_MICMAX
          IT_DATA-CMICMIT
    CHANGING IT_DATA-RANGE_FLAG.
  MODIFY IT_DATA
    INDEX TCERTI-CURRENT_LINE
    TRANSPORTING CHK CMICMIT RANGE_FLAG.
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

*&---------------------------------------------------------------------*
*&      Module  TDETAIL_SET_ICON  OUTPUT
*&---------------------------------------------------------------------*
* 26/11/2026: kolom Out Limit tampil ikon merah bila value di luar
* Lower/Upper Limit (RANGE_FLAG = 'X').
MODULE TDETAIL_SET_ICON OUTPUT.
  " 09/12/2026 (no.15): ikon status lot/mapping + tooltip
  PERFORM BUILD_OUT_ICON USING IT_DETAIL-LOT_ST IT_DETAIL-MANUAL
                               IT_DETAIL-RANGE_FLAG IT_DETAIL-LOT_MAP
                               SPACE IT_DETAIL-MICMIN IT_DETAIL-MICMAX
                      CHANGING IT_DETAIL-OUT_ICON.
ENDMODULE.                    "TDETAIL_SET_ICON OUTPUT

*&---------------------------------------------------------------------*
*&      Module  TCERTI_SET_ICON  OUTPUT
*&---------------------------------------------------------------------*
* 26/11/2026: kolom Out Limit screen 0100 tampil ikon merah bila value
* di luar Lower/Upper Limit (RANGE_FLAG = 'X').
MODULE TCERTI_SET_ICON OUTPUT.
  " 09/12/2026 (no.15): ikon status lot/mapping + tooltip
  PERFORM BUILD_OUT_ICON USING IT_DATA-LOT_ST IT_DATA-MANUAL
                               IT_DATA-RANGE_FLAG IT_DATA-LOT_MAP
                               IT_DATA-INSLOT IT_DATA-MICMIN
                               IT_DATA-MICMAX
                      CHANGING IT_DATA-OUT_ICON.
ENDMODULE.                    "TCERTI_SET_ICON OUTPUT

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
    WHEN 'BATLIST'.
      PERFORM DOWNLOAD_BATCH_LIST_XLSX.
    WHEN 'PRNT'.
      DATA: LV_EMPTY_FOUND TYPE C.
      DATA: LV_RANGE_FOUND TYPE C.
      DATA: LV_CHK_STR TYPE C LENGTH 17.
      DATA: LV_CHK_VAL TYPE QAMR-MITTELWERT.
      " 03/12/2026: validasi cetak dipakai bersama screen 0100 (EXEC)
      PERFORM CHECK_DETAIL_PRINT CHANGING LV_EMPTY_FOUND LV_RANGE_FOUND.

      IF GV_LOT_MSG IS NOT INITIAL.
        MESSAGE GV_LOT_MSG TYPE 'I' DISPLAY LIKE 'E'.
      ELSEIF LV_EMPTY_FOUND = 'X'.
        MESSAGE 'Ada hasil MIC yang belum di-record, COA tidak bisa dicetak. Silakan hubungi Tim QA.' TYPE 'I' DISPLAY LIKE 'E'.
      ELSEIF LV_RANGE_FOUND = 'X'.
        MESSAGE 'Ada value MIC di luar Lower/Upper Limit. Ubah value & Save sebelum Print, atau hubungi Tim QA.' TYPE 'I' DISPLAY LIKE 'E'.
      ELSE.
        PERFORM F_PRINT.
      ENDIF.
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
  SET TITLEBAR 'T0100'.

ENDMODULE.                 " STATUS_0200  OUTPUT
*&---------------------------------------------------------------------*
*&      Module  TDETAIL_MODIFY  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE TDETAIL_MODIFY INPUT.
  PERFORM SET_COA_RANGE_FLAG
    USING IT_DETAIL-TYPE IT_DETAIL-MICMIN
          IT_DETAIL-MICMAX IT_DETAIL-RAW_MICMIN
          IT_DETAIL-RAW_MICMAX IT_DETAIL-CMICMIT
    CHANGING IT_DETAIL-RANGE_FLAG.
  MODIFY IT_DETAIL
    INDEX TDETAIL-CURRENT_LINE
    TRANSPORTING CHK CMICMIT RANGE_FLAG.
ENDMODULE.                 " TDETAIL_MODIFY  INPUT

*&---------------------------------------------------------------------*
*&      Form  SAVE_ADD_INFO
*&---------------------------------------------------------------------*
FORM SAVE_ADD_INFO.
  DATA: V_INDEX TYPE I,
        V_TOTAL TYPE I.
  DATA: LT_DATA LIKE IT_DATA OCCURS 0 WITH HEADER LINE.
  DATA: LS_SUBRC TYPE SY-SUBRC,
        MESS TYPE STRING,
        ZSTAT TYPE STRING,
        ERR TYPE C.
  DATA: LV_KUNNR TYPE KUNNR.
  DATA: LV_STR_VAL TYPE STRING,
        LV_VALUE1 TYPE ZLOG_COA-VALUE1.
  DATA: WA_ZLOG TYPE ZLOG_COA.
  DATA: LV_TERMINAL TYPE ZLOG_COA-TERM1.
  DATA: LV_HAS_CHANGES TYPE C,
        LV_ANSWER TYPE C.

  " Tables for deferred update
  DATA: LT_ZLOG_UPDATE TYPE TABLE OF ZLOG_COA WITH HEADER LINE.
  DATA: LT_ZLOG_INSERT TYPE TABLE OF ZLOG_COA WITH HEADER LINE.
  DATA: LT_IT_DATA_UPDATE LIKE IT_DATA OCCURS 0 WITH HEADER LINE.

  CALL FUNCTION 'TERMINAL_ID_GET'
    EXPORTING
      USERNAME             = SY-UNAME
    IMPORTING
      TERMINAL             = LV_TERMINAL
    EXCEPTIONS
      MULTIPLE_TERMINAL_ID = 1
      NO_TERMINAL_FOUND    = 2
      OTHERS               = 3.
  IF SY-SUBRC <> 0.
    CLEAR LV_TERMINAL.
  ENDIF.

  LT_DATA[] = IT_DATA[].
  DELETE LT_DATA WHERE CHK NE 'X'.

  IF LT_DATA[] IS INITIAL.
    MESSAGE 'Pilih data terlebih dahulu!' TYPE 'I'.
    EXIT.
  ENDIF.

  DESCRIBE TABLE LT_DATA LINES V_TOTAL.
  V_INDEX = 0.
  CLEAR LV_HAS_CHANGES.
  REFRESH: LT_ZLOG_UPDATE, LT_ZLOG_INSERT, LT_IT_DATA_UPDATE.

  " Tahap 1: Pengecekan data mana saja yang benar-benar berubah
  LOOP AT LT_DATA.
    V_INDEX = V_INDEX + 1.
    PERFORM SET_INDICATOR USING V_INDEX V_TOTAL 1 1 'Mengecek perubahan data...'.

    " Get KUNNR
    CLEAR LV_KUNNR.
    SELECT SINGLE KUNAG INTO LV_KUNNR FROM LIKP WHERE VBELN = LT_DATA-VBELN.

    " Try converting input to FLOAT
    CLEAR LV_VALUE1.
    LV_STR_VAL = LT_DATA-CMICMIT.
    REPLACE ALL OCCURRENCES OF ',' IN LV_STR_VAL WITH '.'.
    CONDENSE LV_STR_VAL NO-GAPS.

    TRY.
      LV_VALUE1 = LV_STR_VAL.
    CATCH CX_ROOT.
      CLEAR LV_VALUE1.
    ENDTRY.

    " Check existing in ZLOG_COA
    CLEAR WA_ZLOG.
    SELECT SINGLE * INTO WA_ZLOG FROM ZLOG_COA
      WHERE VBELN    = LT_DATA-VBELN
        AND PRUEFLOS = LT_DATA-INSLOT
        AND MIC      = LT_DATA-MIC
        AND KUNNR    = LV_KUNNR
        AND DELETION <> 'X'.

    DATA: LV_SAVE_REQUIRED TYPE C.
    DATA: LV_MAX_SEQ TYPE ZLOG_COA-SEQ.
    LV_SAVE_REQUIRED = ''.

    IF SY-SUBRC = 0.
      " Data exists in ZLOG_COA. Check if different.
      DATA: LV_ZLOG_STR TYPE C LENGTH 17.
      IF WA_ZLOG-VALUE2 IS NOT INITIAL.
        LV_ZLOG_STR = WA_ZLOG-VALUE2.
      ELSEIF WA_ZLOG-VALUE1 IS NOT INITIAL.
        WRITE WA_ZLOG-VALUE1 TO LV_ZLOG_STR EXPONENT 0 DECIMALS 3 LEFT-JUSTIFIED.
      ENDIF.
      CONDENSE: LV_ZLOG_STR, LT_DATA-CMICMIT.

      IF LT_DATA-CMICMIT <> LV_ZLOG_STR.
        LV_SAVE_REQUIRED = 'X'.

        " Set old record to deleted
        WA_ZLOG-DELETION = 'X'.
        WA_ZLOG-AEDAT = SY-DATUM.
        WA_ZLOG-PSOTM = SY-UZEIT.
        WA_ZLOG-AENAM = SY-UNAME.
        WA_ZLOG-TERM2 = LV_TERMINAL.
        LT_ZLOG_UPDATE = WA_ZLOG.
        APPEND LT_ZLOG_UPDATE.

        " Create new record
        CLEAR WA_ZLOG.
        WA_ZLOG-VBELN    = LT_DATA-VBELN.
        WA_ZLOG-PRUEFLOS = LT_DATA-INSLOT.
        WA_ZLOG-MIC      = LT_DATA-MIC.
        WA_ZLOG-KUNNR    = LV_KUNNR.
        WA_ZLOG-CPUDT    = SY-DATUM.
        WA_ZLOG-CPUTM    = SY-UZEIT.
        WA_ZLOG-USNAM    = SY-UNAME.
        WA_ZLOG-TERM1    = LV_TERMINAL.

        " Get next SEQ
        SELECT SINGLE MAX( SEQ ) INTO LV_MAX_SEQ FROM ZLOG_COA
          WHERE VBELN    = LT_DATA-VBELN
            AND PRUEFLOS = LT_DATA-INSLOT
            AND MIC      = LT_DATA-MIC
            AND KUNNR    = LV_KUNNR.
        WA_ZLOG-SEQ = LV_MAX_SEQ + 1.
      ENDIF.
    ELSE.
      " Not in ZLOG_COA yet. Check if different from ORIGINAL QM VALUE!
      IF LT_DATA-CMICMIT <> LT_DATA-ORIG_CMICMIT.
        LV_SAVE_REQUIRED = 'X'.
        CLEAR WA_ZLOG.
        WA_ZLOG-VBELN    = LT_DATA-VBELN.
        WA_ZLOG-PRUEFLOS = LT_DATA-INSLOT.
        WA_ZLOG-MIC      = LT_DATA-MIC.
        WA_ZLOG-KUNNR    = LV_KUNNR.
        WA_ZLOG-CPUDT    = SY-DATUM.
        WA_ZLOG-CPUTM    = SY-UZEIT.
        WA_ZLOG-USNAM    = SY-UNAME.
        WA_ZLOG-TERM1    = LV_TERMINAL.

        " Get next SEQ
        SELECT SINGLE MAX( SEQ ) INTO LV_MAX_SEQ FROM ZLOG_COA
          WHERE VBELN    = LT_DATA-VBELN
            AND PRUEFLOS = LT_DATA-INSLOT
            AND MIC      = LT_DATA-MIC
            AND KUNNR    = LV_KUNNR.
        WA_ZLOG-SEQ = LV_MAX_SEQ + 1.
      ENDIF.
    ENDIF.

    IF LV_SAVE_REQUIRED = 'X'.
      LV_HAS_CHANGES = 'X'.
      " Cek apakah nilai CMICMIT merupakan huruf atau angka
      IF LV_VALUE1 IS NOT INITIAL OR LT_DATA-CMICMIT = '0'.
        WA_ZLOG-VALUE1 = LV_VALUE1.
        WA_ZLOG-VALUE2 = LT_DATA-CMICMIT.
      ELSE.
        WA_ZLOG-VALUE1 = 0.
        WA_ZLOG-VALUE2 = LT_DATA-CMICMIT.
      ENDIF.

      LT_ZLOG_INSERT = WA_ZLOG.
      APPEND LT_ZLOG_INSERT.

      LT_IT_DATA_UPDATE = LT_DATA.
      APPEND LT_IT_DATA_UPDATE.
    ENDIF.
  ENDLOOP.

  " Tahap 2: Konfirmasi dan Simpan
  IF LV_HAS_CHANGES = 'X'.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        TITLEBAR              = 'Konfirmasi Simpan'
        TEXT_QUESTION         = 'Ada perubahan nilai MIC. Apakah Anda yakin ingin menyimpan perubahan ini ke log?'
        TEXT_BUTTON_1         = 'Ya'(001)
        TEXT_BUTTON_2         = 'Tidak'(002)
        DISPLAY_CANCEL_BUTTON = ' '
      IMPORTING
        ANSWER                = LV_ANSWER
      EXCEPTIONS
        TEXT_NOT_FOUND        = 1
        OTHERS                = 2.

    IF LV_ANSWER = '1'.
      " User klik Ya, lakukan update dan insert
      LOOP AT LT_ZLOG_UPDATE.
        MODIFY ZLOG_COA FROM LT_ZLOG_UPDATE.
      ENDLOOP.

      LOOP AT LT_ZLOG_INSERT.
        INSERT ZLOG_COA FROM LT_ZLOG_INSERT.
      ENDLOOP.

      LOOP AT LT_IT_DATA_UPDATE.
        IT_DATA-ORIG_CMICMIT = LT_IT_DATA_UPDATE-CMICMIT.
        IT_DATA-SAVED_CMICMIT = LT_IT_DATA_UPDATE-CMICMIT.
        IT_DATA-MANUAL = 'X'.                  " 09/12/2026 (no.15)
        MODIFY IT_DATA TRANSPORTING ORIG_CMICMIT SAVED_CMICMIT MANUAL
          WHERE VBELN = LT_IT_DATA_UPDATE-VBELN
            AND INSLOT = LT_IT_DATA_UPDATE-INSLOT
            AND MIC = LT_IT_DATA_UPDATE-MIC.
      ENDLOOP.

      COMMIT WORK AND WAIT.
      MESSAGE 'Data saved successfully.' TYPE 'S'.
    ELSE.
      " User klik Tidak
      MESSAGE 'Penyimpanan dibatalkan.' TYPE 'S'.
    ENDIF.
  ELSE.
    " Jika tidak ada perubahan sama sekali, tidak perlu popup konfirmasi
    MESSAGE 'Tidak ada data yang berubah. Tidak ada yang disimpan.' TYPE 'S'.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  CANCEL_UD
*&---------------------------------------------------------------------*
FORM CANCEL_UD USING PRUEFLOS CHANGING LS_SUBRC MESS ZSTAT ERR.
  DATA: UDSTAT TYPE C,
        OPT TYPE CTU_PARAMS.

  CLEAR: UDSTAT, LS_SUBRC.
  REFRESH : MESSTAB, BDCDATA.

  "Check UD Status
  SELECT SINGLE QALS~STAT35
    INTO UDSTAT
    FROM QALS
   WHERE PRUEFLOS = PRUEFLOS.

  "If Not UD
  IF UDSTAT NE 'X'.
    LS_SUBRC = 0.
    EXIT.
  ENDIF.

  PERFORM BDC_DYNPRO      USING 'SAPMQEVA'          '0100'.
  PERFORM BDC_FIELD       USING 'BDC_CURSOR'        'QALS-PRUEFLOS'.
  PERFORM BDC_FIELD       USING 'BDC_OKCODE'        '/00'.
  PERFORM BDC_FIELD       USING 'QALS-PRUEFLOS'     PRUEFLOS.
  PERFORM BDC_DYNPRO      USING 'SAPMQEVA'          '0200'.
  PERFORM BDC_FIELD       USING 'BDC_OKCODE'        '=+FC1'.
  PERFORM BDC_FIELD       USING 'BDC_CURSOR'        'RQEVA-MHD_01'.
  PERFORM BDC_DYNPRO      USING 'SAPLSPO1'          '0500'.
  PERFORM BDC_FIELD       USING 'BDC_OKCODE'        '=OPT1'.
  PERFORM BDC_DYNPRO      USING 'SAPMQEVA'          '0200'.
  PERFORM BDC_FIELD       USING 'BDC_OKCODE'        '=BU'.
  PERFORM BDC_FIELD       USING 'BDC_CURSOR'        'RQEVA-MHD_01'.
  PERFORM BDC_DYNPRO      USING 'SAPLSTXX'          '1100'.
  PERFORM BDC_FIELD       USING 'BDC_CURSOR'        'RSTXT-TXLINE(02)'.
  PERFORM BDC_FIELD       USING 'BDC_OKCODE'        '=TXBA'.
  OPT-DISMODE   = 'N'.
  OPT-UPDMODE   = 'S'.
  OPT-DEFSIZE   = 'X'.
  OPT-RACOMMIT  = 'X'.
  OPT-NOBINPT   = ''.
  CALL TRANSACTION 'QA12' USING BDCDATA OPTIONS FROM OPT MESSAGES INTO MESSTAB.
  READ TABLE MESSTAB WITH KEY MSGTYP = 'E'.
  IF SY-SUBRC = 0.
    SELECT SINGLE TEXT INTO MESS FROM T100 WHERE SPRSL = 'E' AND ARBGB = MESSTAB-MSGID AND MSGNR = MESSTAB-MSGNR.
    REPLACE FIRST OCCURRENCE OF '&' IN MESS WITH MESSTAB-MSGV2.
    REPLACE FIRST OCCURRENCE OF '&' IN MESS WITH MESSTAB-MSGV1.
    CONCATENATE 'Cancel UD:' MESS INTO MESS SEPARATED BY SPACE.
    ZSTAT    = 'ERROR'.
    ERR      = 'X'.
    LS_SUBRC = -1.
  ELSE.
    COMMIT WORK AND WAIT.
    LS_SUBRC = 0.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  BDC_DYNPRO
*&---------------------------------------------------------------------*
FORM BDC_DYNPRO USING PROGRAM DYNPRO.
  CLEAR BDCDATA.
  BDCDATA-PROGRAM  = PROGRAM.
  BDCDATA-DYNPRO   = DYNPRO.
  BDCDATA-DYNBEGIN = 'X'.
  APPEND BDCDATA.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  BDC_FIELD
*&---------------------------------------------------------------------*
FORM BDC_FIELD USING FNAM FVAL.
  CLEAR BDCDATA.
  BDCDATA-FNAM = FNAM.
  BDCDATA-FVAL = FVAL.
  APPEND BDCDATA.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  SET_INDICATOR
*&---------------------------------------------------------------------*
FORM SET_INDICATOR USING INDEX COUNT_INDEX PROCESS COUNT_PROCESS TEXT.
  DATA: PERCENT    TYPE P,
        LV_IDX     TYPE I,
        LV_CNT     TYPE I,
        LV_PRC     TYPE I,
        LV_CPROC   TYPE I,
        LV_F_IDX   TYPE F,
        LV_F_CNT   TYPE F,
        LV_F_PRC   TYPE F,
        LV_F_CPRC  TYPE F,
        LV_NUM     TYPE F,
        LV_DEN     TYPE F,
        LV_PCT_INT TYPE I.
  STATICS: SV_LAST_PCT TYPE I VALUE -1,
           SV_LAST_TXT TYPE CHAR80.

  CHECK SY-BATCH IS INITIAL.

  LV_IDX   = INDEX.
  LV_CNT   = COUNT_INDEX.
  LV_PRC   = PROCESS.
  LV_CPROC = COUNT_PROCESS.

  IF LV_IDX = 1 AND LV_PRC = 1.
    SV_LAST_PCT = -1.
    CLEAR SV_LAST_TXT.
  ENDIF.

  IF LV_CNT <= 0 OR LV_CPROC <= 0.
    LV_PCT_INT = 0.
  ELSE.
    IF LV_IDX < 1.
      LV_IDX = 1.
    ELSEIF LV_IDX > LV_CNT.
      LV_IDX = LV_CNT.
    ENDIF.
    IF LV_PRC < 1.
      LV_PRC = 1.
    ELSEIF LV_PRC > LV_CPROC.
      LV_PRC = LV_CPROC.
    ENDIF.
    LV_F_IDX  = LV_IDX.
    LV_F_CNT  = LV_CNT.
    LV_F_PRC  = LV_PRC.
    LV_F_CPRC = LV_CPROC.
    LV_NUM = LV_F_IDX + ( LV_F_CNT * LV_F_PRC ) - LV_F_CNT.
    LV_DEN = LV_F_CNT * LV_F_CPRC.
    IF LV_DEN > 0.
      LV_PCT_INT = ( LV_NUM / LV_DEN ) * 100.
    ELSE.
      LV_PCT_INT = 0.
    ENDIF.
    IF LV_PCT_INT < 0.
      LV_PCT_INT = 0.
    ELSEIF LV_PCT_INT > 100.
      LV_PCT_INT = 100.
    ENDIF.
  ENDIF.

  IF LV_PCT_INT = SV_LAST_PCT AND TEXT = SV_LAST_TXT.
    RETURN.
  ENDIF.
  SV_LAST_PCT = LV_PCT_INT.
  SV_LAST_TXT = TEXT.
  PERCENT     = LV_PCT_INT.

  CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
    EXPORTING
      PERCENTAGE = PERCENT
      TEXT       = TEXT.
ENDFORM.
*&---------------------------------------------------------------------*
*&      Form  CHECK_DETAIL_PRINT
*&---------------------------------------------------------------------*
*       Validasi cetak COA atas IT_DETAIL (baris dicentang):
*       P_EMPTY = ada hasil MIC belum di-record,
*       P_RANGE = ada value di luar Lower/Upper Limit.
*       Dipakai tombol Print screen 0100 (EXEC) dan screen 0200 (PRNT).
*----------------------------------------------------------------------*
FORM CHECK_DETAIL_PRINT CHANGING P_EMPTY TYPE C
                                 P_RANGE TYPE C.
  DATA: LV_CHK_STR TYPE C LENGTH 17.
  DATA: LV_CHK_VAL TYPE QAMR-MITTELWERT.
  CLEAR: P_EMPTY, P_RANGE, GV_LOT_MSG.
  " 09/12/2026 (no.15): MIC tanpa hasil lot (belum di-Save manual)
  " tidak boleh tercetak, termasuk 0 pengganti yang masih dalam limit
  " Prioritas pesan: M (mapping) > T/L (lot) > R (belum di-record)
  DO 3 TIMES.
    LOOP AT IT_DETAIL WHERE CHK EQ 'X' AND LOT_ST <> SPACE
                        AND MANUAL = SPACE.
      CASE SY-INDEX.
        WHEN 1. CHECK IT_DETAIL-LOT_ST = 'M'.
        WHEN 2. CHECK IT_DETAIL-LOT_ST = 'T' OR IT_DETAIL-LOT_ST = 'L'.
      ENDCASE.
      IF IT_DETAIL-LOT_ST = 'R'.
        P_EMPTY = 'X'.
      ELSE.
        PERFORM BUILD_LOT_MSG USING IT_DETAIL-LOT_ST IT_DETAIL-MIC
                                    IT_DETAIL-LOT_MAP
                           CHANGING GV_LOT_MSG.
      ENDIF.
      RETURN.
    ENDLOOP.
  ENDDO.
  LOOP AT IT_DETAIL.
    PERFORM SET_COA_RANGE_FLAG
      USING IT_DETAIL-TYPE IT_DETAIL-MICMIN
            IT_DETAIL-MICMAX IT_DETAIL-RAW_MICMIN
            IT_DETAIL-RAW_MICMAX IT_DETAIL-CMICMIT
      CHANGING IT_DETAIL-RANGE_FLAG.
    MODIFY IT_DETAIL TRANSPORTING RANGE_FLAG.
  ENDLOOP.
  " Fix 19/11/2026: baris yang tidak dicentang (tidak dicetak) tidak ikut dicek
  " Fix 03/12/2026: nilai 0/0.00/0.000 valid jika kuantitatif, punya limit, dan dalam limit
  LOOP AT IT_DETAIL WHERE CHK EQ 'X' AND ( CMICMIT EQ '-' OR CMICMIT IS INITIAL OR CMICMIT EQ '00000000'
                          OR CMICMIT EQ '0' OR CMICMIT EQ '0.00' OR CMICMIT EQ '0.000' ).
    IF ( IT_DETAIL-CMICMIT EQ '0' OR IT_DETAIL-CMICMIT EQ '0.00' OR IT_DETAIL-CMICMIT EQ '0.000' )
       AND IT_DETAIL-TYPE EQ 'X'
       AND ( IT_DETAIL-MICMIN IS NOT INITIAL OR IT_DETAIL-MICMAX IS NOT INITIAL )
       AND IT_DETAIL-RANGE_FLAG IS INITIAL.
      CONTINUE.
    ENDIF.
    P_EMPTY = 'X'.
    EXIT.
  ENDLOOP.

  IF P_EMPTY IS INITIAL.
    LOOP AT IT_DETAIL WHERE CHK EQ 'X' AND TYPE EQ 'X'.
      IF IT_DETAIL-MICMIN IS INITIAL AND IT_DETAIL-MICMAX IS INITIAL.
        CONTINUE.
      ENDIF.
      CLEAR: LV_CHK_STR, LV_CHK_VAL.
      LV_CHK_STR = IT_DETAIL-CMICMIT.
      REPLACE ALL OCCURRENCES OF ',' IN LV_CHK_STR WITH '.'.
      CONDENSE LV_CHK_STR NO-GAPS.
      TRY.
          LV_CHK_VAL = LV_CHK_STR.
        CATCH CX_ROOT.
          CONTINUE.
      ENDTRY.
      IF ( IT_DETAIL-MICMIN IS NOT INITIAL AND LV_CHK_VAL < IT_DETAIL-RAW_MICMIN ) OR
         ( IT_DETAIL-MICMAX IS NOT INITIAL AND LV_CHK_VAL > IT_DETAIL-RAW_MICMAX ).
        P_RANGE = 'X'.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDIF.
ENDFORM.                    " CHECK_DETAIL_PRINT

*&---------------------------------------------------------------------*
*&      Form  BUILD_OUT_ICON
*&---------------------------------------------------------------------*
* 09/12/2026 (no.15 tracker COA): ikon kolom Out Limit + tooltip.
*  M (MIC tidak ada di plan)        -> segitiga peringatan
*  R/L/T (data/lot belum lengkap)   -> LED kuning
*  di luar limit                    -> LED merah
*  value sudah di-Save manual       -> ikon status hilang (hanya merah
*                                      bila value di luar limit)
*----------------------------------------------------------------------*
FORM BUILD_OUT_ICON USING    P_ST     TYPE C
                             P_MANUAL TYPE C
                             P_RANGE  TYPE C
                             P_MAP    TYPE CLIKE
                             P_LOT    TYPE ANY
                             P_MIN    TYPE CLIKE
                             P_MAX    TYPE CLIKE
                    CHANGING P_ICON   TYPE ANY.
  DATA: LV_NAME TYPE ICON-NAME,
        LV_INFO TYPE C LENGTH 50,
        LV_LOT  TYPE C LENGTH 12.

  CLEAR P_ICON.
  IF P_ST IS NOT INITIAL AND P_MANUAL IS INITIAL.
    CASE P_ST.
      WHEN 'M'.
        LV_NAME = 'ICON_WARNING'.
        CONCATENATE 'MIC tidak ada di plan' P_MAP '- cek ZQM001A'
          INTO LV_INFO SEPARATED BY SPACE.
      WHEN 'T'.
        LV_NAME = 'ICON_LED_YELLOW'.
        CONCATENATE 'Lot' P_MAP 'tidak ditemukan'
          INTO LV_INFO SEPARATED BY SPACE.
      WHEN 'R'.
        LV_NAME = 'ICON_LED_YELLOW'.
        WRITE P_LOT TO LV_LOT NO-ZERO.
        CONDENSE LV_LOT.
        IF LV_LOT IS INITIAL.
          LV_INFO = 'Hasil belum di-record'.
        ELSE.
          CONCATENATE 'Hasil belum di-record (lot' LV_LOT INTO LV_INFO
            SEPARATED BY SPACE.
          CONCATENATE LV_INFO ')' INTO LV_INFO.
        ENDIF.
      WHEN OTHERS.
        LV_NAME = 'ICON_LED_YELLOW'.
        CONCATENATE 'MIC tidak ada di lot' P_MAP
          INTO LV_INFO SEPARATED BY SPACE.
    ENDCASE.
  ELSEIF P_RANGE = 'X'.
    LV_NAME = 'ICON_LED_RED'.
    CONCATENATE 'Di luar limit' P_MIN '-' P_MAX
      INTO LV_INFO SEPARATED BY SPACE.
  ELSE.
    RETURN.
  ENDIF.

  CALL FUNCTION 'ICON_CREATE'
    EXPORTING
      NAME                  = LV_NAME
      INFO                  = LV_INFO
      ADD_STDINF            = ' '
    IMPORTING
      RESULT                = P_ICON
    EXCEPTIONS
      ICON_NOT_FOUND        = 1
      OUTPUTFIELD_TOO_SHORT = 2
      OTHERS                = 3.
  IF SY-SUBRC <> 0.
    CLEAR P_ICON.
    IF LV_NAME = 'ICON_LED_RED'.
      P_ICON = ICON_LED_RED.
    ELSEIF LV_NAME = 'ICON_WARNING'.
      P_ICON = ICON_WARNING.
    ELSE.
      P_ICON = ICON_LED_YELLOW.
    ENDIF.
  ENDIF.
ENDFORM.                    " BUILD_OUT_ICON

*&---------------------------------------------------------------------*
*&      Form  BUILD_LOT_MSG
*&---------------------------------------------------------------------*
* 09/12/2026 (no.15): pesan Print ditolak untuk MIC tanpa hasil lot.
*----------------------------------------------------------------------*
FORM BUILD_LOT_MSG USING    P_ST  TYPE C
                            P_MIC TYPE CLIKE
                            P_MAP TYPE CLIKE
                   CHANGING P_MSG TYPE STRING.
  CLEAR P_MSG.
  CASE P_ST.
    WHEN 'M'.
      CONCATENATE 'MIC' P_MIC 'tidak ada di inspection plan'
        P_MAP '. Cek Mapping COA (ZQM001A) atau hubungi Tim QA.'
        INTO P_MSG SEPARATED BY SPACE.
    WHEN 'T'.
      CONCATENATE 'Inspection Lot' P_MAP 'untuk MIC' P_MIC
        'tidak ditemukan. Isi value & Save, atau hubungi Tim QA.'
        INTO P_MSG SEPARATED BY SPACE.
    WHEN OTHERS.
      CONCATENATE 'MIC' P_MIC 'tidak ditemukan di Inspection Lot'
        P_MAP '. Isi value & Save, atau hubungi Tim QA.'
        INTO P_MSG SEPARATED BY SPACE.
  ENDCASE.
  REPLACE ALL OCCURRENCES OF ' .' IN P_MSG WITH '.'.
ENDFORM.                    " BUILD_LOT_MSG
