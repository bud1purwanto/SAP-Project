*&---------------------------------------------------------------------*
*&  Include           ZPPR_SLITTING_REKAP_PC_V2_F01
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  VB_INIT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM VB_INIT .
  CALL FUNCTION 'VB_INIT'
    EXPORTING
      INIT_RESET = 'X'.
ENDFORM.                    " VB_INIT
*&---------------------------------------------------------------------*
*&      Form  GET_ATINN
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GET_ATINN USING P_INPUT TYPE STRING
            CHANGING V_ATINN.
  CLEAR: V_ATINN.
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING
      INPUT  = P_INPUT
    IMPORTING
      OUTPUT = V_ATINN.
ENDFORM.                    " GET_ATINN
*&---------------------------------------------------------------------*
*&      Form  F_INITITIALIZATION
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_INITITIALIZATION .

  CLEAR V_LINE.
  REFRESH V_LINE.

  PERFORM GET_ATINN USING 'ZZPRODLINE' CHANGING V_ATINN.
  IF V_ATINN NE '0000000000'.
    SELECT CAWN~ATWRT CAWNT~ATWTB
      INTO TABLE V_LINE
      FROM CAWN
     INNER JOIN CAWNT ON CAWNT~ATINN = CAWN~ATINN AND CAWNT~ATZHL = CAWN~ATZHL
     WHERE CAWN~ATINN = V_ATINN.
  ENDIF.

ENDFORM.                    " F_INITITIALIZATION
*&---------------------------------------------------------------------*
*&      Form  f_get_values_request
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_s_atwrt1  text
*----------------------------------------------------------------------*
FORM F_GET_VALUES_REQUEST CHANGING FC_ATWRT.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      RETFIELD        = 'ATWRT'
      DYNPPROG        = SY-REPID
      DYNPNR          = SY-DYNNR
      DYNPROFIELD     = 'ATWRT'
      VALUE_ORG       = 'S'
    TABLES
      VALUE_TAB       = V_LINE
    EXCEPTIONS
      PARAMETER_ERROR = 1
      NO_VALUES_FOUND = 2
      OTHERS          = 3.
  IF SY-SUBRC <> 0.
    MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
            WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.

ENDFORM.                    "f_get_values_request
*&---------------------------------------------------------------------*
*&      Form  GET_DEC_NOTATION
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GET_DEC_NOTATION CHANGING RIBUAN PULUHAN.

  DATA: USR01_EXP LIKE USR01.

  CALL FUNCTION 'CETA_USR01_READ'
    EXPORTING
      BNAME     = SY-UNAME
    IMPORTING
      USR01_EXP = USR01_EXP
    EXCEPTIONS
      NO_ENTRY  = 1
      OTHERS    = 2.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.

  IF USR01_EXP-DCPFM EQ ''.
    RIBUAN  = '.'.
    PULUHAN = ','.
  ELSEIF USR01_EXP-DCPFM EQ 'X'.
    RIBUAN  = ','.
    PULUHAN = '.'.
  ELSEIF USR01_EXP-DCPFM EQ 'Y'.
    RIBUAN  = SPACE.
    PULUHAN = ','.
  ENDIF.

ENDFORM.                    " GET_DEC_NOTATION
*&---------------------------------------------------------------------*
*&      Form  define_auart
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DEFINE_AUART.

  CLEAR V_AUART.
  REFRESH V_AUART.

  V_AUART-SIGN    =  'I'.
  V_AUART-OPTION  =  'EQ'.
  V_AUART-LOW     =  'ZAD1'.
  APPEND V_AUART.
  CLEAR V_AUART.

  V_AUART-SIGN    =  'I'.
  V_AUART-OPTION  =  'EQ'.
  V_AUART-LOW     =  'ZAD2'.
  APPEND V_AUART.
  CLEAR V_AUART.

  V_AUART-SIGN    =  'I'.
  V_AUART-OPTION  =  'EQ'.
  V_AUART-LOW     =  'ZBS1'.
  APPEND V_AUART.
  CLEAR V_AUART.

  V_AUART-SIGN    =  'I'.
  V_AUART-OPTION  =  'EQ'.
  V_AUART-LOW     =  'ZBS2'.
  APPEND V_AUART.
  CLEAR V_AUART.

  V_AUART-SIGN    =  'I'.
  V_AUART-OPTION  =  'EQ'.
  V_AUART-LOW     =  'ZRR1'.
  APPEND V_AUART.
  CLEAR V_AUART.

  V_AUART-SIGN    =  'I'.
  V_AUART-OPTION  =  'EQ'.
  V_AUART-LOW     =  'ZRR2'.
  APPEND V_AUART.
  CLEAR V_AUART.

ENDFORM.                    " define_auart
*&---------------------------------------------------------------------*
*&      Form  GET_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GET_DATA.
  DATA : BEGIN OF IT_MATNR OCCURS 0,
          MATNR LIKE MARA-MATNR,
         END OF IT_MATNR.
  RANGES :  R_MATNR FOR MARA-MATNR,
            R_BUDAT FOR MKPF-BUDAT.

  DATA : V_BUDAT_LOW LIKE P0001-BEGDA,
         V_BUDAT_HIGH LIKE P0001-BEGDA.

  CLEAR : IT_MATNR,IT_MATNR[].
  SELECT MATNR
    INTO TABLE IT_MATNR
    FROM MARA
    WHERE MATNR IN MATNR AND MATKL IN MATKL AND
         MTART = 'ZFGS'.

  CLEAR : R_MATNR, R_MATNR[].
  LOOP AT IT_MATNR.
    R_MATNR-SIGN = 'I'.
    R_MATNR-OPTION = 'EQ'.
    R_MATNR-LOW = IT_MATNR-MATNR.
    APPEND R_MATNR.
    CLEAR R_MATNR.
  ENDLOOP.

  IF BUDAT-HIGH IS NOT INITIAL.

    V_BUDAT_LOW = BUDAT-LOW.
    V_BUDAT_HIGH = BUDAT-HIGH.

    CLEAR : R_BUDAT.
    R_BUDAT-SIGN = 'I'.
    R_BUDAT-OPTION = 'EQ'.
    R_BUDAT-LOW = V_BUDAT_LOW.
    APPEND R_BUDAT.
    CLEAR : R_BUDAT.

    WHILE V_BUDAT_LOW < V_BUDAT_HIGH.
      V_BUDAT_LOW = V_BUDAT_LOW + 1.

      R_BUDAT-SIGN = 'I'.
      R_BUDAT-OPTION = 'EQ'.
      R_BUDAT-LOW = V_BUDAT_LOW.
      APPEND R_BUDAT.
      CLEAR : R_BUDAT.
    ENDWHILE.
  ELSE.
    R_BUDAT[] = BUDAT[].
  ENDIF.

  SELECT MSEG~MBLNR MSEG~MJAHR MSEG~ZEILE MSEG~SMBLN MSEG~SMBLP MSEG~BWART
         MSEG~MATNR MSEG~CHARG MSEG~WERKS MSEG~LGORT MSEG~MENGE MSEG~MEINS
         MSEG~AUFNR MSEG~KDAUF MSEG~KDPOS MSEG~ABLAD MSEG~BUDAT_MKPF AS BUDAT
    INTO CORRESPONDING FIELDS OF TABLE IT_MSEG
    FROM MSEG
   WHERE MSEG~MANDT = SY-MANDT AND MSEG~MATNR IN R_MATNR AND
         MSEG~BWART = '101'  AND MSEG~WERKS IN WERKS AND
         MSEG~BUDAT_MKPF IN R_BUDAT %_HINTS ORACLE 'INDEX("MSEG" "MSEG~Z15")'.

  IF SY-SUBRC NE 0.
    MESSAGE 'No data selected' TYPE 'I'.                    "#EC NOTEXT
    EXIT.
  ENDIF.

*- add by ALF case of GRN MAterial O TTE
  DELETE IT_MSEG WHERE AUFNR EQ ''.

  PERFORM GET_STOCK.

  UNASSIGN <FS_MSEG>.
  LOOP AT IT_MSEG ASSIGNING <FS_MSEG>.

    SELECT SINGLE SMBLN SMBLP
      INTO (<FS_MSEG>-SMBLN,<FS_MSEG>-SMBLP)
      FROM MSEG
     WHERE SMBLN = <FS_MSEG>-MBLNR AND SJAHR = <FS_MSEG>-MJAHR AND
           SMBLP = <FS_MSEG>-ZEILE AND BWART = '102'.
    IF SY-SUBRC NE 0.

******Additional Order Type 8 January 2013
      SELECT SINGLE AUART
        INTO <FS_MSEG>-AUART
        FROM AUFK
       WHERE AUFNR = <FS_MSEG>-AUFNR.

      CHECK <FS_MSEG>-AUART NOT IN V_AUART.
******End Additional Order Type 8 January 2013

      SELECT SINGLE CPUDT CPUTM
        INTO (<FS_MSEG>-CPUDT,<FS_MSEG>-CPUTM)
        FROM MKPF
       WHERE MBLNR = <FS_MSEG>-MBLNR AND MJAHR = <FS_MSEG>-MJAHR.

*      CLEAR: V_AUFPL, V_ARBID.
*      SELECT SINGLE AUFPL
*        INTO V_AUFPL
*        FROM AFKO
*       WHERE AUFNR = <FS_MSEG>-AUFNR.
*
*      SELECT SINGLE ARBID
*        INTO V_ARBID
*        FROM AFVC
*       WHERE AUFPL = V_AUFPL AND STEUS = 'ZP02'.

      SELECT SINGLE AUFNR
        INTO <FS_MSEG>-COMB
        FROM AFPO
       WHERE MILL_OC_AUFNR_U = <FS_MSEG>-AUFNR.

      CLEAR: V_ARBID.
      SELECT SINGLE ARBID
        INTO V_ARBID
        FROM AFRU
       WHERE AUFNR = <FS_MSEG>-COMB.

      SELECT SINGLE ARBPL
        INTO <FS_MSEG>-ARBPL
        FROM CRHD
       WHERE OBJID = V_ARBID.

      SPLIT <FS_MSEG>-ABLAD AT '/' INTO <FS_MSEG>-LENGTH <FS_MSEG>-GRADE <FS_MSEG>-CRIT.

      IF <FS_MSEG>-CRIT NE ''.
        PERFORM GET_ATINN USING 'ZZCRITERIA' CHANGING V_ATINN.
        CLEAR: V_ATZHL.
        SELECT SINGLE ATZHL
          INTO V_ATZHL
          FROM CAWN
         WHERE ATINN = V_ATINN AND ATWRT = <FS_MSEG>-CRIT.
        IF SY-SUBRC = 0.
          CLEAR: <FS_MSEG>-CRIT.
          SELECT SINGLE ATWTB
            INTO <FS_MSEG>-CRIT
            FROM CAWNT
           WHERE ATINN = V_ATINN AND ATZHL = V_ATZHL AND SPRAS = 'EN'.
        ENDIF.
      ENDIF.

******Kalau v_scon ga di tick, jangan ambil characteristic batch nya biar lebih cepat
      IF V_SCON = ''.
        CHECK <FS_MSEG>-AUFNR NE ''.
      ENDIF.

      CLEAR: CHAR_OF_BATCH.
      REFRESH: CHAR_OF_BATCH.

*      PERFORM VB_INIT.
*
*      CALL FUNCTION 'VB_BATCH_GET_DETAIL'
*        EXPORTING
*          MATNR                    = <FS_MSEG>-MATNR
*          CHARG                    = <FS_MSEG>-CHARG
*          WERKS                    = <FS_MSEG>-WERKS
*          GET_CLASSIFICATION       = 'X'
**         EXISTENCE_CHECK          =
**         READ_FROM_BUFFER         =
**         NO_CLASS_INIT            = ' '
**         LOCK_BATCH               = ' '
**       IMPORTING
**         YMCHA                    =
**         CLASSNAME                =
*        TABLES
*          CHAR_OF_BATCH            = CHAR_OF_BATCH
*        EXCEPTIONS
*          NO_MATERIAL              = 1
*          NO_BATCH                 = 2
*          NO_PLANT                 = 3
*          MATERIAL_NOT_FOUND       = 4
*          PLANT_NOT_FOUND          = 5
*          NO_AUTHORITY             = 6
*          BATCH_NOT_EXIST          = 7
*          LOCK_ON_BATCH            = 8
*          OTHERS                   = 9
*                .
*      IF SY-SUBRC <> 0.
**Implement suitable error handling here
*      ENDIF.
*
*      READ TABLE CHAR_OF_BATCH INDEX 1.
*      CHECK SY-SUBRC = 0.
*
*      SORT CHAR_OF_BATCH BY ATINN.

******Get Object Per Material dan Batch
      SELECT SINGLE CUOBJ_BM INTO <FS_MSEG>-CUOBJ_BM
        FROM MCH1
       WHERE MCH1~MATNR  = <FS_MSEG>-MATNR AND MCH1~CHARG  = <FS_MSEG>-CHARG.

      CHECK SY-SUBRC = 0.
      CHECK <FS_MSEG>-CUOBJ_BM NE ''.

*      SELECT CABN~ATNAM  AS ATNAM
*             AUSP~ATINN  AS ATINN
*             AUSP~ATWRT  AS ATWRT
*             CAWNT~ATWTB AS ATWTB
*             AUSP~ATFLV  AS ATFLV
*        FROM CABN
**        OUTER JOIN AUSP  ON CABN~ATINN = AUSP~ATINN
*        OUTER JOIN AUSP  ON AUSP~ATINN = CABN~ATINN
*        OUTER JOIN CAWN  ON CAWN~ATINN = AUSP~ATINN AND AUSP~ATWRT = CAWN~ATWRT
*        OUTER JOIN CAWNT ON CAWN~ATINN = CAWNT~ATINN AND CAWN~ATZHL = CAWNT~ATZHL
*        INTO CORRESPONDING FIELDS OF TABLE CHAR_OF_BATCH
*       WHERE CABN~ATNAM IN ('ZZCODE','ZZNOMORROLL','ZZWIDTH','ZZPRODLINE','ZZTREATMENT','ZZPACKING',
*                             'ZZCONVERSIONROLLKG') AND AUSP~OBJEK  = <FS_MSEG>-CUOBJ_BM.
**        AND   .

      SELECT CABN~ATNAM AS ATNAM
             AUSP~ATINN AS ATINN
             AUSP~ATWRT AS ATWRT
             AUSP~ATFLV AS ATFLV
        FROM CABN
        JOIN AUSP ON CABN~ATINN = AUSP~ATINN
        INTO CORRESPONDING FIELDS OF TABLE CHAR_OF_BATCH
        WHERE AUSP~OBJEK  = <FS_MSEG>-CUOBJ_BM
*        AND   CABN~ATNAM IN ('ZZCODE','ZZNOMORROLL','ZZWIDTH','ZZPRODLINE','ZZTREATMENT','ZZPACKING',
*                             'ZZCONVERSIONROLLKG').
        AND   CABN~ATNAM IN ('ZZNOMORROLL','ZZWIDTH','ZZCONVERSIONROLLKG', 'ZZEXLENGTH').

      SELECT CABN~ATNAM AS ATNAM
             AUSP~ATINN AS ATINN
             AUSP~ATWRT AS ATWRT
             CAWNT~ATWTB AS ATWTB
        FROM CABN
        JOIN AUSP ON CABN~ATINN = AUSP~ATINN
        JOIN CAWN ON  AUSP~ATINN = CAWN~ATINN
                  AND AUSP~ATWRT = CAWN~ATWRT
        JOIN CAWNT ON CAWN~ATINN = CAWNT~ATINN
                  AND CAWN~ATZHL = CAWNT~ATZHL
        APPENDING CORRESPONDING FIELDS OF TABLE CHAR_OF_BATCH
        WHERE AUSP~OBJEK  = <FS_MSEG>-CUOBJ_BM
        AND   CABN~ATNAM IN ('ZZCODE','ZZNOMORROLL','ZZPRODLINE','ZZTREATMENT','ZZPACKING', 'ZZGRADE', 'ZZCRITERIA').

      READ TABLE CHAR_OF_BATCH INDEX 1. " Add 21 January 2013
      CHECK SY-SUBRC = 0.

      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZCODE'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-ZZCODE = <FS_CHAR_OF_BATCH>-ATWTB.
      ENDIF.

      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZNOMORROLL'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-NOROLL = <FS_CHAR_OF_BATCH>-ATWRT.
      ENDIF.

      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZWIDTH'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-WIDTH2 = <FS_CHAR_OF_BATCH>-ATFLV.
        <FS_MSEG>-WIDTH = <FS_MSEG>-WIDTH2.
      ENDIF.

      UNASSIGN <FS_CHAR_OF_BATCH>.
      PERFORM GET_ATINN USING 'ZZPRODLINE' CHANGING V_ATINN.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZPRODLINE'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-LINE = <FS_CHAR_OF_BATCH>-ATWTB.
        CLEAR: V_ATZHL.
        SELECT SINGLE ATZHL
          INTO V_ATZHL
          FROM CAWNT
         WHERE ATINN = V_ATINN AND ATWTB = <FS_MSEG>-LINE.
        IF SY-SUBRC = 0.
          SELECT SINGLE ATWRT
            INTO <FS_MSEG>-LINECD
            FROM CAWN
           WHERE ATINN = V_ATINN AND ATZHL = V_ATZHL.
        ENDIF.
      ENDIF.

      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZTREATMENT'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-TREAT = <FS_CHAR_OF_BATCH>-ATWTB.
      ENDIF.

      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZPACKING'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-PCKNG = <FS_CHAR_OF_BATCH>-ATWTB.
      ENDIF.

      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZCONVERSIONROLLKG'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-ZCONV = <FS_CHAR_OF_BATCH>-ATFLV.
      ENDIF.
*-- add by ALF
      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZEXLENGTH'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-ZEXTRA = <FS_CHAR_OF_BATCH>-ATFLV.
      ENDIF.

      "---- start ADD 6.6.2017
      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZGRADE'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-V_LASTGRADE = <FS_CHAR_OF_BATCH>-ATWRT.
      ENDIF.

      UNASSIGN <FS_CHAR_OF_BATCH>.
      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATNAM = 'ZZCRITERIA'.
      IF SY-SUBRC = 0.
        <FS_MSEG>-V_LASTCRIT = <FS_CHAR_OF_BATCH>-ATWTB.
      ENDIF.

      CLEAR: IT_STOCK.
      READ TABLE IT_STOCK WITH KEY CHARG = <FS_MSEG>-CHARG.
      IF SY-SUBRC = 0.
        IF IT_STOCK-LABST > 0.
          <FS_MSEG>-V_LASTQTY = IT_STOCK-LABST.
        ELSEIF IT_STOCK-INSME > 0.
          <FS_MSEG>-V_LASTQTY = IT_STOCK-INSME.
        ELSEIF IT_STOCK-SPEME > 0.
          <FS_MSEG>-V_LASTQTY = IT_STOCK-SPEME.
        ELSEIF IT_STOCK-EINME > 0.
          <FS_MSEG>-V_LASTQTY = IT_STOCK-EINME.
        ENDIF.
      ENDIF.

      "----- end ADD 6.6.2017

*      UNASSIGN <FS_CHAR_OF_BATCH>.
*      PERFORM GET_ATINN USING 'ZZCODE' CHANGING V_ATINN.
*      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATINN = V_ATINN BINARY SEARCH.
*      IF SY-SUBRC = 0.
*        <FS_MSEG>-ZZCODE = <FS_CHAR_OF_BATCH>-ATWTB.
*      ENDIF.
*
*      UNASSIGN <FS_CHAR_OF_BATCH>.
*      PERFORM GET_ATINN USING 'ZZNOMORROLL' CHANGING V_ATINN.
*      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATINN = V_ATINN BINARY SEARCH.
*      IF SY-SUBRC = 0.
*        <FS_MSEG>-NOROLL = <FS_CHAR_OF_BATCH>-ATWTB.
*      ENDIF.
*
*      UNASSIGN <FS_CHAR_OF_BATCH>.
*      PERFORM GET_ATINN USING 'ZZWIDTH' CHANGING V_ATINN.
*      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATINN = V_ATINN BINARY SEARCH.
*      IF SY-SUBRC = 0.
*        <FS_MSEG>-WIDTH = <FS_CHAR_OF_BATCH>-ATWTB.
*        REPLACE ALL OCCURRENCES OF RIBUAN IN <FS_MSEG>-WIDTH WITH SPACE.
*        CONDENSE <FS_MSEG>-WIDTH NO-GAPS.
*      ENDIF.
*
*      UNASSIGN <FS_CHAR_OF_BATCH>.
*      PERFORM GET_ATINN USING 'ZZPRODLINE' CHANGING V_ATINN.
*      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATINN = V_ATINN BINARY SEARCH.
*      IF SY-SUBRC = 0.
*        <FS_MSEG>-LINE = <FS_CHAR_OF_BATCH>-ATWTB.
*        CLEAR: V_ATZHL.
*        SELECT SINGLE ATZHL
*          INTO V_ATZHL
*          FROM CAWNT
*         WHERE ATINN = V_ATINN AND ATWTB = <FS_MSEG>-LINE.
*        IF SY-SUBRC = 0.
*          SELECT SINGLE ATWRT
*            INTO <FS_MSEG>-LINECD
*            FROM CAWN
*           WHERE ATINN = V_ATINN AND ATZHL = V_ATZHL.
*        ENDIF.
*      ENDIF.
*
*      UNASSIGN <FS_CHAR_OF_BATCH>.
*      PERFORM GET_ATINN USING 'ZZTREATMENT' CHANGING V_ATINN.
*      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATINN = V_ATINN BINARY SEARCH.
*      IF SY-SUBRC = 0.
*        <FS_MSEG>-TREAT = <FS_CHAR_OF_BATCH>-ATWTB.
*      ENDIF.
*
*      UNASSIGN <FS_CHAR_OF_BATCH>.
*      PERFORM GET_ATINN USING 'ZZPACKING' CHANGING V_ATINN.
*      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATINN = V_ATINN BINARY SEARCH.
*      IF SY-SUBRC = 0.
*        <FS_MSEG>-PCKNG = <FS_CHAR_OF_BATCH>-ATWTB.
*      ENDIF.
*
*      UNASSIGN <FS_CHAR_OF_BATCH>.
*      PERFORM GET_ATINN USING 'ZZCONVERSIONROLLKG' CHANGING V_ATINN.
*      READ TABLE CHAR_OF_BATCH ASSIGNING <FS_CHAR_OF_BATCH> WITH KEY ATINN = V_ATINN BINARY SEARCH.
*      IF SY-SUBRC EQ 0.
*        <FS_MSEG>-ZCONV = <FS_CHAR_OF_BATCH>-ATWTB.
*        REPLACE 'Kg/Rol' IN <FS_MSEG>-ZCONV WITH SPACE.
*        REPLACE ALL OCCURRENCES OF RIBUAN IN <FS_MSEG>-ZCONV WITH SPACE.
*        CONDENSE <FS_MSEG>-ZCONV NO-GAPS.
*      ENDIF.

    ENDIF.

  ENDLOOP.

  DELETE IT_MSEG WHERE SMBLN NE ''.
  IF ZLINE IS NOT INITIAL.
    DELETE IT_MSEG WHERE LINECD NOT IN ZLINE.
  ENDIF.
  IF V_SCON = ''.
    DELETE IT_MSEG WHERE AUFNR = ''.
  ENDIF.

**Additional Case Order Type 8 January 2013
  DELETE IT_MSEG WHERE AUART IN V_AUART.
**End Additional Case Order Type 8 January 2013

  UNASSIGN <FS_MSEG>.
  READ TABLE IT_MSEG ASSIGNING <FS_MSEG> INDEX 1.
  IF SY-SUBRC NE 0.
    MESSAGE 'No data selected' TYPE 'I'.                    "#EC NOTEXT
    EXIT.
  ENDIF.

ENDFORM.                    " GET_DATA
*&---------------------------------------------------------------------*
*&      Form  TO_SCREEN
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM TO_SCREEN .

  UNASSIGN <FS_MSEG>.
  READ TABLE IT_MSEG ASSIGNING <FS_MSEG> INDEX 1.
  IF SY-SUBRC NE 0.
    EXIT.
  ENDIF.

  LOOP AT IT_MSEG ASSIGNING <FS_MSEG>.
*   Shift + tanggal produksi: lihat FORM F_SHIFT_PRODUKSI_2027
    PERFORM F_SHIFT_PRODUKSI_2027 CHANGING <FS_MSEG>.
  ENDLOOP.

  PERFORM F_FIELD_CATALOG.
  PERFORM F_LAYOUT.
  PERFORM F_LIST_DETAIL.

ENDFORM.                    " TO_SCREEN

*&---------------------------------------------------------------------*
*&      Form  f_field_catalog
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_FIELD_CATALOG .
  REFRESH: T_FIELDCAT.
*  PERFORM f_alv_fieldcatg_icon USING 'IT_MSEG' :
  PERFORM F_ALV_FIELDCATG_ICON_WT_ZERO USING 'IT_MSEG' :
   'CPUTM'  '' ''  '' '10' 'Entry Time'        '' ' ' '' '', "#EC NOTEXT
   'ZZCODE' '' ''  '' '30' 'Type Film'         '' ' ' '' '', "#EC NOTEXT
   'NOROLL' '' ''  '' '30' 'No Roll'           '' ' ' '' '', "#EC NOTEXT
   'WIDTH'  '' ''  '' '30' 'Lebar'             '' ' ' '' '', "#EC NOTEXT
   'LENGTH' '' ''  '' '30' 'Panjang'           '' ' ' '' '', "#EC NOTEXT
   'ZEXTRA' '' ''  '' '12' 'Extra Length'      '' ' ' '' '', "#EC NOTEXT
   'GRADE'  '' ''  '' '5'  'Grade'             '' ' ' '' '', "#EC NOTEXT
   'MENGE'  '' ''  '' '16' 'Quantity'          '' ' ' '' '', "#EC NOTEXT
   'ARBPL'  '' ''  '' '15' 'Resource'          '' ' ' '' '', "#EC NOTEXT
   'LINE'   '' ''  '' '30' 'Production Line'   '' ' ' '' '', "#EC NOTEXT
   'CRIT'   '' ''  '' '30' 'Criteria'          '' ' ' '' '', "#EC NOTEXT
   'BUDAT'  '' ''  '' '10' 'Prod.Date'         '' ' ' '' '', "#EC NOTEXT
   'MATNR'  '' ''  '' '10' 'Material'          '' ' ' '' '', "#EC NOTEXT
   'WERKS'  '' ''  '' '4'  'Plant'             '' ' ' '' '', "#EC NOTEXT
   'LGORT'  '' ''  '' '4'  'SLoc'              '' ' ' '' '', "#EC NOTEXT
   'MEINS'  '' ''  '' '3'  'UoM'               '' ' ' '' '', "#EC NOTEXT
   'CHARG'  '' ''  '' '10' 'Batch'             '' 'X' '' '', "#EC NOTEXT
   'TREAT'  '' ''  '' '15' 'Treatment'         '' ' ' '' '', "#EC NOTEXT
   'PCKNG'  '' ''  '' '15' 'Packing'           '' ' ' '' '', "#EC NOTEXT
   'AUFNR'  '' ''  '' '15' 'Order Number'      '' ' ' '' '', "#EC NOTEXT
   'V_LASTGRADE' '' ''  '' '15' 'Last Grade'    '' ' ' '' '', "#EC NOTEXT
   'V_LASTCRIT' '' ''  '' '15' 'Last Crit.Grade' '' ' ' '' '', "#EC NOTEXT
   'V_LASTQTY'  '' ''  '' '15' 'Last Qty'       '' ' ' '' '', "#EC NOTEXT
   'LOTTYB' '' ''  '' '6'  'Lot No Toyobo'     '' '' '' '',   "Added by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
   'ROLTYB' '' ''  '' '9'  'Roll No Toyobo'    '' '' '' '',   "Added by AKBAR 29.11.2019 (Display Lot & Roll Toyobo)
   'ROLTYB2' '' ''  '' '10'  'Roll No MOS-T-SS'    '' '' '' ''.
ENDFORM.                    " f_field_catalog

*&---------------------------------------------------------------------*
*&      Form  f_layout
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_LAYOUT .
  WA_LAYOUT-ZEBRA = 'X'.
  WA_LAYOUT-CONFIRMATION_PROMPT = 'X'.
  WA_LAYOUT-SUBTOTALS_TEXT = 'Sub Total'.                   "#EC NOTEXT
  WA_LAYOUT-TOTALS_TEXT = 'Total'.                          "#EC NOTEXT
  WA_LAYOUT-BOX_FIELDNAME = 'BOX'.
*  WA_LAYOUT-BOX_TABNAME = 'T_HEADER'.
*  WA_LAYOUT-EXPAND_FIELDNAME = 'EXPAND'.
*  wa_layout-expand_all = 'X'.
  WA_LAYOUT-CELL_MERGE = 'X'.
  WA_LAYOUT-COLWIDTH_OPTIMIZE = 'X'.
ENDFORM.                    " f_layout

*&---------------------------------------------------------------------*
*&      Form  f_list_detail
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_LIST_DETAIL .
  D_REPID = SY-REPID.
  T_PRINT-NO_PRINT_LISTINFOS = 'X'.
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      I_CALLBACK_PROGRAM       = D_REPID
      I_CALLBACK_USER_COMMAND  = 'F_USER_COMMAND'
      I_CALLBACK_PF_STATUS_SET = 'F_GUI_STATUS'
      IS_LAYOUT                = WA_LAYOUT
      IT_FIELDCAT              = T_FIELDCAT[]
      IT_EVENTS                = T_EVENTS[]
      IT_EVENT_EXIT            = T_EVENT_EXIT[]
      I_DEFAULT                = 'X'
      I_SAVE                   = 'A'
      IS_VARIANT               = WA_VARIANTE
      IS_PRINT                 = T_PRINT
      IT_SORT                  = T_SORT[]
      IT_EXCLUDING             = T_EXCLUDING[]
      I_BYPASSING_BUFFER       = 'X'
    TABLES
      T_OUTTAB                 = IT_MSEG
    EXCEPTIONS
      PROGRAM_ERROR            = 1
      OTHERS                   = 2.

ENDFORM.                    " f_list_detail

*&---------------------------------------------------------------------
*&      Form  F_GUI_STATUS
*&---------------------------------------------------------------------
FORM F_GUI_STATUS USING FT_EXTAB TYPE SLIS_T_EXTAB.
  REFRESH FT_EXTAB.
  CLEAR FT_EXTAB.
  APPEND 'DETAIL' TO FT_EXTAB.

  SET PF-STATUS 'STANDARD_FULLSCREEN' EXCLUDING FT_EXTAB.
ENDFORM.                    " F_ALV_STATUS

*&---------------------------------------------------------------------*
*&      Form  F_USER_COMMAND
*&---------------------------------------------------------------------*
FORM F_USER_COMMAND USING FU_UCOMM LIKE SY-UCOMM
                          FU_SELFIELD TYPE SLIS_SELFIELD.
  DATA: LT_HUS TYPE HUM_VENUM_T.

  SY-LSIND = 0.
  CASE FU_UCOMM.
    WHEN '&IC1'.
      UNASSIGN <FS_MSEG>.
      READ TABLE IT_MSEG ASSIGNING <FS_MSEG> INDEX FU_SELFIELD-TABINDEX.
*******      CASE fu_selfield-sel_tab_field.
*******        WHEN 'IT_MSEG-CHARG'.
*******          IF <fs_mseg>-matnr ne '' AND <fs_mseg>-charg ne ''.
*******            SET PARAMETER ID 'MAT' FIELD <fs_mseg>-matnr.
*******            SET PARAMETER ID 'CHA' FIELD <fs_mseg>-charg.
*******            CALL TRANSACTION 'MSC3N' AND SKIP FIRST SCREEN. "#EC CI_CALLTA
*******          ENDIF.
*******        WHEN 'IT_MSEG-AUFNR'.
*******          IF <fs_mseg>-aufnr ne ''.
*******            SET PARAMETER ID 'BR1' FIELD <fs_mseg>-aufnr.
*******            CALL TRANSACTION 'COR3' AND SKIP FIRST SCREEN. "#EC CI_CALLTA
*******          ENDIF.
*******      ENDCASE.
      CASE FU_SELFIELD-FIELDNAME.
        WHEN 'CHARG'.
          IF <FS_MSEG>-MATNR NE '' AND <FS_MSEG>-CHARG NE ''.
            SET PARAMETER ID 'MAT' FIELD <FS_MSEG>-MATNR.
            SET PARAMETER ID 'CHA' FIELD <FS_MSEG>-CHARG.
            CALL TRANSACTION 'MSC3N' AND SKIP FIRST SCREEN. "#EC CI_CALLTA
          ENDIF.
*******        WHEN 'AUFNR'.
*******          IF <fs_mseg>-aufnr ne ''.
*******            SET PARAMETER ID 'BR1' FIELD <fs_mseg>-aufnr.
*******            CALL TRANSACTION 'COR3' AND SKIP FIRST SCREEN. "#EC CI_CALLTA
*******          ENDIF.
      ENDCASE.
    WHEN  'GRADE'.
      PERFORM COLLECT_DATA_GRADE.
      PERFORM DISPLAY_DATA_GRADE.
    WHEN  'SHIFT'.
      PERFORM COLLECT_DATA_SHIFT.
      PERFORM DISPLAY_DATA_SHIFT.
    WHEN  'SALES'.
      PERFORM SELECT_DATA_SALES.
      PERFORM WRITE_DATA_SALES.

  ENDCASE.

*  fu_selfield-refresh = 'X'.

ENDFORM.                    "F_USER_COMMAND
*&---------------------------------------------------------------------*
*&      Form  COLLECT_DATA_GRADE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM COLLECT_DATA_GRADE .

  CLEAR: IT_CRIT, IT_MSEG2.
  REFRESH: IT_CRIT, IT_MSEG2.

  IT_MSEG2[] = IT_MSEG[].

  UNASSIGN <FS_MSEG2>.
  SORT IT_MSEG2 BY LINE CRIT ZZCODE GRADE.
  LOOP AT IT_MSEG2 ASSIGNING <FS_MSEG2>.
    IT_CRIT-LINE   = <FS_MSEG2>-LINE.
    IT_CRIT-ZZCODE = <FS_MSEG2>-ZZCODE.
    IT_CRIT-GRADE  = <FS_MSEG2>-GRADE.
    IT_CRIT-MENGE  = <FS_MSEG2>-MENGE.
    IT_CRIT-MEINS  = <FS_MSEG2>-MEINS.

    COLLECT IT_CRIT.
    CLEAR IT_CRIT.
  ENDLOOP.

ENDFORM.                    " COLLECT_DATA_GRADE
*&---------------------------------------------------------------------*
*&      Form  DISPLAY_DATA_GRADE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DISPLAY_DATA_GRADE .
  CALL SCREEN 100 STARTING AT 10 01
                  ENDING   AT 75 24.
ENDFORM.                    " DISPLAY_DATA_GRADE
*&---------------------------------------------------------------------*
*&      Form  print_grade
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM PRINT_GRADE .
  DATA: BEGIN OF IT_DOWN OCCURS 10,
          LINE   LIKE  AUSP-ATWRT,
          ZZCODE LIKE  AUSP-ATWRT,
          GRADE  LIKE  AUSP-ATWRT,
          MENGE  LIKE  AUSP-ATWRT,
          MEINS  LIKE  MSEG-MEINS,
        END OF IT_DOWN.

  DATA : BEGIN OF IT_FIELDNAMES OCCURS 0,
           FIELD(30),
         END OF IT_FIELDNAMES.

  TABLES RLGRAP.
  DATA DEF_PATH LIKE RLGRAP-FILENAME.
  DATA: TMP_FILENAME LIKE RLGRAP-FILENAME.
  DATA V_FILENAME TYPE STRING.

  CLEAR IT_DOWN.
  REFRESH IT_DOWN.

  LOOP AT IT_CRIT.
    IT_DOWN-LINE   =  IT_CRIT-LINE.
    IT_DOWN-ZZCODE =  IT_CRIT-ZZCODE.
    IT_DOWN-GRADE  =  IT_CRIT-GRADE.
    WRITE IT_CRIT-MENGE TO IT_DOWN-MENGE DECIMALS 3.
    IT_DOWN-MEINS  =  IT_CRIT-MEINS.

    APPEND IT_DOWN.
    CLEAR IT_DOWN.
  ENDLOOP.

  REFRESH IT_FIELDNAMES.
  CLEAR IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Production Line'.                  "#EC NOTEXT

  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Type Film'.                        "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Grade Film'.                       "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Quantity'.                         "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'UoM'.                              "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  CALL FUNCTION 'WS_FILENAME_GET'
    EXPORTING
      DEF_FILENAME     = RLGRAP-FILENAME
      DEF_PATH         = DEF_PATH
*     MASK             = '*txt'
*     mask             = tmp_mask
*     mode             = mode
*     TITLE            = ' '
    IMPORTING
      FILENAME         = TMP_FILENAME
*     RC               =
    EXCEPTIONS
      INV_WINSYS       = 01
      NO_BATCH         = 02
      SELECTION_CANCEL = 03
      SELECTION_ERROR  = 04.

  IF SY-SUBRC = 0.
    RLGRAP-FILENAME = TMP_FILENAME.
  ELSE.
    EXIT.
  ENDIF.

  V_FILENAME = RLGRAP-FILENAME.

  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      FILENAME                = V_FILENAME
      FILETYPE                = 'DBF'
    TABLES
      DATA_TAB                = IT_DOWN
      FIELDNAMES              = IT_FIELDNAMES
    EXCEPTIONS
      FILE_WRITE_ERROR        = 1
      NO_BATCH                = 2
      GUI_REFUSE_FILETRANSFER = 3
      INVALID_TYPE            = 4
      NO_AUTHORITY            = 5
      UNKNOWN_ERROR           = 6
      HEADER_NOT_ALLOWED      = 7
      SEPARATOR_NOT_ALLOWED   = 8
      FILESIZE_NOT_ALLOWED    = 9
      HEADER_TOO_LONG         = 10
      DP_ERROR_CREATE         = 11
      DP_ERROR_SEND           = 12
      DP_ERROR_WRITE          = 13
      UNKNOWN_DP_ERROR        = 14
      ACCESS_DENIED           = 15
      DP_OUT_OF_MEMORY        = 16
      DISK_FULL               = 17
      DP_TIMEOUT              = 18
      FILE_NOT_FOUND          = 19
      DATAPROVIDER_EXCEPTION  = 20
      CONTROL_FLUSH_ERROR     = 21
      OTHERS                  = 22.

  IF SY-SUBRC <> 0.
    MESSAGE I000(0K) WITH 'Download error'.                 "#EC NOTEXT
    STOP.
  ENDIF.
ENDFORM.                    " print_grade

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
*&  Form F_SHIFT_PRODUKSI_2027
*&---------------------------------------------------------------------*
*  Semua penentuan Shift dan Group produksi program ini ada di sini.
*  Jangan menulis aturan jam shift di tempat lain.
*
*  CUT OFF jadwal shift : dari mapping ZMAP_TYPE, 1 baris untuk semua
*  program shift: TCODE kosong, PROG ZTMAP_SHIFT, TYPE SHIFT,
*  OPT CUTOFF, VALUE 1, TEXT1 = tanggal YYYYMMDD, TEXT2 = jam HHMMSS.
*  Baris tidak ada / dihapus / format salah -> 31.12.2026 23:00:00.
*  Waktu acuan program  : tanggal/jam dokumen GR (MKPF-CPUDT / CPUTM)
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
*       Jam mulai START_TIME s/d 23:59:59 = hari produksi besok.
*
*  B. Waktu <  cut off -> JADWAL LAMA (blok ELSE)
*     Shift I 00:00-07:00, Shift II 07:00-15:30, Shift III 15:30-24:00.
*     Logika lama dibiarkan apa adanya (termasuk cara baca ZGROUP
*     lama) supaya hasil laporan/label historis tidak berubah.
*&---------------------------------------------------------------------*
*  Hasil: PS_MSEG-SHIFT_NO dan PS_MSEG-PROD_DATE (tanggal produksi).
*&---------------------------------------------------------------------*
FORM F_SHIFT_PRODUKSI_2027 CHANGING PS_MSEG TYPE TY_MSEG.
  STATICS: SV_CUTOFF_READ TYPE C,
           SV_CUTOFF_DATE TYPE D,
           SV_CUTOFF_TIME TYPE T.
  DATA: LS_CUTOFF      TYPE ZMAP_TYPE,
        LV_CUTOFF_DATE TYPE D,
        LV_CUTOFF_TIME TYPE T.
  DATA: LS_MAP_SHIFT TYPE ZTMAP_SHIFT.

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

  CLEAR PS_MSEG-SHIFT_NO.
  PS_MSEG-PROD_DATE = PS_MSEG-BUDAT.

  IF PS_MSEG-CPUDT > SV_CUTOFF_DATE OR
     ( PS_MSEG-CPUDT = SV_CUTOFF_DATE AND
       PS_MSEG-CPUTM >= SV_CUTOFF_TIME ).
*   ---- A. JADWAL BARU ------------------------------------------------
    PS_MSEG-PROD_DATE = PS_MSEG-CPUDT.
    SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_SHIFT
      WHERE START_TIME <= PS_MSEG-CPUTM
      AND   END_TIME   >  PS_MSEG-CPUTM.
    IF SY-SUBRC <> 0.
*     Shift lewat tengah malam (START_TIME > END_TIME)
      SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_SHIFT
        WHERE START_TIME > ZTMAP_SHIFT~END_TIME
        AND ( START_TIME <= PS_MSEG-CPUTM OR
              END_TIME   >  PS_MSEG-CPUTM ).
    ENDIF.
    IF SY-SUBRC = 0.
      PS_MSEG-SHIFT_NO = LS_MAP_SHIFT-COUNTER.
*     Bagian malam shift lewat tengah malam -> hari produksi besok
      IF LS_MAP_SHIFT-START_TIME > LS_MAP_SHIFT-END_TIME.
        IF PS_MSEG-CPUTM >= LS_MAP_SHIFT-START_TIME.
          PS_MSEG-PROD_DATE = PS_MSEG-PROD_DATE + 1.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
*   ---- B. JADWAL LAMA (logika asli, jangan diubah) --------------------
    IF PS_MSEG-CPUTM >= '000000' AND PS_MSEG-CPUTM <= '065959'.
      PS_MSEG-SHIFT_NO = '1'.
    ELSEIF PS_MSEG-CPUTM >= '070000' AND PS_MSEG-CPUTM <= '152959'.
      PS_MSEG-SHIFT_NO = '2'.
    ELSEIF PS_MSEG-CPUTM >= '153000' AND PS_MSEG-CPUTM <= '235959'.
      PS_MSEG-SHIFT_NO = '3'.
    ENDIF.
  ENDIF.
ENDFORM.                    "F_SHIFT_PRODUKSI_2027

*&---------------------------------------------------------------------*
*&      Form  COLLECT_DATA_SHIFT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM COLLECT_DATA_SHIFT .
  DATA: LV_SHIFT TYPE CHAR3,
        LV_QTY_FIELD TYPE SLIS_FIELDNAME,
        LV_ROLL_FIELD TYPE SLIS_FIELDNAME.
  FIELD-SYMBOLS: <LV_QTY> TYPE MSEG-MENGE,
                 <LV_ROLL> TYPE P.

  CLEAR: IT_SHIFT, IT_MSEG2, V_ROLL1, V_ROLL2, V_ROLL3.
  REFRESH: IT_SHIFT, IT_MSEG2.

  IT_MSEG2[] = IT_MSEG[].

  DELETE IT_MSEG2 WHERE LINE EQ ''.

  UNASSIGN <FS_MSEG2>.
  SORT IT_MSEG2 BY LINE CRIT ZZCODE GRADE.
  LOOP AT IT_MSEG2 ASSIGNING <FS_MSEG2>.

    IT_SHIFT-LINE   = <FS_MSEG2>-LINE.
    IT_SHIFT-ARBPL  = <FS_MSEG2>-ARBPL.
    IT_SHIFT-MATNR  = <FS_MSEG2>-MATNR.
    IT_SHIFT-ZZCODE = <FS_MSEG2>-ZZCODE.
    IT_SHIFT-CRIT   = <FS_MSEG2>-CRIT.
    IT_SHIFT-GRADE  = <FS_MSEG2>-GRADE.
    CONDENSE <FS_MSEG2>-LENGTH NO-GAPS.
    IT_SHIFT-LENGTH = <FS_MSEG2>-LENGTH.
    CONDENSE <FS_MSEG2>-WIDTH NO-GAPS.
    IT_SHIFT-WIDTH  =  <FS_MSEG2>-WIDTH.
*   Use the mapped COUNTER to find a column on screen 0200.
*   If the screen has no column for that shift, keep the legacy total.
    IF <FS_MSEG2>-SHIFT_NO IS NOT INITIAL.
      WRITE <FS_MSEG2>-SHIFT_NO TO LV_SHIFT LEFT-JUSTIFIED.
      CONDENSE LV_SHIFT NO-GAPS.
      CONCATENATE 'MENG' LV_SHIFT INTO LV_QTY_FIELD.
      CONCATENATE 'ROLL' LV_SHIFT INTO LV_ROLL_FIELD.
      UNASSIGN: <LV_QTY>, <LV_ROLL>.
      ASSIGN COMPONENT LV_QTY_FIELD OF STRUCTURE IT_SHIFT TO <LV_QTY>.
      ASSIGN COMPONENT LV_ROLL_FIELD OF STRUCTURE IT_SHIFT TO <LV_ROLL>.
      IF <LV_QTY> IS ASSIGNED AND <LV_ROLL> IS ASSIGNED.
        <LV_QTY> = <FS_MSEG2>-MENGE.
        <LV_ROLL> = 1.
      ENDIF.
    ENDIF.
    IT_SHIFT-TOTAL  =  IT_SHIFT-MENG1 + IT_SHIFT-MENG2 + IT_SHIFT-MENG3.
    IT_SHIFT-TROLL  =  IT_SHIFT-ROLL1 + IT_SHIFT-ROLL2 + IT_SHIFT-ROLL3.

    COLLECT IT_SHIFT.
    CLEAR IT_SHIFT.

  ENDLOOP.

****** modify by ALV
*****  delete it_shift where line eq ''.

ENDFORM.                    " COLLECT_DATA_SHIFT
*&---------------------------------------------------------------------*
*&      Form  DISPLAY_DATA_SHIFT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DISPLAY_DATA_SHIFT .
  CALL SCREEN 200 STARTING AT 10 01
                  ENDING   AT 100 24.
ENDFORM.                    " DISPLAY_DATA_SHIFT

*&---------------------------------------------------------------------*
*&      Form  print_shift
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM PRINT_SHIFT .
  DATA: BEGIN OF IT_DOWN OCCURS 10,
          LINE   LIKE  AUSP-ATWRT,
          MATNR  LIKE  AUSP-ATWRT,
          ZZCODE LIKE  AUSP-ATWRT,
          CRIT   LIKE  AUSP-ATWRT,
          GRADE  LIKE  AUSP-ATWRT,
          LENGTH LIKE  AUSP-ATWRT,
          WIDTH  LIKE  AUSP-ATWRT,
          MENG1  LIKE  AUSP-ATWRT,
          ROLL1  LIKE  AUSP-ATWRT,
          MENG2  LIKE  AUSP-ATWRT,
          ROLL2  LIKE  AUSP-ATWRT,
          MENG3  LIKE  AUSP-ATWRT,
          ROLL3  LIKE  AUSP-ATWRT,
          TOTAL  LIKE  AUSP-ATWRT,
          TROLL  LIKE  AUSP-ATWRT,
          ARBPL  LIKE  AUSP-ATWRT,
        END OF IT_DOWN.

  DATA : BEGIN OF IT_FIELDNAMES OCCURS 0,
           FIELD(30),
         END OF IT_FIELDNAMES.

  DATA DEF_PATH LIKE RLGRAP-FILENAME.
  DATA: TMP_FILENAME LIKE RLGRAP-FILENAME.
  DATA V_FILENAME TYPE STRING.

  CLEAR IT_DOWN.
  REFRESH IT_DOWN.

  LOOP AT IT_SHIFT.
    IT_DOWN-LINE   =  IT_SHIFT-LINE.
    IT_DOWN-MATNR  =  IT_SHIFT-MATNR.
    IT_DOWN-ZZCODE =  IT_SHIFT-ZZCODE.
    IT_DOWN-CRIT   =  IT_SHIFT-CRIT.
    IT_DOWN-GRADE  =  IT_SHIFT-GRADE.
    IT_DOWN-LENGTH =  IT_SHIFT-LENGTH.
    IT_DOWN-WIDTH  =  IT_SHIFT-WIDTH.
    IT_DOWN-ARBPL  =  IT_SHIFT-ARBPL.
    WRITE IT_SHIFT-MENG1 TO IT_DOWN-MENG1 DECIMALS 3.
    WRITE IT_SHIFT-ROLL1 TO IT_DOWN-ROLL1 DECIMALS 3.
    WRITE IT_SHIFT-MENG2 TO IT_DOWN-MENG2 DECIMALS 3.
    WRITE IT_SHIFT-ROLL2 TO IT_DOWN-ROLL2 DECIMALS 3.
    WRITE IT_SHIFT-MENG3 TO IT_DOWN-MENG3 DECIMALS 3.
    WRITE IT_SHIFT-ROLL3 TO IT_DOWN-ROLL3 DECIMALS 3.
    WRITE IT_SHIFT-TOTAL TO IT_DOWN-TOTAL DECIMALS 3.
    WRITE IT_SHIFT-TROLL TO IT_DOWN-TROLL DECIMALS 3.

    APPEND IT_DOWN.
    CLEAR IT_DOWN.
  ENDLOOP.

  REFRESH IT_FIELDNAMES.
  CLEAR IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Production Line'.                  "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Material'.                         "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Type Film'.                        "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Criteria Film'.                    "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Grade Film'.                       "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Length'.                           "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Width'.                            "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Qty Shift 1'.                      "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Roll Shift 1'.                     "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Qty Shift 2'.                      "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Roll Shift 2'.                     "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Qty Shift 3'.                      "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Roll Shift 3'.                     "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Total'.                            "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Total Roll'.                       "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  CALL FUNCTION 'WS_FILENAME_GET'
    EXPORTING
      DEF_FILENAME     = RLGRAP-FILENAME
      DEF_PATH         = DEF_PATH
*     MASK             = '*txt'
*     mask             = tmp_mask
*     mode             = mode
*     TITLE            = ' '
    IMPORTING
      FILENAME         = TMP_FILENAME
*     RC               =
    EXCEPTIONS
      INV_WINSYS       = 01
      NO_BATCH         = 02
      SELECTION_CANCEL = 03
      SELECTION_ERROR  = 04.

  IF SY-SUBRC = 0.
    RLGRAP-FILENAME = TMP_FILENAME.
  ELSE.
    EXIT.
  ENDIF.

  V_FILENAME = RLGRAP-FILENAME.

  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      FILENAME                = V_FILENAME
      FILETYPE                = 'DBF'
*     MODE                    = ' '
*     write_field_separator   = 'X'
    TABLES
      DATA_TAB                = IT_DOWN
      FIELDNAMES              = IT_FIELDNAMES
    EXCEPTIONS
      FILE_WRITE_ERROR        = 1
      NO_BATCH                = 2
      GUI_REFUSE_FILETRANSFER = 3
      INVALID_TYPE            = 4
      NO_AUTHORITY            = 5
      UNKNOWN_ERROR           = 6
      HEADER_NOT_ALLOWED      = 7
      SEPARATOR_NOT_ALLOWED   = 8
      FILESIZE_NOT_ALLOWED    = 9
      HEADER_TOO_LONG         = 10
      DP_ERROR_CREATE         = 11
      DP_ERROR_SEND           = 12
      DP_ERROR_WRITE          = 13
      UNKNOWN_DP_ERROR        = 14
      ACCESS_DENIED           = 15
      DP_OUT_OF_MEMORY        = 16
      DISK_FULL               = 17
      DP_TIMEOUT              = 18
      FILE_NOT_FOUND          = 19
      DATAPROVIDER_EXCEPTION  = 20
      CONTROL_FLUSH_ERROR     = 21
      OTHERS                  = 22.

  IF SY-SUBRC <> 0.
    MESSAGE I000(0K) WITH 'Download error'.                 "#EC NOTEXT
    STOP.
  ENDIF.

ENDFORM.                    " print_shift
*&---------------------------------------------------------------------*
*&      Form  SELECT_DATA_SALES
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM SELECT_DATA_SALES .

  CLEAR: IT_MSEG2, IT_SALE, IT_DATS, IT_DATT.
  REFRESH: IT_MSEG2, IT_SALE, IT_DATS, IT_DATT.

  IT_MSEG2[] = IT_MSEG[].

  UNASSIGN <FS_MSEG2>.
  SORT IT_MSEG2 BY CHARG.

  LOOP AT IT_MSEG2 ASSIGNING <FS_MSEG2>.
    CLEAR: <FS_MSEG2>-BOX.
    MOVE-CORRESPONDING <FS_MSEG2> TO IT_SALE.
    IT_SALE-PCONV  =  <FS_MSEG2>-ZCONV.
    MOVE-CORRESPONDING <FS_MSEG2> TO IT_DATT.
    IF <FS_MSEG2>-CHARG NE SPACE.
      AT NEW CHARG.

        CLEAR IT_MSKA.
        REFRESH IT_MSKA.

        SELECT MATNR CHARG VBELN POSNR WERKS LGORT KALAB KASPE INTO TABLE IT_MSKA FROM MSKA WHERE MATNR = <FS_MSEG2>-MATNR AND
                                                                                                  CHARG = <FS_MSEG2>-CHARG.
      ENDAT.

      IF IT_MSKA[] IS NOT INITIAL.
        LOOP AT IT_MSKA WHERE KALAB <> 0 OR KASPE <> 0.
          IT_SALE-VBELN  =  IT_MSKA-VBELN.
          IT_SALE-POSNR  =  IT_MSKA-POSNR.

          SELECT SINGLE PERNR INTO VBPA-PERNR FROM VBPA WHERE VBELN = IT_SALE-VBELN AND PARVW = 'VE'.
          SELECT SINGLE ENAME INTO IT_SALE-ZNAME FROM PA0001 WHERE PERNR = VBPA-PERNR.

          SELECT SINGLE KUNNR INTO VBPA-KUNNR FROM VBPA WHERE VBELN = IT_SALE-VBELN AND PARVW = 'WE'.
          SELECT SINGLE NAME1 INTO IT_SALE-NAME1 FROM KNA1 WHERE KUNNR = VBPA-KUNNR.

          SELECT SINGLE KUNNR INTO VBPA-KUNNR FROM VBPA WHERE VBELN = IT_SALE-VBELN AND PARVW = 'AG'.
          SELECT SINGLE NAME1 INTO IT_SALE-NAME2 FROM KNA1 WHERE KUNNR = VBPA-KUNNR.

          IT_DATT-VBELN  =  IT_MSKA-VBELN.
          IT_DATT-POSNR  =  IT_MSKA-POSNR.
*          EXIT.
        ENDLOOP.

        IF SY-SUBRC <> 0.
          READ TABLE IT_MSKA WITH KEY WERKS = <FS_MSEG2>-WERKS
                                     LGORT = <FS_MSEG2>-LGORT.
          IF SY-SUBRC = 0.
            IT_SALE-VBELN  =  ''.
            IT_SALE-POSNR  =  ''.

            IF IT_SALE-VBELN NE ''.
              SELECT SINGLE PERNR INTO VBPA-PERNR FROM VBPA WHERE VBELN = IT_SALE-VBELN AND PARVW = 'VE'.
              SELECT SINGLE ENAME INTO IT_SALE-ZNAME FROM PA0001 WHERE PERNR = VBPA-PERNR.

              SELECT SINGLE KUNNR INTO VBPA-KUNNR FROM VBPA WHERE VBELN = IT_SALE-VBELN AND PARVW = 'WE'.
              SELECT SINGLE NAME1 INTO IT_SALE-NAME1 FROM KNA1 WHERE KUNNR = VBPA-KUNNR.

              SELECT SINGLE KUNNR INTO VBPA-KUNNR FROM VBPA WHERE VBELN = IT_SALE-VBELN AND PARVW = 'AG'.
              SELECT SINGLE NAME1 INTO IT_SALE-NAME2 FROM KNA1 WHERE KUNNR = VBPA-KUNNR.
            ENDIF.

            IT_DATT-VBELN  =  IT_MSKA-VBELN.
            IT_DATT-POSNR  =  IT_MSKA-POSNR.
          ENDIF.
        ENDIF.

      ENDIF.
    ENDIF.

    IF <FS_MSEG2>-CHARG NE ''.
      COLLECT IT_SALE.
    ENDIF.

    APPEND IT_DATT.
    CLEAR IT_DATT.
    CLEAR IT_SALE.

  ENDLOOP.

ENDFORM.                    " SELECT_DATA_SALES
*&---------------------------------------------------------------------*
*&      Form  WRITE_DATA_SALES
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM WRITE_DATA_SALES .
  PERFORM F_FIELD_CATALOG_SALES.
  PERFORM F_LAYOUT_SALES.
  PERFORM F_LIST_DETAIL_SALES.
ENDFORM.                    " WRITE_DATA_SALES

*&---------------------------------------------------------------------*
*&      Form  f_field_catalog_sales
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_FIELD_CATALOG_SALES .
  REFRESH: T_FIELDCAT.
  PERFORM F_ALV_FIELDCATG_ICON USING 'IT_SALE' :
   'VBELN'  '' ''  '' '10' 'SO Number'      '' 'X' '' '',   "#EC NOTEXT
   'POSNR'  '' ''  '' '6'  'SO Item'        '' ' ' '' '',   "#EC NOTEXT
   'ZZCODE' '' ''  '' '10' 'Type Film'      '' ' ' '' '',   "#EC NOTEXT
   'WIDTH'  '' ''  '' '10' 'Width'          '' ' ' '' '',   "#EC NOTEXT
   'LENGTH' '' ''  '' '10' 'Length'         '' ' ' '' '',   "#EC NOTEXT
   'TREAT'  '' ''  '' '10' 'Treatment'      '' ' ' '' '',   "#EC NOTEXT
   'ZCONV'  '' ''  '' '10' 'Qty Produced'   '' ' ' '' '',   "#EC NOTEXT
   'ZNAME'  '' ''  '' '20' 'Sales Employee' '' ' ' '' '',   "#EC NOTEXT
   'NAME1'  '' ''  '' '20' 'Ship To Party'  '' ' ' '' '',   "#EC NOTEXT
   'LINE'   '' ''  '' '12' 'Prod. Line'  '' ' ' '' ''.      "#EC NOTEXT

ENDFORM.                    " f_field_catalog_sales


*&---------------------------------------------------------------------*
*&      Form  f_layout_sales
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_LAYOUT_SALES .
  CLEAR WA_LAYOUT.
  WA_LAYOUT-ZEBRA = 'X'.
  WA_LAYOUT-CONFIRMATION_PROMPT = 'X'.
  WA_LAYOUT-SUBTOTALS_TEXT = 'Sub Total'.                   "#EC NOTEXT
  WA_LAYOUT-TOTALS_TEXT = 'Total'.                          "#EC NOTEXT
  WA_LAYOUT-BOX_FIELDNAME = 'BOX'.
  WA_LAYOUT-CELL_MERGE = 'X'.
  WA_LAYOUT-COLWIDTH_OPTIMIZE = 'X'.
ENDFORM.                    " f_layout_sales


*&---------------------------------------------------------------------*
*&      Form  f_list_detail_sales
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_LIST_DETAIL_SALES .
  D_REPID = SY-REPID.
  T_PRINT-NO_PRINT_LISTINFOS = 'X'.
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      I_CALLBACK_PROGRAM       = D_REPID
      I_CALLBACK_USER_COMMAND  = 'F_USER_COMMAND_SALES'
      I_CALLBACK_PF_STATUS_SET = 'F_GUI_STATUS_SALES'
      IS_LAYOUT                = WA_LAYOUT
      IT_FIELDCAT              = T_FIELDCAT[]
      IT_EVENTS                = T_EVENTS[]
      IT_EVENT_EXIT            = T_EVENT_EXIT[]
      I_DEFAULT                = 'X'
      I_SAVE                   = 'A'
      IS_VARIANT               = WA_VARIANTE
      IS_PRINT                 = T_PRINT
      IT_SORT                  = T_SORT[]
      IT_EXCLUDING             = T_EXCLUDING[]
      I_BYPASSING_BUFFER       = 'X'
    TABLES
      T_OUTTAB                 = IT_SALE
    EXCEPTIONS
      PROGRAM_ERROR            = 1
      OTHERS                   = 2.

ENDFORM.                    " f_list_detail_sales

*&---------------------------------------------------------------------
*&      Form  F_GUI_STATUS
*&---------------------------------------------------------------------
FORM F_GUI_STATUS_SALES USING FT_EXTAB TYPE SLIS_T_EXTAB.
  REFRESH FT_EXTAB.
  CLEAR FT_EXTAB.
  APPEND 'GRADE' TO FT_EXTAB.
  APPEND 'SALES' TO FT_EXTAB.
  APPEND 'SHIFT' TO FT_EXTAB.

  SET PF-STATUS 'STANDARD_FULLSCREEN' EXCLUDING FT_EXTAB.
ENDFORM.                    " F_ALV_STATUS

*&---------------------------------------------------------------------*
*&      Form  F_USER_COMMAND
*&---------------------------------------------------------------------*
FORM F_USER_COMMAND_SALES USING FU_UCOMM LIKE SY-UCOMM
                          FU_SELFIELD TYPE SLIS_SELFIELD.
  DATA: LT_HUS TYPE HUM_VENUM_T.

  SY-LSIND = 0.
  CASE FU_UCOMM.
    WHEN '&IC1'.
      READ TABLE IT_SALE INDEX FU_SELFIELD-TABINDEX.
      CASE FU_SELFIELD-SEL_TAB_FIELD.
        WHEN 'IT_SALE-VBELN'.
          IF IT_SALE-VBELN NE ''.
            SET PARAMETER ID 'AUN' FIELD IT_SALE-VBELN.
            CALL TRANSACTION 'VA03' AND SKIP FIRST SCREEN. "#EC CI_CALLTA
          ENDIF.
      ENDCASE.
    WHEN 'DETAIL'.
      READ TABLE IT_SALE WITH KEY BOX = 'X'.
      IF SY-SUBRC = 0.
        PERFORM SELECT_STOCK.
      ELSE.
*        MESSAGE i001(00) WITH 'Please select at least one line'. "#EC NOTEXT
        MESSAGE 'Please select at least one line' TYPE 'I'. "#EC NOTEXT
        EXIT.
      ENDIF.
  ENDCASE.

ENDFORM.                    "F_USER_COMMAND

*&---------------------------------------------------------------------*
*&      Form  select_stock
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM SELECT_STOCK .
  CLEAR IT_DATS.
  REFRESH IT_DATS.

  LOOP AT IT_SALE WHERE BOX = 'X'.
    LOOP AT IT_DATT WHERE VBELN = IT_SALE-VBELN AND POSNR = IT_SALE-POSNR.
      MOVE-CORRESPONDING IT_DATT TO IT_DATS.
      CONDENSE IT_DATS-LENGTH NO-GAPS.
      CONDENSE IT_DATS-WIDTH  NO-GAPS.

      APPEND IT_DATS.
      CLEAR IT_DATS.
    ENDLOOP.
  ENDLOOP.

  CALL SCREEN 300 STARTING AT 10 01
                  ENDING   AT 75 24.

ENDFORM.                    " select_stock
*&---------------------------------------------------------------------*
*&      Form  DOWNLOAD_SALES
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM DOWNLOAD_SALES .

  DATA: BEGIN OF IT_DOWN OCCURS 10,
          VBELN  LIKE  VBAP-VBELN,
          POSNR  LIKE  VBAP-POSNR,
          MATNR  LIKE  VBAP-MATNR,
          CHARG  LIKE  MSEG-CHARG,
          MENGE  LIKE  AUSP-ATWRT,
          MEINS  LIKE  MSEG-MEINS,
          BUDAT  LIKE  MKPF-BUDAT,
          CPUTM  LIKE  MKPF-CPUTM,
          THICK  LIKE  AUSP-ATWRT,
          ZZCODE LIKE  AUSP-ATWRT,
          WIDTH  LIKE  AUSP-ATWRT,
          LENGTH LIKE  AUSP-ATWRT,
          NOROLL LIKE  CAWN-ATWRT,
        END OF IT_DOWN.

  DATA : BEGIN OF IT_FIELDNAMES OCCURS 0,
           FIELD(30),
         END OF IT_FIELDNAMES.

  DATA DEF_PATH LIKE RLGRAP-FILENAME.
  DATA: TMP_FILENAME LIKE RLGRAP-FILENAME.
  DATA V_FILENAME TYPE STRING.
  DATA: VMESS TYPE STRING.

  CLEAR IT_DOWN.
  REFRESH IT_DOWN.

  UNASSIGN <FS_MSEG>.
*  LOOP AT it_mseg ASSIGNING <fs_mseg>.
  LOOP AT IT_DATS ASSIGNING <FS_MSEG>.
    CLEAR: VMESS.
    IT_DOWN-VBELN  = <FS_MSEG>-VBELN.
    IT_DOWN-POSNR  = <FS_MSEG>-POSNR.
    IT_DOWN-MATNR  = <FS_MSEG>-MATNR.
    IT_DOWN-CHARG  = <FS_MSEG>-CHARG.
    WRITE <FS_MSEG>-MENGE TO IT_DOWN-MENGE EXPONENT 0 DECIMALS 3.
    IT_DOWN-MEINS  = <FS_MSEG>-MEINS.
    IT_DOWN-BUDAT  = <FS_MSEG>-BUDAT.
    IT_DOWN-CPUTM  = <FS_MSEG>-CPUTM.
*    it_down-zzcode = <fs_mseg>-zzcode.
    FIND '-' IN <FS_MSEG>-ZZCODE.
    IF SY-SUBRC = 0.
      SPLIT <FS_MSEG>-ZZCODE AT '-' INTO IT_DOWN-THICK IT_DOWN-ZZCODE.
    ELSE.
      IT_DOWN-ZZCODE  = <FS_MSEG>-ZZCODE.
    ENDIF.
    IT_DOWN-WIDTH  = <FS_MSEG>-WIDTH.
    IT_DOWN-LENGTH = <FS_MSEG>-LENGTH.
    IT_DOWN-NOROLL = <FS_MSEG>-NOROLL.

    APPEND IT_DOWN.
    CLEAR IT_DOWN.
  ENDLOOP.

  REFRESH IT_FIELDNAMES.
  CLEAR IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'SO Number'.                        "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'SO Item'.                          "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Material'.                         "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Batch Number'.                     "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Qty'.                              "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'UoM'.                              "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Prod.Date'.                        "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Prod.Time'.                        "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Type Film'.                        "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Thickness'.                        "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Width'.                            "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Length'.                           "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  IT_FIELDNAMES-FIELD = 'Roll Number'.                      "#EC NOTEXT
  APPEND IT_FIELDNAMES.

  CALL FUNCTION 'WS_FILENAME_GET'
    EXPORTING
      DEF_FILENAME     = RLGRAP-FILENAME
      DEF_PATH         = DEF_PATH
    IMPORTING
      FILENAME         = TMP_FILENAME
    EXCEPTIONS
      INV_WINSYS       = 01
      NO_BATCH         = 02
      SELECTION_CANCEL = 03
      SELECTION_ERROR  = 04.

  IF SY-SUBRC = 0.
    RLGRAP-FILENAME = TMP_FILENAME.
  ELSE.
    EXIT.
  ENDIF.

  V_FILENAME = RLGRAP-FILENAME.

  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      FILENAME                = V_FILENAME
      FILETYPE                = 'DBF'
    TABLES
      DATA_TAB                = IT_DOWN
      FIELDNAMES              = IT_FIELDNAMES
    EXCEPTIONS
      FILE_WRITE_ERROR        = 1
      NO_BATCH                = 2
      GUI_REFUSE_FILETRANSFER = 3
      INVALID_TYPE            = 4
      NO_AUTHORITY            = 5
      UNKNOWN_ERROR           = 6
      HEADER_NOT_ALLOWED      = 7
      SEPARATOR_NOT_ALLOWED   = 8
      FILESIZE_NOT_ALLOWED    = 9
      HEADER_TOO_LONG         = 10
      DP_ERROR_CREATE         = 11
      DP_ERROR_SEND           = 12
      DP_ERROR_WRITE          = 13
      UNKNOWN_DP_ERROR        = 14
      ACCESS_DENIED           = 15
      DP_OUT_OF_MEMORY        = 16
      DISK_FULL               = 17
      DP_TIMEOUT              = 18
      FILE_NOT_FOUND          = 19
      DATAPROVIDER_EXCEPTION  = 20
      CONTROL_FLUSH_ERROR     = 21
      OTHERS                  = 22.

  IF SY-SUBRC <> 0.
    MESSAGE I000(0K) WITH 'Download error'.                 "#EC NOTEXT
    STOP.
  ENDIF.

ENDFORM.                    " DOWNLOAD_SALES
*&---------------------------------------------------------------------*
*&      Form  WRITE_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM WRITE_DATA .

  DATA : V_THICK  TYPE STRING,
         V_THICK2 TYPE I,
         V_PDATE  TYPE CHAR10.
  DATA:  V_NAME1 LIKE KNA1-NAME1,
         V_VBELN LIKE VBAP-VBELN.

  EXEC SQL.
    CONNECT TO 'TRIASDB' AS 'DBTRIAL'
  ENDEXEC.

  EXEC SQL.
    SET CONNECTION 'DBTRIAL'
  ENDEXEC.

  EXEC SQL.
    DELETE FROM XSR_MPAGI
  ENDEXEC.

** -- bagus
  EXEC SQL.
    COMMIT WORK
  ENDEXEC.
*
  UNASSIGN <FS_MSEG>.
  SORT IT_MSEG BY VBELN POSNR.
  LOOP AT IT_MSEG ASSIGNING <FS_MSEG>.
    CLEAR: V_THICK, V_PDATE.
    FIND '-' IN <FS_MSEG>-ZZCODE.
    IF SY-SUBRC = 0.
      SPLIT <FS_MSEG>-ZZCODE AT '-' INTO <FS_MSEG>-ZZCODE V_THICK.
      V_THICK2 = V_THICK.
    ENDIF.
    CONCATENATE <FS_MSEG>-BUDAT+6(2) '/' <FS_MSEG>-BUDAT+4(2) '/' <FS_MSEG>-BUDAT+0(4) INTO V_PDATE.
    CONDENSE V_PDATE NO-GAPS.
*- get name1
    IF <FS_MSEG>-VBELN NE V_VBELN.
      CLEAR V_NAME1.
      SELECT SINGLE B~NAME1 INTO V_NAME1
        FROM VBPA AS A JOIN ADRC AS B ON A~ADRNR = B~ADDRNUMBER
       WHERE A~VBELN = <FS_MSEG>-VBELN AND A~PARVW = 'SP'.
      IF SY-SUBRC NE 0.
        SELECT SINGLE NAME1 INTO V_NAME1
          FROM VBPA AS A JOIN KNA1 AS B ON A~KUNNR = B~KUNNR
          WHERE A~VBELN = <FS_MSEG>-VBELN.
      ENDIF.
    ENDIF.

*    <FS_MSEG>-PCKNG = V_NAME1.
    V_VBELN = <FS_MSEG>-VBELN.
*- end get name1
    EXEC SQL.
      INSERT INTO XSR_MPAGI(COL001,COL002,COL003,COL004,COL005,COL006,COL007,COL008,COL009,COL010,COL011,COL012,COL013,COL014,COL015,
                            COL016,COL017,COL018,COL019,COL020,COL021,COL022)
      VALUES(:v_pdate,:<fs_mseg>-cputm,:<fs_mseg>-line,:<fs_mseg>-werks,:<fs_mseg>-lgort,:<fs_mseg>-matnr,
             :<fs_mseg>-length,:<fs_mseg>-width,:<fs_mseg>-menge,:<fs_mseg>-grade,:<fs_mseg>-zzcode,:v_thick2,
             :<fs_mseg>-noroll,:<fs_mseg>-charg,:<fs_mseg>-zextra,:<fs_mseg>-vbeln,:<fs_mseg>-posnr, :v_name1,
             :<fs_mseg>-arbpl,:<fs_mseg>-aufnr,:<fs_mseg>-treat,:<fs_mseg>-pckng)
    ENDEXEC.
  ENDLOOP.

  MESSAGE 'Penyimpanan Data ke SQL sukses!!!' TYPE 'I'.

ENDFORM.                    " WRITE_DATA


*&---------------------------------------------------------------------*
*&      Form  fill_so
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM FILL_SO.
  LOOP AT IT_MSEG ASSIGNING <FS_MSEG>.
*    CLEAR <FS_MSEG>-PCKNG.   "clear to fill with customer name
    SELECT SINGLE KDAUF KDPOS
      INTO (<FS_MSEG>-VBELN, <FS_MSEG>-POSNR)
      FROM AFPO
      WHERE AUFNR = <FS_MSEG>-AUFNR.
  ENDLOOP.
ENDFORM.   "fill_so.

*&---------------------------------------------------------------------*
*&      Form  GET_STOCK
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_STOCK.
  CLEAR: IT_STOCK.
  REFRESH: IT_STOCK.

  SELECT DISTINCT MATNR WERKS LGORT CHARG
                  CLABS AS LABST "Unrestricted
                  CINSM AS INSME "In Qual. Insp.
                  CEINM AS EINME "Restricted-Use
                  CSPEM AS SPEME "Blocked
   INTO CORRESPONDING FIELDS OF TABLE IT_STOCK
   FROM MCHB
   FOR ALL ENTRIES IN IT_MSEG
   WHERE MATNR EQ IT_MSEG-MATNR AND
         WERKS EQ IT_MSEG-WERKS AND
         CHARG EQ IT_MSEG-CHARG AND
         ( CLABS > 0 OR CINSM > 0 OR CEINM > 0 OR CSPEM > 0 ).

  SELECT DISTINCT MATNR WERKS LGORT CHARG
                  KALAB AS LABST "Unrestricted
                  KAINS AS INSME "In Qual. Insp.
                  KAEIN AS EINME "Restricted-Use
                  KASPE AS SPEME "Blocked
  APPENDING CORRESPONDING FIELDS OF TABLE IT_STOCK
  FROM MSKA
  FOR ALL ENTRIES IN IT_MSEG
  WHERE MATNR EQ IT_MSEG-MATNR AND
        WERKS EQ IT_MSEG-WERKS AND
        CHARG EQ IT_MSEG-CHARG AND
        CHARG NE '' AND
        ( KALAB > 0 OR KAINS > 0 OR KAEIN > 0 OR KASPE > 0 ).

  SELECT DISTINCT MATNR WERKS CHARG
                  LBLAB AS LABST "Unrestricted
                  LBINS AS INSME "In Qual. Insp.
                  LBEIN AS EINME "Restricted-Use
  APPENDING CORRESPONDING FIELDS OF TABLE IT_STOCK
  FROM MSLB
  FOR ALL ENTRIES IN IT_MSEG
  WHERE MATNR EQ IT_MSEG-MATNR AND
        WERKS EQ IT_MSEG-WERKS AND
        CHARG EQ IT_MSEG-CHARG AND
        ( LBLAB > 0 OR LBINS > 0 OR LBEIN > 0 ).

  SELECT DISTINCT MATNR WERKS CHARG
                  KULAB AS LABST
                  KUINS AS INSME
                  KUEIN AS EINME
  APPENDING CORRESPONDING FIELDS OF TABLE IT_STOCK
  FROM MSKU
  FOR ALL ENTRIES IN IT_MSEG
  WHERE MATNR EQ IT_MSEG-MATNR AND
        WERKS EQ IT_MSEG-WERKS AND
        CHARG EQ IT_MSEG-CHARG AND
        ( KULAB > 0 OR KUINS > 0 OR KUEIN > 0 ).

  DELETE IT_STOCK WHERE LABST EQ 0 AND INSME EQ 0 AND EINME EQ 0 AND SPEME EQ 0.

ENDFORM.                    "GET_STOCK
*&---------------------------------------------------------------------*
*&      Form  GET_DATA_TYB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GET_DATA_TYB .
  DATA: V_ATINN TYPE ATINN.

  SELECT SINGLE ATINN INTO V_ATINN FROM CABN WHERE ATNAM = 'ZZNOROLLTOYOBO2'.

  LOOP AT IT_MSEG.
    CLEAR: IT_MSEG-LOTTYB, IT_MSEG-ROLTYB, IT_MSEG-ROLTYB2.

    SELECT SINGLE LOTNO ROLNO INTO (IT_MSEG-LOTTYB, IT_MSEG-ROLTYB)
      FROM ZMRTYB
     WHERE CHARG = IT_MSEG-CHARG.

    SELECT SINGLE ATWRT INTO IT_MSEG-ROLTYB2
      FROM MCH1
      JOIN AUSP ON AUSP~OBJEK EQ MCH1~CUOBJ_BM
     WHERE MATNR EQ IT_MSEG-MATNR
       AND CHARG EQ IT_MSEG-CHARG
       AND ATINN EQ V_ATINN.

    MODIFY IT_MSEG.

  ENDLOOP.

ENDFORM.                    " GET_DATA_TYB
