*&---------------------------------------------------------------------*
*& Report  ZPPC_UPLOAD_SLITROLL
*&
*----------------------------------------------------------------------*
* Description      : Upload Process Order Slitroll
*
* Application Area - PP
* ABAPer           - Anthony Wijaya
* Date             -
*----------------------------------------------------------------------*
* Amendment History
*~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~*
* Ref | Date     | Programmer  | Correction | Description              *
* ~~~   ~~~~~~~~   ~~~~~~~~~~    ~~~~~~~~~~   ~~~~~~~~~~~~~~~~~~~~~~~~~*
* 001 | ##.##.## |             |            | Program created          *
* 002 | 18.11.19 | Fathir      |            | Insert Combine Order     *
*     |          |             |            | and Batch to AGS (TTE Only)
* 003 | 03.12.19 | Fathir      |            | Insert ZZALIAS batch     *
*     |          |             |            | characteristics          *
* 004 | 04.05.21 | Fathir      |            | Insert ZZTYBCOMBINATIONNO*
*     |          |             |            | batch characteristics    *
*----------------------------------------------------------------------*

REPORT  ZPPC_UPLOAD_SLITROLL_BAPI.

TABLES: AUFK.

TYPE-POOLS: ICON.

INCLUDE ZBDCREX3.

DATA: ZORDER_NUMBER LIKE BAPI_ORDER_KEY-ORDER_NUMBER,
      ZORDERDATA    TYPE BAPI_PI_ORDER_CREATE OCCURS 0 WITH HEADER LINE,
      IT_RETURN     LIKE BAPIRET2 OCCURS 0 WITH HEADER LINE,
      ZRETURN       LIKE BAPIRET2,
      IT_CHAR       LIKE BAPI1003_ALLOC_VALUES_CHAR OCCURS 0 WITH HEADER LINE,
      IT_NUM       	LIKE BAPI1003_ALLOC_VALUES_NUM OCCURS 0 WITH HEADER LINE,
      IT_CURR       LIKE BAPI1003_ALLOC_VALUES_CURR OCCURS 0 WITH HEADER LINE,
      ZBATCHATTRIBUTES  LIKE  BAPIBATCHATT.

DATA: BEGIN OF IT_ORDERDATA OCCURS 0,
        ORDER_NUMBER      TYPE AUFNR,
        ID                TYPE I,
        MATERIAL          TYPE CO_MATNR,
        ORDER_TYPE        TYPE AUFART,
        PLANT             TYPE WERKS_D,
        SALES_ORDER       TYPE C LENGTH 10,
        SALES_ORDER_ITEM  TYPE C LENGTH 6,
        ZVBELN1           TYPE AUFK-ZVBELN1,
        ZPOSNR1           TYPE C LENGTH 6,
        ZVBELN2           TYPE AUFK-ZVBELN2,
        ZPOSNR2           TYPE C LENGTH 6,
        ZVBELN3           TYPE AUFK-ZVBELN3,
        ZPOSNR3           TYPE C LENGTH 6,
        QUANTITY          TYPE C LENGTH 18,
        QUANTITY_UOM      TYPE C LENGTH 3,
        BASIC_END_DATE    TYPE C LENGTH 10,
        BASIC_END_TIME    TYPE C LENGTH 6,
        PROD_VERSION      TYPE VERID,
        STORAGE_LOCATION  TYPE LGORT_D,
        KODE_FILM         TYPE C LENGTH 3,
        TREATMENT         TYPE C LENGTH 4,
        CORE              TYPE C LENGTH 1,
        WIDTH             TYPE C LENGTH 5,
        LENGTH            TYPE C LENGTH 7,
        GRADE             TYPE C LENGTH 2,
        DERIVATIVEMS      TYPE C LENGTH 2,
        POSITIONMS        TYPE C LENGTH 2,
        DERIVATIVESS      TYPE C LENGTH 2,
        POSITIONSS        TYPE C LENGTH 2,
        PACKING           TYPE C LENGTH 2,
        LABEL             TYPE C LENGTH 4,
        PACKINGCODE      TYPE C LENGTH 30,
        EXTRALENGTH       TYPE C LENGTH 30,
        PRODLINE          TYPE C LENGTH 2,  "new company
        NOLOTTOYOBO       TYPE C LENGTH 15,
        NOROLLTOYOBO      TYPE C LENGTH 18,
        CONVERTION        TYPE C LENGTH 8,
        UNLOADING_POINT   TYPE C LENGTH 25,
        ZZALIAS            TYPE C LENGTH 40, "ADDED FOR AGS BY FATHIR ON 03.12.2019 - Alias of Film Type
        ZZCOMBNO          TYPE C LENGTH 30, "ADDED FOR AGS BY FATHIR ON 04.05.2021 - Combination No
      END OF IT_ORDERDATA.

DATA: BEGIN OF IT_DISPLAY OCCURS 0.
        INCLUDE STRUCTURE BAPIRET2.
DATA:   ZORDERNUMBER LIKE BAPI_ORDER_KEY-ORDER_NUMBER,
        ZID TYPE C LENGTH 10,
        VCOMBINE LIKE AFPO-AUFNR,
        VBATCH TYPE C LENGTH 10,
        ICON   TYPE C LENGTH 4,
        MATERIAL          TYPE CO_MATNR,
        ORDER_TYPE        TYPE AUFART,
        PLANT             TYPE WERKS_D,
        SALES_ORDER       TYPE C LENGTH 10,
        SALES_ORDER_ITEM  TYPE C LENGTH 6,
        QUANTITY          TYPE GAMNG,
        QUANTITY_UOM      TYPE C LENGTH 3,
      END OF IT_DISPLAY.

"-- ADDED FOR AGS BY FATHIR ON 03.12.2019 - Variable for AGS
DATA: BEGIN OF IT_AGSPLANRESULT OCCURS 0,
        AUFNR LIKE AUFK-AUFNR,              "Order number
        CHARG LIKE MCH1-CHARG,              "Batch
       END OF IT_AGSPLANRESULT.
DATA: IT_AGSPARAM LIKE STANDARD TABLE OF IT_AGSPLANRESULT.
"-- ADDED FOR AGS BY FATHIR ON 03.12.2019 - Variable for AGS

DATA : FNAME TYPE STRING,
*       FPATH type IBIPPARMS-PATH,
       MSG_ERROR TYPE C LENGTH 250,
       IT_ORDERDATA2 LIKE IT_ORDERDATA OCCURS 0 WITH HEADER LINE,
       IT_ORDERDATA3 LIKE IT_ORDERDATA OCCURS 0 WITH HEADER LINE,
       IT_DISPLAY2 LIKE IT_DISPLAY OCCURS 0 WITH HEADER LINE,
       IT_DISPLAY3 LIKE IT_DISPLAY OCCURS 0  WITH HEADER LINE,
       VDATE TYPE C LENGTH 10,
       NUM TYPE I,
       NUMC TYPE C LENGTH 2,
       NAMAF TYPE C LENGTH 50,
       NAMAF2 TYPE C LENGTH 2,
       VBATCH TYPE C LENGTH 10,
       VCLASS LIKE  KLAH-CLASS,
       VKLART LIKE  KLAH-KLART,
       VOBTAB LIKE  TCLT-OBTAB,
       VOBJEC LIKE  KSSK-OBJEK,
       VCOMBINE LIKE AFPO-AUFNR,
       VQTY TYPE GAMNG,
       VTEXT TYPE C LENGTH 100,
       VROWS TYPE C LENGTH 10,
       VTOTROWS TYPE C LENGTH 10,
       VVQTY TYPE C LENGTH 20,
       ZAUFNR1 LIKE AUFK-AUFNR,
       ZAUFNR2 LIKE AUFK-AUFNR,
       FLAGS TYPE C LENGTH 1,
       ZFLAGS TYPE C LENGTH 50,
       VAUFNR LIKE AUFK-AUFNR,
       VCHAR TYPE C LENGTH 10,
       CHARG TYPE CHARG_D,
       ZID TYPE C LENGTH 32,
       MATNR LIKE MARA-MATNR,
       WERKS TYPE WERKS_D,
       VMSG TYPE C LENGTH 50,
       VPLANT LIKE VBAP-WERKS,   "ADD NEW COMPANY
       V_VBELN  TYPE VBEP-VBELN, "ADD NEW COMPANY
       V_POSNR  TYPE VBEP-POSNR. "ADD NEW COMPANY

DATA: GS_LAYOUT TYPE SLIS_LAYOUT_ALV,
       G_EXIT_CAUSED_BY_CALLER,
       GS_EXIT_CAUSED_BY_USER TYPE SLIS_EXIT_BY_USER,
       GT_FIELDCAT TYPE SLIS_T_FIELDCAT_ALV WITH HEADER LINE,
       G_REPID LIKE SY-REPID,
       Y_PRINT TYPE SLIS_PRINT_ALV.

DATA:
      GT_EVENTS TYPE SLIS_T_EVENT,
      GT_LIST_TOP_OF_PAGE TYPE SLIS_T_LISTHEADER,
      G_STATUS_SET TYPE SLIS_FORMNAME VALUE 'PF_STATUS_SET',
      G_USER_COMMAND TYPE SLIS_FORMNAME VALUE 'USER_COMMAND',
      G_TOP_OF_PAGE TYPE SLIS_FORMNAME VALUE 'TOP_OF_PAGE',
      G_TOP_OF_LIST TYPE SLIS_FORMNAME VALUE 'TOP_OF_LIST',
      G_END_OF_LIST TYPE SLIS_FORMNAME VALUE 'END_OF_LIST'.

DATA : GS_VARIANT LIKE DISVARIANT, G_SAVE.

INITIALIZATION.
  "Validasi TTA
  IF SY-TCODE EQ 'ZAPP003P'.
    SET TITLEBAR 'TTA'.
  ENDIF.

  G_REPID = SY-REPID. "call report id
  Y_PRINT-NO_PRINT_SELINFOS = 'X'.
  Y_PRINT-NO_PRINT_LISTINFOS = 'X'.
  PERFORM LAYOUT_INIT USING GS_LAYOUT. "call ALV layout for report by gs_layout
*  PERFORM EVENTTAB_BUILD USING GT_EVENTS[]. "NEW COMPANY
  GS_VARIANT-REPORT = G_REPID.
  G_SAVE = 'A'.

  SELECTION-SCREEN BEGIN OF BLOCK 1 WITH FRAME TITLE TEXT-001.

  PARAMETERS: FPATH LIKE RLGRAP-FILENAME MEMORY ID PID LOWER CASE OBLIGATORY,
              X_FLD LIKE /SAPDMC/LSFSCREEN-X_FLDNAMES DEFAULT 'X'.

  SELECTION-SCREEN END OF BLOCK 1.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR FPATH.
  CALL FUNCTION 'WS_FILENAME_GET'
    EXPORTING
      DEF_PATH         = 'C:\'
      MASK             = ',*.*,*.*.'
      MODE             = 'O'
    IMPORTING
      FILENAME         = FPATH
    EXCEPTIONS
      INV_WINSYS       = 1
      NO_BATCH         = 2
      SELECTION_CANCEL = 3
      SELECTION_ERROR  = 4
      OTHERS           = 5.

START-OF-SELECTION.

  DATA LT_UPLOAD_LINES TYPE STANDARD TABLE OF STRING WITH DEFAULT KEY.

  MOVE FPATH TO FNAME.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      FILENAME            = FNAME
      FILETYPE            = 'ASC'
    TABLES
      DATA_TAB            = LT_UPLOAD_LINES
    EXCEPTIONS
      CONVERSION_ERROR    = 1
      INVALID_TABLE_WIDTH = 2
      INVALID_TYPE        = 3
      NO_BATCH            = 4
      UNKNOWN_ERROR       = 5
      FILE_OPEN_ERROR     = 6
      FILE_READ_ERROR     = 7
      ACCESS_DENIED       = 9
      BAD_DATA_FORMAT     = 10
      GUI_REFUSE_FILETRANSFER = 11
      NO_AUTHORITY        = 12
      SEPARATOR_NOT_ALLOWED = 13
      UNKNOWN_DP_ERROR    = 14
      DP_TIMEOUT          = 15
      HEADER_NOT_ALLOWED  = 16
      HEADER_TOO_LONG     = 17
      DP_OUT_OF_MEMORY    = 18
      DISK_FULL           = 19
      OTHERS              = 8.

* Added by William at 07.12.2026 (Diagnostik upload pilot - generate by AI)
  IF SY-SUBRC <> 0.
    DATA: LV_UPLOAD_CODE TYPE CHAR3,
          LV_UPLOAD_REASON TYPE CHAR45.
    LV_UPLOAD_CODE = SY-SUBRC.
    CASE SY-SUBRC.
      WHEN 1. LV_UPLOAD_REASON = 'Conversion error'.
      WHEN 2. LV_UPLOAD_REASON = 'Invalid table width'.
      WHEN 3. LV_UPLOAD_REASON = 'Invalid file type'.
      WHEN 4. LV_UPLOAD_REASON = 'No frontend session'.
      WHEN 5. LV_UPLOAD_REASON = 'Unknown frontend error'.
      WHEN 6. LV_UPLOAD_REASON = 'File open error'.
      WHEN 7. LV_UPLOAD_REASON = 'File read error'.
      WHEN 9. LV_UPLOAD_REASON = 'Access denied'.
      WHEN 10. LV_UPLOAD_REASON = 'Bad data format'.
      WHEN 11. LV_UPLOAD_REASON = 'GUI refused file transfer'.
      WHEN 12. LV_UPLOAD_REASON = 'No upload authority'.
      WHEN 13. LV_UPLOAD_REASON = 'Separator not allowed'.
      WHEN 14. LV_UPLOAD_REASON = 'Unknown data provider error'.
      WHEN 15. LV_UPLOAD_REASON = 'Data provider timeout'.
      WHEN 16. LV_UPLOAD_REASON = 'Header not allowed'.
      WHEN 17. LV_UPLOAD_REASON = 'Header too long'.
      WHEN 18. LV_UPLOAD_REASON = 'Data provider out of memory'.
      WHEN 19. LV_UPLOAD_REASON = 'Disk full'.
      WHEN OTHERS. LV_UPLOAD_REASON = 'Other frontend exception'.
    ENDCASE.
    MESSAGE I000(0K) WITH 'GUI_UPLOAD' LV_UPLOAD_CODE LV_UPLOAD_REASON.
    STOP.
  ENDIF.
* End added by William at 07.12.2026 (Diagnostik upload pilot - generate by AI)



* Added by William at 07.12.2026 (Validasi kolom TSV sebelum posting - generate by AI)
  DATA: LV_UPLOAD_LINE TYPE STRING,
        LV_UPLOAD_VALUE TYPE STRING,
        LV_UPLOAD_ROW TYPE I,
        LV_UPLOAD_COL TYPE I,
        LV_UPLOAD_COUNT TYPE I,
        LV_UPLOAD_WIDTH TYPE I,
        LV_UPLOAD_KIND TYPE C,
        LV_UPLOAD_ROW_TEXT TYPE CHAR10,
        LV_UPLOAD_COL_TEXT TYPE CHAR10,
        LT_UPLOAD_FIELDS TYPE STANDARD TABLE OF STRING WITH DEFAULT KEY.
  FIELD-SYMBOLS <LV_UPLOAD_FIELD> TYPE ANY.

  LOOP AT LT_UPLOAD_LINES INTO LV_UPLOAD_LINE.
    LV_UPLOAD_ROW = SY-TABIX.
    IF LV_UPLOAD_ROW = 1 AND X_FLD IS NOT INITIAL.
      CONTINUE.
    ENDIF.
    IF LV_UPLOAD_LINE IS INITIAL.
      CONTINUE.
    ENDIF.

    " Tambahkan penanda agar kolom kosong di akhir baris tetap terbaca.
    CONCATENATE LV_UPLOAD_LINE CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
                '#' INTO LV_UPLOAD_LINE.
    SPLIT LV_UPLOAD_LINE AT CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB
      INTO TABLE LT_UPLOAD_FIELDS.
    DESCRIBE TABLE LT_UPLOAD_FIELDS LINES LV_UPLOAD_COUNT.
    DELETE LT_UPLOAD_FIELDS INDEX LV_UPLOAD_COUNT.
    SUBTRACT 1 FROM LV_UPLOAD_COUNT.
    WRITE LV_UPLOAD_ROW TO LV_UPLOAD_ROW_TEXT.
    IF LV_UPLOAD_COUNT <> 40.
      MESSAGE I000(0K) WITH 'Baris' LV_UPLOAD_ROW_TEXT
                             'harus berisi 40 kolom TSV'.
      STOP.
    ENDIF.

    CLEAR IT_ORDERDATA.
    LOOP AT LT_UPLOAD_FIELDS INTO LV_UPLOAD_VALUE.
      LV_UPLOAD_COL = SY-TABIX.
      ASSIGN COMPONENT LV_UPLOAD_COL OF STRUCTURE IT_ORDERDATA
        TO <LV_UPLOAD_FIELD>.
      IF SY-SUBRC <> 0.
        MESSAGE I000(0K) WITH 'Struktur upload tidak sesuai'.
        STOP.
      ENDIF.
      DESCRIBE FIELD <LV_UPLOAD_FIELD> TYPE LV_UPLOAD_KIND.
      IF LV_UPLOAD_KIND = 'C' OR LV_UPLOAD_KIND = 'N'.
        DESCRIBE FIELD <LV_UPLOAD_FIELD> LENGTH LV_UPLOAD_WIDTH
          IN CHARACTER MODE.
        IF STRLEN( LV_UPLOAD_VALUE ) > LV_UPLOAD_WIDTH.
          WRITE LV_UPLOAD_COL TO LV_UPLOAD_COL_TEXT.
          MESSAGE I000(0K) WITH 'Nilai terlalu panjang di baris'
                                 LV_UPLOAD_ROW_TEXT 'kolom' LV_UPLOAD_COL_TEXT.
          STOP.
        ENDIF.
      ENDIF.
      TRY.
          <LV_UPLOAD_FIELD> = LV_UPLOAD_VALUE.
        CATCH CX_SY_CONVERSION_ERROR.
          WRITE LV_UPLOAD_COL TO LV_UPLOAD_COL_TEXT.
          MESSAGE I000(0K) WITH 'Konversi gagal di baris'
                                 LV_UPLOAD_ROW_TEXT 'kolom' LV_UPLOAD_COL_TEXT.
          STOP.
      ENDTRY.
    ENDLOOP.
    APPEND IT_ORDERDATA.
  ENDLOOP.

  IF IT_ORDERDATA[] IS INITIAL.
    MESSAGE I000(0K) WITH 'File tidak berisi baris data'.
    STOP.
  ENDIF.
* End added by William at 07.12.2026 (Validasi kolom TSV sebelum posting - generate by AI)


* Added by William at 15.12.2026 (Batasi input ke skenario SHDB ADB - generate by AI)
  IF LINES( IT_ORDERDATA[] ) <> 2 OR SY-SYSID <> 'ADB' OR SY-MANDT <> '130'.
    MESSAGE I000(0K) WITH 'Pilot perlu dua baris dalam satu grup ADB 130'.
    STOP.
  ENDIF.
  READ TABLE IT_ORDERDATA INDEX 1.
  DATA(LS_FIRST_ORDER) = IT_ORDERDATA.
  READ TABLE IT_ORDERDATA INDEX 2.
  IF IT_ORDERDATA-ID <> LS_FIRST_ORDER-ID OR IT_ORDERDATA-ID IS INITIAL
     OR IT_ORDERDATA-ORDER_NUMBER = LS_FIRST_ORDER-ORDER_NUMBER
     OR IT_ORDERDATA-UNLOADING_POINT <> LS_FIRST_ORDER-UNLOADING_POINT.
    MESSAGE I000(0K) WITH 'Gunakan dua order berbeda dan satu grup' 'dengan unloading point yang sama'.
    STOP.
  ENDIF.
  LOOP AT IT_ORDERDATA.
  PERFORM CONV_ALPHA_INPUT.
  IF IT_ORDERDATA-MATERIAL <> 'SRAANI' OR IT_ORDERDATA-PLANT <> '2000'
     OR IT_ORDERDATA-ORDER_TYPE <> 'ZPE2' OR IT_ORDERDATA-QUANTITY <> '1'
     OR ( IT_ORDERDATA-QUANTITY_UOM <> 'KG' AND IT_ORDERDATA-QUANTITY_UOM <> 'ROL' )
     OR IT_ORDERDATA-PROD_VERSION <> '0001' OR V_VBELN <> '0000000003'
     OR V_POSNR <> '000010' OR IT_ORDERDATA-BASIC_END_DATE <> '20231120'
     OR IT_ORDERDATA-ORDER_NUMBER IS INITIAL
     OR IT_ORDERDATA-WIDTH IS INITIAL OR IT_ORDERDATA-LENGTH IS INITIAL
     OR IT_ORDERDATA-STORAGE_LOCATION IS NOT INITIAL
     OR IT_ORDERDATA-ZVBELN1 IS NOT INITIAL OR IT_ORDERDATA-ZPOSNR1 IS NOT INITIAL
     OR IT_ORDERDATA-ZVBELN2 IS NOT INITIAL OR IT_ORDERDATA-ZPOSNR2 IS NOT INITIAL
     OR IT_ORDERDATA-ZVBELN3 IS NOT INITIAL OR IT_ORDERDATA-ZPOSNR3 IS NOT INITIAL.
    MESSAGE I000(0K) WITH 'Input di luar skenario SHDB W4 ADB'.
    STOP.
  ENDIF.
  CLEAR VAUFNR.
  SELECT SINGLE AUFNR INTO VAUFNR FROM AUFK
    WHERE AUFNR = IT_ORDERDATA-ORDER_NUMBER.
  IF SY-SUBRC = 0.
    MESSAGE I000(0K) WITH 'Nomor process order sudah ada' VAUFNR.
    STOP.
  ENDIF.
  ENDLOOP.
* End added by William at 15.12.2026 (Batasi input ke skenario SHDB ADB - generate by AI)

  IT_ORDERDATA2[] = IT_ORDERDATA[].
  IT_ORDERDATA3[] = IT_ORDERDATA[].
  SORT IT_ORDERDATA ASCENDING BY ORDER_NUMBER.
  DELETE ADJACENT DUPLICATES FROM IT_ORDERDATA COMPARING ORDER_NUMBER.
  SORT IT_ORDERDATA2 ASCENDING BY ID.
  DELETE ADJACENT DUPLICATES FROM IT_ORDERDATA2 COMPARING ID.
  SORT IT_ORDERDATA3 ASCENDING BY ORDER_NUMBER POSITIONMS POSITIONSS.

  "Validasi TTA
  IF SY-TCODE EQ 'ZAPP003P'.
    PERFORM VALIDASI_TTA.
  ENDIF.

  DESCRIBE TABLE IT_ORDERDATA2 LINES VTOTROWS.

  LOOP AT IT_ORDERDATA2.

    CLEAR VTEXT.
    ADD 1 TO VROWS.
    CONCATENATE 'Retrieving record no. '  VROWS '/' VTOTROWS
              INTO VTEXT.

*Informasi data progress
    CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
      EXPORTING
        PERCENTAGE = 100
        TEXT       = VTEXT.

    LOOP AT IT_ORDERDATA WHERE ID = IT_ORDERDATA2-ID.

      PERFORM OPEN_GROUP.

* Modified by William at 15.12.2026 (BDC COR1 berdasarkan SHDB ADB - generate by AI)
      CONCATENATE IT_ORDERDATA-BASIC_END_DATE+6(2)
                  IT_ORDERDATA-BASIC_END_DATE+4(2)
                  IT_ORDERDATA-BASIC_END_DATE+0(4) INTO VDATE
                  SEPARATED BY '.'.

      VVQTY = '1'.
      PERFORM BDC_DYNPRO USING 'SAPLCOKO' '5100'.
      PERFORM BDC_FIELD USING 'BDC_CURSOR' 'CAUFVD-AUFNR'.
      PERFORM BDC_FIELD USING 'BDC_OKCODE' '=VOWE'.
      PERFORM BDC_FIELD USING 'CAUFVD-MATNR' IT_ORDERDATA-MATERIAL.
      PERFORM BDC_FIELD USING 'CAUFVD-WERKS' IT_ORDERDATA-PLANT.
      PERFORM BDC_FIELD USING 'AUFPAR-PI_AUFART' IT_ORDERDATA-ORDER_TYPE.
      PERFORM BDC_FIELD USING 'CAUFVD-AUFNR' IT_ORDERDATA-ORDER_NUMBER.

      PERFORM BDC_DYNPRO USING 'SAPLCOKO' '5135'.
      PERFORM BDC_FIELD USING 'BDC_OKCODE' '=ENT1'.
      PERFORM BDC_FIELD USING 'BDC_CURSOR' 'AFPOD-KDPOS'.
      PERFORM BDC_FIELD USING 'AFPOD-KDAUF' IT_ORDERDATA-SALES_ORDER.
      PERFORM BDC_FIELD USING 'AFPOD-KDPOS' IT_ORDERDATA-SALES_ORDER_ITEM.
      PERFORM BDC_FIELD USING 'RC62C-COPY_OPR' 'X'.
      PERFORM BDC_FIELD USING 'RC62C-COPY_MAT' 'X'.
      PERFORM BDC_FIELD USING 'RC62C-COPY_AOB' 'X'.
      PERFORM BDC_FIELD USING 'RC62C-COPY_PV' 'X'.

      PERFORM BDC_DYNPRO USING 'SAPLCOKO' '5115'.
      PERFORM BDC_FIELD USING 'BDC_OKCODE' '=+COI'.
      PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                              'SAPLCOKO                                5120SUBSCR_5115'.
      PERFORM BDC_FIELD USING 'BDC_CURSOR' 'CAUFVD-GSTRP'.
      PERFORM BDC_FIELD USING 'CAUFVD-GAMNG' '1'.
      PERFORM BDC_FIELD USING 'CAUFVD-GMEIN' 'ROL'.
      PERFORM BDC_FIELD USING 'CAUFVD-BMENGE' '1'.
      PERFORM BDC_FIELD USING 'CAUFVD-GLTRP' VDATE.
      PERFORM BDC_FIELD USING 'CAUFVD-GLUZP' '24:00:00'.
      PERFORM BDC_FIELD USING 'CAUFVD-GSTRP' VDATE.
      PERFORM BDC_FIELD USING 'CAUFVD-GSUZP' '00:00:00'.
      PERFORM BDC_FIELD USING 'CAUFVD-TERKZ' '5'.

      PERFORM BDC_DYNPRO USING 'SAPLCOSD' '5132'.
      PERFORM BDC_FIELD USING 'BDC_CURSOR' 'MDFQ-VERID(01)'.
      PERFORM BDC_FIELD USING 'BDC_OKCODE' '=AUSW'.

      PERFORM BDC_DYNPRO USING 'SAPLCOKO' '5115'.
* Modified by William at 16.12.2026 (Unlimited overdelivery mengikuti ECC - generate by AI)
      PERFORM BDC_FIELD USING 'BDC_OKCODE' '=KOWE'.
      PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                              'SAPLCOKO                                5900SUBSCR_5115'.
      PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                              'SAPLXCO1                                5100SSCR115'.
      PERFORM BDC_FIELD USING 'BDC_CURSOR' 'ZFILM-ZLENGTH'.
      PERFORM BDC_FIELD USING 'ZFILM-ZWIDTH' IT_ORDERDATA-WIDTH.
      PERFORM BDC_FIELD USING 'ZFILM-ZLENGTH' IT_ORDERDATA-LENGTH.

* Tab Goods Receipt dari SHDB ZW4UEB1216; indikator sama dengan BDC ECC.
      PERFORM BDC_DYNPRO USING 'SAPLCOKO' '5115'.
      PERFORM BDC_FIELD USING 'BDC_OKCODE' '=+COI'.
      PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                              'SAPLCOKO                                5190SUBSCR_5115'.
      PERFORM BDC_FIELD USING 'AFPOD-UEBTK' 'X'.
      PERFORM BDC_FIELD USING 'AFPOD-LGORT' IT_ORDERDATA-STORAGE_LOCATION.

      PERFORM BDC_DYNPRO USING 'SAPLCOKO' '5115'.
      PERFORM BDC_FIELD USING 'BDC_OKCODE' '=BU'.
      PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                              'SAPLCOKO                                5900SUBSCR_5115'.
      PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                              'SAPLXCO1                                5100SSCR115'.
* End modified by William at 16.12.2026 (Unlimited overdelivery mengikuti ECC - generate by AI)
* End modified by William at 15.12.2026 (BDC COR1 berdasarkan SHDB ADB - generate by AI)

      PERFORM BDC_TRANSACTION USING 'COR1'.

      PERFORM CLOSE_GROUP.

      CLEAR: VAUFNR, FLAGS.
      SELECT SINGLE AUFK~AUFNR INTO (VAUFNR)
        FROM AUFK
        WHERE AUFK~AUFNR = IT_ORDERDATA-ORDER_NUMBER.

      IF VAUFNR IS INITIAL.

        LOOP AT MESSTAB WHERE MSGTYP = 'E' OR MSGTYP = 'I'.
          SELECT SINGLE T100~TEXT INTO (IT_DISPLAY2-MESSAGE)
            FROM T100
            WHERE T100~SPRSL = 'EN'
            AND T100~ARBGB = MESSTAB-MSGID
            AND T100~MSGNR = MESSTAB-MSGNR.
          IT_DISPLAY2-ZORDERNUMBER      = IT_ORDERDATA-ORDER_NUMBER.
          IT_DISPLAY2-ZID               = IT_ORDERDATA-ID.
          IT_DISPLAY2-ICON              = ICON_RED_LIGHT.
          IT_DISPLAY2-MATERIAL          = IT_ORDERDATA-MATERIAL.
          IT_DISPLAY2-ORDER_TYPE        = IT_ORDERDATA-ORDER_TYPE.
          IT_DISPLAY2-PLANT             = IT_ORDERDATA-PLANT.
          IT_DISPLAY2-SALES_ORDER       = IT_ORDERDATA-SALES_ORDER.
          IT_DISPLAY2-SALES_ORDER_ITEM  = IT_ORDERDATA-SALES_ORDER_ITEM.
          IT_DISPLAY2-QUANTITY          = VVQTY.
          IT_DISPLAY2-QUANTITY_UOM      = IT_ORDERDATA-QUANTITY_UOM.
          APPEND IT_DISPLAY2.
          FLAGS = 'X'.
        ENDLOOP.

      ELSE.

        LOOP AT MESSTAB WHERE MSGTYP = 'E'.
          SELECT SINGLE T100~TEXT INTO (IT_DISPLAY2-MESSAGE)
            FROM T100
            WHERE T100~SPRSL = 'EN'
            AND T100~ARBGB = MESSTAB-MSGID
            AND T100~MSGNR = MESSTAB-MSGNR.
          IT_DISPLAY2-ZORDERNUMBER      = IT_ORDERDATA-ORDER_NUMBER.
          IT_DISPLAY2-ZID               = IT_ORDERDATA-ID.
          IT_DISPLAY2-ICON              = ICON_RED_LIGHT.
          IT_DISPLAY2-MATERIAL          = IT_ORDERDATA-MATERIAL.
          IT_DISPLAY2-ORDER_TYPE        = IT_ORDERDATA-ORDER_TYPE.
          IT_DISPLAY2-PLANT             = IT_ORDERDATA-PLANT.
          IT_DISPLAY2-SALES_ORDER       = IT_ORDERDATA-SALES_ORDER.
          IT_DISPLAY2-SALES_ORDER_ITEM  = IT_ORDERDATA-SALES_ORDER_ITEM.
          IT_DISPLAY2-QUANTITY          = VVQTY.
          IT_DISPLAY2-QUANTITY_UOM      = IT_ORDERDATA-QUANTITY_UOM.
          APPEND IT_DISPLAY2.
          FLAGS = 'X'.
        ENDLOOP.

      ENDIF.


      IF FLAGS = 'X'.
        APPEND LINES OF IT_DISPLAY TO IT_DISPLAY2.
        PERFORM DISPLAY.
        LEAVE PROGRAM.
      ELSE.
        IT_DISPLAY-ZORDERNUMBER = VAUFNR.
        IT_DISPLAY-ZID = IT_ORDERDATA-ID.
        IT_DISPLAY-MESSAGE      = 'Process Order Created'.
        IT_DISPLAY-ICON         = ICON_GREEN_LIGHT.
        APPEND IT_DISPLAY.
      ENDIF.

    ENDLOOP.
    CLEAR: ZAUFNR1, ZAUFNR2.
    SORT IT_DISPLAY ASCENDING BY ZORDERNUMBER.
    READ TABLE IT_DISPLAY INDEX 1.
    ZAUFNR1 = IT_DISPLAY-ZORDERNUMBER.

    SORT IT_DISPLAY DESCENDING BY ZORDERNUMBER.
    READ TABLE IT_DISPLAY INDEX 1.
    ZAUFNR2 = IT_DISPLAY-ZORDERNUMBER.

    WAIT UP TO 1 SECONDS.
    PERFORM OPEN_GROUP.

* Modified by William at 16.12.2026 (Seleksi order persis sesuai SHDB ADB - generate by AI)
    PERFORM BDC_DYNPRO USING 'SAPLMILL_OC' '0010'.
    PERFORM BDC_FIELD USING 'BDC_CURSOR' 'MILL_OC_PRESELECT-SELID'.
    PERFORM BDC_FIELD USING 'BDC_OKCODE' '=COM1'.
    PERFORM BDC_FIELD USING 'MILL_OC_PRESELECT-WERKS' IT_ORDERDATA2-PLANT.
    PERFORM BDC_FIELD USING 'MILL_OC_PRESELECT-SELID' IT_ORDERDATA2-ORDER_TYPE.

    PERFORM BDC_DYNPRO USING 'SAPLALDB' '3000'.
    PERFORM BDC_FIELD USING 'BDC_OKCODE' '=ACPT'.
    PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                            'SAPLALDB                                3010SCREEN_HEADER'.
    PERFORM BDC_FIELD USING 'BDC_CURSOR' 'RSCSEL_255-SLOW_I(02)'.
    PERFORM BDC_FIELD USING 'RSCSEL_255-SLOW_I(01)' ZAUFNR1.
    PERFORM BDC_FIELD USING 'RSCSEL_255-SLOW_I(02)' ZAUFNR2.

    PERFORM BDC_DYNPRO USING 'SAPLMILL_OC' '0010'.
    PERFORM BDC_FIELD USING 'BDC_CURSOR' 'MILL_OC_PRESELECT-WERKS'.
    PERFORM BDC_FIELD USING 'BDC_OKCODE' '=AUSF'.
    PERFORM BDC_FIELD USING 'MILL_OC_PRESELECT-WERKS' IT_ORDERDATA2-PLANT.
    PERFORM BDC_FIELD USING 'MILL_OC_PRESELECT-SELID' IT_ORDERDATA2-ORDER_TYPE.
    PERFORM BDC_FIELD USING 'MILL_OC_PRESELECT-AUFNR1' ZAUFNR1.

    PERFORM BDC_DYNPRO USING 'SAPLMILL_OC' '0100'.
    PERFORM BDC_FIELD USING 'BDC_CURSOR' 'MILL_OC_ORDER_COMB_STRUC-VORLAGEAUFTR(01)'.
    PERFORM BDC_FIELD USING 'BDC_OKCODE' '=AUSF'.
    PERFORM BDC_FIELD USING 'MILL_OC_ORDER_COMB_STRUC-MARK(01)' 'X'.
    PERFORM BDC_FIELD USING 'MILL_OC_ORDER_COMB_STRUC-VORLAGEAUFTR(01)' 'X'.
    PERFORM BDC_FIELD USING 'MILL_OC_ORDER_COMB_STRUC-MARK(02)' 'X'.

    PERFORM BDC_DYNPRO USING 'SAPLCOKO' '5115'.
    PERFORM BDC_FIELD USING 'BDC_OKCODE' '=KOWE'.
    PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                            'SAPLCOKO                                5120SUBSCR_5115'.
    PERFORM BDC_FIELD USING 'BDC_CURSOR' 'CAUFVD-GAMNG'.

    PERFORM BDC_DYNPRO USING 'SAPLCOKO' '5115'.
    PERFORM BDC_FIELD USING 'BDC_OKCODE' '=BACK'.
    PERFORM BDC_FIELD USING 'BDC_SUBSCR'
                            'SAPLCOKO                                5190SUBSCR_5115'.
    IF IT_ORDERDATA2-UNLOADING_POINT IS INITIAL.
      PERFORM BDC_FIELD USING 'BDC_CURSOR' 'AFPOD-INSMK'.
    ELSE.
      PERFORM BDC_FIELD USING 'BDC_CURSOR' 'AFPOD-ABLAD'.
      PERFORM BDC_FIELD USING 'AFPOD-ABLAD' IT_ORDERDATA2-UNLOADING_POINT.
    ENDIF.

    PERFORM BDC_DYNPRO USING 'SAPLSPO1' '0300'.
    PERFORM BDC_FIELD USING 'BDC_OKCODE' '=YES'.
    PERFORM BDC_TRANSACTION USING 'MILL_OC'.
* End modified by William at 16.12.2026 (Seleksi order persis sesuai SHDB ADB - generate by AI)

    PERFORM CLOSE_GROUP.


*                                IT_CHAR-CHARACT     = 'ZZCODE'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-KODE_FILM.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZTREATMENT'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-TREATMENT.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZCORE'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-CORE.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZWIDTH'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-WIDTH.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZGRADE'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-GRADE.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZDERIVATIVEMS'.
*                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-DERIVATIVEMS.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZDERIVATIVESS'.
*                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-DERIVATIVESS.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZPACKING'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-PACKING.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZLABEL'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-LABEL.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZPACKINGCODE'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-PACKINGCODE.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZEXLENGTH'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-EXTRALENGTH.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZPRODLINE'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-PRODLINE.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZNOLOTTOYOBO'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-NOLOTTOYOBO.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZNOROLLTOYOBO'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-NOROLLTOYOBO.
*                                APPEND IT_CHAR.
*
*                                IT_CHAR-CHARACT     = 'ZZPOSITIONMS'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-POSITIONMS.
*                                APPEND IT_CHAR.
**
*                                IT_CHAR-CHARACT     = 'ZZPOSITIONSS'.
**                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA2-POSITIONSS.
*                                APPEND IT_CHAR.
*
*                                CLEAR VCOMBINE.
*                                SELECT SINGLE AFPO~AUFNR INTO (VCOMBINE)
*                                  FROM AFPO
*                                  WHERE AFPO~MILL_OC_AUFNR_U = IT_ORDERDATA2-ORDER_NUMBER.
*
**              LOOP AT IT_DISPLAY.
*                LOOP AT IT_ORDERDATA3 WHERE ID = IT_ORDERDATA2-ID." AND ORDER_NUMBER = IT_DISPLAY-ZORDERNUMBER.
*
*
*                       ZBATCHATTRIBUTES-VENDRBATCH = IT_ORDERDATA3-ORDER_NUMBER.
*                       CALL FUNCTION 'BAPI_BATCH_CREATE'
*                           EXPORTING
*                             MATERIAL             = IT_ORDERDATA3-MATERIAL
*                             PLANT                = IT_ORDERDATA3-PLANT
*                             BATCHATTRIBUTES      = ZBATCHATTRIBUTES
*                           IMPORTING
*                             BATCH                = VBATCH
*                           TABLES
*                             RETURN               = IT_RETURN.
*
*                       CALL FUNCTION 'DEQUEUE_ALL'.
*
*                       IF IT_RETURN-TYPE EQ 'E'.
*                             IT_DISPLAY2-VCOMBINE      = VCOMBINE.
*                             IT_DISPLAY2-ZORDERNUMBER  = IT_ORDERDATA3-ORDER_NUMBER.
*                             IT_DISPLAY2-VBATCH        = VBATCH.
*                             IT_DISPLAY2-MESSAGE       = IT_RETURN-MESSAGE.
*                             APPEND IT_DISPLAY2.
*                       ELSE.
*
*                        CALL FUNCTION 'QMSP_MATERIAL_BATCH_CLASS_READ'
*                              EXPORTING
*                                I_MATNR      = IT_ORDERDATA3-MATERIAL
*                                I_WERKS      = IT_ORDERDATA3-PLANT
*                                I_CHARG      = VBATCH
*                                I_MARA_LEVEL = 'X'
*                              IMPORTING
*                                E_CLASS      = VCLASS
*                                E_KLART      = VKLART
*                                E_OBTAB      = VOBTAB
*                                E_OBJEC      = VOBJEC.
*
*                        CALL FUNCTION 'DEQUEUE_ALL'.
*                        WAIT UP TO 1 SECONDS.
*
*                          IF VCLASS = 'ZZSRSHEET'.
*                                IT_CHAR-CHARACT     = 'ZZLENGTHSHT'.
*                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA3-LENGTH.
*                                APPEND IT_CHAR.
*                          ELSE.
*                                IT_CHAR-CHARACT     = 'ZZLENGTH'.
*                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA3-LENGTH.
*                                APPEND IT_CHAR.
*                          ENDIF.
*
*                          LOOP AT IT_CHAR.
*                              IF IT_CHAR-CHARACT     = 'ZZCODE'.
*                                IT_CHAR-VALUE_CHAR  = IT_ORDERDATA3-KODE_FILM.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZTREATMENT'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-TREATMENT.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZCORE'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-CORE.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZWIDTH'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-WIDTH.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZGRADE'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-GRADE.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZPACKING'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-PACKING.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZLABEL'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-LABEL.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZPACKINGCODE'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-PACKINGCODE.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZEXLENGTH'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-EXTRALENGTH.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZPRODLINE'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-PRODLINE.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZNOLOTTOYOBO'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA2-NOLOTTOYOBO.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZNOROLLTOYOBO'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA2-NOROLLTOYOBO.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZPOSITIONMS'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-POSITIONMS.
*                              ELSEIF IT_CHAR-CHARACT = 'ZZPOSITIONSS'.
*                                IT_CHAR-VALUE_CHAR   = IT_ORDERDATA3-POSITIONSS.
*                              ENDIF.
*                              MODIFY IT_CHAR.
*                          ENDLOOP.
*
*                          CALL FUNCTION 'BAPI_OBJCL_CHANGE'
*                              EXPORTING
*                                OBJECTKEY          = VOBJEC
*                                OBJECTTABLE        = VOBTAB
*                                CLASSNUM           = VCLASS
*                                CLASSTYPE          = VKLART
*                              TABLES
*                                ALLOCVALUESNUMNEW  = IT_NUM
*                                ALLOCVALUESCHARNEW = IT_CHAR
*                                ALLOCVALUESCURRNEW = IT_CURR
*                                RETURN             = IT_RETURN.
*
*                            CALL FUNCTION 'DEQUEUE_ALL'.
*                             READ TABLE IT_RETURN INDEX 1.
*                             IT_DISPLAY2-VCOMBINE          = VCOMBINE.
*                             IT_DISPLAY2-ZORDERNUMBER      = IT_ORDERDATA3-ORDER_NUMBER.
*                             IT_DISPLAY2-VBATCH            = VBATCH.
*                             IT_DISPLAY2-MESSAGE           = IT_RETURN-MESSAGE.
*                             IT_DISPLAY2-MATERIAL          = IT_ORDERDATA3-MATERIAL.
*                             IT_DISPLAY2-ORDER_TYPE        = IT_ORDERDATA3-ORDER_TYPE.
*                             IT_DISPLAY2-PLANT             = IT_ORDERDATA3-PLANT.
*                             IT_DISPLAY2-SALES_ORDER       = IT_ORDERDATA3-SALES_ORDER.
*                             IT_DISPLAY2-SALES_ORDER_ITEM  = IT_ORDERDATA3-SALES_ORDER_ITEM.
*                             IT_DISPLAY2-QUANTITY          = IT_ORDERDATA3-QUANTITY.
*                             IT_DISPLAY2-QUANTITY_UOM      = IT_ORDERDATA3-QUANTITY_UOM.
*                           IF IT_RETURN-TYPE EQ 'S'.
*                             IT_DISPLAY2-ICON              = ICON_GREEN_LIGHT.
*                           ELSE.
*                             IT_DISPLAY2-ICON              = ICON_RED_LIGHT.
*                           ENDIF.
*                             APPEND IT_DISPLAY2.
*
*
*                             CLEAR IT_RETURN. REFRESH IT_RETURN.
*
*
*                          CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
*                               EXPORTING
*                                 WAIT          = 'X'.
*                        ENDIF.
*                 ENDLOOP.
**               ENDLOOP.

    CLEAR VCOMBINE.
    SELECT SINGLE AFPO~AUFNR INTO (VCOMBINE)
      FROM AFPO
      WHERE AFPO~MILL_OC_AUFNR_U = IT_ORDERDATA2-ORDER_NUMBER.

    IF VCOMBINE IS INITIAL. "VALIDATION (COMBINE ORDER ERROR = LEAVE PROGRAM)

      CONCATENATE ZAUFNR1 ZAUFNR2 'Combine order FAILED' INTO IT_DISPLAY-MESSAGE.
      APPEND LINES OF IT_DISPLAY TO IT_DISPLAY2.
      PERFORM DISPLAY.
      LEAVE PROGRAM.

    ELSEIF VCOMBINE IS NOT INITIAL.

      LOOP AT IT_ORDERDATA3 WHERE ID = IT_ORDERDATA2-ID.

        CALL FUNCTION 'QMSP_MATERIAL_BATCH_CLASS_READ'
          EXPORTING
            I_MATNR      = IT_ORDERDATA3-MATERIAL
            I_WERKS      = IT_ORDERDATA3-PLANT
            I_MARA_LEVEL = 'X'
          IMPORTING
            E_CLASS      = VCLASS
            E_KLART      = VKLART
            E_OBTAB      = VOBTAB
            E_OBJEC      = VOBJEC.

        CLEAR: VCHAR.
        IF VCLASS = 'ZZSRSHEET'.
          VCHAR     = 'ZZLENGTHSHT'.
        ELSE.
          VCHAR     = 'ZZLENGTH'.
        ENDIF.


* Modified by William at 07.12.2026 (Pembuatan batch langsung via BAPI - generate by AI)
        PERFORM RUN_SLITROLL_BATCH_BAPI.
* End modified by William at 07.12.2026 (Pembuatan batch langsung via BAPI - generate by AI)
      ENDLOOP.

    ENDIF.
    CLEAR IT_DISPLAY. REFRESH IT_DISPLAY.
  ENDLOOP.

  "-- ADDED FOR AGS BY FATHIR ON 25.11.2019 - Insert SR Plan Result to AGS SQL
  REFRESH IT_AGSPLANRESULT.
  IF WERKS = 'TTE'.
    CLEAR IT_DISPLAY2.
    LOOP AT IT_DISPLAY2 WHERE ICON = ICON_GREEN_LIGHT.
      IF IT_DISPLAY2-VCOMBINE IS NOT INITIAL
         AND IT_DISPLAY2-VBATCH IS NOT INITIAL.

        CLEAR IT_AGSPLANRESULT.
        IT_AGSPLANRESULT-AUFNR = IT_DISPLAY2-VCOMBINE.
        IT_AGSPLANRESULT-CHARG = IT_DISPLAY2-VBATCH.
        APPEND IT_AGSPLANRESULT.

      ENDIF.
    ENDLOOP.

    PERFORM F_INSERTAGS_SQL TABLES IT_AGSPLANRESULT.
  ENDIF.
  "-- ADDED FOR AGS BY FATHIR ON 25.11.2019 - Insert SR Plan Result to AGS SQL

  CALL FUNCTION 'DEQUEUE_ALL'.
  PERFORM DISPLAY.

*&---------------------------------------------------------------------*
*&      Form  DISPLAY
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM DISPLAY.
*tambahan untuk ALV
  PERFORM BUILD_FIELDCATALOG.
*perform comment_build using gt_list_top_of_page[]. "NEW COMPANY

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      I_CALLBACK_PROGRAM = G_REPID
      IS_LAYOUT          = GS_LAYOUT
      IT_FIELDCAT        = GT_FIELDCAT[]
      IS_PRINT           = Y_PRINT
      I_SAVE             = G_SAVE
      IS_VARIANT         = GS_VARIANT
      IT_EVENTS          = GT_EVENTS[]
    TABLES
      T_OUTTAB           = IT_DISPLAY2
    EXCEPTIONS
      PROGRAM_ERROR      = 1
      OTHERS             = 2.

  IF SY-SUBRC <> 0.
*  message 'Sorry, Report cannot be generated' type i.
  ENDIF.
ENDFORM.                    "DISPLAY

*&---------------------------------------------------------------------*
*&      Form  build_fieldcatalog
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM BUILD_FIELDCATALOG.
  DATA: XFIELDCAT TYPE SLIS_FIELDCAT_ALV,
        N TYPE I.

  REFRESH GT_FIELDCAT.
  N = 0.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'VCOMBINE'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'Combine Order'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  XFIELDCAT-FIX_COLUMN = 'X'.
  XFIELDCAT-EMPHASIZE = 'C110'.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'ZORDERNUMBER'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'Order Number'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  XFIELDCAT-FIX_COLUMN = 'X'.
  XFIELDCAT-EMPHASIZE = 'C110'.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'VBATCH'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'Batch Number'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.


  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'MATERIAL'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'Material'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'ORDER_TYPE'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'Order Type'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'PLANT'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'Plant'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'SALES_ORDER'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'SO Number'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'SALES_ORDER_ITEM'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'SO Item'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'QUANTITY'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'Quantity'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'QUANTITY_UOM'.
  "xfieldcat-tabname  = 'IT_DETAILS'.
  XFIELDCAT-SELTEXT_M = 'UoM'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'MESSAGE'.
  XFIELDCAT-SELTEXT_M = 'Message'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

  N = N + 1.
  CLEAR XFIELDCAT.
  XFIELDCAT-FIELDNAME = 'ICON'.
  XFIELDCAT-SELTEXT_M = 'Indicator'.
*  xfieldcat-row_pos = 1.
  XFIELDCAT-COL_POS = N.
  XFIELDCAT-OUTPUTLEN = 20.
  APPEND XFIELDCAT TO GT_FIELDCAT.

ENDFORM. "build_fieldcatalog

*&---------------------------------------------------------------------*
*&      Form  layout_init
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->RS_LAYOUT  text
*----------------------------------------------------------------------*
FORM LAYOUT_INIT USING RS_LAYOUT TYPE SLIS_LAYOUT_ALV.
  RS_LAYOUT-DETAIL_POPUP = 'X'.
  RS_LAYOUT-COLWIDTH_OPTIMIZE = 'X'.
  RS_LAYOUT-ZEBRA             = 'X'.
ENDFORM.            "Layout_init

*&---------------------------------------------------------------------*
*&      Form  eventtab_build
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->RT_EVENTS  text
*----------------------------------------------------------------------*
FORM EVENTTAB_BUILD USING RT_EVENTS TYPE SLIS_T_EVENT.
  DATA : LS_EVENT TYPE SLIS_ALV_EVENT.
  CALL FUNCTION 'REUSE_ALV_EVENTS_GET'
    EXPORTING
      I_LIST_TYPE = 0
    IMPORTING
      ET_EVENTS   = RT_EVENTS.

  READ TABLE RT_EVENTS WITH KEY NAME = SLIS_EV_TOP_OF_PAGE
                            INTO LS_EVENT.

  IF SY-SUBRC = 0.
    MOVE G_TOP_OF_PAGE TO LS_EVENT-FORM.
    APPEND LS_EVENT TO RT_EVENTS.
  ENDIF.
ENDFORM.              "eventtab_build

*&---------------------------------------------------------------------*
*&      Form  comment_build
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->LT_TOP_OF_PAGE  text
*----------------------------------------------------------------------*
FORM COMMENT_BUILD USING LT_TOP_OF_PAGE TYPE SLIS_T_LISTHEADER.
  DATA: LS_LINE TYPE SLIS_LISTHEADER.

  CLEAR LS_LINE.
  REFRESH LT_TOP_OF_PAGE.
  LS_LINE-TYP = 'H'.
  LS_LINE-INFO = 'PT.Trias Sentosa, Tbk.'.
  APPEND LS_LINE TO LT_TOP_OF_PAGE.
  CLEAR LS_LINE.
  LS_LINE-TYP = 'A'.
  LS_LINE-INFO = 'Report Upload Process Order Slitroll'.
  APPEND LS_LINE TO LT_TOP_OF_PAGE.
ENDFORM.                    "comment_build

*&---------------------------------------------------------------------*
*&      Form  top_of_page
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM TOP_OF_PAGE.
  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      I_LOGO             = ' '
      IT_LIST_COMMENTARY = GT_LIST_TOP_OF_PAGE.
ENDFORM.                    "top_of_page

*&---------------------------------------------------------------------*
*&      Form  CONV_ALPHA_OUTPUT
*&---------------------------------------------------------------------*
*       text New Company
*----------------------------------------------------------------------*
FORM CONV_ALPHA_INPUT.
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = IT_ORDERDATA-SALES_ORDER
    IMPORTING
      OUTPUT = V_VBELN.
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = IT_ORDERDATA-SALES_ORDER_ITEM
    IMPORTING
      OUTPUT = V_POSNR.
ENDFORM.                    "CONV_ALPHA_OUTPUT

*&---------------------------------------------------------------------*
*&      Form  F_INSERTAGS_SQL
*&---------------------------------------------------------------------*
*       Insert planned SR data to AGS SQL database
*
*       ADDED FOR AGS BY FATHIR ON 25.11.2019
*----------------------------------------------------------------------*
*      -->PIN_CHARG  text
*      -->PIN_AUFNR  text
*----------------------------------------------------------------------*
FORM F_INSERTAGS_SQL
  TABLES PIN_PLANRESULT LIKE IT_AGSPARAM.

  RANGES: R_CHARG FOR MCHB-CHARG,
          R_AUFNR FOR AUFK-AUFNR.
  REFRESH: R_CHARG,
           R_AUFNR.
  CLEAR: R_CHARG,
         R_AUFNR.

  IF PIN_PLANRESULT[] IS NOT INITIAL.

    LOOP AT PIN_PLANRESULT.

      CLEAR R_CHARG.
      R_CHARG-SIGN = 'I'.
      R_CHARG-OPTION = 'EQ'.
      R_CHARG-LOW = PIN_PLANRESULT-CHARG.
      APPEND R_CHARG.

      CLEAR R_AUFNR.
      R_AUFNR-SIGN = 'I'.
      R_AUFNR-OPTION = 'EQ'.
      R_AUFNR-LOW = PIN_PLANRESULT-AUFNR.
      APPEND R_AUFNR.

    ENDLOOP.

* Remarked by William at 15.12.2026 (tunda pengiriman AGS di pilot ADB - generate by AI)
*    SUBMIT ZTPPI_PLANNINGDATA_AGS
*      WITH S_CHARG IN R_CHARG
*      WITH S_AUFNR IN R_AUFNR
*      AND RETURN.
* End remarked by William at 15.12.2026 (tunda pengiriman AGS di pilot ADB - generate by AI)

  ENDIF.

ENDFORM.                    "F_INSERTAGS_SQL

*&---------------------------------------------------------------------*
*&      Form  VALIDASI_TTA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM VALIDASI_TTA.
  DATA: BEGIN OF IT_DUPLICATE OCCURS 0,
        MESS           TYPE CHAR255,
        AUFNR          TYPE AUFNR,
        CHARG          TYPE CHARG_D,
        ATWRT          TYPE ATWRT,
        END OF IT_DUPLICATE.

  DATA: V_ZZNOROLLTOYOBO TYPE ATINN,
        V_CHARG          TYPE CHARG_D,
        V_ATWRT          TYPE ATWRT,
        V_ANSWER,
        V_MESS TYPE C LENGTH 150,
        V_INDEX TYPE I,
      V_INDEX2 TYPE I.

  DATA: GT_FIELDCAT TYPE SLIS_T_FIELDCAT_ALV,
        GS_FIELDCAT TYPE SLIS_FIELDCAT_ALV,
        LS_SELFIELD TYPE SLIS_SELFIELD,
        IT_EXCLUDING TYPE SLIS_T_EXTAB WITH HEADER LINE,
        IT_CHECK LIKE IT_ORDERDATA OCCURS 0 WITH HEADER LINE,
        IT_DUPLICATE2 LIKE IT_DUPLICATE OCCURS 0 WITH HEADER LINE.

  CLEAR: IT_DUPLICATE, IT_DUPLICATE2, IT_CHECK, V_ANSWER, V_MESS, V_CHARG, V_ATWRT.
  REFRESH: IT_DUPLICATE, IT_DUPLICATE2, IT_CHECK.

  SELECT SINGLE ATINN INTO V_ZZNOROLLTOYOBO FROM CABN WHERE ATNAM EQ 'ZZNOROLLTOYOBO'.

  LOOP AT IT_ORDERDATA.
    CLEAR: V_CHARG, V_ATWRT.

    SELECT SINGLE CHARG ATWRT
     INTO (V_CHARG, V_ATWRT)
     FROM MCH1
     JOIN AUSP ON AUSP~OBJEK EQ MCH1~CUOBJ_BM
    WHERE AUSP~ATWRT = IT_ORDERDATA-NOROLLTOYOBO
      AND MCH1~FVDT1 = '00000000'
      AND AUSP~KLART = '023'
      AND AUSP~MAFID = 'O'
      AND AUSP~ATINN = V_ZZNOROLLTOYOBO.

    IF V_CHARG IS NOT INITIAL.
      IT_DUPLICATE-AUFNR = IT_ORDERDATA-ORDER_NUMBER.
      IT_DUPLICATE-CHARG = V_CHARG.
      IT_DUPLICATE-ATWRT = V_ATWRT.
      APPEND IT_DUPLICATE.
      CLEAR IT_DUPLICATE.
    ENDIF.
  ENDLOOP.


  LOOP AT IT_DUPLICATE.
    CONCATENATE 'No Roll Toyobo' IT_DUPLICATE-ATWRT 'telah digunakan pada batch:' IT_DUPLICATE-CHARG INTO IT_DUPLICATE-MESS SEPARATED BY SPACE.

    MODIFY IT_DUPLICATE.
    CLEAR IT_DUPLICATE.
  ENDLOOP.

  IT_CHECK[] = IT_ORDERDATA[].

  LOOP AT IT_ORDERDATA.
    LOOP AT IT_CHECK WHERE NOROLLTOYOBO EQ IT_ORDERDATA-NOROLLTOYOBO AND ORDER_NUMBER NE IT_ORDERDATA-ORDER_NUMBER.
      CONCATENATE 'No Roll Toyobo' IT_ORDERDATA-NOROLLTOYOBO 'telah digunakan pada Order:' IT_ORDERDATA-ORDER_NUMBER INTO IT_DUPLICATE2-MESS SEPARATED BY SPACE.

      IT_DUPLICATE2-AUFNR = IT_ORDERDATA-ORDER_NUMBER.
      IT_DUPLICATE2-ATWRT = IT_ORDERDATA-NOROLLTOYOBO.

      APPEND IT_DUPLICATE2.
      CLEAR IT_DUPLICATE2.

      IF IT_CHECK-ORDER_NUMBER NE IT_ORDERDATA-ORDER_NUMBER.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

  APPEND LINES OF IT_DUPLICATE2 TO IT_DUPLICATE.

  IF IT_DUPLICATE[] IS NOT INITIAL.
    CLEAR: V_INDEX, V_INDEX2.

    IT_DUPLICATE-MESS = ''.
    APPEND IT_DUPLICATE.
    CLEAR IT_DUPLICATE.

    IT_DUPLICATE-MESS = 'Tetap dilanjutkan...?'.
    APPEND IT_DUPLICATE.
    CLEAR IT_DUPLICATE.

    DESCRIBE TABLE IT_DUPLICATE LINES V_INDEX.

    V_INDEX2 = V_INDEX + 3.

    CLEAR: GS_FIELDCAT, GT_FIELDCAT, LS_SELFIELD, IT_EXCLUDING.
    REFRESH: GT_FIELDCAT, IT_EXCLUDING.

    GS_FIELDCAT-FIELDNAME = 'MESS'.
    GS_FIELDCAT-SELTEXT_M = 'Message'.
    GS_FIELDCAT-OUTPUTLEN = 98.
    APPEND GS_FIELDCAT TO GT_FIELDCAT.

    V_INDEX2 = V_INDEX + 6.

    APPEND '&OUP'  TO IT_EXCLUDING.
    APPEND '&ODN'  TO IT_EXCLUDING.
    APPEND '&OL0'  TO IT_EXCLUDING.
    APPEND '&ILT'  TO IT_EXCLUDING.
    APPEND '%SC'   TO IT_EXCLUDING.
    APPEND '%SC+'  TO IT_EXCLUDING.
    APPEND '&ETA'  TO IT_EXCLUDING.

    CALL FUNCTION 'REUSE_ALV_POPUP_TO_SELECT'
      EXPORTING
        I_TITLE                 = 'Warning...!!'
        I_SELECTION             = 'X'
        I_ALLOW_NO_SELECTION    = 'X'
        I_ZEBRA                 = ''
        I_SCREEN_START_COLUMN   = 30
        I_SCREEN_START_LINE     = V_INDEX
        I_SCREEN_END_COLUMN     = 130
        I_SCREEN_END_LINE       = V_INDEX2
        IT_FIELDCAT             = GT_FIELDCAT
        I_TABNAME               = 'A'
        IT_EXCLUDING            = IT_EXCLUDING[]
        I_CALLBACK_USER_COMMAND = 'USER_COMMAND'
      IMPORTING
        ES_SELFIELD             = LS_SELFIELD
      TABLES
        T_OUTTAB                = IT_DUPLICATE
      EXCEPTIONS
        PROGRAM_ERROR           = 1
        OTHERS                  = 2.

    IF SY-XCODE EQ '&AC1'.
      LOOP AT IT_ORDERDATA.
        READ TABLE IT_DUPLICATE WITH KEY AUFNR = IT_ORDERDATA-ORDER_NUMBER.
        IF SY-SUBRC EQ 0.
          IT_DISPLAY2-MESSAGE       = IT_DUPLICATE-MESS.
        ELSE.
          IT_DISPLAY2-MESSAGE       = 'Action cancelled by user'.
        ENDIF.

        IT_DISPLAY2-ZORDERNUMBER  = IT_ORDERDATA-ORDER_NUMBER.
        IT_DISPLAY2-MATERIAL      = IT_ORDERDATA-MATERIAL.
        IT_DISPLAY2-ORDER_TYPE    = IT_ORDERDATA-ORDER_TYPE.
        IT_DISPLAY2-PLANT         = IT_ORDERDATA-PLANT.
        IT_DISPLAY2-QUANTITY      = IT_ORDERDATA-QUANTITY.
        IT_DISPLAY2-QUANTITY_UOM  = IT_ORDERDATA-QUANTITY_UOM.
        IT_DISPLAY2-ICON          = ICON_RED_LIGHT.

        APPEND IT_DISPLAY2.
      ENDLOOP.

      PERFORM DISPLAY.
      LEAVE LIST-PROCESSING.
    ENDIF.
  ENDIF.
ENDFORM.                    "VALIDASI_TTA

* Added by William at 07.12.2026 (Adapter BAPI batch untuk pilot - generate by AI)
* Added by William at 07.12.2026 (Adapter BAPI batch untuk pilot - generate by AI)
TYPES: TY_SLITROLL_BAPI_RETURN TYPE STANDARD TABLE OF BAPIRET2
                               WITH DEFAULT KEY,
       TY_SLITROLL_BAPI_CHAR   TYPE STANDARD TABLE OF BAPI1003_ALLOC_VALUES_CHAR
                               WITH DEFAULT KEY,
       TY_SLITROLL_BAPI_NUM    TYPE STANDARD TABLE OF BAPI1003_ALLOC_VALUES_NUM
                               WITH DEFAULT KEY,
       TY_SLITROLL_BAPI_CURR   TYPE STANDARD TABLE OF BAPI1003_ALLOC_VALUES_CURR
                               WITH DEFAULT KEY.

*---------------------------------------------------------------------*
* Siapkan batch dengan nomor internal dan simpan nomor order asal
* sebagai vendor batch, sesuai isian Licha pada alur MSC1.
* USING material, plant, nomor order asal, dan atribut batch.
* CHANGING nomor batch dan seluruh pesan BAPI.
* Pemanggil memiliki LUW dan memeriksa pesan sebelum commit.
*---------------------------------------------------------------------*
FORM CREATE_SLITROLL_BATCH_BAPI
  USING    IV_MATERIAL TYPE BAPIBATCHKEY-MATERIAL_LONG
           IV_PLANT    TYPE BAPIBATCHKEY-PLANT
           IV_ORDER    TYPE AUFNR
           IS_ATTRS    TYPE BAPIBATCHATT
  CHANGING CV_BATCH    TYPE BAPIBATCHKEY-BATCH
           CT_RETURN   TYPE TY_SLITROLL_BAPI_RETURN.

  DATA: LS_ATTRS TYPE BAPIBATCHATT,
        LS_CONTROL TYPE BAPIBATCHCTRL.

  CLEAR: CV_BATCH, CT_RETURN.
  LS_ATTRS = IS_ATTRS.
  LS_ATTRS-VENDRBATCH = IV_ORDER.
* Modified by William at 16.12.2026 (Link klasifikasi batch standar - generate by AI)
* Minta pembuatan link objek klasifikasi oleh API batch, tanpa commit internal.
  LS_CONTROL-NOCOMMIT = ABAP_TRUE.
  LS_CONTROL-DOCLASSIFY = ABAP_TRUE.
* End modified by William at 16.12.2026 (Link klasifikasi batch standar - generate by AI)

  CALL FUNCTION 'BAPI_BATCH_CREATE'
    EXPORTING
      MATERIAL_LONG      = IV_MATERIAL
      PLANT              = IV_PLANT
      BATCHATTRIBUTES    = LS_ATTRS
      BATCHCONTROLFIELDS = LS_CONTROL
    IMPORTING
      BATCH           = CV_BATCH
    TABLES
      RETURN          = CT_RETURN.

ENDFORM.

*---------------------------------------------------------------------*
* Simpan nilai klasifikasi pada batch yang sudah diidentifikasi.
* USING key objek SAP, tabel objek, class, class type, dan nilai lengkap
* per tipe karakteristik. Pemanggil menyusun key sesuai batch level.
* CHANGING seluruh pesan BAPI. Pemanggil memiliki commit atau rollback.
*---------------------------------------------------------------------*
FORM CLASSIFY_SLITROLL_BATCH_BAPI
  USING    IV_OBJECTKEY   TYPE BAPI1003_KEY-OBJECT_LONG
           IV_OBJECTTABLE TYPE BAPI1003_KEY-OBJECTTABLE
           IV_CLASSNUM    TYPE BAPI1003_KEY-CLASSNUM
           IV_CLASSTYPE   TYPE BAPI1003_KEY-CLASSTYPE
           IT_CHAR        TYPE TY_SLITROLL_BAPI_CHAR
           IT_NUM         TYPE TY_SLITROLL_BAPI_NUM
           IT_CURR        TYPE TY_SLITROLL_BAPI_CURR
  CHANGING CT_RETURN      TYPE TY_SLITROLL_BAPI_RETURN.

  DATA: LT_CHAR TYPE TY_SLITROLL_BAPI_CHAR,
        LT_NUM  TYPE TY_SLITROLL_BAPI_NUM,
        LT_CURR TYPE TY_SLITROLL_BAPI_CURR.

  CLEAR CT_RETURN.
  LT_CHAR = IT_CHAR.
  LT_NUM  = IT_NUM.
  LT_CURR = IT_CURR.

* Modified by William at 16.12.2026 (Isi klasifikasi batch yang sudah dibuat - generate by AI)
* Batch API membentuk assignment class; isi nilainya melalui API change.
  CALL FUNCTION 'BAPI_OBJCL_CHANGE'
    EXPORTING
      OBJECTKEY_LONG     = IV_OBJECTKEY
      OBJECTTABLE        = IV_OBJECTTABLE
      CLASSNUM           = IV_CLASSNUM
      CLASSTYPE          = IV_CLASSTYPE
    TABLES
      ALLOCVALUESCHARNEW = LT_CHAR
      ALLOCVALUESNUMNEW  = LT_NUM
      ALLOCVALUESCURRNEW = LT_CURR
      RETURN             = CT_RETURN.
* End modified by William at 16.12.2026 (Isi klasifikasi batch yang sudah dibuat - generate by AI)

ENDFORM.
* End added by William at 07.12.2026 (Adapter BAPI batch untuk pilot - generate by AI)
* End added by William at 07.12.2026 (Adapter BAPI batch untuk pilot - generate by AI)

* Added by William at 07.12.2026 (Pembuatan dan klasifikasi batch pilot - generate by AI)
*---------------------------------------------------------------------*
* Buat batch untuk baris upload aktif, lalu simpan klasifikasi kelas 023.
* Hasilnya ditambahkan langsung ke ALV agar kegagalan setelah commit
* tetap menunjukkan order combination dan nomor batch untuk pemulihan.
*---------------------------------------------------------------------*
FORM RUN_SLITROLL_BATCH_BAPI.
  TYPES: BEGIN OF TY_INPUT,
           NAME TYPE CABN-ATNAM,
           VALUE TYPE STRING,
         END OF TY_INPUT.
  DATA: LT_INPUT TYPE STANDARD TABLE OF TY_INPUT,
        LS_INPUT TYPE TY_INPUT,
        LT_META TYPE STANDARD TABLE OF CABN,
        LS_META TYPE CABN,
        LT_CHAR TYPE TY_SLITROLL_BAPI_CHAR,
        LS_CHAR LIKE LINE OF LT_CHAR,
        LT_NUM TYPE TY_SLITROLL_BAPI_NUM,
        LS_NUM LIKE LINE OF LT_NUM,
        LT_CURR TYPE TY_SLITROLL_BAPI_CURR,
        LT_RETURN TYPE TY_SLITROLL_BAPI_RETURN,
        LS_RETURN TYPE BAPIRET2,
        LS_ATTRS TYPE BAPIBATCHATT,
        LV_MESSAGE TYPE BAPIRET2-MESSAGE,
        LV_BATCH TYPE BAPIBATCHKEY-BATCH,
        LV_KEY TYPE BAPI1003_KEY-OBJECT_LONG,
        LT_OBJECT_KEYS TYPE STANDARD TABLE OF BAPI1003_OBJECT_KEYS WITH EMPTY KEY,
        LV_TABLE TYPE BAPI1003_KEY-OBJECTTABLE,
        LV_CLASS TYPE BAPI1003_KEY-CLASSNUM,
        LV_TYPE TYPE BAPI1003_KEY-CLASSTYPE,
        LV_ORDER TYPE AUFNR,
        LV_MATERIAL TYPE BAPIBATCHKEY-MATERIAL_LONG,
        LV_PLANT TYPE BAPIBATCHKEY-PLANT,
        LV_ROLL_QUANTITY TYPE AFKO-GAMNG,
        LV_ORDER_UOM TYPE AFKO-GMEIN.

  CLEAR IT_DISPLAY2.
  IT_DISPLAY2-VCOMBINE = VCOMBINE.
  IT_DISPLAY2-ZORDERNUMBER = IT_ORDERDATA3-ORDER_NUMBER.
  IT_DISPLAY2-MATERIAL = IT_ORDERDATA3-MATERIAL.
  IT_DISPLAY2-ORDER_TYPE = IT_ORDERDATA3-ORDER_TYPE.
  IT_DISPLAY2-PLANT = IT_ORDERDATA3-PLANT.
  IT_DISPLAY2-SALES_ORDER = IT_ORDERDATA3-SALES_ORDER.
  IT_DISPLAY2-SALES_ORDER_ITEM = IT_ORDERDATA3-SALES_ORDER_ITEM.
  IT_DISPLAY2-QUANTITY = IT_ORDERDATA3-QUANTITY.
  IT_DISPLAY2-QUANTITY_UOM = IT_ORDERDATA3-QUANTITY_UOM.
  IT_DISPLAY2-ICON = ICON_RED_LIGHT.

  IF VCLASS IS INITIAL OR VKLART <> '023' OR VOBTAB <> 'MCH1'.
    IF VCLASS IS INITIAL.
      MESSAGE E503(CL) WITH VKLART VCLASS INTO IT_DISPLAY2-MESSAGE.
    ELSE.
      MESSAGE E627(CL) WITH VKLART INTO IT_DISPLAY2-MESSAGE.
    ENDIF.
    APPEND IT_DISPLAY2.
    RETURN.
  ENDIF.

  LS_INPUT-NAME = 'ZZCODE'.
  LS_INPUT-VALUE = IT_ORDERDATA3-KODE_FILM.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZTREATMENT'.
  LS_INPUT-VALUE = IT_ORDERDATA3-TREATMENT.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZCORE'.
  LS_INPUT-VALUE = IT_ORDERDATA3-CORE.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZWIDTH'.
  LS_INPUT-VALUE = IT_ORDERDATA3-WIDTH.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZGRADE'.
  LS_INPUT-VALUE = IT_ORDERDATA3-GRADE.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZDERIVATIVEMS'.
  LS_INPUT-VALUE = IT_ORDERDATA3-DERIVATIVEMS.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZDERIVATIVESS'.
  LS_INPUT-VALUE = IT_ORDERDATA3-DERIVATIVESS.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZPACKING'.
  LS_INPUT-VALUE = IT_ORDERDATA3-PACKING.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZLABEL'.
  LS_INPUT-VALUE = IT_ORDERDATA3-LABEL.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZPACKINGCODE'.
  LS_INPUT-VALUE = IT_ORDERDATA3-PACKINGCODE.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZEXLENGTH'.
  LS_INPUT-VALUE = IT_ORDERDATA3-EXTRALENGTH.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZPRODLINE'.
  LS_INPUT-VALUE = IT_ORDERDATA3-PRODLINE.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZNOLOTTOYOBO'.
  LS_INPUT-VALUE = IT_ORDERDATA3-NOLOTTOYOBO.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZNOROLLTOYOBO'.
  LS_INPUT-VALUE = IT_ORDERDATA3-NOROLLTOYOBO.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZPOSITIONMS'.
  LS_INPUT-VALUE = IT_ORDERDATA3-POSITIONMS.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZPOSITIONSS'.
  LS_INPUT-VALUE = IT_ORDERDATA3-POSITIONSS.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = VCHAR.
  LS_INPUT-VALUE = IT_ORDERDATA3-LENGTH.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZALIAS'.
  LS_INPUT-VALUE = IT_ORDERDATA3-ZZALIAS.
  APPEND LS_INPUT TO LT_INPUT.
  LS_INPUT-NAME = 'ZZTYBCOMBINATIONNO'.
  LS_INPUT-VALUE = IT_ORDERDATA3-ZZCOMBNO.
  APPEND LS_INPUT TO LT_INPUT.
* Added by William at 16.12.2026 (Jumlah roll dari process order - generate by AI)
* Kelas roll BOPP memerlukan jumlah roll untuk dependency luas dan KG/M2.
* Gunakan quantity order yang sudah tersimpan, bukan faktor konversi hardcode.
* Unit ROL/PAK mengikuti kondisi dependency ECC; kelas lain tidak diubah.
  IF VCLASS = 'ZZSRBOPP'.
    SELECT SINGLE GAMNG GMEIN FROM AFKO
      INTO (LV_ROLL_QUANTITY, LV_ORDER_UOM)
      WHERE AUFNR = IT_ORDERDATA3-ORDER_NUMBER.
    IF SY-SUBRC = 0 AND LV_ROLL_QUANTITY > 0 AND
       ( LV_ORDER_UOM = 'ROL' OR LV_ORDER_UOM = 'PAK' ).
      LS_INPUT-NAME = 'ZZNUMBEROFROLL'.
      LS_INPUT-VALUE = |{ LV_ROLL_QUANTITY NUMBER = RAW }|.
      APPEND LS_INPUT TO LT_INPUT.
    ENDIF.
  ENDIF.
* End added by William at 16.12.2026 (Jumlah roll dari process order - generate by AI)
  DELETE LT_INPUT WHERE VALUE IS INITIAL.
  IF LT_INPUT IS NOT INITIAL.
    SELECT ATNAM ATFOR MSEHI FROM CABN
      INTO CORRESPONDING FIELDS OF TABLE LT_META
      FOR ALL ENTRIES IN LT_INPUT
      WHERE ATNAM = LT_INPUT-NAME AND ADZHL = '0000'.
  ENDIF.
  LOOP AT LT_INPUT INTO LS_INPUT.
    READ TABLE LT_META INTO LS_META WITH KEY ATNAM = LS_INPUT-NAME.
    IF SY-SUBRC <> 0.
      MESSAGE E003(C1) WITH LS_INPUT-NAME INTO LV_MESSAGE.
      EXIT.
    ENDIF.
    CASE LS_META-ATFOR.
      WHEN 'CHAR'.
        CLEAR LS_CHAR.
        LS_CHAR-CHARACT = LS_INPUT-NAME.
        LS_CHAR-VALUE_CHAR = LS_INPUT-VALUE.
        APPEND LS_CHAR TO LT_CHAR.
      WHEN 'NUM'.
        CLEAR LS_NUM.
        LS_NUM-CHARACT = LS_INPUT-NAME.
        LS_NUM-UNIT_FROM = LS_META-MSEHI.
        TRY.
            LS_NUM-VALUE_FROM = LS_INPUT-VALUE.
          CATCH CX_SY_CONVERSION_NO_NUMBER CX_SY_CONVERSION_OVERFLOW.
            MESSAGE E679(CL) WITH LS_INPUT-VALUE LS_META-ATFOR
              INTO LV_MESSAGE.
            EXIT.
        ENDTRY.
        APPEND LS_NUM TO LT_NUM.
      WHEN OTHERS.
        MESSAGE E056(CL) WITH LS_INPUT-NAME INTO LV_MESSAGE.
        EXIT.
    ENDCASE.
  ENDLOOP.
  IF LV_MESSAGE IS NOT INITIAL.
    IT_DISPLAY2-MESSAGE = LV_MESSAGE.
    APPEND IT_DISPLAY2.
    RETURN.
  ENDIF.

  LV_MATERIAL = IT_ORDERDATA3-MATERIAL.
  LV_PLANT = IT_ORDERDATA3-PLANT.
  LV_ORDER = IT_ORDERDATA3-ORDER_NUMBER.
  PERFORM CREATE_SLITROLL_BATCH_BAPI USING LV_MATERIAL LV_PLANT LV_ORDER LS_ATTRS
    CHANGING LV_BATCH LT_RETURN.
  PERFORM SLITROLL_BAPI_ERROR USING LT_RETURN CHANGING LV_MESSAGE.
  IF LV_MESSAGE IS NOT INITIAL OR LV_BATCH IS INITIAL.
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    IF LV_MESSAGE IS INITIAL.
      MESSAGE E879(NF) WITH LV_BATCH LV_MATERIAL LV_PLANT INTO LV_MESSAGE.
    ENDIF.
    IT_DISPLAY2-MESSAGE = LV_MESSAGE.
    APPEND IT_DISPLAY2.
    RETURN.
  ENDIF.

* Modified by William at 16.12.2026 (Object key S/4 dan satu LUW batch - generate by AI)
  LV_TABLE = VOBTAB.
  LT_OBJECT_KEYS = VALUE #(
    ( KEY_FIELD = 'MATNR' VALUE_INT_LONG = LV_MATERIAL )
    ( KEY_FIELD = 'CHARG' VALUE_INT_LONG = LV_BATCH ) ).
  CLEAR LT_RETURN.
  CALL FUNCTION 'BAPI_OBJCL_CONCATENATEKEY'
    EXPORTING
      OBJECTTABLE        = LV_TABLE
    IMPORTING
      OBJECTKEY_CONC_LONG = LV_KEY
    TABLES
      OBJECTKEYTABLE     = LT_OBJECT_KEYS
      RETURN             = LT_RETURN.
  PERFORM SLITROLL_BAPI_ERROR USING LT_RETURN CHANGING LV_MESSAGE.
  IF LV_MESSAGE IS NOT INITIAL OR LV_KEY IS INITIAL.
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    IF LV_MESSAGE IS INITIAL.
      LV_MESSAGE = 'SAP tidak mengembalikan object key klasifikasi batch'.
    ENDIF.
    IT_DISPLAY2-MESSAGE = LV_MESSAGE.
    APPEND IT_DISPLAY2.
    RETURN.
  ENDIF.
* End modified by William at 16.12.2026 (Object key S/4 dan satu LUW batch - generate by AI)
  LV_CLASS = VCLASS.
  LV_TYPE = VKLART.
  PERFORM CLASSIFY_SLITROLL_BATCH_BAPI
    USING LV_KEY LV_TABLE LV_CLASS LV_TYPE LT_CHAR LT_NUM LT_CURR
    CHANGING LT_RETURN.
  PERFORM SLITROLL_BAPI_ERROR USING LT_RETURN CHANGING LV_MESSAGE.
  IF LV_MESSAGE IS NOT INITIAL.
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    IT_DISPLAY2-MESSAGE = LV_MESSAGE.
    APPEND IT_DISPLAY2.
    RETURN.
  ENDIF.

  CLEAR LS_RETURN.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
    EXPORTING WAIT = 'X'
    IMPORTING RETURN = LS_RETURN.
  IF LS_RETURN-TYPE CA 'AEX' AND LS_RETURN-TYPE IS NOT INITIAL.
    IT_DISPLAY2-MESSAGE = LS_RETURN-MESSAGE.
  ELSE.
    IT_DISPLAY2-VBATCH = LV_BATCH.
    WERKS = LV_PLANT.
    IT_DISPLAY2-ICON = ICON_GREEN_LIGHT.
    IT_DISPLAY2-MESSAGE = 'Saving changes to assignments'.
  ENDIF.
  APPEND IT_DISPLAY2.
ENDFORM.

*---------------------------------------------------------------------*
* Ambil pesan pertama yang menghalangi commit dari hasil BAPI.
*---------------------------------------------------------------------*
FORM SLITROLL_BAPI_ERROR USING IT_RETURN TYPE TY_SLITROLL_BAPI_RETURN
                         CHANGING CV_MESSAGE TYPE BAPIRET2-MESSAGE.
  DATA LS_RETURN TYPE BAPIRET2.
  DATA LV_MESSAGE TYPE BAPIRET2-MESSAGE.
  CLEAR CV_MESSAGE.
  LOOP AT IT_RETURN INTO LS_RETURN
    WHERE TYPE = 'A' OR TYPE = 'E' OR TYPE = 'X'.
    CLEAR LV_MESSAGE.
    SELECT SINGLE TEXT INTO LV_MESSAGE FROM T100
      WHERE SPRSL = 'EN' AND ARBGB = LS_RETURN-ID
        AND MSGNR = LS_RETURN-NUMBER.
    IF LV_MESSAGE IS INITIAL.
      LV_MESSAGE = LS_RETURN-MESSAGE.
    ENDIF.
    IF CV_MESSAGE IS INITIAL.
      CV_MESSAGE = LV_MESSAGE.
    ENDIF.
    " CL117 hanya memuat konteks batch. Dahulukan pesan penyebab.
    IF LS_RETURN-ID <> 'CL' OR LS_RETURN-NUMBER <> '117'.
      CV_MESSAGE = LV_MESSAGE.
      EXIT.
    ENDIF.
  ENDLOOP.
ENDFORM.
* End added by William at 07.12.2026 (Pembuatan dan klasifikasi batch pilot - generate by AI)
