*&---------------------------------------------------------------------*
*&  Include           ZPPR_JR_DAILY_F01
*&---------------------------------------------------------------------*


*&---------------------------------------------------------------------*
*&      Form  GET_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GET_DATA.


  DATA: LV_CONFIRMATION_WARNING TYPE C,
        LV_GROUP_WARNING TYPE C.


  DATA: V_BUDAT_TEMP LIKE V_BUDAT OCCURS 0 WITH HEADER LINE.
  DATA: V_DATE1 LIKE MKPF-BUDAT, V_DATE2 LIKE MKPF-BUDAT.
  DATA : V_COUNT TYPE I.

  DATA L_EX_REF TYPE REF TO CX_ROOT.
  DATA: MSG_TEXT TYPE STRING.

  DATA: V_AUFNR_TMP LIKE AUFK-AUFNR.

  CLEAR : ITAB.
  REFRESH : ITAB.

  V_BUDAT_TEMP[] = V_BUDAT[].
  V_BUDAT-SIGN = 'I'.
  V_BUDAT-OPTION = 'EQ'.
  CLEAR: V_BUDAT-HIGH.
  LOOP AT V_BUDAT_TEMP WHERE OPTION = 'BT'.
    V_DATE1 = V_BUDAT_TEMP-LOW.
    V_DATE2 = V_BUDAT_TEMP-HIGH.

    WHILE V_DATE1 <= V_DATE2.
      V_BUDAT-LOW = V_DATE1.
      APPEND V_BUDAT.
      V_DATE1 = V_DATE1 + 1.
    ENDWHILE.
  ENDLOOP.

  DELETE V_BUDAT WHERE OPTION = 'BT'.
  CLEAR: V_BUDAT_TEMP.
  REFRESH: V_BUDAT_TEMP.

  V_COUNT = LINES( V_BUDAT ).

  READ TABLE V_MATNR WITH KEY OPTION = 'BT'.
  IF SY-SUBRC = 0.
    IF V_COUNT > 31.
      MESSAGE 'Parameter Material dalam RANGE, tanggal Tidak Boleh Lebih Dari 31 Hari' TYPE 'I'.
      STOP.
    ENDIF.
  ELSE.
    IF V_MATNR[] IS INITIAL.
      IF V_COUNT > 31.
        MESSAGE 'Parameter Material kosong, tanggal Tidak Boleh Lebih Dari 31 Hari' TYPE 'I'.
        STOP.
      ENDIF.
    ENDIF.
  ENDIF.


  SELECT
    MKPF~BUDAT
    MKPF~CPUTM
    AUFM~MBLNR
    AUFM~CHARG
    AUFM~LGORT
    AUFM~MENGE
    AUFM~MATNR
    AUFM~AUFNR
    AUFM~WERKS
*    AUFK~AUART AS ZLINE
    INTO TABLE ITAB
    FROM MKPF
    JOIN AUFM ON AUFM~MBLNR = MKPF~MBLNR
    JOIN MARA ON MARA~MATNR = AUFM~MATNR
*    JOIN AUFK ON AUFK~AUFNR = AUFM~AUFNR
      WHERE AUFM~MATNR IN V_MATNR
      AND AUFM~WERKS IN V_WERKS
      AND MARA~MATKL IN V_MATKL
      AND AUFM~LGORT IN V_LGORT
      AND MKPF~BUDAT IN V_BUDAT
      AND AUFM~BWART EQ '101'.

  SORT ITAB BY AUFNR.
  CLEAR: V_AUFNR_TMP.
  LOOP AT ITAB.
    IF V_AUFNR_TMP = ITAB-AUFNR.
      CONTINUE.
    ENDIF.
    SELECT SINGLE AUART INTO ITAB-ZLINE FROM AUFK WHERE AUFNR = ITAB-AUFNR.
    MODIFY ITAB TRANSPORTING ZLINE WHERE AUFNR = ITAB-AUFNR.
    V_AUFNR_TMP = ITAB-AUFNR.
  ENDLOOP.

  DELETE ITAB WHERE
  ZLINE NE 'ZP01'
  AND ZLINE NE 'ZP02'
  AND ZLINE NE 'ZP03'
  AND ZLINE NE 'ZP04'
  AND ZLINE NE 'ZP05'
  AND ZLINE NE 'ZP06'
  AND ZLINE NE 'ZP07'
  AND ZLINE NE 'ZP08'
  AND ZLINE NE 'ZP09'
  AND ZLINE NE 'ZP10'
  AND ZLINE NE 'ZP11'
  AND ZLINE NE 'ZP12'     "ADD FOR EXLAM 21.01.2019 - ADD ORDER TYPE ZP12
  AND ZLINE NE 'ZTR1'
  AND ZLINE NE 'ZTR2'
  AND ZLINE NE 'ZTR3'
  AND ZLINE NE 'ZTR4'
  AND ZLINE NE 'ZTR5'
  AND ZLINE NE 'ZTR6'
  AND ZLINE NE 'ZTR7'     "ADD FOR EXLAM 21.01.2019 - ADD ORDER TYPE ZTR7
  AND ZLINE NE 'ZP90'.


  ITAB-ZLINE = ''.
  MODIFY ITAB TRANSPORTING ZLINE WHERE ZLINE NE ''.

*---
  DATA: BEGIN OF IT_SMBLN OCCURS 0,
        MBLNR LIKE MSEG-MBLNR,
        SMBLN LIKE MSEG-MBLNR,
        SGTXT LIKE MSEG-SGTXT,
        END OF IT_SMBLN.

  IF ITAB[] IS INITIAL.
    MESSAGE 'Data tidak ditemukan..!' TYPE 'I'.
    STOP.
  ENDIF.

  SELECT MBLNR SMBLN SGTXT INTO TABLE IT_SMBLN FROM MSEG
    FOR ALL ENTRIES IN ITAB WHERE SMBLN = ITAB-MBLNR.

  SORT ITAB BY MBLNR.
  LOOP AT IT_SMBLN.
    DELETE ITAB WHERE MBLNR = IT_SMBLN-SMBLN.
  ENDLOOP.

  REFRESH IT_SMBLN.
  SELECT MBLNR SMBLN SGTXT INTO TABLE IT_SMBLN FROM MSEG
    FOR ALL ENTRIES IN ITAB WHERE MBLNR = ITAB-MBLNR.

  SORT ITAB BY MBLNR.
  LOOP AT IT_SMBLN.
    IF IT_SMBLN-SGTXT = ''.
      CONTINUE.
    ENDIF.

    CLEAR: V_TEMP1, V_TEMP2.
    SPLIT IT_SMBLN-SGTXT AT '-' INTO V_TEMP1 V_TEMP2.
    CONDENSE V_TEMP1 NO-GAPS.
    CONDENSE V_TEMP2 NO-GAPS.

    TRY.
        V_LENGTH1 = V_TEMP1.

      CATCH CX_SY_CONVERSION_NO_NUMBER INTO L_EX_REF.
        MSG_TEXT = L_EX_REF->GET_TEXT( ).
        CONCATENATE IT_SMBLN-MBLNR MSG_TEXT INTO MSG_TEXT SEPARATED BY ': '.
        MESSAGE MSG_TEXT TYPE 'I'.
        STOP.
    ENDTRY.

    V_LENGTH1 = V_TEMP1.
    IF V_LENGTH1 <> 0.
      WRITE V_LENGTH1 TO ITAB-ZLENGTH.
    ELSE.
      ITAB-ZLENGTH = ''.
    ENDIF.

    WRITE V_TEMP2 TO ITAB-ZCONV.
    MODIFY ITAB TRANSPORTING ZLENGTH ZCONV WHERE MBLNR = IT_SMBLN-MBLNR.
  ENDLOOP.
  REFRESH: IT_SMBLN.
*-----

  LOOP AT ITAB ASSIGNING <FS_ITAB>.

*   Konfirmasi + Shift + Group: lihat FORM F_SHIFT_PRODUKSI_2027
    PERFORM F_SHIFT_PRODUKSI_2027 CHANGING <FS_ITAB> V_NIK
                                           LV_CONFIRMATION_WARNING
                                           LV_GROUP_WARNING.

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
      EXPORTING
        INPUT  = V_NIK
      IMPORTING
        OUTPUT = <FS_ITAB>-PERNR.


    "- Storage Location
    SELECT SINGLE MSEG~LGORT
      INTO <FS_ITAB>-LGORT
      FROM MSEG
      WHERE MSEG~CHARG = <FS_ITAB>-CHARG.


    "- Characteristic
    IF <FS_ITAB>-CHARG NE ''.
      CLEAR : IT_CHAR.
      REFRESH : IT_CHAR.
      CALL FUNCTION 'ZCHARACTERISTICS_ZPP011'
        EXPORTING
          I_VAL_MATNR  = <FS_ITAB>-MATNR
          I_VAL_CHARGE = <FS_ITAB>-CHARG
        TABLES
          T_VAL_TAB    = IT_CHAR
        EXCEPTIONS
          NO_OBJECT    = 1
          NO_VALUES    = 2.

      IF SY-SUBRC EQ '0'.
        "- Width
        READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZWIDTH' ASSIGNING <FS_CHAR>.
        IF SY-SUBRC = 0.
          MOVE <FS_CHAR>-ATFLV TO ATFLV2.
          WRITE ATFLV2 TO <FS_ITAB>-ZWIDTH.
          CONDENSE <FS_ITAB>-ZWIDTH NO-GAPS.
        ENDIF.

        "- Nomor Roll
        READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZNOMORROLL' ASSIGNING <FS_CHAR>.
        IF SY-SUBRC = 0.
          <FS_ITAB>-ZNROLL = <FS_CHAR>-ATWRT.
        ENDIF.

        "- Code
        READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZCODE' ASSIGNING <FS_CHAR>.
        IF SY-SUBRC = 0.
          <FS_ITAB>-ZCODE = <FS_CHAR>-ATWTB.
        ENDIF.

        "- Inside
        READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZINSIDE' ASSIGNING <FS_CHAR>.
        IF SY-SUBRC = 0.
          <FS_ITAB>-ZINSIDE = <FS_CHAR>-ATWTB.
        ENDIF.

        "- Outside
        READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZOUTSIDE' ASSIGNING <FS_CHAR>.
        IF SY-SUBRC = 0.
          <FS_ITAB>-ZOUTSIDE = <FS_CHAR>-ATWTB.
        ENDIF.

        "- Length
        CLEAR : VLENGTH.
        READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZLENGTH' ASSIGNING <FS_CHAR>.
        IF SY-SUBRC = 0.
          MOVE <FS_CHAR>-ATFLV TO VLENGTH.
        ENDIF.

        "- Status
        IF VLENGTH <> 0.
          <FS_ITAB>-ZSTATUS = 'Complete'.
        ELSE.
          <FS_ITAB>-ZSTATUS = 'NA'.
        ENDIF.

        "- Grade
        READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZGRADEJR' ASSIGNING <FS_CHAR>.
        IF SY-SUBRC = 0.
          <FS_ITAB>-ZGRADE = <FS_CHAR>-ATWTB.
        ENDIF.

        "- Line
        READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZPRODLINE' ASSIGNING <FS_CHAR>.
        IF SY-SUBRC = 0.
          <FS_ITAB>-ZLINE = <FS_CHAR>-ATWRT.
        ENDIF.

      ENDIF.
    ENDIF.

    "- Roll Input
    IF <FS_ITAB>-ZNROLL NE ''.
      CLEAR : IT_BATCH, V_BATCH.
      REFRESH : IT_BATCH.
      SELECT
        MSEG~MBLNR
        MSEG~CHARG
        INTO CORRESPONDING FIELDS OF TABLE IT_BATCH
        FROM MSEG
        INNER JOIN MKPF ON MSEG~MBLNR = MKPF~MBLNR
        WHERE MSEG~AUFNR = <FS_ITAB>-AUFNR
          AND ( MSEG~BWART EQ '261' OR MSEG~BWART EQ '901' )
          AND MSEG~CHARG NE ''
          AND MKPF~BKTXT = <FS_ITAB>-ZNROLL.

      LOOP AT IT_BATCH.
        AT NEW MBLNR.
          "- Cancel Mat.Doc
          SELECT SINGLE MSEG~SMBLN
            INTO IT_BATCH-SMBLN
            FROM MSEG
            WHERE MSEG~SMBLN = IT_BATCH-MBLNR.

          IF SY-SUBRC = 0.
            DELETE IT_BATCH.
            CONTINUE.
          ENDIF.
        ENDAT.
      ENDLOOP.
      SORT IT_BATCH ASCENDING BY CHARG.
      DELETE ADJACENT DUPLICATES FROM IT_BATCH COMPARING CHARG.

      LOOP AT IT_BATCH.
        CONCATENATE IT_BATCH-CHARG V_BATCH INTO V_BATCH SEPARATED BY ','.
      ENDLOOP.
      CONDENSE V_BATCH NO-GAPS.

      SPLIT V_BATCH AT ',' INTO <FS_ITAB>-ZROLL1 <FS_ITAB>-ZROLL2 <FS_ITAB>-ZROLL3 <FS_ITAB>-ZROLL4.
    ENDIF.

    "- Roll Input 1
    IF <FS_ITAB>-ZROLL1 NE ''.
      PERFORM GET_MATERIAL USING <FS_ITAB>-ZROLL1.
      PERFORM GET_NOROLL USING P_CHARG P_MATNR CHANGING <FS_ITAB>-ZROLL1.
    ENDIF.

    "- Roll Input 2
    IF <FS_ITAB>-ZROLL2 NE ''.
      PERFORM GET_MATERIAL USING <FS_ITAB>-ZROLL2.
      PERFORM GET_NOROLL USING P_CHARG P_MATNR CHANGING <FS_ITAB>-ZROLL2.
    ENDIF.

    "- Roll Input 3
    IF <FS_ITAB>-ZROLL1 NE ''.
      PERFORM GET_MATERIAL USING <FS_ITAB>-ZROLL3.
      PERFORM GET_NOROLL USING P_CHARG P_MATNR CHANGING <FS_ITAB>-ZROLL3.
    ENDIF.

    "- Roll Input 4
    IF <FS_ITAB>-ZROLL1 NE ''.
      PERFORM GET_MATERIAL USING <FS_ITAB>-ZROLL4.
      PERFORM GET_NOROLL USING P_CHARG P_MATNR CHANGING <FS_ITAB>-ZROLL4.
    ENDIF.

    "- Keterangan Winder
    CLEAR : V_NAME, V_LENGTH, V_CHARG, IT_LINES, WA_LINES.
    REFRESH : IT_LINES.

    V_CHARG = <FS_ITAB>-CHARG.
    CONDENSE V_CHARG NO-GAPS.

    V_LENGTH = 22 - STRLEN( <FS_ITAB>-MATNR ).
    SHIFT V_CHARG BY V_LENGTH PLACES RIGHT.
    CONCATENATE <FS_ITAB>-MATNR V_CHARG INTO V_NAME.

    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        CLIENT                  = SY-MANDT
        ID                      = 'VERM'
        LANGUAGE                = 'E'
        NAME                    = V_NAME
        OBJECT                  = 'CHARGE'
      TABLES
        LINES                   = IT_LINES
      EXCEPTIONS
        ID                      = 1
        LANGUAGE                = 2
        NAME                    = 3
        NOT_FOUND               = 4
        OBJECT                  = 5
        REFERENCE_CHECK         = 6
        WRONG_ACCESS_TO_ARCHIVE = 7
        OTHERS                  = 8.

    READ TABLE IT_LINES INTO WA_LINES.
    IF SY-SUBRC = 0.
      <FS_ITAB>-ZWINDER = WA_LINES-TDLINE.
    ENDIF.

    "- Lab Info
    CLEAR : V_NAME, V_PRUEFLOS, IT_LINES, WA_LINES.
    REFRESH : IT_LINES.

    SELECT SINGLE QALS~PRUEFLOS
      INTO V_PRUEFLOS
      FROM QALS
      WHERE QALS~CHARG = <FS_ITAB>-CHARG
        AND QALS~HERKUNFT = '04'.

    CONCATENATE SY-MANDT V_PRUEFLOS 'L' INTO V_NAME.
    CONDENSE V_NAME NO-GAPS.

    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        CLIENT                  = SY-MANDT
        ID                      = 'QAVE'
        LANGUAGE                = 'E'
        NAME                    = V_NAME
        OBJECT                  = 'QPRUEFLOS'
      TABLES
        LINES                   = IT_LINES
      EXCEPTIONS
        ID                      = 1
        LANGUAGE                = 2
        NAME                    = 3
        NOT_FOUND               = 4
        OBJECT                  = 5
        REFERENCE_CHECK         = 6
        WRONG_ACCESS_TO_ARCHIVE = 7
        OTHERS                  = 8.

    READ TABLE IT_LINES INTO WA_LINES.
    IF SY-SUBRC = 0.
      <FS_ITAB>-ZLAB = WA_LINES-TDLINE.
    ENDIF.

  ENDLOOP.


  IF LV_CONFIRMATION_WARNING = 'X' OR LV_GROUP_WARNING = 'X'.
    MESSAGE 'JR: Periksa konfirmasi atau Group shift yang kosong.'
      TYPE 'S' DISPLAY LIKE 'W'.
  ENDIF.

ENDFORM.                    " GET_DATA


*&---------------------------------------------------------------------*
*&      Form  DISPLAY_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DISPLAY_DATA .
  IF ITAB[] IS INITIAL.
    MESSAGE 'No Data Selected.' TYPE 'I'.
    EXIT.
  ENDIF.

  ITAB_TEMP[] = ITAB[].
  SORT ITAB_TEMP ASCENDING BY MATNR BUDAT CPUTM.
  SORT ITAB ASCENDING BY MATNR.
  DELETE ADJACENT DUPLICATES FROM ITAB COMPARING MATNR.

  CLEAR : FLAG, V_COUNT.
  CLEAR : V_GRANDTOT_WEIGHT_MATNR,
          V_GRANDTOT_WEIGHT_GRADEOK,
          V_GRANDTOT_WEIGHT_GRADESCRAP,
          V_GRANDTOT_WEIGHT_GRADENULL.

  LOOP AT ITAB.
    IF FLAG EQ ''.
      FLAG = 'X'.
    ELSEIF FLAG EQ 'X'.
      WRITE : /1(514) SY-ULINE.     "Modified by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
    ENDIF.

    V_COUNT = V_COUNT + 1.

    CLEAR : V_MENGE, V_OK, V_NOTOK.
    CLEAR : V_TOT_WEIGHT_MATNR,
            V_TOT_WEIGHT_GRADEOK,
            V_TOT_WEIGHT_GRADESCRAP,
            V_TOT_WEIGHT_GRADENULL.

    LOOP AT ITAB_TEMP WHERE MATNR = ITAB-MATNR.
      "- Colour
      IF V_COUNT MOD 2 = 0.
        PERFORM SET_COLOR.
      ENDIF.

      V_MENGE = V_MENGE + ITAB_TEMP-MENGE.

      TRANSLATE ITAB_TEMP-ZGRADE TO UPPER CASE.
      IF ITAB_TEMP-ZGRADE EQ 'OK'.
        V_OK = V_OK + ITAB_TEMP-MENGE.
      ELSEIF ITAB_TEMP-ZGRADE EQ 'NOT OK'.
        V_NOTOK = V_NOTOK + ITAB_TEMP-MENGE.
      ENDIF.

      WRITE:
        /1 SY-VLINE NO-GAP,
        (14) ITAB_TEMP-AUFNR NO-GAP, SY-VLINE NO-GAP,
        (18) ITAB_TEMP-MATNR NO-GAP RIGHT-JUSTIFIED, SY-VLINE NO-GAP,
        (12) ITAB_TEMP-CHARG NO-GAP, SY-VLINE NO-GAP,
        (30) ITAB_TEMP-ZCODE NO-GAP, SY-VLINE NO-GAP,
        (14) ITAB_TEMP-ZWIDTH NO-GAP RIGHT-JUSTIFIED, SY-VLINE NO-GAP,
        (17) ITAB_TEMP-ZINSIDE NO-GAP, SY-VLINE NO-GAP,
        (18) ITAB_TEMP-ZOUTSIDE NO-GAP, SY-VLINE NO-GAP,
        (14) ITAB_TEMP-ZLENGTH NO-GAP RIGHT-JUSTIFIED, SY-VLINE NO-GAP,
        (7)  ITAB_TEMP-ZGRADE NO-GAP, SY-VLINE NO-GAP,
        (14) ITAB_TEMP-ZCONV NO-GAP RIGHT-JUSTIFIED, SY-VLINE NO-GAP,
        (20) ITAB_TEMP-ZNROLL NO-GAP, SY-VLINE NO-GAP,
        (12) ITAB_TEMP-BUDAT NO-GAP, SY-VLINE NO-GAP,
        (10) ITAB_TEMP-ISDZ NO-GAP, SY-VLINE NO-GAP,
        (11) ITAB_TEMP-IEDZ NO-GAP, SY-VLINE NO-GAP,
        (6)  ITAB_TEMP-ZGROUP NO-GAP, SY-VLINE NO-GAP,
        (8)  ITAB_TEMP-ZSHIFT NO-GAP, SY-VLINE NO-GAP,
        (15) ITAB_TEMP-PERNR NO-GAP, SY-VLINE NO-GAP,
        (10) ITAB_TEMP-ZSTATUS NO-GAP, SY-VLINE NO-GAP,
        (30) ITAB_TEMP-ZROLL1 NO-GAP CENTERED, SY-VLINE NO-GAP,
        (30) ITAB_TEMP-ZROLL2 NO-GAP CENTERED, SY-VLINE NO-GAP,
        (30) ITAB_TEMP-ZROLL3 NO-GAP CENTERED, SY-VLINE NO-GAP,
        (30) ITAB_TEMP-ZROLL4 NO-GAP CENTERED, SY-VLINE NO-GAP,
        (5)  ITAB_TEMP-ZLINE NO-GAP CENTERED, SY-VLINE NO-GAP,
        (40) ITAB_TEMP-ZWINDER NO-GAP, SY-VLINE NO-GAP,
        (40) ITAB_TEMP-ZLAB NO-GAP, SY-VLINE NO-GAP,
        (5) ITAB_TEMP-LGORT NO-GAP, SY-VLINE NO-GAP,
        (10) ITAB_TEMP-LOTTYB NO-GAP, SY-VLINE NO-GAP,     "Added by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
        (15) ITAB_TEMP-ROLTYB NO-GAP, SY-VLINE NO-GAP.     "Added by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
    ENDLOOP.

    "- Total Berat
    V_TOT_WEIGHT_MATNR = V_MENGE.

    "- Total Berat OK
    V_TOT_WEIGHT_GRADEOK = V_OK.

    "- Total Berat di Scrap
    V_TOT_WEIGHT_GRADESCRAP = V_NOTOK.

    "- Total Berat Sisa
    V_TOT_WEIGHT_GRADENULL = V_TOT_WEIGHT_MATNR - V_TOT_WEIGHT_GRADEOK.

    WRITE : /1(514) SY-ULINE,             "Modified by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
              /13 'TOTAL BERAT     : ' NO-GAP,
              V_TOT_WEIGHT_MATNR COLOR COL_TOTAL  RIGHT-JUSTIFIED,
              '       TOTAL BERAT OK        : ' NO-GAP,
              V_TOT_WEIGHT_GRADEOK COLOR COL_TOTAL  RIGHT-JUSTIFIED,
              '       TOTAL BERAT DI SCRAP  : ' NO-GAP,
              V_TOT_WEIGHT_GRADESCRAP COLOR COL_TOTAL  RIGHT-JUSTIFIED.

    V_GRANDTOT_WEIGHT_MATNR      = V_GRANDTOT_WEIGHT_MATNR      + V_TOT_WEIGHT_MATNR.
    V_GRANDTOT_WEIGHT_GRADEOK    = V_GRANDTOT_WEIGHT_GRADEOK    + V_TOT_WEIGHT_GRADEOK.
    V_GRANDTOT_WEIGHT_GRADESCRAP = V_GRANDTOT_WEIGHT_GRADESCRAP + V_TOT_WEIGHT_GRADESCRAP.
    V_GRANDTOT_WEIGHT_GRADENULL  = V_GRANDTOT_WEIGHT_GRADENULL  + V_TOT_WEIGHT_GRADENULL.

  ENDLOOP.

  WRITE : /.
  WRITE :  /1(331) SY-ULINE,
              /7 'GRAND TOTAL BERAT     : ' NO-GAP,
              V_GRANDTOT_WEIGHT_MATNR COLOR COL_TOTAL  RIGHT-JUSTIFIED,
              '  GRAND TOTAL BERAT OK       : ' NO-GAP,
              V_GRANDTOT_WEIGHT_GRADEOK COLOR COL_TOTAL  RIGHT-JUSTIFIED,
              '  GRAND TOTAL BERAT DI SCRAP : ' NO-GAP,
              V_GRANDTOT_WEIGHT_GRADESCRAP COLOR COL_TOTAL  RIGHT-JUSTIFIED.

  SET LEFT SCROLL-BOUNDARY COLUMN 32.
ENDFORM.                    " DISPLAY_DATA


*&---------------------------------------------------------------------*
*&      Form  DISPLAY_HEADER
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DISPLAY_HEADER .

  WRITE : /60 'REPORT JUMBO ROLL HARIAN' COLOR COL_NORMAL.

*  WRITE :/7 'PT. TRIAS SENTOSA Tbk,'. "NEW COMPANY
  WRITE :/.
  WRITE :/7 'Plant          :',
         24 V_WERKS-LOW,
         30 ' To ',
         36 V_WERKS-HIGH.

*         /2 'Line (SLoc) :'.
  WRITE :/7 'Storage Loc.   :',
         24 V_LGORT-LOW,
         30 ' To ',
         36 V_LGORT-HIGH.

  WRITE :/7 'Date           :',
         24 V_BUDAT-LOW,
         34 ' To ',
         38 V_BUDAT-HIGH.
*         /2 'Line (SLoc) :'.

  WRITE : /7 'Material Group :',
          24 V_MATKL-LOW,
          30 ' To ',
          36 V_MATKL-HIGH.

  WRITE :/7 'Page           :',
          25 SY-PAGNO.


*write header
  WRITE : /1(514) SY-ULINE,             "Modified by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
          /1 SY-VLINE,
          (13) 'PO No.' COLOR COL_HEADING NO-GAP,
          SY-VLINE NO-GAP,
          (18) 'Material Number' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (12) 'Batch Number' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (30) 'Film Type' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (14) 'Width of Film' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (17) 'Inside Treatment' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (18) 'Outside Treatment' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (14) 'Length of Film' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (7) 'Grade' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (14) 'Weight of Film' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (20) 'Roll Number' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (12) 'Posting Date' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (10) 'Start Time' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (11) 'Finish Time' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (6) 'Group' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (8) 'Shift' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (15) 'NIK' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (10) 'Status' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (30) 'Roll Input 1' COLOR COL_HEADING NO-GAP CENTERED,
           SY-VLINE NO-GAP,
          (30) 'Roll Input 2' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (30) 'Roll Input 3' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (30) 'Roll Input 4' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (5) 'Line' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (40) 'Keterangan Winder' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (40) 'Lab Info' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (5) 'Sloc' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,
          (10) 'Lot Toyobo' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,                            "Added by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
          (15) 'Roll Toyobo' COLOR COL_HEADING NO-GAP CENTERED,
          SY-VLINE NO-GAP,                            "Added by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
          /1(514) SY-ULINE.             "Modified by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)

ENDFORM.                    " DISPLAY_HEADER


*&---------------------------------------------------------------------*
*&      Form  SET_COLOR
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM SET_COLOR .
  DATA : C(1).
  IF C IS INITIAL.
    FORMAT COLOR COL_NORMAL INTENSIFIED.
    C = 'X'.
  ELSE.
    FORMAT COLOR COL_NORMAL INTENSIFIED OFF.
    CLEAR C.
  ENDIF.

ENDFORM.                    " SET_COLOR


*&---------------------------------------------------------------------*
*&      Form  GET_MATERIAL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_ITAB_ZROLL1  text
*----------------------------------------------------------------------*
FORM GET_MATERIAL  USING    P_ITAB_ZROLL.
  CLEAR : P_MATNR, P_CHARG.

  P_CHARG = P_ITAB_ZROLL(10).

  SELECT SINGLE MCHB~MATNR
    INTO P_MATNR
    FROM MCHB
    WHERE MCHB~CHARG = P_CHARG.

ENDFORM.                    " GET_MATERIAL


*&---------------------------------------------------------------------*
*&      Form  GET_NOROLL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_P_CHARG  text
*      -->P_P_MATNR  text
*      -->P_ITAB_WERKS  text
*      <--P_V_TAB  text
*----------------------------------------------------------------------*
FORM GET_NOROLL  USING    P_CHARG
                          P_MATNR
                 CHANGING ZROLL.

  IF P_CHARG NE ''.
    CLEAR : IT_CHAR.
    REFRESH : IT_CHAR.
    CALL FUNCTION 'ZCHARACTERISTICS_ZPP011'
      EXPORTING
        I_VAL_MATNR  = P_MATNR
        I_VAL_CHARGE = P_CHARG
      TABLES
        T_VAL_TAB    = IT_CHAR
      EXCEPTIONS
        NO_OBJECT    = 1
        NO_VALUES    = 2.

    IF SY-SUBRC EQ '0'.
      "- Nomor Roll
      READ TABLE IT_CHAR WITH KEY ATNAM = 'ZZNOMORROLL' ASSIGNING <FS_CHAR>.
      IF SY-SUBRC = 0.
        ZROLL = <FS_CHAR>-ATWRT.
      ENDIF.

    ENDIF.
  ENDIF.

ENDFORM.                    " GET_NOROLL
*&---------------------------------------------------------------------*
*&      Form  GET_DATA_TYB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GET_DATA_TYB .

  LOOP AT ITAB.
    CLEAR: ITAB-LOTTYB, ITAB-ROLTYB.

    SELECT SINGLE LOTNO ROLNO INTO (ITAB-LOTTYB, ITAB-ROLTYB)
      FROM ZMRTYB
     WHERE CHARG = ITAB-CHARG.

    MODIFY ITAB.
  ENDLOOP.

ENDFORM.                    " GET_DATA_TYB

*&---------------------------------------------------------------------*
*&  Form F_SHIFT_PRODUKSI_2027
*&---------------------------------------------------------------------*
*  Semua penentuan Shift dan Group produksi program ini ada di sini.
*  Jangan menulis aturan jam shift di tempat lain.
*
*  CUT OFF jadwal shift : dari mapping ZMAP_TYPE, 1 baris untuk semua
*  program shift: TCODE kosong, PROG ZTMAP_SHIFT, TYPE SHIFT,
*  OPT CUTOFF, VALUE 1, TEXT1 = tanggal YYYYMMDD, TEXT2 = jam HHMMSS.
*  Baris tidak ada / dihapus / format salah -> 31.12.2026 23:00:00.
*  Waktu acuan program  : tanggal/jam selesai konfirmasi (AFRU-IEDD / IEDZ);
*                         tanpa konfirmasi: tanggal/jam GR (BUDAT/CPUTM)
*
*  A. Waktu >= cut off -> JADWAL BARU
*     Shift I   23:00 - 07:00 (melewati tengah malam)
*     Shift II  07:00 - 15:00
*     Shift III 15:00 - 23:00
*     - Nomor shift dibaca dari tabel ZTMAP_SHIFT, tidak ada jam
*       yang ditulis di program:
*       START_TIME <= jam < END_TIME, nomor shift = COUNTER.
*       Jam bulat: 07:00-15:00, 15:00-23:00, 23:00-07:00.
*       Jadwal berubah cukup ubah isi ZTMAP_SHIFT.
*     - Shift lewat tengah malam disimpan 1 baris, START_TIME lebih
*       besar dari END_TIME (mis. 23:00:00 - 07:00:00).
*     - Group dibaca dari ZGROUP format upload Aisyah:
*       ZZJAM_MASUK <= jam < ZZJAM_KELUAR, ZZJAM_KELUAR 00:00:00
*       berarti tengah malam (akhir hari), tanggal = AFRU-IEDD.
*
*  B. Waktu <  cut off -> JADWAL LAMA (blok ELSE)
*     Shift I 00:00-07:00, Shift II 07:00-15:30, Shift III 15:30-24:00.
*     Logika lama dibiarkan apa adanya (termasuk cara baca ZGROUP
*     lama) supaya hasil laporan/label historis tidak berubah.
*&---------------------------------------------------------------------*
FORM F_SHIFT_PRODUKSI_2027 CHANGING PS_ITAB LIKE LINE OF ITAB
                                    PV_NIK LIKE V_NIK
                                    PV_CONF_WARNING TYPE C
                                    PV_GROUP_WARNING TYPE C.
  STATICS: SV_CUTOFF_READ TYPE C,
           SV_CUTOFF_DATE TYPE D,
           SV_CUTOFF_TIME TYPE T.
  DATA: LS_CUTOFF      TYPE ZMAP_TYPE,
        LV_CUTOFF_DATE TYPE D,
        LV_CUTOFF_TIME TYPE T.
  TYPES: BEGIN OF TY_SHIFT_CONFIRMATION,
           IEDD TYPE AFRU-IEDD,
           IEDZ TYPE AFRU-IEDZ,
           ISDZ TYPE AFRU-ISDZ,
           PERNR TYPE AFRU-PERNR,
         END OF TY_SHIFT_CONFIRMATION.

  DATA: LT_CONFIRMATION TYPE STANDARD TABLE OF TY_SHIFT_CONFIRMATION,
        LS_CONFIRMATION TYPE TY_SHIFT_CONFIRMATION,
        LS_MAP_SHIFT    TYPE ZTMAP_SHIFT,
        LV_SHIFT_NO(3)  TYPE C,
        LT_GROUP TYPE STANDARD TABLE OF ZGROUP-ZZGROUP,
        LV_GROUP TYPE ZGROUP-ZZGROUP.

*  Cut off dari ZMAP_TYPE, dibaca sekali per proses
  IF SV_CUTOFF_READ IS INITIAL.
    SV_CUTOFF_READ = 'X'.
*   Cadangan bila baris tidak ada / dihapus / formatnya salah
    SV_CUTOFF_DATE = '20261231'.
    SV_CUTOFF_TIME = '230000'.
    SELECT SINGLE * FROM ZMAP_TYPE INTO LS_CUTOFF
      WHERE TCODE = SPACE
      AND   PROG  = 'ZTMAP_SHIFT'
      AND   TYPE  = 'SHIFT'
      AND   OPT   = 'CUTOFF'
      AND   VALUE = '1'.
    IF SY-SUBRC = 0 AND LS_CUTOFF-DELETION IS INITIAL AND
       STRLEN( LS_CUTOFF-TEXT1 ) = 8 AND
       LS_CUTOFF-TEXT1(8) CO '0123456789' AND
       STRLEN( LS_CUTOFF-TEXT2 ) = 6 AND
       LS_CUTOFF-TEXT2(6) CO '0123456789'.
      LV_CUTOFF_DATE = LS_CUTOFF-TEXT1(8).
      LV_CUTOFF_TIME = LS_CUTOFF-TEXT2(6).
      CALL FUNCTION 'DATE_CHECK_PLAUSIBILITY'
        EXPORTING
          DATE   = LV_CUTOFF_DATE
        EXCEPTIONS
          OTHERS = 1.
      IF SY-SUBRC = 0.
        CALL FUNCTION 'TIME_CHECK_PLAUSIBILITY'
          EXPORTING
            TIME   = LV_CUTOFF_TIME
          EXCEPTIONS
            OTHERS = 1.
      ENDIF.
      IF SY-SUBRC = 0.
        SV_CUTOFF_DATE = LV_CUTOFF_DATE.
        SV_CUTOFF_TIME = LV_CUTOFF_TIME.
      ENDIF.
    ENDIF.
  ENDIF.

*  Konfirmasi valid terakhir (dipakai untuk tahu jadwal baru/lama)
  CLEAR LS_CONFIRMATION.
  SELECT AFRU~IEDD AFRU~IEDZ AFRU~ISDZ AFRU~PERNR
    INTO TABLE LT_CONFIRMATION
    FROM AFRU
    WHERE AFRU~AUFNR = PS_ITAB-AUFNR
    AND   AFRU~LTXA1 = PS_ITAB-MBLNR
    AND   AFRU~STOKZ = SPACE
    AND   AFRU~STZHL = '00000000'
    AND   AFRU~IEDD <> '00000000'
    ORDER BY AFRU~IEDD DESCENDING AFRU~IEDZ DESCENDING.
  IF LT_CONFIRMATION IS INITIAL.
*     Fallback seperti logika lama: konfirmasi apa pun untuk GR ini
    SELECT AFRU~IEDD AFRU~IEDZ AFRU~ISDZ AFRU~PERNR
      INTO TABLE LT_CONFIRMATION UP TO 1 ROWS
      FROM AFRU
      WHERE AFRU~LTXA1 = PS_ITAB-MBLNR.
  ENDIF.
  READ TABLE LT_CONFIRMATION INTO LS_CONFIRMATION INDEX 1.

  IF LS_CONFIRMATION-IEDD > SV_CUTOFF_DATE OR
     ( LS_CONFIRMATION-IEDD = SV_CUTOFF_DATE AND
       LS_CONFIRMATION-IEDZ >= SV_CUTOFF_TIME ).
*   ---- A. JADWAL BARU ------------------------------------------------
*     Konfirmasi valid terakhir, atau fallback seperti logika lama
    PS_ITAB-ISDZ = LS_CONFIRMATION-ISDZ.
    PS_ITAB-IEDZ = LS_CONFIRMATION-IEDZ.
    PV_NIK = LS_CONFIRMATION-PERNR.

*   Shift: COUNTER ZTMAP_SHIFT -> 'Shift1' / 'Shift2' / 'Shift3'
    SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_SHIFT
      WHERE START_TIME <= PS_ITAB-IEDZ
      AND   END_TIME   >  PS_ITAB-IEDZ.
    IF SY-SUBRC <> 0.
*     Shift lewat tengah malam (START_TIME > END_TIME)
      SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_SHIFT
        WHERE START_TIME > ZTMAP_SHIFT~END_TIME
        AND ( START_TIME <= PS_ITAB-IEDZ OR
              END_TIME   >  PS_ITAB-IEDZ ).
    ENDIF.
    IF SY-SUBRC = 0.
      LV_SHIFT_NO = LS_MAP_SHIFT-COUNTER.
      CONDENSE LV_SHIFT_NO.
      CONCATENATE 'Shift' LV_SHIFT_NO INTO PS_ITAB-ZSHIFT.
    ENDIF.

*   Group: tanggal kalender konfirmasi, harus tepat 1 baris
    SELECT ZZGROUP INTO TABLE LT_GROUP UP TO 2 ROWS
      FROM ZGROUP
      WHERE ZZTANGGAL = LS_CONFIRMATION-IEDD
      AND   ZZJAM_MASUK <= PS_ITAB-IEDZ
      AND ( ZZJAM_KELUAR > PS_ITAB-IEDZ OR ZZJAM_KELUAR = '000000' ).
    IF LINES( LT_GROUP ) = 1.
      READ TABLE LT_GROUP INTO LV_GROUP INDEX 1.
    ENDIF.
    IF STRLEN( LV_GROUP ) = 1 AND
       LV_GROUP(1) CO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
      PS_ITAB-ZGROUP = LV_GROUP.
    ELSE.
      PV_GROUP_WARNING = 'X'.
    ENDIF.

*   GR sesudah cutover tapi konfirmasi tidak ada: kosongkan, beri peringatan
  ELSEIF LT_CONFIRMATION IS INITIAL AND
     ( PS_ITAB-BUDAT > SV_CUTOFF_DATE OR
       ( PS_ITAB-BUDAT = SV_CUTOFF_DATE AND
         PS_ITAB-CPUTM >= SV_CUTOFF_TIME ) ).
    PV_CONF_WARNING = 'X'.
    CLEAR PV_NIK.
  ELSE.
*   ---- B. JADWAL LAMA (logika asli, jangan diubah) --------------------
    "- Start Time , Finish Time , Personel Number
    SELECT SINGLE AFRU~ISDZ AFRU~IEDZ AFRU~PERNR
      INTO (PS_ITAB-ISDZ, PS_ITAB-IEDZ, PV_NIK)
      FROM AFRU
      WHERE AFRU~LTXA1 = PS_ITAB-MBLNR.

    "- Shift
    IF PS_ITAB-IEDZ BETWEEN '000001' AND '070000'.
      PS_ITAB-ZSHIFT = 'Shift1'.
    ELSEIF PS_ITAB-IEDZ BETWEEN '070001' AND '153000'.
      PS_ITAB-ZSHIFT = 'Shift2'.
    ELSEIF PS_ITAB-IEDZ BETWEEN '153001' AND '240000'.
      PS_ITAB-ZSHIFT = 'Shift3'.
    ELSEIF PS_ITAB-IEDZ EQ '000000'.
      PS_ITAB-ZSHIFT = 'Shift1'.
    ENDIF.

    "- Group
    SELECT SINGLE ZGROUP~ZZGROUP
      INTO PS_ITAB-ZGROUP
      FROM ZGROUP
      WHERE ZGROUP~ZZTANGGAL = PS_ITAB-BUDAT
        AND ZZJAM_MASUK <= PS_ITAB-IEDZ
        AND ZZJAM_KELUAR >= PS_ITAB-IEDZ.
  ENDIF.
ENDFORM.                    "F_SHIFT_PRODUKSI_2027
