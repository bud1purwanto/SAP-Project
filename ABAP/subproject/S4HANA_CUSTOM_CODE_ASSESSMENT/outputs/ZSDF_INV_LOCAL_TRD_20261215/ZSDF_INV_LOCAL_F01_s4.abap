*&---------------------------------------------------------------------*
*&  Include           ZSDF_INV_LOCAL_F01
*&---------------------------------------------------------------------*

*---------------------------------------------------------------------*
*       FORM INVOICE                                                  *
*---------------------------------------------------------------------*
*       Entry INVOICE                                                 *
*---------------------------------------------------------------------*
*  -->  RETURN_CODE                                                   *
*  -->  US_SCREEN                                                     *
*---------------------------------------------------------------------*
FORM ENTRY USING RETURN_CODE US_SCREEN.
  CLEAR RETCODE.
  XSCREEN = US_SCREEN.

  PERFORM PROCESSING USING    US_SCREEN
                     CHANGING RETURN_CODE.

  CASE RETCODE.
    WHEN 0.
      RETURN_CODE = 0.
    WHEN 3.
      RETURN_CODE = 3.
    WHEN OTHERS.
      RETURN_CODE = 1.
  ENDCASE.

ENDFORM.                    "ENTRY


*&--------------------------------------------------------------------*
*&      Form  processing
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
*      -->P_US_SCREENtext
*      -->P_LF_RETCODtext
*---------------------------------------------------------------------*
FORM PROCESSING USING    P_US_SCREEN
                CHANGING P_LF_RETCODE.


  DATA: LS_DELIVERY_KEY TYPE  LESHP_DELIVERY_KEY.

  FIELD-SYMBOLS: <FS_PRINT_DATA_TO_READ> TYPE XFELD.
  DATA: LT_FIELDLIST TYPE TSFFIELDS.

  DATA: LS_FIELDLIST TYPE LINE OF TSFFIELDS.
  DATA: LF_FIELD1 TYPE LINE OF TSFFIELDS.
  DATA: LF_FIELD2 TYPE LINE OF TSFFIELDS.
  DATA: LF_FIELD3 TYPE LINE OF TSFFIELDS.

* set print data requirements
  DO.
    ASSIGN COMPONENT SY-INDEX OF STRUCTURE
                     IS_PRINT_DATA_TO_READ TO <FS_PRINT_DATA_TO_READ>.
    IF SY-SUBRC <> 0. EXIT. ENDIF.
    <FS_PRINT_DATA_TO_READ> = 'X'.
  ENDDO.

  CLEAR : IS_BIL_INVOICE.

  LS_DELIVERY_KEY-VBELN = NAST-OBJKY.

* SmartForm from customizing table TNAPR


  CALL FUNCTION 'SSF_FIELD_LIST'
    EXPORTING
      FORMNAME           = TNAPR-SFORM    "v_formname
    IMPORTING
      FIELDLIST          = LT_FIELDLIST
    EXCEPTIONS
      NO_FORM            = 1
      NO_FUNCTION_MODULE = 2
      OTHERS             = 3.
  IF SY-SUBRC <> 0.
*  error handling
    P_LF_RETCODE = SY-SUBRC.
    PERFORM PROTOCOL_UPDATE.
    CLEAR LT_FIELDLIST.
  ENDIF.


  IF NAST-OBJKY+10 NE SPACE.
    NAST-OBJKY = NAST-OBJKY+16(10).
  ELSE.
    NAST-OBJKY = NAST-OBJKY.
  ENDIF.


* read print data
  CALL FUNCTION 'LB_BIL_INV_OUTP_READ_PRTDATA'
    EXPORTING
      IF_BIL_NUMBER         = NAST-OBJKY
      IF_PARVW              = NAST-PARVW
      IF_PARNR              = NAST-PARNR
      IF_LANGUAGE           = NAST-SPRAS
      IS_PRINT_DATA_TO_READ = IS_PRINT_DATA_TO_READ
    IMPORTING
      ES_BIL_INVOICE        = IS_BIL_INVOICE
    EXCEPTIONS
      RECORDS_NOT_FOUND     = 1
      RECORDS_NOT_REQUESTED = 2
      OTHERS                = 3.
  IF SY-SUBRC <> 0.
    P_LF_RETCODE = SY-SUBRC.
    PERFORM PROTOCOL_UPDATE.
  ENDIF.


*- get PPN
  PERFORM GET_PPN.
*- end of PPN

** Collect data from several tables
  PERFORM F_COLLECT_DATA.
*

*- get remark from DO Item Text
  PERFORM GET_REMARK.

*** Display form
  PERFORM F_DISPLAY_FORM.
ENDFORM.                    "ENTRY

*&---------------------------------------------------------------------*
*&      Form  f_collect_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM F_COLLECT_DATA .
  DATA : IT_VBRK LIKE STANDARD TABLE OF VBRK WITH HEADER LINE,
         IT_LIPST LIKE STANDARD TABLE OF LIPS WITH HEADER LINE,
         IT_VBRP LIKE STANDARD TABLE OF VBRP WITH HEADER LINE,
         WA_VBRK LIKE LINE OF IT_VBRK,
         WA_LIPST LIKE LINE OF IT_LIPST,
         WA_VBRP LIKE LINE OF IT_VBRP.
  DATA:  LC_ZTYPE(10) TYPE C,
         LC_ALIAS  LIKE  AUSP-ATWRT,
         ZTHICKNESS LIKE IBSYMBOL-ATFLV,
         ZWIDTH LIKE IBSYMBOL-ATFLV,
         ZLENGTH LIKE IBSYMBOL-ATFLV,
         ZROLL LIKE IBSYMBOL-ATFLV,
         ZPACK LIKE IBSYMBOL-ATFLV,
         ZSHEET LIKE IBSYMBOL-ATFLV,"ZZNUMBEROFSHEET Add By PST 07 February 2013
         ZM2 LIKE IBSYMBOL-ATFLV,
         ZMT LIKE IBSYMBOL-ATFLV,
         ZCONV  LIKE  AUSP-ATFLV,
         SHT, "Sheet Indicator Add By PST 07 February 2013
         ZCODE  LIKE  AUSP-ATWRT,
         TYPE LIKE IBSYMBOL-ATWRT,
         ZCONV2 LIKE IBSYMBOL-ATFLV, "9-11-2012
         ZCONVOR  LIKE  AUSP-ATFLV,
         LC_ZCONV2(10) TYPE C,
         LC_ZTHICKNESS(10) TYPE C,
         LC_ZWIDTH(10)  TYPE C,
         LC_ZLENGTH(10) TYPE C,
         LC_ZLEFT(10)   TYPE C,
         LC_ZRIGHT(10)  TYPE C,
         LC_ZPRICE(5) TYPE C.

  DATA:  LC_NETWR LIKE VBRK-NETWR,
        LC_NETWR1 LIKE VBRK-NETWR,
        LC_NETWR2 TYPE P DECIMALS 4,
         LC_PPN   LIKE VBRK-NETWR,
         LC_TOTAL LIKE VBRK-NETWR,
         LC_DISCOUNT LIKE VBRK-NETWR,
         LC_DISC TYPE CHAR20,
         LC_DISCAMT TYPE P DECIMALS 2,
         LC_DISCAMTT(20),
         LC_DISCOUNTPER TYPE P DECIMALS 2, " LIKE vbrk-netwr,
         LC_FLAGDISCOUNT(1),
         LC_INSURANCE LIKE VBRK-NETWR,
         LC_FREIGHT LIKE VBRK-NETWR,
         LC_DPP LIKE VBRK-NETWR,
         LC_KMEIN LIKE KONV-KMEIN,
         LC_KMEIN1 LIKE KONV-KMEIN,
         LV_COUNC LIKE KNA1-COUNC. "Add by Dila 05.08.2026

  DATA : LC_COUNT TYPE I.

  DATA : LC_LANGU LIKE SY-LANGU,
         LC_END TYPE CHAR10.
*         V_NAME LIKE  THEAD-TDNAME.

  DATA : LC_SPELL LIKE SPELL,
         RFMNG TYPE P DECIMALS 2,
         TEMP  TYPE P DECIMALS 2,
         TEST  TYPE P DECIMALS 3,
         SATUAN  TYPE  P,
         ZZNETWR TYPE P DECIMALS 2,
         ZTZNETWR TYPE C LENGTH 18," 15,
         TROLLM2   TYPE P DECIMALS 8,
         TKGM2   TYPE P DECIMALS 8,
         TJLHROLL   TYPE P DECIMALS 8,
         TJLHPACK   TYPE P DECIMALS 8,
         TJLHROLLLB TYPE P DECIMALS 1,
         TTOTALKG TYPE P DECIMALS 8,
         TTOTALM2(15) TYPE C,
         TROLLLB   TYPE P DECIMALS 8,
         TKGLB   TYPE P DECIMALS 8,
         TTOTALLB(15) TYPE C, " TYPE p DECIMALS 2.
         LC_TROLLKG TYPE P DECIMALS 2,
         LC_TROLLM2 TYPE P DECIMALS 2,
         LC_TLBKG TYPE P DECIMALS 2,
         LC_TM2KG TYPE P DECIMALS 2,
         LC_TKGM2 TYPE P DECIMALS 2,
         LC_TPAKKG TYPE P DECIMALS 2,
         VFKIMG LIKE VBRP-FKIMG,
         VVRKME LIKE VBRP-VRKME,
         V_PRICE_DATE TYPE SY-DATUM,
         V_PRICE_DATE2(8),
         V_YEAR(4).

  DATA : LC_HARGA_SATUAN TYPE P DECIMALS 6,
         LC_SATUAN  LIKE  KONV-KWERT,
         LC_KAPEIN  TYPE  CHAR13,
         KPEIN  LIKE KONV-KPEIN,
         TEMP1 LIKE VBRK-NETWR,
         TEMP2 TYPE P DECIMALS 4,
         P_CUOBJ LIKE VBAP-CUOBJ,
         P_AUBEL LIKE VBRP-AUBEL,
         IT_CONF_RECORD TYPE IBCO2_INSTANCE_REC2 OCCURS 0 WITH HEADER LINE,
         IT_CONFIGURATION LIKE CONF_OUT OCCURS 0 WITH HEADER LINE,
         IT_CONFIGURATION_IDOC LIKE API_VALUE OCCURS 0 WITH HEADER LINE.

  DATA : NAMABARANG LIKE ZSF_INVOICE-ZNAMA_BARANG,
         KNUMV LIKE KONV-KNUMV,
         KBETR LIKE KONV-KBETR,
         KUNNR LIKE VBPA-KUNNR,
         KWERT LIKE KONV-KWERT,
         ZATWTB TYPE P DECIMALS 0,
         V_ZZTYPE LIKE CONF_OUT-ATINN,
         V_ZZTHICKNESS LIKE CONF_OUT-ATINN,
         V_ZZWIDTH LIKE CONF_OUT-ATINN,
         V_ZZLENGTH LIKE CONF_OUT-ATINN,
         V_FKART LIKE VBRP-VGBEL,
         V_VGBEL LIKE VBRP-VGBEL,
         V_AUBEL LIKE VBRP-AUBEL, VGPOS LIKE VBRP-VGPOS, AUPOS LIKE VBRP-AUPOS,
         "Add by Royyan 10.10.2023
         VKORG LIKE VBRK-VKORG,
         BUKRS LIKE VBRK-BUKRS,
         FKART LIKE VBRK-FKART,
         HBKID LIKE T012K-HBKID,
         TEXT1 LIKE T012T-TEXT1.
  DATA : LC_CURRENCY LIKE IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
*  DATA : LINES LIKE TLINE OCCURS 0 WITH HEADER LINE,
  DATA: WA_ITEM LIKE LINE OF I_ITEM.
  DATA : VBTYP LIKE VBRK-VBTYP.
  DATA : TD1(20) TYPE C,
         TD2(20) TYPE C,
         TD3(20) TYPE C.

  DATA: V_DS LIKE ADRC-EXTENSION2.

  DATA: IT_BANK TYPE TABLE OF STRING WITH HEADER LINE. "Add by Royyan 10.10.2023

  REFRESH I_ITEM.
  CLEAR I_ITEM.

  CLEAR : LC_NETWR, LC_DISCOUNT, LC_INSURANCE, LC_FREIGHT, LC_DPP.
  CLEAR : I_LB_T_BIL_IT_GEN.
  CLEAR LC_CURRENCY.

  CLEAR I_LB_T_BIL_HD_ADR.
  I_LB_T_BIL_HD_ADR[] = IS_BIL_INVOICE-HD_ADR[].

*baca v_vbeln (doc Number)
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = IS_BIL_INVOICE-HD_REF-BIL_NUMBER
    IMPORTING
      OUTPUT = V_VBELN.

*baca type invoice(domestic / export ) (add by Irma)
  CLEAR VBELN.
  VBELN = V_VBELN.
  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = VBELN
    IMPORTING
      OUTPUT = VBELN.

  CLEAR V_PTYPE.
  SELECT SINGLE VTWEG_AUFT
    INTO V_PTYPE
    FROM VBRP
    WHERE VBELN = VBELN.

  CLEAR KUNAG.
  SELECT SINGLE KUNAG
    INTO KUNAG
    FROM VBRK
    WHERE VBELN = VBELN.
  CLEAR : WA_LB_T_BIL_HD_ADR, WA_LIPST , WA_VBRK, WA_VBRP, KUNNR,
          V_FKART, V_VGBEL.

  LOOP AT I_LB_T_BIL_HD_ADR INTO WA_LB_T_BIL_HD_ADR
                            WHERE PARTN_ROLE = 'RG'. "BILL to party
    CLEAR: WA_ITEM, V_KEPADA, V_CITY, V_COUNTRY.
*   baca v_kepada (nama perusahaan)
**    CLEAR kna1.
**    SELECT SINGLE name1 adrnr anred
**    INTO (kna1-name1, kna1-adrnr, kna1-anred)
**    FROM kna1 WHERE kunnr = wa_lb_t_bil_hd_adr-partn_numb.
**    TRANSLATE kna1-name1 TO UPPER CASE.
**    CONCATENATE kna1-anred kna1-name1 INTO v_kepada SEPARATED BY space .
    "(spek baru) untuk domestic/export
    CLEAR : KNA1, KUNNR.
*isi v_kepada
    SELECT SINGLE VBPA~KUNNR
      INTO KUNNR
      FROM VBPA JOIN VBRK ON VBPA~VBELN = VBRK~VBELN
          WHERE VBPA~PARVW IN ('RE','BP') AND
                VBRK~VBELN = VBELN AND
                VBPA~VBELN = VBELN.

    SELECT SINGLE NAME1 NAME2 NAME3 STRAS PSTLZ ANRED ADRNR ORT01
      INTO (KNA1-NAME1, KNA1-NAME2, KNA1-NAME3, KNA1-STRAS, KNA1-PSTLZ, KNA1-ANRED, KNA1-ADRNR, KNA1-ORT01)
      FROM KNA1
      WHERE KUNNR = KUNNR.

*            TRANSLATE kna1-name1 TO UPPER CASE.

*****    CONCATENATE KNA1-NAME1 KNA1-NAME2 KNA1-NAME3 INTO V_KEPADA SEPARATED BY SPACE . "Remarked By PST 22 February 2013
*            KNA1-ADRNR KNA1-anred

*        baca v_address_kirim - street
*            CLEAR adrc.
*            SELECT SINGLE street post_code1 city1
*            INTO (adrc-street, adrc-post_code1, adrc-city1)
*            FROM adrc WHERE addrnumber = wa_lb_t_bil_hd_adr-addr_no.
*
*            CONCATENATE adrc-street adrc-post_code1 adrc-city1 INTO
*            v_address_kirim SEPARATED BY space.
    "(spek baru) untuk domestic/export
*isi v_street
    CLEAR: ADRC, V_STREET.
    SELECT SINGLE ADRC~STREET ADRC~STR_SUPPL1 ADRC~STR_SUPPL2 ADRC~STR_SUPPL3 ADRC~POST_CODE1
                  ADRC~NAME1 ADRC~NAME2 ADRC~NAME3 ADRC~NAME4 "Add By PST 22 February 2013
      INTO (ADRC-STREET, ADRC-STR_SUPPL1, ADRC-STR_SUPPL2, ADRC-STR_SUPPL3, ADRC-POST_CODE1,
            ADRC-NAME1, ADRC-NAME2, ADRC-NAME3, ADRC-NAME4) "Add By PST 22 February 2013
      FROM ADRC JOIN KNA1 ON ADRC~ADDRNUMBER = KNA1~ADRNR
      WHERE ADRC~ADDRNUMBER = KNA1-ADRNR.
    CONCATENATE ADRC-STREET ADRC-STR_SUPPL1 ADRC-STR_SUPPL2 ADRC-STR_SUPPL3
    INTO V_STREET SEPARATED BY SPACE.

    CONCATENATE ADRC-NAME1 ADRC-NAME2 ADRC-NAME3 ADRC-NAME4 INTO V_KEPADA SEPARATED BY SPACE . "Add By PST 22 February 2013

*        baca kota
    SELECT SINGLE KNA1~PSTLZ KNA1~ORT01 KNA1~LAND1
      INTO (KNA1-PSTLZ, KNA1-ORT01, KNA1-LAND1)
      FROM KNA1
      WHERE KUNNR = KUNNR.

    V_CITY = KNA1-ORT01.
    CONCATENATE KNA1-PSTLZ V_CITY INTO V_CITY SEPARATED BY SPACE.
    SHIFT V_CITY LEFT DELETING LEADING '0'.
*        baca negara
    SELECT SINGLE T005T~LANDX
      INTO COUNTRY
      FROM T005T JOIN KNA1 ON T005T~LAND1 = KNA1~LAND1
      WHERE T005T~LAND1 = KNA1-LAND1 AND
            T005T~SPRAS = 'EN'.
    V_COUNTRY = COUNTRY.
    IF WA_LB_T_BIL_HD_ADR-PARTN_NUMB EQ '1700000000' OR
           WA_LB_T_BIL_HD_ADR-PARTN_NUMB EQ '1700000001'.
      CLEAR : I_XVBADR[], I_XVBPA[], I_YVBADR[], I_YVBPA[], I_XVBPA2[], I_YVBPA2[].
      REFRESH : I_XVBADR[], I_XVBPA[], I_YVBADR[], I_YVBPA[], I_XVBPA2[], I_YVBPA2[].

      CALL FUNCTION 'SD_PARTNER_READ'
        EXPORTING
          F_VBELN          = VBELN
          OBJECT           = 'VBPA'
*         NO_MASTER_ADRESS = ' '
*         IV_NO_INIT       = ' '
*         IV_PARVW         =
*         IV_POSNR         =
        TABLES
          I_XVBADR         = I_XVBADR
          I_XVBPA          = I_XVBPA
          I_YVBADR         = I_YVBADR
          I_YVBPA          = I_YVBPA
          I_XVBPA2         = I_XVBPA2
          I_YVBPA2         = I_YVBPA2.
      CLEAR: KNA1, COUNTRY, V_KEPADA, V_STREET, V_CITY.
      READ TABLE  I_XVBADR INDEX 1.
      KNA1-ADRNR = I_XVBADR-ADRNR.
      KNA1-ANRED = I_XVBADR-ANRED.
      KNA1-NAME1 = I_XVBADR-NAME1.
      KNA1-NAME2 = I_XVBADR-NAME2.
      KNA1-NAME3 = I_XVBADR-NAME3.
      KNA1-NAME4 = I_XVBADR-NAME4.
      KNA1-PSTLZ = I_XVBADR-PSTLZ.
      SELECT SINGLE T005T~LANDX
        INTO COUNTRY
        FROM T005T
        WHERE LAND1 = I_XVBADR-LAND1 AND T005T~SPRAS = 'EN'.
      "V_KEPADA = I_XVBADR-NAME1.
      "V_STREET = I_XVBADR-STRAS.
      "V_CITY = I_XVBADR-ORT01.

      CLEAR: ADRC, V_STREET.
      SELECT SINGLE ADRC~STREET ADRC~STR_SUPPL1 ADRC~STR_SUPPL2 ADRC~STR_SUPPL3 ADRC~POST_CODE1
             INTO (ADRC-STREET, ADRC-STR_SUPPL1, ADRC-STR_SUPPL2, ADRC-STR_SUPPL3, ADRC-POST_CODE1)
             FROM ADRC
             WHERE ADRC~ADDRNUMBER = I_XVBADR-ADRNR.
      CONCATENATE ADRC-STREET ADRC-STR_SUPPL1 ADRC-STR_SUPPL2 ADRC-STR_SUPPL3
      INTO V_STREET SEPARATED BY SPACE.

      CLEAR:  V_CITY.
      V_CITY = I_XVBADR-ORT01.
      CONCATENATE KNA1-PSTLZ V_CITY INTO V_CITY SEPARATED BY SPACE.
      SHIFT V_CITY LEFT DELETING LEADING '0'.

      CLEAR:  V_KEPADA.
      CONCATENATE KNA1-NAME1 KNA1-NAME2 KNA1-NAME3 KNA1-NAME4 INTO V_KEPADA SEPARATED BY SPACE.
      SHIFT V_CITY LEFT DELETING LEADING '0'.

      SELECT SINGLE T005T~LANDX
        INTO V_COUNTRY
        FROM T005T
        WHERE LAND1 = I_XVBADR-LAND1 AND T005T~SPRAS = 'EN'.
    ELSE.
      CLEAR : KNA1, KUNNR, V_KEPADA.
*isi v_kepada
      SELECT SINGLE VBPA~KUNNR
        INTO KUNNR
        FROM VBPA JOIN VBRK ON VBPA~VBELN = VBRK~VBELN
            WHERE VBPA~PARVW IN ('RE','BP') AND
                  VBRK~VBELN = VBELN AND
                  VBPA~VBELN = VBELN.

      SELECT SINGLE NAME1 NAME2 NAME3 STRAS ANRED ADRNR ORT01 LAND1 PSTLZ
        INTO (KNA1-NAME1, KNA1-NAME2, KNA1-NAME3, KNA1-STRAS, KNA1-ANRED, KNA1-ADRNR , KNA1-ORT01, KNA1-LAND1, KNA1-PSTLZ)
        FROM KNA1
        WHERE KUNNR = KUNNR.

*            TRANSLATE kna1-name1 TO UPPER CASE.

*****    CONCATENATE KNA1-NAME1 KNA1-NAME2 KNA1-NAME3 INTO V_KEPADA SEPARATED BY SPACE . "Remarked By PST 22 February 2013

*(spek baru) untuk domestic/export
*isi v_street
      CLEAR: ADRC, V_STREET.
      SELECT SINGLE ADRC~STREET ADRC~STR_SUPPL1 ADRC~STR_SUPPL2 ADRC~STR_SUPPL3 ADRC~POST_CODE1
                    ADRC~NAME1 ADRC~NAME2 ADRC~NAME3 ADRC~NAME4 "Add By PST 22 February 2013
        INTO (ADRC-STREET, ADRC-STR_SUPPL1, ADRC-STR_SUPPL2, ADRC-STR_SUPPL3, ADRC-POST_CODE1,
              ADRC-NAME1, ADRC-NAME2, ADRC-NAME3, ADRC-NAME4) "Add By PST 22 February 2013
        FROM ADRC JOIN KNA1 ON ADRC~ADDRNUMBER = KNA1~ADRNR
        WHERE ADRC~ADDRNUMBER = KNA1-ADRNR.
      CONCATENATE ADRC-STREET ADRC-STR_SUPPL1 ADRC-STR_SUPPL2 ADRC-STR_SUPPL3
      INTO V_STREET SEPARATED BY SPACE.

      CONCATENATE ADRC-NAME1 ADRC-NAME2 ADRC-NAME3 ADRC-NAME4 INTO V_KEPADA SEPARATED BY SPACE . "Add By PST 22 February 2013

*        baca kota
      V_CITY = KNA1-ORT01.
      CONCATENATE KNA1-PSTLZ V_CITY INTO V_CITY SEPARATED BY SPACE.
      SHIFT V_CITY LEFT DELETING LEADING '0'.
*        baca negara
      SELECT SINGLE T005T~LANDX
        INTO COUNTRY
        FROM T005T JOIN KNA1 ON T005T~LAND1 = KNA1~LAND1
        WHERE T005T~LAND1 = KNA1-LAND1 AND T005T~SPRAS = 'EN'.
      V_COUNTRY = COUNTRY.
    ENDIF.

*   baca tt (penanda tangan)
    CLEAR : WA_LIPST, WA_VBRK, WA_VBRP, SOFFICE.
*    SELECT SINGLE * FROM knvv WHERE kunnr = wa_lb_t_bil_hd_adr-partn_numb.
    SELECT SINGLE * FROM VBRK
           INTO WA_VBRK
           WHERE VBELN  = VBELN.
    SELECT SINGLE * FROM LIPS
           INTO WA_LIPST
           WHERE VBELN  = VBELN.

    SELECT SINGLE * FROM VBRP
      INTO WA_VBRP
      WHERE VBELN = VBELN.

    SELECT SINGLE VBAK~VKBUR
      INTO SOFFICE
      FROM VBAK JOIN VBRP ON VBAK~VBELN = VBRP~AUBEL
                JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
    WHERE VBRK~VBELN = VBELN.

    IF WA_VBRK-FKART EQ 'ZDSF' OR WA_VBRK-FKART EQ 'ZDSN'  OR WA_VBRK-FKART EQ 'ZDSV'.      "ADDED BY FATHIR 21.11.2018
      SELECT SINGLE NAMA SIGN "JABATAN
        INTO (TT, SIGN)
        FROM ZSIGN
        WHERE VKBUR = WA_VBRP-VKBUR AND
              VBTYP = WA_VBRK-VBTYP AND
              BUKRS = WA_VBRK-BUKRS. "add by gani
    ELSE.
      SELECT SINGLE NAMA SIGN "JABATAN
        INTO (TT, SIGN)
        FROM ZSIGN
        WHERE VKBUR = SOFFICE AND
              VBTYP = WA_VBRK-VBTYP AND
              BUKRS = WA_VBRK-BUKRS. "add by gani
    ENDIF.

    " Check apakah termasuk customer buat dihapus signnya?
    CLEAR: V_DS.
    SELECT SINGLE ADRC~EXTENSION2
      INTO V_DS
      FROM KNA1
      JOIN ADRC ON ADRC~ADDRNUMBER = KNA1~ADRNR
      WHERE KNA1~KUNNR = WA_VBRK-KUNAG.

    TRANSLATE V_DS TO UPPER CASE.

    IF V_DS NE 'DS'.
      SIGN = ''.
    ENDIF.

  ENDLOOP.

  TRANSLATE V_CITY TO UPPER CASE.
  TRANSLATE V_COUNTRY TO UPPER CASE.
*baca v_pono (nomor kontrak)
*  IF is_bil_invoice-hd_ref-purch_no NE space.
*    v_pono = is_bil_invoice-hd_ref-purch_no_C.
*  ELSE.
*    v_pono = is_bil_invoice-hd_ref-order_numb.
*  ENDIF.
  CLEAR : V_PONOHI, V_PONOHII.
  IF V_PTYPE EQ '01' OR V_PTYPE EQ '03'. "domestic and inter company, add new company
    SELECT SINGLE VBKD~BSTKD
      INTO V_PONO
      FROM VBKD JOIN VBRP ON VBKD~VBELN = VBRP~AUBEL
                JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
      WHERE VBRK~VBELN = VBELN.
    V_PONOHI = V_PONO.
**Isi no kontrak
    CLEAR: V_PONO1, V_AUBEL, V_FKART, V_VGBEL, V_NAME, LINES.
    REFRESH LINES.
    SELECT SINGLE VBRP~AUBEL VBRK~FKART VBRP~VGBEL
      INTO (V_AUBEL, V_FKART, V_VGBEL)
      FROM VBRP JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
      WHERE VBRK~VBELN = VBELN AND
            VBRP~VBELN = VBELN .
    CLEAR V_NAME.

    IF V_FKART EQ 'ZDSF' OR V_FKART EQ 'ZDSN' OR V_FKART EQ 'ZDSV' OR V_LFART EQ 'ZSCF' OR V_LFART EQ 'ZSCN'.      "ADDED BY FATHIR 21.11.2018
      V_NAME = V_VGBEL.
      CALL FUNCTION 'READ_TEXT'
        EXPORTING
*             CLIENT                        = SY-MANDT
          ID                            = 'Z111'
          LANGUAGE                      = 'E'
          NAME                          = V_NAME
          OBJECT                        = 'VBBK'
*             ARCHIVE_HANDLE                = 0
*             LOCAL_CAT                     = ' '
*           IMPORTING
*             HEADER                        =
*             OLD_LINE_COUNTER              =
        TABLES
          LINES                         = LINES
       EXCEPTIONS
         ID                            = 1
         LANGUAGE                      = 2
         NAME                          = 3
         NOT_FOUND                     = 4
         OBJECT                        = 5
         REFERENCE_CHECK               = 6
         WRONG_ACCESS_TO_ARCHIVE       = 7
         OTHERS                        = 8
                .
      IF SY-SUBRC <> 0.
*     Implement suitable error handling here
      ELSE.
        READ TABLE LINES INDEX 1.
        V_PONO1 = LINES-TDLINE.
      ENDIF.
    ELSE.
      V_NAME = V_AUBEL.
      CALL FUNCTION 'READ_TEXT'
        EXPORTING
*             CLIENT                        = SY-MANDT
          ID                            = 'Z012'
          LANGUAGE                      = 'E'
          NAME                          = V_NAME
          OBJECT                        = 'VBBK'
*             ARCHIVE_HANDLE                = 0
*             LOCAL_CAT                     = ' '
*           IMPORTING
*             HEADER                        =
*             OLD_LINE_COUNTER              =
        TABLES
          LINES                         = LINES
       EXCEPTIONS
         ID                            = 1
         LANGUAGE                      = 2
         NAME                          = 3
         NOT_FOUND                     = 4
         OBJECT                        = 5
         REFERENCE_CHECK               = 6
         WRONG_ACCESS_TO_ARCHIVE       = 7
         OTHERS                        = 8
                .
      IF SY-SUBRC <> 0.
*     Implement suitable error handling here
      ELSE.
        READ TABLE LINES INDEX 1.
        V_PONO1 = LINES-TDLINE.
      ENDIF.
    ENDIF.
    V_PONOHII = V_PONO1.
    IF V_PONOHI EQ ''.
      V_PONOHI = V_PONOHII.
      CLEAR V_PONOHII.
    ENDIF.

  ELSEIF V_PTYPE EQ '02'. "export
    CLEAR : V_PONO, V_PONOHI, V_PONOHII.
    SELECT SINGLE VBKD~BSTKD
      INTO V_PONO
      FROM VBKD JOIN VBRP ON VBKD~VBELN = VBRP~AUBEL
                JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
      WHERE VBRK~VBELN = VBELN.

*          v_ponohI = V_PONO.
**Isi no kontrak
    CLEAR: V_PONO1, V_AUBEL, V_FKART, V_VGBEL, V_NAME, LINES.
    REFRESH LINES.
    SELECT SINGLE VBRP~AUBEL VBRK~FKART VBRP~VGBEL
      INTO (V_AUBEL, V_FKART, V_VGBEL)
      FROM VBRP JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
      WHERE VBRK~VBELN = VBELN AND
            VBRP~VBELN = VBELN .
    CLEAR V_NAME.

    V_NAME = V_AUBEL.
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
*             CLIENT                        = SY-MANDT
        ID                            = 'Z101'
        LANGUAGE                      = 'E'
        NAME                          = V_NAME
        OBJECT                        = 'VBBK'
*             ARCHIVE_HANDLE                = 0
*             LOCAL_CAT                     = ' '
*           IMPORTING
*             HEADER                        =
*             OLD_LINE_COUNTER              =
      TABLES
        LINES                         = LINES
     EXCEPTIONS
       ID                            = 1
       LANGUAGE                      = 2
       NAME                          = 3
       NOT_FOUND                     = 4
       OBJECT                        = 5
       REFERENCE_CHECK               = 6
       WRONG_ACCESS_TO_ARCHIVE       = 7
       OTHERS                        = 8
              .
    IF SY-SUBRC <> 0.
*     Implement suitable error handling here
    ELSE.
      READ TABLE LINES INDEX 1.
      V_PONO1 = LINES-TDLINE.
    ENDIF.

    IF V_PONO1 NE ''.
      V_PONOHI = V_PONO1.
    ELSE.
      V_PONOHI = V_PONO.
    ENDIF.
    CLEAR V_PONOHII.
  ENDIF.

*baca surat jalan
*  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
*    EXPORTING
*      input  = is_bil_invoice-hd_ref-deliv_numb
*    IMPORTING
*      output = v_suratj.
  CLEAR VGBEL.
  SELECT SINGLE VBRP~VGBEL
    INTO VGBEL
    FROM VBRP
    WHERE VBELN = VBELN.

  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      INPUT  = VGBEL
    IMPORTING
      OUTPUT = V_SURATJ.

*baca tanggal
  V_PO_DATE = IS_BIL_INVOICE-HD_REF-PURCH_DATE.
  V_SO_DATE = IS_BIL_INVOICE-HD_REF-ORDER_DATE.

*baca syarat
  CLEAR TVZBT.
  SELECT SINGLE VTEXT INTO TVZBT-VTEXT
  FROM TVZBT WHERE ZTERM = IS_BIL_INVOICE-HD_GEN-TERMS_PAYM AND
                   SPRAS = SY-LANGU.

  V_SYARAT = TVZBT-VTEXT.

*baca tanggal jatuh tempo
  REFRESH I_T052.
  CALL FUNCTION 'FI_CHECK_ZTERM'
    EXPORTING
      I_KOART       = 'D'
      I_ZTERM       = IS_BIL_INVOICE-HD_GEN-TERMS_PAYM
    IMPORTING
      E_T052        = I_T052
    EXCEPTIONS
      INVALID_ZTERM = 1
      OTHERS        = 2.
  IF SY-SUBRC <> 0.
    MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
            WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.

  V_DUE_DATE = I_T052-ZTAG1 + IS_BIL_INVOICE-HD_GEN-BIL_DATE.
  V_FAK_DATE = IS_BIL_INVOICE-HD_GEN-BIL_DATE.


  I_LB_T_BIL_IT_GEN[]   = IS_BIL_INVOICE-IT_GEN[].
  I_LB_T_BIL_IT_PRICE[] = IS_BIL_INVOICE-IT_PRICE[].
  I_LB_T_BIL_IT_KOND[]  = IS_BIL_INVOICE-IT_KOND[].
  I_LB_T_BIL_IT_REFORD[] = IS_BIL_INVOICE-IT_REFORD[].

*BACA TIPE
  CLEAR: VBTYP, V_DONOC, V_CANCEL.
  SELECT SINGLE VBTYP INTO VBTYP
    FROM VBRK WHERE VBELN = VBELN.

*isi data level item
  REFRESH : I_ITEM.
  CLEAR   : WA_LB_T_BIL_IT_GEN.
  CLEAR :LC_COUNT, LC_NETWR1, LC_FLAGDISCOUNT, LC_DISCOUNT.
  LOOP AT I_LB_T_BIL_IT_GEN INTO WA_LB_T_BIL_IT_GEN.
    CLEAR : IT_CONF_RECORD[], IT_CONFIGURATION[], IT_CONFIGURATION_IDOC[].
    REFRESH : IT_CONF_RECORD[], IT_CONFIGURATION[], IT_CONFIGURATION_IDOC[].
    CLEAR: I_ITEM, NAMABARANG , WA_ITEM, LC_KMEIN, LC_TROLLKG,
         LC_TROLLM2 ,
         LC_TLBKG ,
         LC_TM2KG ,
         LC_TKGM2 ,
         LC_TPAKKG .
    CLEAR IT_VBRPI. REFRESH IT_VBRPI.
    SELECT DISTINCT VBRP~AUBEL VBRK~FKART VBRP~VGBEL
      INTO CORRESPONDING FIELDS OF TABLE IT_VBRPI
      FROM VBRP JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
      WHERE VBRP~VBELN EQ VBELN.

*isi no Item
    LC_COUNT = LC_COUNT + 1.
    WRITE LC_COUNT TO I_ITEM-ZNO.

    I_ITEM-VBELN = WA_LB_T_BIL_IT_GEN-BIL_NUMBER.
    I_ITEM-POSNR = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.

    CLEAR KUNAG.
    SELECT SINGLE KUNAG
      INTO KUNAG
      FROM VBRK
      WHERE VBELN = VBELN.

*isi nomor kontrak " BY IRMA ON 17-12-2012
    CLEAR: LINE, V_PONO, V_PONO1.
    SELECT SINGLE VBKD~BSTKD
        INTO V_PONO
        FROM VBKD JOIN VBRP ON VBKD~VBELN = VBRP~AUBEL
                  JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
        WHERE VBRK~VBELN = VBELN AND
              VBRP~POSNR = I_ITEM-POSNR.
    I_ITEM-PONO = V_PONO.

    READ TABLE IT_VBRPI INDEX 1.
    IF IT_VBRPI-FKART EQ 'ZDSF' OR IT_VBRPI-FKART EQ 'ZDSN' OR IT_VBRPI-FKART EQ 'ZDSV'.     "ADDED BY FATHIR 21.11.2018
      SORT IT_VBRPI BY VGBEL.
      DELETE ADJACENT DUPLICATES FROM IT_VBRPI COMPARING VGBEL.
    ELSE.
      SORT IT_VBRPI BY AUBEL.
      DELETE ADJACENT DUPLICATES FROM IT_VBRPI COMPARING AUBEL.
    ENDIF.

    CLEAR LINE.
    LOOP AT IT_VBRPI.
      LINE =  LINE + 1.
      IT_VBRPI-NO = LINE.
      MODIFY IT_VBRPI.
    ENDLOOP.

*CEK LIKP LFART
    CLEAR  V_SURATJIN.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        INPUT  = V_SURATJ
      IMPORTING
        OUTPUT = V_SURATJIN.

    CLEAR V_LFART.
    SELECT SINGLE LFART INTO V_LFART
      FROM LIKP
      WHERE VBELN =  V_SURATJIN .

**Isi no kontrak
    CLEAR: V_PONO1, V_AUBEL, V_FKART, V_VGBEL, V_NAME, LINES.
*  REFRESH LINES.
    SELECT SINGLE VBRP~AUBEL VBRK~FKART VBRP~VGBEL
      INTO (V_AUBEL, V_FKART, V_VGBEL)
      FROM VBRP JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
      WHERE VBRK~VBELN = VBELN AND
            VBRP~VBELN = VBELN AND
            VBRP~POSNR = I_ITEM-POSNR.
    CLEAR V_NAME.

    IF V_FKART EQ 'ZDSF' OR V_FKART EQ 'ZDSN' OR V_FKART EQ 'ZDSV' OR V_LFART EQ 'ZSCF' OR V_LFART EQ 'ZSCN'.      "ADDED BY FATHIR 21.11.2018
      V_NAME = V_VGBEL.
      CALL FUNCTION 'READ_TEXT'
        EXPORTING
*             CLIENT                        = SY-MANDT
          ID                            = 'Z111'
          LANGUAGE                      = 'E'
          NAME                          = V_NAME
          OBJECT                        = 'VBBK'
*             ARCHIVE_HANDLE                = 0
*             LOCAL_CAT                     = ' '
*           IMPORTING
*             HEADER                        =
*             OLD_LINE_COUNTER              =
        TABLES
          LINES                         = LINES
       EXCEPTIONS
         ID                            = 1
         LANGUAGE                      = 2
         NAME                          = 3
         NOT_FOUND                     = 4
         OBJECT                        = 5
         REFERENCE_CHECK               = 6
         WRONG_ACCESS_TO_ARCHIVE       = 7
         OTHERS                        = 8
                .
      IF SY-SUBRC <> 0.
*     Implement suitable error handling here
      ELSE.
        READ TABLE LINES INDEX 1.
        V_PONO1 = LINES-TDLINE.
      ENDIF.
    ELSE.
      V_NAME = V_AUBEL.
      CALL FUNCTION 'READ_TEXT'
        EXPORTING
*             CLIENT                        = SY-MANDT
          ID                            = 'Z012'
          LANGUAGE                      = 'E'
          NAME                          = V_NAME
          OBJECT                        = 'VBBK'
*             ARCHIVE_HANDLE                = 0
*             LOCAL_CAT                     = ' '
*           IMPORTING
*             HEADER                        =
*             OLD_LINE_COUNTER              =
        TABLES
          LINES                         = LINES
       EXCEPTIONS
         ID                            = 1
         LANGUAGE                      = 2
         NAME                          = 3
         NOT_FOUND                     = 4
         OBJECT                        = 5
         REFERENCE_CHECK               = 6
         WRONG_ACCESS_TO_ARCHIVE       = 7
         OTHERS                        = 8
                .
      IF SY-SUBRC <> 0.
*     Implement suitable error handling here
      ELSE.
        READ TABLE LINES INDEX 1.
        V_PONO1 = LINES-TDLINE.
      ENDIF.
    ENDIF.
*  ENDIF.

    IF I_ITEM-PONO NE ''.
      IF V_PONO1 NE ''.
        WA_ITEM-PONO = V_PONO1.
      ELSE.
        CLEAR: WA_ITEM, V_PONO1.
      ENDIF.
    ELSE.
      I_ITEM-PONO = V_PONO1.
      CLEAR : WA_ITEM, V_PONO1.
    ENDIF.

**isi Surat jalan
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
      EXPORTING
        INPUT  = V_VGBEL
      IMPORTING
        OUTPUT = V_VGBEL.

    I_ITEM-SURATJ = V_VGBEL.

*isi nama barang
    CLEAR: V_FKART.
    SELECT SINGLE FKART
           INTO V_FKART
           FROM VBRK
           WHERE VBELN = VBELN.

    CLEAR KUNAG.
    SELECT SINGLE KUNAG
      INTO KUNAG
      FROM VBRK
      WHERE VBELN = VBELN.
*****
**Baca nama barang po ke 2 " BY IRMA (MUNCULIN PO KE 2)
*    IF V_PONO1 NE ''.
    CLEAR: V_AUBEL, AUPOS.
    SELECT SINGLE AUBEL AUPOS
         INTO (V_AUBEL, AUPOS)
         FROM VBRP JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
         WHERE VBRK~VBELN = VBELN AND
               VBRP~VBELN = VBELN AND
               VBRP~POSNR = I_ITEM-POSNR.

*----------Start Add by Afir 12-07-2021
    DATA: V_VBELN LIKE THEAD-TDNAME,
          V_SONUM TYPE VBAK-VBELN,
          V_SOITEM TYPE VBAP-POSNR,
          V_STRING TYPE STRING.

    SELECT SINGLE VBAP~KDMAT
      INTO WA_ITEM-ZNAMA_BARANG
      FROM VBAP
      WHERE VBELN = V_AUBEL AND
            POSNR = AUPOS. "I_ITEM-POSNR.
*    ENDIF.

    V_SONUM = V_AUBEL.
    V_SOITEM = AUPOS.

    CONCATENATE V_SONUM V_SOITEM INTO V_VBELN.

    CLEAR V_STRING.
    PERFORM F_READ_TEXT USING 'Z103' 'VBBP' V_VBELN CHANGING V_STRING. "- Remarks

    IF V_STRING IS NOT INITIAL.
      WA_ITEM-ZNAMA_BARANG = V_STRING.
    ENDIF.
*----End Modify by Afir 12-07-2021

*baca harga
    CLEAR KNUMV.
    SELECT SINGLE KNUMV
      INTO KNUMV
      FROM VBRK
      WHERE VBELN = I_ITEM-VBELN.
    SELECT SINGLE V_KONV_CDS~KBETR
      INTO KBETR
      FROM V_KONV_CDS
      WHERE KNUMV = KNUMV AND
            KPOSN = I_ITEM-POSNR AND
            KSCHL IN ('ZD00' , 'ZE00', 'ZSCR', 'ZSCW', 'ZCSV') AND  "Add 'ZCSV' By Jarwo 28.09.2018
            KINAK = ''. " 4 February 2013
    I_ITEM-ZKBETR = KBETR.

************** baca qty
    CLEAR: VBFA, SHT.
    SELECT VBELV POSNV VBELN POSNN VBTYP_N RFMNG INTO TABLE V_VBFA FROM VBFA WHERE VBTYP_V = 'J' AND
                                    VBELN   = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
                                    POSNN   = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.
    IF SY-SUBRC EQ 0.
      LOOP AT V_VBFA INTO WA_VBFA.
        CLEAR LIPS.
        SELECT SINGLE * FROM LIPS WHERE VBELN = WA_VBFA-VBELV AND
                                        POSNR = WA_VBFA-POSNV.
        IF SY-SUBRC EQ 0.
          CLEAR RFMNG.
          SELECT VBELN POSNR LFIMG INTO TABLE V_LIPS FROM LIPS WHERE VBELN = WA_VBFA-VBELV AND
                                                                     UECHA = WA_VBFA-POSNV.
          IF SY-SUBRC EQ 0.
            SET COUNTRY 'US'.
            REFRESH : V_TAB,
                      V_TAB2,
                      V_TAB3.

            SELECT SINGLE * FROM VBRP WHERE VBELN = NAST-OBJKY AND
                                      POSNR = WA_VBFA-POSNV.    " Revised by William at Apr, 7 2020 15.55

            " Revised by William at Apr, 7 2020 15.55
*            IF VBRP-PSTYV = 'ZTAN'. "as is
*              I_ITEM-ZNAMA_BARANG = VBRP-ARKTX.
*            ELSE.
            CLEAR: ZCONV, ZCONV2, ZCONVOR, SHT.
            PERFORM GET_BATCH_VALUES USING LIPS-CUOBJ
                                        CHANGING LC_ZTYPE
                                                 ZTHICKNESS
                                                 ZWIDTH
                                                 ZLENGTH
                                                 LC_ZPRICE
                                                 ZROLL
                                                 ZPACK
                                                 ZM2
                                                 TYPE
                                                 LC_ALIAS
                                                 ZMT
                                                 ZCONV
                                                 ZCODE
                                                 ZCONV2
                                                 ZCONVOR
                                                 SHT
                                                 ZSHEET.

            IF LC_ALIAS NE SPACE.
              I_ITEM-ZNAMA_BARANG = LC_ALIAS. "as is
            ELSE.
              I_ITEM-ZNAMA_BARANG = LC_ZTYPE. "as is

              IF ZTHICKNESS NE 0.
                WRITE ZTHICKNESS TO LC_ZTHICKNESS EXPONENT 0 DECIMALS 0.
                CONDENSE LC_ZTHICKNESS NO-GAPS.
                CONCATENATE I_ITEM-ZNAMA_BARANG '-' LC_ZTHICKNESS INTO I_ITEM-ZNAMA_BARANG.
              ENDIF.
            ENDIF.
            IF ZWIDTH NE 0.
              WRITE ZWIDTH TO LC_ZWIDTH EXPONENT 0 DECIMALS 0.
              CONDENSE LC_ZWIDTH NO-GAPS.
              CONCATENATE I_ITEM-ZNAMA_BARANG LC_ZWIDTH 'mm' INTO I_ITEM-ZNAMA_BARANG
              SEPARATED BY SPACE. "as is
            ENDIF.

            IF ZLENGTH NE 0.
              WRITE ZLENGTH TO LC_ZLENGTH EXPONENT 0 DECIMALS 0.
              CONDENSE LC_ZLENGTH NO-GAPS.
              IF SHT = ''.
                CONCATENATE I_ITEM-ZNAMA_BARANG ' X ' LC_ZLENGTH 'm' INTO I_ITEM-ZNAMA_BARANG
                SEPARATED BY SPACE. " as is
              ELSE.
                CONCATENATE I_ITEM-ZNAMA_BARANG ' X ' LC_ZLENGTH 'mm' INTO I_ITEM-ZNAMA_BARANG
                SEPARATED BY SPACE. " as is
              ENDIF.
            ENDIF.

            IF LC_ZPRICE = 'KG'.
              CLEAR RFMNG.
              CLEAR TEMP.
              CLEAR TEST.
              LOOP AT V_LIPS INTO WA_LIPS.
                CLEAR SATUAN.
                IF ZCONV <> 0.
                  SATUAN = WA_LIPS-LFIMG / ZCONV.
                ENDIF.
                IF SATUAN > 1.
                  TEST = ZCONV.
                  TEMP = TEST.
                  TEMP = TEMP * SATUAN.
                  RFMNG = RFMNG + TEMP.
                ELSE.
                  TEMP = WA_LIPS-LFIMG.
                  RFMNG = RFMNG + TEMP.
                ENDIF.
              ENDLOOP.
              WRITE RFMNG TO I_ITEM-ZQTY UNIT WA_LB_T_BIL_IT_GEN-SALES_UNIT.
*                    i_item-sat = wa_lb_t_bil_it_gen-sales_unit.
              I_ITEM-ZZQTY = RFMNG.
              CLEAR: VBAP, V_AUBEL.
              SELECT SINGLE AUBEL
               INTO V_AUBEL
               FROM VBRP JOIN VBRK ON VBRP~VBELN = VBRK~VBELN
               WHERE VBRK~VBELN = VBELN.
              SELECT SINGLE * FROM
                VBAP WHERE VBELN = V_AUBEL AND
                           POSNR = I_ITEM-POSNR.
              I_ITEM-SAT = VBAP-KMEIN.
            ELSEIF LC_ZPRICE = 'ROL'.
              SELECT SINGLE FKIMG INTO VBRP-FKIMG FROM VBRP WHERE VBELN = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
                                                                  POSNR = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.
              IF SY-SUBRC = 0.
                IF VBRP-FKIMG <> 0.
                  WRITE VBRP-FKIMG TO I_ITEM-ZQTY EXPONENT 0 DECIMALS 0.
                ELSE.
                  WRITE ZROLL TO I_ITEM-ZQTY EXPONENT 0 DECIMALS 0.
                ENDIF.
              ENDIF.
              CLEAR RFMNG.
              CLEAR TEMP.
              LOOP AT V_LIPS INTO WA_LIPS.
                TEMP = WA_LIPS-LFIMG.
                RFMNG = RFMNG + TEMP.
              ENDLOOP.
              I_ITEM-ZZQTY = RFMNG.
              I_ITEM-SAT = 'ROL'. "ROLL
              CLEAR LC_TROLLKG.
              LC_TROLLKG = VBRP-FKIMG * ZCONV.
            ELSEIF LC_ZPRICE = 'PAK'. "PACK
              WRITE ZSHEET TO I_ITEM-ZQTY EXPONENT 0 DECIMALS 0.
******                SELECT SINGLE FKIMG INTO VBRP-FKIMG FROM VBRP WHERE VBELN = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
******                                                                    POSNR = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.
******                IF SY-SUBRC = 0.
******                  IF VBRP-FKIMG <> 0.
******                    WRITE VBRP-FKIMG TO I_ITEM-ZQTY EXPONENT 0 DECIMALS 0.
******                  ELSE.
******                    WRITE ZPACK TO I_ITEM-ZQTY EXPONENT 0 DECIMALS 2.
******                  ENDIF.
******                ENDIF.
******                CLEAR RFMNG.
******                CLEAR TEMP.
******                LOOP AT V_LIPS INTO WA_LIPS.
******                  CLEAR SATUAN.
******                  IF ZCONV <> 0.
******                    SATUAN = WA_LIPS-LFIMG / ZCONV.
******                  ENDIF.
******                  IF SATUAN > 1.
******                    TEST = ZCONV.
******                    TEMP = TEST.
******                    TEMP = TEMP * SATUAN.
******                    RFMNG = RFMNG + TEMP.
******                  ELSE.
******                    TEMP = WA_LIPS-LFIMG.
******                    RFMNG = RFMNG + TEMP.
******                  ENDIF.
******                ENDLOOP.
******                I_ITEM-ZZQTY = RFMNG.
******                I_ITEM-SAT = 'PAK'. "PACKS
******                CLEAR TJLHPACK.
******                TJLHPACK = LINES( V_LIPS ).
******                CLEAR LC_TPAKKG.
******                LC_TPAKKG = ZCONV * TJLHPACK. "zpack.
            ELSEIF LC_ZPRICE = 'M2'.
              SELECT SINGLE FKIMG INTO VBRP-FKIMG FROM VBRP WHERE VBELN = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
                                                                  POSNR = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.
*                    IF sy-subrc = 0.
*                      IF vbrp-fkimg <> 0.
*                        WRITE vbrp-fkimg TO i_item-zqty EXPONENT 0 DECIMALS 0.
**                        i_item-sat = vbrp-VRKME. "by irm
*                      ELSE.
*                        WRITE zmt TO i_item-zqty EXPONENT 0 DECIMALS 2.
*                      ENDIF.
*                    ENDIF.
*                    CLEAR rfmng.
*                    CLEAR temp.
*                    LOOP AT v_lips INTO wa_lips.
*                      CLEAR satuan.
*                      IF ZCONV <> 0.
*                        satuan = wa_lips-lfimg / zconv.
*                      ENDIF.
*                      IF satuan > 1.
*                        test = zconv.
*                        temp = test.
*                        temp = temp * satuan.
*                        rfmng = rfmng + temp.
*                      ELSE.
*                        temp = wa_lips-lfimg.
*                        rfmng = rfmng + temp.
*                      ENDIF.
*                    ENDLOOP.
*                    i_item-zzqty = rfmng.
              I_ITEM-SAT = 'M2'. "'MT2'.
*                added
***                ROLLM2 = ZZCONVERSION2 / ZZNUMBEROFROLL
***                         232292.67/3 = 77430.89
***                KGM2  = ROLLM2 / ZZCONVERSIONROLLKG  = 77430.89 / 2113.90
***
***                JLHROLL = VBRP-FKIMG / ROLLM2
***                             77430.89/77430.89
***
***                TOTALKG = ZZCONVERSIONROLLKG * JLHROLL
***                TOTALM2 = (ROUND (TOTALKG * KGM2),2))

              CLEAR : TROLLM2, TKGM2, TJLHROLL, TTOTALKG, TTOTALM2.
              TROLLM2   = ZCONV2 / ZROLL.
              TKGM2   = TROLLM2 / ZCONV.
              TJLHROLL   = LINES( V_LIPS ). "VBRP-FKIMG / tROLLM2.
              TTOTALKG = ZCONV *  TJLHROLL.
              CLEAR TEMP.
              TEMP = TTOTALKG * TKGM2.
              WRITE TEMP TO TTOTALM2 EXPONENT 0 DECIMALS 2.
              I_ITEM-ZQTY = TTOTALM2.
              I_ITEM-ZZQTY = TEMP. "TTOTALM2.

              CLEAR LC_TM2KG.
              LC_TM2KG = TTOTALKG.
            ELSE.
              SELECT SINGLE FKIMG INTO VBRP-FKIMG FROM VBRP WHERE VBELN = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
                                                                  POSNR = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.
***                    IF sy-subrc = 0.
***                      IF vbrp-fkimg <> 0.
***                        WRITE vbrp-fkimg TO i_item-zqty EXPONENT 0 DECIMALS 2.
****                        i_item-sat = vbrp-VRKME. "by irm
***                      ELSE.
***                        WRITE zm2 TO i_item-zqty EXPONENT 0 DECIMALS 2.
***                      ENDIF.
***                    ENDIF.
***                    CLEAR rfmng.
***                    CLEAR temp.
***                    LOOP AT v_lips INTO wa_lips.
***                      CLEAR satuan.
***                      IF ZCONV <> 0.
***                        satuan = wa_lips-lfimg / zconv.
***                      ENDIF.
***                      IF satuan > 1.
***                        test = zconv.
***                        temp = test.
***                        temp = temp * satuan.
***                        rfmng = rfmng + temp.
***                      ELSE.
***                        temp = wa_lips-lfimg.
***                        rfmng = rfmng + temp.
***                      ENDIF.
***                    ENDLOOP.
***                    i_item-zzqty = rfmng.
*                    i_item-sat = 'M2'.
*                    ROLLLB = ZZORDERQTYWRITE / ZZNUMBEROFROLL
*                    KGLB   = ROLLLB / ZZCONVERSIONROLLKG
*
*                    JLHROLL = (ROUND (VBRP-FKIMG/ROLLLB),1))
*
*                    TOTALKG = ZZCONVERSIONROLLKG *JLHROLL
*                    TOTALLB = ROUND(TOTALKG * KGLB),2))
              CLEAR : TROLLLB, TKGLB, TJLHROLLLB, TTOTALKG, TTOTALLB.

              IF ZROLL > 0.
                TROLLLB = ZCONVOR / ZROLL.
              ENDIF.
              IF ZCONV > 0.
                TKGLB = TROLLLB / ZCONV.
              ENDIF.
              CLEAR TEMP.
              TJLHROLLLB = LINES( V_LIPS ).
              TTOTALKG = ZCONV * TJLHROLLLB.
              CLEAR TEMP.
              TEMP = TTOTALKG * TKGLB.
*                TEMP = ZCONVOR * ZROLL.
              WRITE TEMP TO TTOTALLB EXPONENT 0 DECIMALS 2.
              I_ITEM-ZQTY = TTOTALLB.
              I_ITEM-ZZQTY = TEMP. "TTOTALM2.
              CLEAR LC_TLBKG.
              LC_TLBKG = TTOTALKG.
            ENDIF.
*            ENDIF.
          ELSE.
            CLEAR: ZCONV2, ZCONVOR, SHT.
            SELECT SINGLE * FROM LIPS WHERE VBELN = WA_VBFA-VBELV AND
                                            POSNR = WA_VBFA-POSNV.
            PERFORM GET_BATCH_VALUES USING LIPS-CUOBJ
                                        CHANGING LC_ZTYPE
                                                 ZTHICKNESS
                                                 ZWIDTH
                                                 ZLENGTH
                                                 LC_ZPRICE
                                                 ZROLL
                                                 ZPACK
                                                 ZM2
                                                 TYPE
                                                 LC_ALIAS
                                                 ZMT
                                                 ZCONV
                                                 ZCODE
                                                 ZCONV2
                                                 ZCONVOR
                                                 SHT
                                                 ZSHEET.
            IF LC_ALIAS NE SPACE.
              I_ITEM-ZNAMA_BARANG = LC_ALIAS.
            ELSEIF LC_ALIAS EQ SPACE.
              I_ITEM-ZNAMA_BARANG = LC_ZTYPE.

              IF ZTHICKNESS NE 0.
                WRITE ZTHICKNESS TO LC_ZTHICKNESS EXPONENT 0 DECIMALS 0.
                CONDENSE LC_ZTHICKNESS NO-GAPS.
                CONCATENATE I_ITEM-ZNAMA_BARANG  LC_ZTHICKNESS INTO I_ITEM-ZNAMA_BARANG
                SEPARATED BY SPACE.
              ELSE.
                CONCATENATE LIPS-MATNR LIPS-ARKTX INTO I_ITEM-ZNAMA_BARANG SEPARATED BY SPACE.  " by ALF for change material name
*                I_ITEM-ZNAMA_BARANG = LIPS-ARKTX.
              ENDIF.
            ENDIF.

            IF ZWIDTH NE 0.
              WRITE ZWIDTH TO LC_ZWIDTH EXPONENT 0 DECIMALS 0.
              CONDENSE LC_ZWIDTH NO-GAPS.
              CONCATENATE I_ITEM-ZNAMA_BARANG  LC_ZWIDTH 'mm' INTO I_ITEM-ZNAMA_BARANG
              SEPARATED BY SPACE.
            ENDIF.

            IF ZLENGTH NE 0.
              WRITE ZLENGTH TO LC_ZLENGTH EXPONENT 0 DECIMALS 0.
              CONDENSE LC_ZLENGTH NO-GAPS.
              CONCATENATE I_ITEM-ZNAMA_BARANG LC_ZLENGTH 'm' INTO I_ITEM-ZNAMA_BARANG
              SEPARATED BY SPACE.
            ENDIF.

*              loop at v_vbfa into wa_vbfa.
            CLEAR SATUAN.
* add by ALV for price per ROll or PACK
            CASE LC_ZPRICE.
              WHEN 'ROL'.
                RFMNG = RFMNG + WA_LB_T_BIL_IT_GEN-FKIMG.
                I_ITEM-SAT = WA_LB_T_BIL_IT_GEN-SALES_UNIT.
                CLEAR LC_TROLLKG.
                LC_TROLLKG = LIPS-LFIMG * ZCONV.
              WHEN 'PAK'.
                RFMNG = RFMNG + WA_LB_T_BIL_IT_GEN-FKIMG.
                I_ITEM-SAT = WA_LB_T_BIL_IT_GEN-SALES_UNIT.
              WHEN OTHERS.
                IF ZCONV NE SPACE AND ZCONV <> 0.
                  SATUAN = WA_VBFA-RFMNG / ZCONV.
                  IF SATUAN > 1.
                    TEST = ZCONV.
                    TEMP = TEST.
                    TEMP = TEMP * SATUAN.
                    RFMNG = RFMNG + TEMP.
                  ELSE.
                    TEMP = WA_VBFA-RFMNG.
                    RFMNG = RFMNG + TEMP.
                  ENDIF.
                ELSE.
                  TEMP = WA_VBFA-RFMNG.
                  RFMNG = RFMNG + TEMP.
                ENDIF.
            ENDCASE.
            WRITE RFMNG TO I_ITEM-ZQTY UNIT WA_LB_T_BIL_IT_GEN-SALES_UNIT.
*            i_item-sat = wa_lb_t_bil_it_gen-sales_unit.
            I_ITEM-ZZQTY = RFMNG.
*            i_item-sat = wa_lb_t_bil_it_gen-SALES_UNIT. "by irma
          ENDIF. "lips uecha
        ENDIF. "lips posnn
      ENDLOOP.
    ENDIF. "vbfa

    SELECT SINGLE VBRP~FKIMG VBRP~VRKME INTO (VFKIMG, VVRKME)
      FROM VBRP
      WHERE VBELN = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
            POSNR = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.

    IF VVRKME = 'ST'.
      I_ITEM-ZZQTY = VFKIMG.
      I_ITEM-ZQTY = VFKIMG.
    ENDIF.

**************
*isi jumlah
    CLEAR TEST.
    CONDENSE: I_ITEM-ZQTY, I_ITEM-ZKBETR.
    REPLACE ALL OCCURRENCES OF ',' IN I_ITEM-ZQTY WITH ''.
    REPLACE ALL OCCURRENCES OF ',' IN I_ITEM-ZKBETR WITH ''.
    TEMP  = I_ITEM-ZQTY * I_ITEM-ZKBETR.
    I_ITEM-ZNETWR = TEMP.
    SET COUNTRY SPACE.

***baca satuan
    CLEAR LC_NETWR.
    LOOP AT I_LB_T_BIL_IT_PRICE INTO WA_LB_T_BIL_IT_PRICE
                                WHERE BIL_NUMBER = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
                                      ITM_NUMBER = WA_LB_T_BIL_IT_GEN-ITM_NUMBER .
      CLEAR KPEIN.
      IF VBTYP EQ 'N'.
        SELECT SINGLE * FROM VBFA WHERE VBTYP_N = 'N' AND
                                        VBELN   = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
                                        POSNN   = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.
      ELSE.
        SELECT SINGLE * FROM VBFA WHERE VBTYP_N = 'M' AND
                                        VBELN   = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
                                        POSNN   = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.
      ENDIF.
      SELECT SINGLE KNUMV INTO VBAK-KNUMV FROM VBAK WHERE VBELN = VBFA-VBELV.
*      SELECT SINGLE kbetr kpein INTO (konv-kbetr, konv-kpein) FROM konv
*      WHERE knumv = vbak-knumv AND
*            kposn = vbfa-posnv AND
*            kschl IN ('ZD00', 'ZE00') AND
*            kinak EQ space.
      SELECT SINGLE KBETR KPEIN KMEIN INTO (KONV-KBETR, KONV-KPEIN, KONV-KMEIN)
      FROM V_KONV_CDS
      WHERE KNUMV = KNUMV AND
            KPOSN = I_ITEM-POSNR AND
            KSCHL IN ('ZD00' , 'ZE00', 'ZSCR', 'ZSCW', 'ZCSV') AND  "Add 'ZCSV' By Jarwo 28.09.2018
            KINAK = ''. " 4 February 2013

      CLEAR LC_KMEIN.
      IF KONV-KMEIN NE ''.
        LC_KMEIN = KONV-KMEIN.
      ENDIF.

      KPEIN = KONV-KPEIN.
      CLEAR LC_HARGA_SATUAN.
      IF KONV-KPEIN <> 0.
        IF KONV-KBETR <> 0.
          IF KONV-KPEIN <> 0.
            LC_HARGA_SATUAN = KONV-KBETR / KONV-KPEIN.
            LC_SATUAN = KONV-KBETR / KONV-KPEIN.

            IF I_ITEM-SAT = 'M2'.
              WRITE KONV-KPEIN TO LC_KAPEIN DECIMALS 0 EXPONENT 0.
              CONDENSE LC_KAPEIN NO-GAPS.
              CONCATENATE '1' 'M2' INTO LC_KAPEIN. " SEPARATED BY space.
            ENDIF.
          ELSE.
            IF I_ITEM-SAT = 'M2'.
              WRITE KONV-KPEIN TO LC_KAPEIN DECIMALS 0 EXPONENT 0.
              CONDENSE LC_KAPEIN NO-GAPS.
              CONCATENATE LC_KAPEIN 'M2' INTO LC_KAPEIN. " SEPARATED BY space.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
*isi ZNETWR
      IF KONV-KBETR <> 0.
        CLEAR TEMP.
        TEMP = I_ITEM-ZZQTY.
        IF LC_TROLLKG NE '' AND LC_KMEIN EQ 'KG' AND I_ITEM-SAT EQ 'ROL'.
          TEMP1 = LC_TROLLKG * LC_HARGA_SATUAN.
          TEMP2 = LC_TROLLKG * LC_HARGA_SATUAN.
        ELSE.
          TEMP1 = LC_HARGA_SATUAN * TEMP.
          TEMP2 = LC_HARGA_SATUAN * TEMP.
        ENDIF.
        WRITE TEMP1 TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK. " decimals 2 currency is_bil_invoice-hd_gen-bil_waerk.

*isi ZKBETR
        LC_NETWR = LC_NETWR + TEMP1.
        IF IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'IDR' OR IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'JPY'.
*          lc_harga_satuan = lc_harga_satuan * 100.
          CLEAR : AMOUNT_INTERNAL, AMOUNT_DISPLAY.
********** Tambahan 4 February 2013
*          CLEAR: I_ITEM-ZKBETR.
*          IF SHT = ''. "Add By PST 07 February 2013
          I_ITEM-ZKBETR = LC_HARGA_SATUAN.
*          ELSE.
*            I_ITEM-ZKBETR = LC_HARGA_SATUAN / I_ITEM-ZQTY.
*          ENDIF.
********** Tambahan 4 February 2013
          AMOUNT_INTERNAL = I_ITEM-ZKBETR.
*          WRITE lc_harga_satuan TO i_item-zkbetr DECIMALS 2. "currency is_bil_invoice-hd_gen-bil_waerk.
          CALL FUNCTION 'CURRENCY_AMOUNT_SAP_TO_DISPLAY'
            EXPORTING
              CURRENCY        = IS_BIL_INVOICE-HD_GEN-BIL_WAERK
              AMOUNT_INTERNAL = AMOUNT_INTERNAL
            IMPORTING
              AMOUNT_DISPLAY  = AMOUNT_DISPLAY
            EXCEPTIONS
              INTERNAL_ERROR  = 1
              OTHERS          = 2.
          IF SY-SUBRC <> 0.
*   Implement suitable error handling here
          ELSE.
            IF SHT = 'X'. "Add By PST 07 February 2013
              AMOUNT_DISPLAY = AMOUNT_DISPLAY / I_ITEM-ZQTY.
              IF IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'IDR'.
                WRITE AMOUNT_DISPLAY TO I_ITEM-ZKBETR EXPONENT 0 DECIMALS 3.
              ELSE.
                WRITE AMOUNT_DISPLAY TO I_ITEM-ZKBETR EXPONENT 0 DECIMALS 6.
              ENDIF.
              CLEAR: TEMP1.
              TEMP1 = I_ITEM-ZKBETR * I_ITEM-ZQTY.
              TEMP2 = I_ITEM-ZKBETR * I_ITEM-ZQTY.
            ELSE.
              WRITE AMOUNT_DISPLAY TO I_ITEM-ZKBETR EXPONENT 0 DECIMALS 2.
            ENDIF.
          ENDIF.
*            temp1 = AMOUNT_DISPLAY * TEMP.
*            WRITE temp1 TO i_item-znetwr EXPONENT 0 DECIMALS 0.
        ELSE.
          IF SHT = ''. "Add By PST 07 February 2013
            CLEAR: TD1, TD2, TD3.
            WRITE  LC_HARGA_SATUAN  TO TD1 DECIMALS 4.
            CONDENSE TD1.
            SPLIT TD1 AT '.' INTO TD2 TD3.
            IF KPEIN > 1.
              WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 4. " currency is_bil_invoice-hd_gen-bil_waerk. " by irma on 3-12-2012
            ELSE.
              WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 2. " currency is_bil_invoice-hd_gen-bil_waerk. " by irma on 3-12-2012
            ENDIF.
          ELSE.
            LC_HARGA_SATUAN = LC_HARGA_SATUAN / I_ITEM-ZQTY.
            CLEAR: TD1, TD2, TD3.
            WRITE  LC_HARGA_SATUAN  TO TD1 DECIMALS 4.
            CONDENSE TD1.
            SPLIT TD1 AT '.' INTO TD2 TD3.
            IF KPEIN > 1.
              WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 4. " currency is_bil_invoice-hd_gen-bil_waerk. " by irma on 3-12-2012
            ELSE.
*              WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 2. " currency is_bil_invoice-hd_gen-bil_waerk. " by irma on 3-12-2012
*              WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 6. " currency is_bil_invoice-hd_gen-bil_waerk. " by irma on 3-12-2012
              IF IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'IDR'.
                WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 3.
              ELSE.
                WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 6.
              ENDIF.
            ENDIF.
            CLEAR: TEMP1.
            TEMP1 = I_ITEM-ZKBETR * I_ITEM-ZQTY.
            TEMP2 = I_ITEM-ZKBETR * I_ITEM-ZQTY.
          ENDIF.
*          WRITE temp1 TO i_item-znetwr CURRENCY is_bil_invoice-hd_gen-bil_waerk. " decimals 2 currency is_bil_invoice-hd_gen-bil_waerk.
        ENDIF.
        IF I_ITEM-SAT = 'M2' AND KONV-KMEIN = 'M2'.
          CONDENSE I_ITEM-ZKBETR NO-GAPS.
          CLEAR: TD1, TD2, TD3.
          WRITE  LC_HARGA_SATUAN  TO TD1 DECIMALS 4.
          MOVE I_ITEM-ZKBETR TO TD1.
          SPLIT TD1 AT '.' INTO TD2 TD3.
          IF KPEIN > 1.
            CONCATENATE I_ITEM-ZKBETR ' /' LC_KAPEIN INTO I_ITEM-ZKBETR.
          ELSE.
            CONCATENATE TD2 TD3(3) INTO I_ITEM-ZKBETR SEPARATED BY '.'.
            CONCATENATE I_ITEM-ZKBETR ' /' LC_KAPEIN INTO I_ITEM-ZKBETR.
          ENDIF.
        ENDIF.
      ELSE.
        CLEAR TEMP.
        TEMP = I_ITEM-ZZQTY.
        SELECT SINGLE NETWR
               INTO VBRP-NETWR
               FROM VBRP
               WHERE VBELN = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND
                     POSNR = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.

        WRITE VBRP-NETWR TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.

        LC_NETWR = LC_NETWR + VBRP-NETWR.
        IF TEMP > 0.
          LC_HARGA_SATUAN = VBRP-NETWR / TEMP.
        ENDIF.

        IF LC_TROLLKG NE '' AND LC_KMEIN EQ 'KG' AND I_ITEM-SAT EQ 'ROL'.
          CLEAR: TEMP1.
          TEMP1 = LC_TROLLKG * LC_HARGA_SATUAN.
          TEMP2 = LC_TROLLKG * LC_HARGA_SATUAN.
          WRITE TEMP1 TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
        ENDIF.

        IF IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'IDR' OR IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'JPY'.
*          lc_harga_satuan = lc_harga_satuan * 100.
          CLEAR : AMOUNT_INTERNAL, AMOUNT_DISPLAY.
*********** Tambahan 4 February 2013
*          CLEAR: I_ITEM-ZKBETR.
*          IF SHT = ''. "Add By PST 07 February 2013
          I_ITEM-ZKBETR = LC_HARGA_SATUAN.
*          ELSE.
*            I_ITEM-ZKBETR = LC_HARGA_SATUAN / I_ITEM-ZQTY.
*          ENDIF.
********** Tambahan 4 February 2013
          AMOUNT_INTERNAL = I_ITEM-ZKBETR.
*          WRITE lc_harga_satuan TO i_item-zkbetr DECIMALS 2. "currency is_bil_invoice-hd_gen-bil_waerk.
          CALL FUNCTION 'CURRENCY_AMOUNT_SAP_TO_DISPLAY'
            EXPORTING
              CURRENCY        = IS_BIL_INVOICE-HD_GEN-BIL_WAERK
              AMOUNT_INTERNAL = AMOUNT_INTERNAL
            IMPORTING
              AMOUNT_DISPLAY  = AMOUNT_DISPLAY
            EXCEPTIONS
              INTERNAL_ERROR  = 1
              OTHERS          = 2.
          IF SY-SUBRC <> 0.
*   Implement suitable error handling here
          ELSE.
            IF SHT = 'X'."Add By PST 07 February 2013
              AMOUNT_DISPLAY = AMOUNT_DISPLAY / I_ITEM-ZQTY.
              IF IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'IDR'.
                WRITE AMOUNT_DISPLAY TO I_ITEM-ZKBETR EXPONENT 0 DECIMALS 3.
              ELSE.
                WRITE AMOUNT_DISPLAY TO I_ITEM-ZKBETR EXPONENT 0 DECIMALS 6.
              ENDIF.
              CLEAR: TEMP1.
              TEMP1 = I_ITEM-ZKBETR * I_ITEM-ZQTY.
              TEMP2 = I_ITEM-ZKBETR * I_ITEM-ZQTY.
            ELSE.
              WRITE AMOUNT_DISPLAY TO I_ITEM-ZKBETR EXPONENT 0 DECIMALS 2.
            ENDIF.
          ENDIF.
        ELSE.
********** Tambahan 4 February 2013
          CLEAR: I_ITEM-ZKBETR.
          IF SHT = 'X'. "Add By PST 07 February 2013
            LC_HARGA_SATUAN = LC_HARGA_SATUAN / I_ITEM-ZQTY.
          ENDIF.
********** Tambahan 4 February 2013
          WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 2. "currency is_bil_invoice-hd_gen-bil_waerk. "DECIMALS 2.
          IF SHT = 'X'. "Add By PST 07 February 2013
            IF IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'IDR'.
              WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 3.
            ELSE.
              WRITE LC_HARGA_SATUAN TO I_ITEM-ZKBETR DECIMALS 6.
            ENDIF.
            CLEAR: TEMP1.
            TEMP1 = LC_HARGA_SATUAN * I_ITEM-ZQTY.
            TEMP2 = LC_HARGA_SATUAN * I_ITEM-ZQTY.
          ENDIF.
        ENDIF.
*        add by Irma on 28-12-2012
        IF I_ITEM-ZKBETR = 0.
          CLEAR : PSTYV, KSCHL, KNUMV, KWERT.
          SELECT SINGLE PSTYV INTO PSTYV
            FROM VBRP
            WHERE VBELN =  VBELN.
          IF PSTYV EQ 'ZSPN' OR PSTYV EQ 'ZSPP' OR PSTYV EQ 'ZP' OR PSTYV EQ 'ZN' OR PSTYV EQ 'ZSBS'.
            SELECT SINGLE KNUMV INTO KNUMV
              FROM VBRK
              WHERE VBELN =  VBELN.

            SELECT SINGLE KWERT INTO KWERT"i_item-zkbetr
              FROM V_KONV_CDS
              WHERE KNUMV = KNUMV AND KPOSN = WA_LB_T_BIL_IT_PRICE-ITM_NUMBER AND
                    KSCHL IN ('ZE00' , 'ZD00').

          ENDIF.
          CLEAR : I_ITEM-ZNETWR.
          WRITE KWERT TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
        ENDIF.

        IF I_ITEM-SAT = 'M2' AND KONV-KMEIN EQ 'M2'.
          CONDENSE I_ITEM-ZKBETR NO-GAPS.
          CONCATENATE I_ITEM-ZKBETR ' /' LC_KAPEIN INTO I_ITEM-ZKBETR.
          WRITE KONV-KPEIN TO LC_KAPEIN DECIMALS 0 EXPONENT 0.
          CONDENSE LC_KAPEIN . "NO-GAPS.
          CONCATENATE LC_KAPEIN 'M2' INTO LC_KAPEIN. " SEPARATED BY space.
        ENDIF.
      ENDIF.
    ENDLOOP.

*baca satuan by Irma 31-10-2012
    IF WA_LB_T_BIL_IT_GEN-SALES_UNIT NE 'KG'.
      CLEAR V_MEINS.
      V_MEINS = WA_LB_T_BIL_IT_GEN-SALES_UNIT.
      CALL FUNCTION 'CONVERSION_EXIT_CUNIT_OUTPUT'
        EXPORTING
          INPUT          = V_MEINS
          LANGUAGE       = SY-LANGU
        IMPORTING
          OUTPUT         = V_MEINS
        EXCEPTIONS
          UNIT_NOT_FOUND = 1
          OTHERS         = 2.
      IF SY-SUBRC <> 0.
* Implement suitable error handling here
      ENDIF.

      I_ITEM-SAT = V_MEINS.
    ELSE.
      I_ITEM-SAT = 'KG'.
    ENDIF.

*tambahan konversi tanggal 14-11-2012
    IF I_ITEM-SAT EQ 'ROL'.
      CLEAR: TEMP1.
      IF LC_KMEIN EQ 'KG'.
        TEMP1 = LC_TROLLKG * LC_HARGA_SATUAN.
        TEMP2 = LC_TROLLKG * LC_HARGA_SATUAN.
        WRITE TEMP1 TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
      ELSEIF LC_KMEIN EQ 'M2'.
        TEMP1 = LC_TROLLM2 * LC_HARGA_SATUAN.
        TEMP2 = LC_TROLLM2 * LC_HARGA_SATUAN.
        WRITE TEMP1 TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
      ENDIF.
    ELSEIF I_ITEM-SAT EQ 'LB'.
      CLEAR: TEMP1.
      IF LC_KMEIN EQ 'KG'.
        TEMP1 = LC_TLBKG * LC_HARGA_SATUAN.
        TEMP2 = LC_TLBKG * LC_HARGA_SATUAN.
        WRITE TEMP1 TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
      ENDIF.
    ELSEIF I_ITEM-SAT EQ 'M2'.
      CLEAR: TEMP1.
      IF LC_KMEIN EQ 'KG'.
        TEMP1 = LC_TM2KG * LC_HARGA_SATUAN.
        TEMP2 = LC_TM2KG * LC_HARGA_SATUAN.
        WRITE TEMP1 TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
      ENDIF.
    ELSEIF I_ITEM-SAT EQ 'KG'.
      CLEAR: TEMP1.
      IF LC_KMEIN EQ 'M2'.
        TEMP1 = LC_TKGM2 * LC_HARGA_SATUAN.
        TEMP2 = LC_TKGM2 * LC_HARGA_SATUAN.
        WRITE TEMP1 TO I_ITEM-ZNETWR CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
      ENDIF.
    ELSEIF I_ITEM-SAT EQ 'PAK' OR I_ITEM-SAT EQ 'PAC'.
***      CLEAR TEMP1.
***      IF LC_KMEIN EQ 'KG'.
***        TEMP1 = LC_TPAKKG * LC_HARGA_SATUAN.
      IF I_ITEM-ZKBETR NE 0.
        IF IS_BIL_INVOICE-HD_GEN-BIL_WAERK = 'IDR'.
          WRITE TEMP1 TO I_ITEM-ZNETWR DECIMALS 0.
        ELSE.
          WRITE TEMP1 TO I_ITEM-ZNETWR." CURRENCY IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
        ENDIF.
      ENDIF.
***      ENDIF.
***      I_ITEM-ZKBETR = I_ITEM-ZKBETR / I_ITEM-ZQTY. "Add By PST 07 February 2013
***      I_ITEM-ZNETWR = I_ITEM-ZKBETR * I_ITEM-ZQTY. "Add By PST 07 February 2013
    ENDIF.
*tambahan tanggal 14-11-2012
    IF LC_KMEIN NE I_ITEM-SAT AND LC_KMEIN NE '' AND LC_KMEIN NE 'M2'.
      SHIFT I_ITEM-ZKBETR LEFT DELETING LEADING '0'.
      CONDENSE I_ITEM-ZKBETR.
      CLEAR : LC_KMEIN1.
      PERFORM GETOUTMEIN USING LC_KMEIN CHANGING LC_KMEIN1.
      IF LC_KMEIN1 = 'PAC' OR LC_KMEIN1 = 'PAK'."Add By PST 07 February 2013
        LC_KMEIN1 = 'SHT'.
      ENDIF.
      CONCATENATE I_ITEM-ZKBETR LC_KMEIN1 INTO I_ITEM-ZKBETR SEPARATED BY ' /1'.
      CONDENSE  I_ITEM-ZKBETR.
    ENDIF.

*    SET WAERS
    CLEAR V_WAERS.
    V_WAERS = IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
    V_WAERS2 = IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
    IF V_WAERS NE ''.
      CONCATENATE '(' V_WAERS ')' INTO V_WAERS.
    ENDIF.

******satuan
    CLEAR : ZZNETWR, ZTZNETWR.
    ZTZNETWR = I_ITEM-ZNETWR.
    CONDENSE ZTZNETWR.
    REPLACE ALL OCCURRENCES OF ',' IN ZTZNETWR WITH ''.
    ZZNETWR = ZTZNETWR.
    LC_NETWR1 = LC_NETWR1 + ZZNETWR.
    LC_NETWR2 = LC_NETWR2 + TEMP2.

    IF LC_DISCOUNT EQ '' AND LC_FLAGDISCOUNT EQ ''.
*     baca discount/ bentuk persen(baca per level header(ambil 1 aja))
      CLEAR: KBETR, LC_DISCOUNT, LC_DISCOUNTPER. ", lc_flagdiscount, lc_discount.
      SELECT SINGLE V_KONV_CDS~KBETR
        INTO KBETR
        FROM V_KONV_CDS
        WHERE KNUMV = KNUMV AND
              KPOSN = I_ITEM-POSNR AND
              KSCHL IN ('Z100' , 'ZDSC'). " 'ZDSV').
      IF SY-SUBRC = 0.
        CLEAR LC_DISCOUNT.
        LC_DISCOUNT = LC_DISCOUNT + KBETR.
        LC_FLAGDISCOUNT =  'X'.
      ELSE.
*     baca discount (baca per level header(ambil 1 aja))
        CLEAR: KBETR. ", lc_flagdiscount, lc_discount.
        SELECT SINGLE V_KONV_CDS~KBETR
          INTO KBETR
          FROM V_KONV_CDS
          WHERE KNUMV = KNUMV AND
                KPOSN = I_ITEM-POSNR AND
                KSCHL IN ('ZDSV'). " 'ZDSV').
        IF SY-SUBRC = 0.
          CLEAR  LC_DISCOUNTPER.
          LC_DISCOUNT = LC_DISCOUNT + KBETR.
          LC_FLAGDISCOUNT =  ''.
        ENDIF.
      ENDIF.
    ENDIF.

    CONDENSE I_ITEM-ZKBETR.
*baca insurance
    CLEAR: KBETR, LC_INSURANCE.
    SELECT SINGLE V_KONV_CDS~KBETR
      INTO KBETR
      FROM V_KONV_CDS
      WHERE KNUMV = KNUMV AND
            KPOSN = I_ITEM-POSNR AND
            KSCHL IN ('ZIN1').
    LC_INSURANCE = LC_INSURANCE + KBETR.

*baca freight
    CLEAR: KBETR, LC_FREIGHT.
    SELECT SINGLE V_KONV_CDS~KBETR
      INTO KBETR
      FROM V_KONV_CDS
      WHERE KNUMV = KNUMV AND
            KPOSN = I_ITEM-POSNR AND
            KSCHL IN ('ZFR1', 'ZSFR', 'ZSFR').
    LC_FREIGHT = LC_FREIGHT + KBETR.

    IF I_ITEM-SAT EQ 'KG'.
      I_ITEM-SAT = ''.
    ELSEIF I_ITEM-SAT EQ 'PAK' OR I_ITEM-SAT EQ 'PAC'. "Add By PST 07 February 2013
      I_ITEM-SAT = 'SHT'. "Add By PST 07 February 2013
    ENDIF.

*- add like SJ by ALF
    PERFORM ADD_NAMA_BARANG USING WA_ITEM-ZNAMA_BARANG.
    APPEND I_ITEM.  " Matnr + PO

    I_ITEM = WA_ITEM.
    APPEND I_ITEM.   " Mat Descriotion

*- by ALF: concatenate PO into materialdescription
*    IF WA_ITEM-ZNAMA_BARANG NE ''. "CHANGED AT 17-12-2012
*      IF WA_ITEM-ZNO = 0.
*        CLEAR WA_ITEM-ZNO.
*      ENDIF.
*
*      IF WA_ITEM-ZQTY = 0.
*        CLEAR WA_ITEM-ZQTY.
*      ENDIF.
*
*      APPEND WA_ITEM TO I_ITEM.
*    ENDIF.

    CLEAR I_ITEM-ZNETWR.
    LC_CURRENCY = IS_BIL_INVOICE-HD_GEN-BIL_WAERK.
  ENDLOOP.
***
  CLEAR : V_PPN, V_TOTAL, V_JUMLAH, V_DISCOUNT, V_INSURANCE, V_FREIGHT, V_DPP,
          V_FLAGDISCOUNT, V_TOTFDISCOUNT, LC_DISCAMT, LC_DISC, V_JUM, V_JUMAMT.

*add by Irma ON 21-12-2012
  DATA : QTY TYPE P DECIMALS 2.
  LOOP AT I_ITEM.
    CLEAR QTY.
    QTY = I_ITEM-ZQTY.
    CLEAR I_ITEM-ZQTY.
    WRITE QTY TO I_ITEM-ZQTY EXPONENT 0 DECIMALS 2.
    MODIFY I_ITEM.
  ENDLOOP.

  IF LC_CURRENCY EQ 'IDR'. " OR LC_CURRENCY EQ 'JPY'.
    WRITE LC_NETWR1  TO V_JUMLAH EXPONENT 0 DECIMALS 0. "   CURRENCY is_bil_invoice-hd_gen-bil_waerk.
    WRITE LC_INSURANCE TO V_INSURANCE EXPONENT 0 DECIMALS 0. " CURRENCY is_bil_invoice-hd_gen-bil_waerk.
    WRITE LC_FREIGHT TO V_FREIGHT EXPONENT 0 DECIMALS 0. "CURRENCY is_bil_invoice-hd_gen-bil_waerk.
  ELSE.
    WRITE LC_NETWR1  TO V_JUMLAH. "   CURRENCY is_bil_invoice-hd_gen-bil_waerk.
    WRITE LC_INSURANCE TO V_INSURANCE. " CURRENCY is_bil_invoice-hd_gen-bil_waerk.
    WRITE LC_FREIGHT TO V_FREIGHT . "CURRENCY is_bil_invoice-hd_gen-bil_waerk.
  ENDIF.

  IF LC_DISCOUNT < 0.
    LC_DISCOUNT = LC_DISCOUNT * -1.
  ENDIF.

  IF LC_FLAGDISCOUNT NE ''.
    V_FLAGDISCOUNT = LC_FLAGDISCOUNT.

    LC_DISC = LC_DISCOUNT.
    REPLACE ALL OCCURRENCES OF ',' IN LC_DISC WITH ''.
    LC_DISCAMT = LC_DISC.
    V_JUM = V_JUMLAH.
    REPLACE ALL OCCURRENCES OF ',' IN V_JUM WITH ''.
    V_JUMAMT = V_JUM.
    LC_DISCAMT = LC_DISCAMT / 10. "(untuk sementara dibagi 10)
    CLEAR LC_DISCAMTT.
    LC_DISCAMTT = LC_DISCAMT.
    WRITE LC_DISCAMT TO V_TOTFDISCOUNT EXPONENT 0 DECIMALS 0.
*    V_TOTFDISCOUNT = Lc_discamt.
    LC_DISCAMT = LC_DISCAMT * V_JUM / 100.
    LC_DISCOUNTPER = LC_DISCAMT.
    SHIFT V_TOTFDISCOUNT LEFT DELETING LEADING '0'.
    CONDENSE V_TOTFDISCOUNT.
    LC_DISCOUNT = LC_DISCOUNTPER.
  ENDIF.

  IF LC_CURRENCY EQ 'IDR'.
    WRITE LC_DISCOUNT TO V_DISCOUNT EXPONENT 0 DECIMALS 0.
  ELSE.
    WRITE LC_DISCOUNT TO V_DISCOUNT.
  ENDIF.

  "PPN
  SELECT SINGLE FKDAT INTO V_PRICE_DATE FROM VBRK WHERE VBELN EQ VBELN.
  IF SY-SUBRC EQ 0.
    V_YEAR = V_PRICE_DATE(4).
  ENDIF.

*hitung dasar pengenaan pajak
  IF V_YEAR GE 2025 AND WA_VBRK-FKART NE 'ZEIN'.
    LC_NETWR2 = LC_NETWR2 * 100.
    LC_DPP =  LC_NETWR2 - LC_DISCOUNT + LC_INSURANCE + LC_FREIGHT.
  ELSE.
    LC_DPP =  LC_NETWR1 - LC_DISCOUNT + LC_INSURANCE + LC_FREIGHT.
  ENDIF.

  V_DPP_TXT = 'Dasar Pengenaan Pajak                     :'.
  "New Format DPP
  IF V_YEAR GE 2025 AND WA_VBRK-FKART NE 'ZEIN'.
    V_PPN_PRC = 12.
    LC_DPP = ( 11 / 12 ) * LC_DPP.

    " Added by William at 03.02.2025
    V_PRICE_DATE2 = V_PRICE_DATE.
    IF V_PRICE_DATE2 GE 20250101 AND V_PRICE_DATE2 LT 20250201.
      V_DPP_TXT = 'Dasar Pengenaan Pajak Nilai Lain   :'.
      V_PPN_TXT = 'PPN     (12%)'.
    ENDIF.
  ENDIF.

  IF LC_CURRENCY EQ 'IDR'. " OR LC_CURRENCY EQ 'JPY'.
    WRITE LC_DPP TO V_DPP EXPONENT 0 DECIMALS 0.
  ELSE.
    WRITE LC_DPP TO V_DPP. " CURRENCY is_bil_invoice-hd_gen-bil_waerk.
  ENDIF.

  CLEAR WA_VBRK.
  SELECT SINGLE *
    INTO WA_VBRK
    FROM VBRK
    WHERE VBELN = VBELN.

*       Added by Dila 05.08.2026, untuk kawasan berikat PPN = 0
    SELECT SINGLE COUNC INTO LV_COUNC
    FROM KNA1
    WHERE KUNNR = WA_VBRK-KUNAG.
*End ---

  IF WA_VBRK-VTWEG EQ '01' OR WA_VBRK-VTWEG EQ '03'. "ADD NEW COMPANY INTERCOMPANY

*- EXIT by get PPN from KONV for kawasan berikat
    IF WA_VBRK-TAXK1 = '8'.
      PERFORM GET_PPN_KNUMV USING WA_VBRK-KNUMV WA_VBRK-WAERK CHANGING V_PPN.
    ELSE.
      WRITE WA_VBRK-MWSBK TO V_PPN CURRENCY WA_VBRK-WAERK NO-GROUPING.
    ENDIF.
*- end of EXIT by get PPN from KONV for kawasan berikat

                                                            "PPN 2025
    IF V_YEAR GE 2025 AND WA_VBRK-FKART NE 'ZEIN'.
      V_PPN     = ( V_PPN_PRC / 100 ) * LC_DPP.
    ENDIF.

    LC_PPN = V_PPN.
    IF WA_VBRK-WAERK = 'IDR'.
      LC_PPN = ROUND( VAL = LC_PPN DEC = 0 ).
    ENDIF.
*- end of add by ALF - rounded PPN
  ELSEIF WA_VBRK-VTWEG EQ '02'.
    LC_PPN = 0.
  ENDIF.

*  LC_TOTAL = LC_DPP + LC_PPN.
  LC_TOTAL = LC_NETWR1 + LC_PPN.

   IF LV_COUNC = '07' AND WA_VBRK-BUKRS = '9999'.        " Added by Dila 05.08.2026, untuk kawasan berikat PPN = 0
    LC_TOTAL = LC_NETWR1.
  ENDIF.

  IF LC_CURRENCY EQ 'IDR'. " OR LC_CURRENCY EQ 'JPY'.
    WRITE LC_PPN    TO V_PPN EXPONENT 0 DECIMALS 0. "     CURRENCY is_bil_invoice-hd_gen-bil_waerk.
    WRITE LC_TOTAL  TO V_TOTAL EXPONENT 0 DECIMALS 0. "   CURRENCY is_bil_invoice-hd_gen-bil_waerk.
  ELSE.
    WRITE LC_PPN    TO V_PPN . "     CURRENCY is_bil_invoice-hd_gen-bil_waerk.
    WRITE LC_TOTAL  TO V_TOTAL . "   CURRENCY is_bil_invoice-hd_gen-bil_waerk.
  ENDIF.

  CLEAR LC_LANGU.
  CLEAR LC_END.
  CLEAR LC_SPELL.
  CLEAR V_TERBILANG.

  IF IS_BIL_INVOICE-HD_GEN-BIL_WAERK NE 'IDR'.
    CALL FUNCTION 'SPELL_AMOUNT'
      EXPORTING
        AMOUNT    = LC_TOTAL
        CURRENCY  = IS_BIL_INVOICE-HD_GEN-BIL_WAERK
        FILLER    = ' '
        LANGUAGE  = 'E'
      IMPORTING
        IN_WORDS  = LC_SPELL
      EXCEPTIONS
        NOT_FOUND = 1
        TOO_LARGE = 2
        OTHERS    = 3.
    IF SY-SUBRC <> 0.
      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    ENDIF.
  ENDIF.

  DATA : DECI LIKE SPELL-NUMBER,
         V_TER TYPE CHAR255.
  CLEAR: DECI, V_TER, V_TERBILANG, HASIL.

  IF LC_CURRENCY NE 'IDR'.
    CLEAR : V_TOT, V_DEC, V_TER, V_TERBILANG.
    SPLIT V_TOTAL AT '.' INTO V_TOT V_DEC.
    IF V_TOT NE ''.
      REPLACE ALL OCCURRENCES OF ',' IN V_TOT WITH ''.
      REPLACE ALL OCCURRENCES OF '.' IN V_TOT WITH ''.
      PERFORM TERBILANG USING V_TERBILANG V_TOT.
    ENDIF.

    IF V_DEC NE ''.
      REPLACE ALL OCCURRENCES OF '.' IN V_DEC WITH ''.
      REPLACE ALL OCCURRENCES OF ',' IN V_DEC WITH ''.
      PERFORM TERBILANG USING V_TER V_DEC.
    ENDIF.

    IF V_DEC NE ''.
*      CONCATENATE V_TERBILANG 'KOMA' V_TER 'PER SERATUS DOLLAR' INTO V_TERBILANG SEPARATED BY SPACE.
      CONCATENATE V_TERBILANG 'KOMA' V_TER 'PER SERATUS' LC_CURRENCY INTO V_TERBILANG SEPARATED BY SPACE.
    ENDIF.
  ELSE.
    CLEAR V_AMOUNT.
    WRITE LC_TOTAL TO V_AMOUNT EXPONENT 0 DECIMALS 0.
*    v_amount = v_total.
    REPLACE ALL OCCURRENCES OF ',' IN V_AMOUNT WITH ''.
    REPLACE ALL OCCURRENCES OF '.' IN V_AMOUNT WITH ''.
    PERFORM TERBILANG USING V_TERBILANG V_AMOUNT.
    CONCATENATE V_TERBILANG 'RUPIAH' INTO V_TERBILANG SEPARATED BY SPACE.
  ENDIF.
  TRANSLATE V_TERBILANG TO UPPER CASE.

  DATA : LINE(3) TYPE C.
  DATA : VBELN1 LIKE VBRP-VBELN.
  CLEAR: LINE, WA_ZNAST, V_PRINTF.
*  HITUNG FREQPRINT
  VBELN1 = VBELN.

*JIKA  DIPRINT BARU NAMBAH
  SELECT SINGLE COUNTER
    INTO LINE
    FROM ZNAST "NAST "CHANGE BY IRMA
    WHERE "KAPPL = 'V3' AND
          OBJKY2 = VBELN AND "'0090000088' AND
          OBJKY1 = KUNNR. "'1420000001' .

  V_PRINT = LINE + 1.
  CONDENSE V_PRINT.
  IF V_PRINT < 10.
    CONCATENATE '00' V_PRINT INTO V_PRINTF.
  ELSE.
    CONCATENATE '0' V_PRINT INTO V_PRINTF.
  ENDIF.
***
***    LINE = LINE  + 1.
  WA_ZNAST-OBJKY1 = KUNNR.
  WA_ZNAST-OBJKY2 = VBELN.
  WA_ZNAST-USER1 = SY-UNAME.
****    WA_ZNAST-USER2
***    WA_ZNAST-COUNTER = LINE.
***
***    IF LINE = 1.
***      INSERT INTO ZNAST VALUES WA_ZNAST.
***    ELSEIF LINE > 1.
***      MODIFY ZNAST FROM WA_ZNAST.
***    ENDIF.

*ADDED ON 8-11-2012
*speck doc cancellation
  CLEAR V_NAME.
  IF VBTYP EQ 'N'.
    V_CANCEL = 'N'.
    SELECT SINGLE VBELN
      INTO V_NAME
      FROM VBRK WHERE VBELN = VBELN.

    SELECT SINGLE SFAKN  INTO V_DONOC
      FROM VBRK WHERE VBELN = VBELN.
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
      EXPORTING
        INPUT  = V_DONOC
      IMPORTING
        OUTPUT = V_DONOC.
  ENDIF.

* COMMERCIAL INVOICE FOR EXPORT
  CLEAR : V_COM, V_NAME.
  IF V_PTYPE EQ '02'.
    SELECT SINGLE VBELN
      INTO V_NAME
      FROM VBRK WHERE VBELN = VBELN.

    CLEAR: LINES. REFRESH LINES.
    CALL FUNCTION 'READ_TEXT'
      EXPORTING
*             CLIENT                        = SY-MANDT
        ID                            = 'Z127'
        LANGUAGE                      = 'E'
        NAME                          = V_NAME
        OBJECT                        = 'VBBK'
*             ARCHIVE_HANDLE                = 0
*             LOCAL_CAT                     = ' '
*           IMPORTING
*             HEADER                        =
*             OLD_LINE_COUNTER              =
      TABLES
        LINES                         = LINES
     EXCEPTIONS
       ID                            = 1
       LANGUAGE                      = 2
       NAME                          = 3
       NOT_FOUND                     = 4
       OBJECT                        = 5
       REFERENCE_CHECK               = 6
       WRONG_ACCESS_TO_ARCHIVE       = 7
       OTHERS                        = 8
              .
    IF SY-SUBRC <> 0.
*     Implement suitable error handling here
    ELSE.
      READ TABLE LINES INDEX 1.
      V_COM = LINES-TDLINE.
    ENDIF.
  ENDIF.

* Add info bank account
  SELECT SINGLE VBRK~BUKRS VBRK~FKART T001~BUTXT INTO (BUKRS, FKART, P_COMPANY)
    FROM VBRK
    JOIN T001 ON VBRK~BUKRS = T001~BUKRS
    WHERE VBRK~VBELN = VBELN.

  IF FKART EQ 'ZDIN' OR FKART EQ 'ZDSF' OR FKART EQ 'ZDSN' OR FKART EQ 'ZDSV' OR FKART EQ 'ZDSI'.
    TRANSLATE P_COMPANY TO UPPER CASE.
    IF BUKRS = '9999'.
*      HBKID = 'BCA06'.

      "Diganti dengan mapping <Dila 05.08.2026>
      CLEAR: LV_PERNR, LV_PERNR_C.

      SELECT SINGLE PERNR INTO LV_PERNR
        FROM KNVP
        WHERE KUNNR = KUNAG
          AND VKORG = WA_VBRK-VKORG
*          AND VTWEG = WA_VBRK-VTWEG
*          AND SPART = WA_VBRK-SPART
          AND PARVW = 'VE'.
      " LV_PERNR sudah didapat sebelumnya dari KNVP (PARVW = 'VE')
      LV_PERNR_C = LV_PERNR.
      SHIFT LV_PERNR_C LEFT DELETING LEADING '0'.   " buang leading zero, biar '00001774' jadi '1774'

      SELECT SINGLE TEXT1 INTO HBKID
        FROM ZMAP_TYPE
        WHERE TCODE = SY-TCODE
          AND TYPE  = 'SALES EMPLOYEE'
          AND OPT   = 'ACCOUNT BANK INVOICE'
          AND VALUE = LV_PERNR_C.

      IF HBKID IS INITIAL.
        HBKID = 'BCA06'.
      ENDIF.
      TEXT1 = 'PEPELEGI - SIDOARJO'.
    ELSEIF BUKRS = '9701'.
      HBKID = 'BCA01'.
      TEXT1 = 'PEPELEGI - SIDOARJO'.
    ELSEIF BUKRS = '9800'.
      HBKID = 'BCA01'.
      TEXT1 = 'PEPELEGI - SIDOARJO'.
    ELSEIF BUKRS = '6500'.
      HBKID = 'BCA01'.
      TEXT1 = 'PEPELEGI - SIDOARJO'.
    ENDIF.

    SELECT SINGLE T012K~BANKN T012T~TEXT1 INTO (P_BANKN, P_TEXT1)
      FROM T012K
      JOIN T012T ON T012K~BUKRS = T012T~BUKRS AND T012K~HBKID = T012T~HBKID AND T012K~HKTID = T012T~HKTID
      WHERE T012K~BUKRS = BUKRS
      AND T012K~HBKID = HBKID
      AND T012K~HKTID = V_WAERS2.

    IF SY-SUBRC NE 0.
      EXIT.
    ENDIF.

    CLEAR: IT_BANK.
    REFRESH: IT_BANK.

    SPLIT P_TEXT1 AT '-' INTO TABLE IT_BANK.
    READ TABLE IT_BANK INDEX 1.
    P_BANK = IT_BANK.
    P_TEXT1 = TEXT1.
    P_WAERS2 = V_WAERS2.

    P_BANKSTAMP = 'X'.
  ENDIF.
ENDFORM.                    "f_collect_data
*&---------------------------------------------------------------------*
*&      Form  protocol_update
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM PROTOCOL_UPDATE .
  CHECK XSCREEN = SPACE.
  CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
    EXPORTING
      MSG_ARBGB = SYST-MSGID
      MSG_NR    = SYST-MSGNO
      MSG_TY    = SYST-MSGTY
      MSG_V1    = SYST-MSGV1
      MSG_V2    = SYST-MSGV2
      MSG_V3    = SYST-MSGV3
      MSG_V4    = SYST-MSGV4
    EXCEPTIONS
      OTHERS    = 1.
ENDFORM.                    " protocol_update

*&---------------------------------------------------------------------*
*&      Form  set_print_param
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LS_ADDR_KEY  text
*      <--P_I_SSFCTRLOP  text
*      <--P_I_SSFCTRLOP  text
*      <--P_I_RECIPIENT  text
*      <--P_I_SENDER  text
*      <--P_ENDFORM  text
*----------------------------------------------------------------------*
FORM SET_PRINT_PARAM  USING    P_LS_ADDR_KEY
                      CHANGING P_I_SSFCTRLOP TYPE SSFCTRLOP
                               P_I_SSFCOMPOP TYPE SSFCOMPOP
                               P_I_RECIPIENT
                               P_I_SENDER.

  DATA: LS_ITCPO     TYPE ITCPO.
  DATA: LF_REPID     TYPE SY-REPID.
  DATA: LF_DEVICE    TYPE TDDEVICE.
  DATA: LS_RECIPIENT TYPE SWOTOBJID.
  DATA: LS_SENDER    TYPE SWOTOBJID.
  DATA : L_SUBRC LIKE SY-SUBRC VALUE 0.
  LF_REPID = SY-REPID.

  CALL FUNCTION 'WFMC_PREPARE_SMART_FORM'
    EXPORTING
      PI_NAST       = NAST
      PI_ADDR_KEY   = P_LS_ADDR_KEY
      PI_REPID      = LF_REPID
    IMPORTING
      PE_RETURNCODE = L_SUBRC
      PE_ITCPO      = LS_ITCPO
      PE_DEVICE     = LF_DEVICE
      PE_RECIPIENT  = P_I_RECIPIENT
      PE_SENDER     = P_I_SENDER.

  IF L_SUBRC  = 0.
    MOVE-CORRESPONDING LS_ITCPO TO  P_I_SSFCOMPOP.
*   CS_CONTROL_PARAM-NO_OPEN
*   CS_CONTROL_PARAM-NO_CLOSE
    P_I_SSFCTRLOP-DEVICE      = LF_DEVICE.
    P_I_SSFCTRLOP-NO_DIALOG   = 'X'.
    P_I_SSFCTRLOP-PREVIEW     = XSCREEN.
    P_I_SSFCTRLOP-GETOTF      = LS_ITCPO-TDGETOTF.
    P_I_SSFCTRLOP-LANGU       = NAST-SPRAS.
*   CS_CONTROL_PARAM-REPLANGU1
*   CS_CONTROL_PARAM-REPLANGU2
*   CS_CONTROL_PARAM-REPLANGU3
*   CS_CONTROL_PARAM-STARTPAGE
  ENDIF.

ENDFORM.                    " set_print_param





*&---------------------------------------------------------------------*
*&      Form  f_display_form
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_DISPLAY_FORM .
  DATA : COUNTER TYPE ZNAST-COUNTER.
  CLEAR COUNTER.

  PERFORM F_SMARTFORMS_CONFIGURE.
*-- Begin of MD01
  DATA: LD_INFO  TYPE SSFCRESCL.
*-- End of MD01

* Get Function Module name of SmartForms
* --------------------------------------
  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
    EXPORTING
      FORMNAME           = TNAPR-SFORM    "v_formname
    IMPORTING
      FM_NAME            = V_FUNCNAME
    EXCEPTIONS
      NO_FORM            = 1
      NO_FUNCTION_MODULE = 2
      OTHERS             = 3.

*add by Irma on 22-11-2012
  IF I_SSFCTRLOP-PREVIEW = 'X'.
    I_SSFCOMPOP-TDNOPRINT = 'X'.
    COUNTER = COUNTER + 1.
    SIGN = ''.
  ELSE.
    IF SIGN NE ''.
      I_SSFCOMPOP-TDDEST = 'ZLDR'.
      V_USERSET = ''.
    ENDIF.
  ENDIF.

  IF SY-SUBRC = 0.
    PERFORM IS_SHIP.

    V_ADDRESS_KIRIM = WA_LB_T_BIL_HD_ADR-ADDR_NO.
    V_SYARAT        = IS_BIL_INVOICE-HD_GEN-TERMS_PAYM.
    CONDENSE V_CITY. "IRM 23-11-2012
    CALL FUNCTION V_FUNCNAME
      EXPORTING
        USER_SETTINGS      = V_USERSET
        CONTROL_PARAMETERS = I_SSFCTRLOP
        OUTPUT_OPTIONS     = I_SSFCOMPOP
        MAIL_RECIPIENT     = I_RECIPIENT
        MAIL_SENDER        = I_SENDER
        P_VBELN            = V_VBELN
        P_ADDRESS_KIRIM    = V_ADDRESS_KIRIM
        P_PONO             = V_PONOHI "V_PONO
        P_KEPADA           = V_KEPADA
        P_SURATJ           = V_SURATJ
        P_SYARAT           = V_SYARAT
        P_DUE_DATE         = V_DUE_DATE
        P_FAK_DATE         = V_FAK_DATE
        P_PPN              = V_PPN
        P_TOTAL            = V_TOTAL
        P_JUMLAH           = V_JUMLAH
        P_TERBILANG        = V_TERBILANG
        ADRNR              = KNA1-ADRNR
        TT                 = TT
        SIGN               = SIGN
        P_PTYPE            = V_PTYPE "add by Irma on 27-09-2012 01(domestics), 02(export)
        P_DISCOUNT         = V_DISCOUNT
        P_INSURANCE        = V_INSURANCE
        P_FREIGHT          = V_FREIGHT
        P_DPP              = V_DPP
        P_STREET           = V_STREET
        P_CITY             = V_CITY
        P_COUNTRY          = V_COUNTRY
        P_WAERS            = V_WAERS
        P_PRINT            = V_PRINTF "V_PRINT
        P_DONOC	           = V_DONOC
        P_COM	             = V_COM
        P_CANCEL           = V_CANCEL
        P_FLAGDISCOUNT     = V_FLAGDISCOUNT
        P_TOTFD            = V_TOTFDISCOUNT
        P_PONOII           = V_PONOHII
        P_PPN_TXT          = V_PPN_TXT
        P_REMARKS          = P_REMARKS
        P_BANKSTAMP        = P_BANKSTAMP
        P_COMPANY          = P_COMPANY
        P_BANK             = P_BANK
        P_WAERS2           = P_WAERS2
        P_BANKN            = P_BANKN
        P_TEXT1            = P_TEXT1
        P_DPP_TXT          = V_DPP_TXT
      IMPORTING
        JOB_OUTPUT_INFO    = LD_INFO
      TABLES
        IT_ITEM            = I_ITEM
      EXCEPTIONS
        FORMATTING_ERROR   = 1
        INTERNAL_ERROR     = 2
        SEND_ERROR         = 3
        USER_CANCELED      = 4
        OTHERS             = 5.
** Begin of MD01
    IF SY-SUBRC EQ 0.
      IF LD_INFO-OUTPUTDONE EQ 'X'.
        DATA: LD_FLOW TYPE ZCONV_FLW.
        I_LB_T_BIL_IT_REF[] = IS_BIL_INVOICE-IT_REF[].
        LOOP AT I_LB_T_BIL_IT_REF INTO WA_LB_T_BIL_IT_REF.
          SELECT SINGLE * FROM ZCONV_FLW INTO LD_FLOW
          WHERE VBELNL EQ WA_LB_T_BIL_IT_REF-REF_DOC.
          IF SY-SUBRC NE 0.
            LD_FLOW-VBELNL = WA_LB_T_BIL_IT_REF-REF_DOC .
            READ TABLE I_LB_T_BIL_IT_REFORD
            WITH KEY BIL_NUMBER = WA_LB_T_BIL_IT_REF-BIL_NUMBER
                     ITM_NUMBER = WA_LB_T_BIL_IT_REF-ITM_NUMBER
            INTO WA_LB_T_BIL_IT_REFORD.
            LD_FLOW-VBELN = WA_LB_T_BIL_IT_REFORD-ORDER_NUMB.
          ENDIF.
          LD_FLOW-VBELNF = WA_LB_T_BIL_IT_REFORD-BIL_NUMBER.
          LD_FLOW-STINV = 'X'.
          LD_FLOW-CHGBY = SY-UNAME.
          LD_FLOW-CHGON = SY-DATUM.
          LD_FLOW-CHGAT = SY-UZEIT.
          MODIFY ZCONV_FLW FROM LD_FLOW.
        ENDLOOP.
        COMMIT WORK AND WAIT.

        IF V_PRINT = 1.
          CONDENSE : WA_ZNAST-OBJKY1, WA_ZNAST-OBJKY2.
          WA_ZNAST-COUNTER = V_PRINT.
          INSERT INTO ZNAST VALUES WA_ZNAST.
          COMMIT WORK AND WAIT.
        ELSEIF V_PRINT > 1.
          CONDENSE : WA_ZNAST-OBJKY1, WA_ZNAST-OBJKY2.
          WA_ZNAST-COUNTER = V_PRINT.
          MODIFY ZNAST FROM WA_ZNAST.
          COMMIT WORK AND WAIT.
        ENDIF.
      ENDIF.
    ENDIF.
*-- End of MD01
  ENDIF.
ENDFORM.                    " f_display_form
*&---------------------------------------------------------------------*
*&      Form  f_smartforms_configure
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM F_SMARTFORMS_CONFIGURE .
* Smartforms control device

  DATA: LS_RECIPIENT          TYPE SWOTOBJID.
  DATA: LS_SENDER             TYPE SWOTOBJID.
  DATA: LS_ADDR_KEY           LIKE ADDR_KEY.

  PERFORM SET_PRINT_PARAM USING    LS_ADDR_KEY
                          CHANGING I_SSFCTRLOP
                                   I_SSFCOMPOP
                                   I_RECIPIENT
                                   I_SENDER.

ENDFORM.                    " f_smartforms_configu


*&---------------------------------------------------------------------*
*&      Form  right_justified
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_V_TY_LEN_LOTN  text
*      -->P_V_TAB_ATWRT  text
*----------------------------------------------------------------------*
FORM RIGHT_JUSTIFIED  USING V_LENGTH
                            V_VALUE.
  CLEAR V_STRLEN.
  CONDENSE V_VALUE. "NO-GAPS.
  REPLACE ALL OCCURRENCES OF '00' IN V_VALUE WITH ' '.
  V_STRLEN = V_LENGTH - STRLEN( V_VALUE ).
  SHIFT V_VALUE BY V_STRLEN PLACES RIGHT.

ENDFORM.                    "right_justified


*&--------------------------------------------------------------------*
*&      Form  conv_to_char
*&--------------------------------------------------------------------*
*       text
*---------------------------------------------------------------------*
*      -->V_TAB_ATWRTtext
*---------------------------------------------------------------------*
FORM CONV_TO_CHAR  USING    V_TAB_ATWRT.
  V_TEST = V_TAB_ATWRT.
  REPLACE ALL OCCURRENCES OF '00' IN V_TEST WITH ' '.
*  REPLACE ALL OCCURRENCES OF '.' IN v_test WITH ' '.
  REPLACE ALL OCCURRENCES OF ',' IN V_TEST WITH ' '.

*  REPLACE ALL OCCURRENCES OF ',' IN v_test WITH '.'.
*    REPLACE '.' IN v_test WITH ' '.
*    REPLACE ',' IN v_test WITH '.'.
*  v_atwrt_length = v_test.
  V_TAB-ATWRT = V_TEST.
ENDFORM.                    "conv_to_char

*&---------------------------------------------------------------------*
*&      Form  get_batch_values
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->CUOBJ      text
*      -->TIPE       text
*      -->THICK      text
*      -->WIDTH      text
*      -->LENGTH     text
*      -->PRICE      text
*      -->ROLL       text
*      -->PACK       text
*      -->M2         text
*----------------------------------------------------------------------*
FORM GET_BATCH_VALUES USING CUOBJ
                      CHANGING TIPE
                               THICK
                               WIDTH
                               LENGTH
                               PRICE
                               ROLL
                               PACK
                               M2
                               TYPES
                               P_ALIAS
                               MT
                               ZCONV
                               ZCODE
                               ZCONV2
                               ZCONVOR
                               SHT
                               ZSHEET.

  TABLES : IBIN, IBINVALUES.
  DATA   : BEGIN OF I_IBINVALUES OCCURS 10,
            SYMBOL_ID TYPE IBINVALUES-SYMBOL_ID,
           END OF I_IBINVALUES.

  CLEAR: TIPE, THICK, WIDTH, LENGTH, PRICE, ROLL, PACK, M2, TYPES, P_ALIAS, MT, ZCONV, ZCODE, SHT, ZSHEET.
* Get characteristic value
  CLEAR IBIN-IN_RECNO.
  SELECT SINGLE IN_RECNO
        INTO IBIN-IN_RECNO
        FROM IBIN
        WHERE INSTANCE = CUOBJ.

  CLEAR   I_IBINVALUES.
  REFRESH I_IBINVALUES.
*    clear ibinvalues-symbol_id.
  SELECT SYMBOL_ID
        INTO CORRESPONDING FIELDS OF TABLE I_IBINVALUES
        FROM IBINVALUES
        WHERE IN_RECNO = IBIN-IN_RECNO.

  DATA : V_ZZTYPE   LIKE IBSYMBOL-ATWRT,
         V_ZZTHICK TYPE P,
         V_ZZTHICK_C(10),
         V_ZZWIDTH TYPE P,
         V_ZZWIDTH_C(10),
         V_ZZLENGTH TYPE P,
         V_ZZLENGTH_C(10),
         V_ATWRT LIKE IBSYMBOL-ATWRT,
         V_ATFLV LIKE IBSYMBOL-ATFLV, "type p,
         P_ATFLV LIKE IBSYMBOL-ATFLV, "type  p decimals 3,
         V_ATINN LIKE IBSYMBOL-ATINN,
         V_ATNAM LIKE CABN-ATNAM,
         V_ATWTB LIKE CAWNT-ATWTB,
         V_ATZHL LIKE CAWN-ATZHL,
         V_ZZORDERQTY LIKE IBSYMBOL-ATFLV.

  CLEAR: V_ZZORDERQTY.

  LOOP AT I_IBINVALUES.
* Get value : atwrt = char, atflv = num
    CLEAR : V_ATWRT, V_ATFLV, V_ATINN.
    SELECT SINGLE ATWRT ATFLV ATINN
          INTO (V_ATWRT, P_ATFLV, V_ATINN )
          FROM IBSYMBOL
          WHERE SYMBOL_ID = I_IBINVALUES.
    V_ATFLV  =  P_ATFLV.
* Get charac code like ZZTYPE
    CLEAR V_ATNAM.
    SELECT SINGLE ATNAM
          INTO V_ATNAM
          FROM CABN
          WHERE ATINN = V_ATINN.
* Get int.count
    CLEAR V_ATZHL.
    SELECT SINGLE ATZHL
          INTO V_ATZHL
          FROM CAWN
          WHERE ATINN = V_ATINN AND
                ATWRT = V_ATWRT.
* Get charac. description
    CLEAR V_ATWTB.
    SELECT SINGLE ATWTB
          INTO V_ATWTB
          FROM CAWNT
          WHERE ATINN = V_ATINN AND
                ATZHL = V_ATZHL AND
                SPRAS = SY-LANGU.
    CASE V_ATNAM.
***Get Code
      WHEN 'ZZCODE'.
        ZCODE = V_ATWRT.
        CONDENSE ZCODE NO-GAPS.
***Get Type
      WHEN 'ZZTYPE'.
        TIPE = V_ATWRT.
        CONDENSE TIPE NO-GAPS.
***Get Thick
      WHEN 'ZZTHICKNESS'.
        THICK = V_ATFLV.
*          condense thick no-gaps.
***Get Width
      WHEN 'ZZWIDTH'.
        WIDTH = V_ATFLV.
*          condense width no-gaps.
***Get Length
      WHEN 'ZZLENGTH'.
        LENGTH = V_ATFLV.
*          condense length no-gaps.
*Add By PST 07 February 2013
***Get Length sheet
      WHEN 'ZZLENGTHSHT'.
        SHT = 'X'.
        LENGTH = V_ATFLV.
***Get PriceIn
      WHEN 'ZZORDERUOM'."'ZZPRICEIN'.
        PRICE = V_ATWRT.
        CONDENSE PRICE NO-GAPS.
***Get Roll
      WHEN 'ZZNUMBEROFROLL'.
        ROLL = V_ATFLV.
***Get ZZCONVERSION2 "add 0n 9-11-2102
      WHEN 'ZZTOTALM2'.
        ZCONV2 = V_ATFLV.
***GET ZZORDERQTYWRITE
      WHEN 'ZZORDERQTYWRITE'.
        ZCONVOR = V_ATFLV.
***GET ZZORDERQTY ADD BY WHIKA "07-11-2016
      WHEN 'ZZORDERQTY'.
        V_ZZORDERQTY = V_ATFLV.
        ZCONVOR = V_ATFLV * ROLL.
***Get Pack
      WHEN 'ZZNUMOFPACK'.
        PACK = V_ATFLV.
***Get M2
      WHEN 'ZZTOTALM2'.
        M2 = V_ATFLV.
***Get MT
      WHEN 'ZZTOTALM23'.
        MT = V_ATFLV.
***Get ZCONVERSIONROLLKG
      WHEN 'ZZCONVERSIONROLLKG'.
        ZCONV = P_ATFLV.

*add by ALV for conversion pack to Kg
***Get ZZCONVERSIONPACKG
      WHEN 'ZZCONVERSIONPACKG'.
        ZCONV = P_ATFLV.
*******************************
***Get TypeIn
      WHEN 'ZZTYPEIN'.
        M2 = V_ATWRT.
***Get Alias
      WHEN 'ZZALIAS'.
        P_ALIAS = V_ATWRT.
*Add By PST 07 February 2013
***Get Number Of Sheet
      WHEN 'ZZNUMBEROFSHEET'.
        ZSHEET = V_ATFLV.
    ENDCASE.
  ENDLOOP.

  IF PRICE EQ 'LB' AND ZCONVOR = 0. "cek qty LB yg 0
    ZCONVOR = V_ZZORDERQTY * ROLL.
  ENDIF.
ENDFORM.                    "get_batch_values

*Add by Irma
*&---------------------------------------------------------------------*
*&      Form  TERBILANG
*&---------------------------------------------------------------------*
FORM TERBILANG USING V_TERB AMOUNT.
  DATA : ANGKA2(15),
         ANGKA(20).
  CLEAR : ANGKA2, HASIL, NUMERIK.

  ANGKA = AMOUNT.
  SHIFT ANGKA LEFT DELETING LEADING '0'.
  CONDENSE ANGKA.
  IF ANGKA < 0.
    ANGKA = ANGKA * -1.
  ENDIF.

  MOVE ANGKA TO ANGKA2.
  BUFFER   = ANGKA2.

  LEN = LEN = STRLEN( BUFFER ).
  M = 0.

  DO LEN TIMES.
    C = BUFFER+M(1).
    IF C = '.'.
      EXIT.
    ELSE.
      CONCATENATE NUMERIK C INTO NUMERIK.
    ENDIF.
    M = M + 1.
  ENDDO.

  WRITE NUMERIK TO NUMERIK RIGHT-JUSTIFIED.
  SHIFT NUMERIK LEFT CIRCULAR BY 1 PLACES.

  DO 14 TIMES.
    SHIFT NUMERIK RIGHT CIRCULAR.
    T = NUMERIK+13(1).
    CHECK T NE SPACE.
    PERFORM TEKS.

    CASE SY-INDEX.
      WHEN 1.
        CHECK T NE 0.
        IF NUMERIK+12(1) NE 1.
          CONCATENATE H HASIL INTO HASIL SEPARATED BY SPACE.
        ELSE.
          IF T EQ 1.
            CONCATENATE 'sebelas' HASIL INTO HASIL SEPARATED BY SPACE.
          ELSEIF T NE 0.
            CONCATENATE H 'belas' HASIL INTO HASIL SEPARATED BY SPACE.
          ENDIF.
        ENDIF.
      WHEN 2.
        CHECK T NE 0.
        PERFORM PULUH.
      WHEN 3.
        CHECK T NE 0.
        PERFORM RATUS.
      WHEN 4.
        IF NUMERIK+11(2) EQ 00.
          CHECK T NE 0.
        ELSEIF T EQ 0.
          CLEAR H.
        ENDIF.
        IF T EQ 1.
          PERFORM TEKS.
          IF NUMERIK+12(1) NE 1.
            IF NUMERIK+11(2) EQ 00.
              CONCATENATE 'seribu' HASIL INTO HASIL SEPARATED BY SPACE.
            ELSE.
              CONCATENATE H 'ribu' HASIL INTO HASIL SEPARATED BY SPACE.
            ENDIF.
          ELSEIF T NE 0.
            CONCATENATE 'sebelas ribu' HASIL INTO HASIL SEPARATED BY SPACE.
          ENDIF.
        ELSE.
          IF NUMERIK+12(1) NE 1.
            CONCATENATE H 'ribu' HASIL INTO HASIL SEPARATED BY SPACE.
          ELSEIF T NE 0.
            CONCATENATE H 'belas ribu' HASIL INTO HASIL SEPARATED BY SPACE.
          ELSEIF NUMERIK+12(1) NE 0.
            CONCATENATE H 'ribu' HASIL INTO HASIL SEPARATED BY SPACE.
          ENDIF.
        ENDIF.
      WHEN 5.
        CHECK T NE 0.
        PERFORM PULUH.
      WHEN 6.
        CHECK T NE 0.
        PERFORM RATUS.
      WHEN 7.
        IF NUMERIK+11(2) EQ 00.
          CHECK T NE 0.
        ELSEIF T EQ 0.
          CLEAR H.
        ENDIF.
        IF NUMERIK+12(1) NE 1.
          CONCATENATE H 'juta' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF T NE 1 AND T NE 0.
          CONCATENATE H 'belas juta' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF T NE 0.
          CONCATENATE 'sebelas juta' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF NUMERIK+12(1) NE 0.
          CONCATENATE H 'juta' HASIL INTO HASIL SEPARATED BY SPACE.
        ENDIF.
      WHEN 8.
        CHECK T NE 0.
        PERFORM PULUH.
      WHEN 9.
        CHECK T NE 0.
        PERFORM RATUS.
      WHEN 10.
        IF NUMERIK+11(2) EQ 00.
          CHECK T NE 0.
        ELSEIF T EQ 0.
          CLEAR H.
        ENDIF.
        IF NUMERIK+12(1) NE 1.
          CONCATENATE H 'miliar' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF T NE 1 AND T NE 0.
          CONCATENATE H 'belas miliar' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF T NE 0.
          CONCATENATE 'sebelas miliar' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF NUMERIK+12(1) NE 0.
          CONCATENATE H 'miliar' HASIL INTO HASIL SEPARATED BY SPACE.
        ENDIF.
      WHEN 11.
        CHECK T NE 0.
        PERFORM PULUH.
      WHEN 12.
        CHECK T NE 0.
        PERFORM RATUS.
      WHEN 13.
        IF NUMERIK+11(2) EQ 00.
          CHECK T NE 0.
        ELSEIF T EQ 0.
          CLEAR H.
        ENDIF.
        IF NUMERIK+12(1) NE 1.
          CONCATENATE H 'triliun' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF T NE 1 AND T NE 0.
          CONCATENATE H 'belas triliun' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF T NE 0.
          CONCATENATE 'sebelas triliun' HASIL INTO HASIL SEPARATED BY SPACE.
        ELSEIF NUMERIK+12(1) NE 0.
          CONCATENATE H 'triliun' HASIL INTO HASIL SEPARATED BY SPACE.
        ENDIF.
      WHEN 14.
        CHECK T NE 0.
        PERFORM PULUH.
    ENDCASE.
  ENDDO.
  CONDENSE HASIL.
  IF ANGKA EQ 0.
    HASIL = 'nol'.
  ENDIF.
  MOVE HASIL TO V_TERB.
ENDFORM.                    " TERBILANG


*&---------------------------------------------------------------------*
*&      Form  PULUH
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM PULUH.
  IF T NE 1.
    CONCATENATE H 'puluh' HASIL INTO HASIL SEPARATED BY SPACE.
  ELSEIF NUMERIK(1) EQ 0.
    CONCATENATE 'sepuluh' HASIL INTO HASIL SEPARATED BY SPACE.
  ENDIF.
ENDFORM.                    " PULUH

*&---------------------------------------------------------------------*
*&      Form  RATUS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM RATUS.
  IF T EQ 1.
    CONCATENATE 'seratus' HASIL INTO HASIL SEPARATED BY SPACE.
  ELSE.
    CONCATENATE H 'ratus' HASIL INTO HASIL SEPARATED BY SPACE.
  ENDIF.
ENDFORM.                    " RATUS

*&---------------------------------------------------------------------*
*&      Form  SPLIT
*&---------------------------------------------------------------------*
FORM SPLIT.
  CONCATENATE HASIL 'RUPIAH' INTO HASIL SEPARATED BY SPACE.
  ASAL = HASIL.
  CONCATENATE ASAL  '.' INTO ASAL SEPARATED BY SPACE.

  LEN = STRLEN( ASAL ).
  M   = 0.
  DO LEN TIMES.
    N = SY-INDEX.
    C = ASAL+M(1).
    CONCATENATE BUFF C INTO BUFF.
    IF C IS INITIAL.
      KATA = BUFF.
      LEN2 = STRLEN( DESCR1 ).
      LEN4 = STRLEN( DESCR2 ).
      LEN5 = STRLEN( DESCR3 ).
      LEN6 = STRLEN( DESCR4 ).
      LEN7 = STRLEN( DESCR5 ).
      LEN3 = STRLEN( BUFF ).
      LEN2 = LEN2 + 1 + LEN3 + LEN4 + LEN5 + LEN6 + LEN7.
      IF LEN2 < 51.
        CONCATENATE DESCR1 BUFF INTO DESCR1 SEPARATED BY SPACE.
      ELSEIF LEN4 < 51.
        CONCATENATE DESCR2 BUFF INTO DESCR2 SEPARATED BY SPACE.
      ELSEIF LEN5 < 51.
        CONCATENATE DESCR3 BUFF INTO DESCR3 SEPARATED BY SPACE.
      ELSEIF LEN6 < 51.
        CONCATENATE DESCR4 BUFF INTO DESCR4 SEPARATED BY SPACE.
      ELSE.
        CONCATENATE DESCR5 BUFF INTO DESCR5 SEPARATED BY SPACE.
      ENDIF .
      CLEAR BUFF.
    ENDIF.
    M = M + 1.
  ENDDO.

ENDFORM.                    " SPLIT


*&---------------------------------------------------------------------*
*&      Form  TEKS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM TEKS.
  CASE T.
    WHEN 1.
      H = T1.
    WHEN 2.
      H = T2.
    WHEN 3.
      H = T3.
    WHEN 4.
      H = T4.
    WHEN 5.
      H = T5.
    WHEN 6.
      H = T6.
    WHEN 7.
      H = T7.
    WHEN 8.
      H = T8.
    WHEN 9.
      H = T9.
  ENDCASE.
ENDFORM.                    " TEKS

*&---------------------------------------------------------------------*
*&      Form  GETOUTMEIN
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM GETOUTMEIN USING LC_MEIN CHANGING LC_MEIN2.
  CALL FUNCTION 'CONVERSION_EXIT_CUNIT_OUTPUT'
    EXPORTING
      INPUT          = LC_MEIN
      LANGUAGE       = SY-LANGU
    IMPORTING
*     LONG_TEXT      =
      OUTPUT         = LC_MEIN2
*     SHORT_TEXT     =
    EXCEPTIONS
      UNIT_NOT_FOUND = 1
      OTHERS         = 2.
  IF SY-SUBRC <> 0.
* Implement suitable error handling here
  ENDIF.

ENDFORM.                    " GETOUTMEIN

*&---------------------------------------------------------------------*
*&      Form  READ_TEXT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->VALUE      text
*      -->(P_ID)     text
*      -->VALUE      text
*      -->(P_OBJECT) text
*      -->P_VBELN    text
*----------------------------------------------------------------------*
FORM F_READ_TEXT  USING    VALUE(P_ID)
                           VALUE(P_OBJECT)
                           P_VBELN
                  CHANGING V_STRING TYPE STRING.

  DATA : IT_LINE TYPE TLINE OCCURS 0 WITH HEADER LINE,
         WA_LINE LIKE LINE OF IT_LINE.

  REFRESH : IT_LINE.
  CLEAR : WA_LINE.

  CALL FUNCTION 'READ_TEXT'
    EXPORTING
      CLIENT                  = SY-MANDT
      ID                      = P_ID
      LANGUAGE                = SY-LANGU
      NAME                    = P_VBELN
      OBJECT                  = P_OBJECT
    TABLES
      LINES                   = IT_LINE
    EXCEPTIONS
      ID                      = 1
      LANGUAGE                = 2
      NAME                    = 3
      NOT_FOUND               = 4
      OBJECT                  = 5
      REFERENCE_CHECK         = 6
      WRONG_ACCESS_TO_ARCHIVE = 7
      OTHERS                  = 8.

  IF SY-SUBRC EQ 0.
    LOOP AT IT_LINE INTO WA_LINE.
      IF WA_LINE-TDLINE+0(4) EQ 'ZPRC'.
        IF V_STRING IS INITIAL.
          V_STRING = WA_LINE-TDLINE+5. CONDENSE V_STRING.
        ELSE.
          CONCATENATE V_STRING WA_LINE-TDLINE+5 INTO V_STRING SEPARATED BY SPACE.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.

ENDFORM.                    "READ_TEXT


*&---------------------------------------------------------------------*
*&      Form  get_ppn
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_PPN.
  SELECT SINGLE KBETR FROM V_KONV_CDS INTO V_PPN_PRC
    WHERE KNUMV = IS_BIL_INVOICE-HD_GEN-KOND_NUMB AND KSCHL = 'ZPPN'.
  V_PPN_PRC = V_PPN_PRC / 10.
*  V_PPN_TXT = V_PPN_PRC.
  WRITE V_PPN_PRC TO V_PPN_TXT DECIMALS 0.
  CONDENSE V_PPN_TXT.
  IF V_PPN_PRC NE V_PPN_TXT.
    V_PPN_TXT = V_PPN_PRC.
    CONDENSE V_PPN_TXT.
    CONCATENATE 'PPN (' V_PPN_TXT '%)' INTO V_PPN_TXT.
  ELSE.
    CONCATENATE 'PPN     (' V_PPN_TXT '%)' INTO V_PPN_TXT.
  ENDIF.
ENDFORM.                    "get_ppn

*&---------------------------------------------------------------------*
*&      Form  is_ship
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM IS_SHIP.
  IF WA_LB_T_BIL_HD_ADR-PARTN_NUMB EQ '1700000000' OR WA_LB_T_BIL_HD_ADR-PARTN_NUMB EQ '1700000001'. "One time customer
    EXIT.
  ENDIF.

  DATA: V_DATLT LIKE KNA1-DATLT.
  CLEAR: V_DATLT.

  SELECT SINGLE DATLT INTO V_DATLT FROM VBRK JOIN KNA1 ON VBRK~KUNRG = KNA1~KUNNR
    WHERE VBRK~VBELN = NAST-OBJKY AND KNA1~DATLT NE ''.

  TRANSLATE V_DATLT TO UPPER CASE.
  IF V_DATLT CA 'D'.
    LOOP AT I_LB_T_BIL_HD_ADR INTO WA_LB_T_BIL_HD_ADR
                               WHERE PARTN_ROLE = 'WE'. "BILL to party
      CLEAR: ADRC, V_STREET.
      SELECT SINGLE ADRC~STREET ADRC~STR_SUPPL1 ADRC~STR_SUPPL2 ADRC~STR_SUPPL3 ADRC~POST_CODE1
                    ADRC~NAME1 ADRC~NAME2 ADRC~NAME3 ADRC~NAME4 "Add By PST 22 February 2013
        INTO (ADRC-STREET, ADRC-STR_SUPPL1, ADRC-STR_SUPPL2, ADRC-STR_SUPPL3, ADRC-POST_CODE1,
              ADRC-NAME1, ADRC-NAME2, ADRC-NAME3, ADRC-NAME4) "Add By PST 22 February 2013
        FROM ADRC JOIN KNA1 ON ADRC~ADDRNUMBER = KNA1~ADRNR
        WHERE ADRC~ADDRNUMBER = WA_LB_T_BIL_HD_ADR-ADDR_NO.  "KNA1-ADRNR.
      CONCATENATE ADRC-STREET ADRC-STR_SUPPL1 ADRC-STR_SUPPL2 ADRC-STR_SUPPL3
      INTO V_STREET SEPARATED BY SPACE.

*    CONCATENATE ADRC-NAME1 ADRC-NAME2 ADRC-NAME3 ADRC-NAME4 INTO V_KEPADA SEPARATED BY SPACE . "Add By PST 22 February 2013

*        baca kota
      SELECT SINGLE KNA1~PSTLZ KNA1~ORT01 KNA1~LAND1
        INTO (KNA1-PSTLZ, KNA1-ORT01, KNA1-LAND1)
        FROM KNA1
        WHERE KUNNR = WA_LB_T_BIL_HD_ADR-PARTN_NUMB. "KUNNR.

      V_CITY = KNA1-ORT01.
      CONCATENATE KNA1-PSTLZ V_CITY INTO V_CITY SEPARATED BY SPACE.
      SHIFT V_CITY LEFT DELETING LEADING '0'.
*        baca negara
      SELECT SINGLE T005T~LANDX
        INTO COUNTRY
        FROM T005T JOIN KNA1 ON T005T~LAND1 = KNA1~LAND1
        WHERE T005T~LAND1 = KNA1-LAND1 AND
              T005T~SPRAS = 'EN'.
      V_COUNTRY = COUNTRY.
      TRANSLATE V_COUNTRY TO UPPER CASE.

    ENDLOOP.
  ENDIF.
ENDFORM.                    "is_ship



*&---------------------------------------------------------------------*
*&      Form  get_remark
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_REMARK.
  REFRESH : LINES.
  CLEAR: V_NAME, WA_VBFA.

  SELECT VBELV POSNV VBELN POSNN VBTYP_N
    INTO CORRESPONDING FIELDS OF WA_VBFA
    FROM VBFA WHERE VBTYP_V = 'J' AND VBELN = WA_LB_T_BIL_HD_ADR-BIL_NUMBER ORDER BY VBELV POSNV.
    IF SY-SUBRC = 0.
*      CONCATENATE WA_VBFA-VBELV WA_VBFA-POSNV INTO V_NAME.
      V_NAME = WA_VBFA-VBELV.
      EXIT.
    ENDIF.
  ENDSELECT.

  CLEAR : LINES. REFRESH : LINES.
  CALL FUNCTION 'READ_TEXT'
    EXPORTING
      ID                      = 'Z010'
      LANGUAGE                = SY-LANGU
      NAME                    = V_NAME
      OBJECT                  = 'VBBK'
    TABLES
      LINES                   = LINES
    EXCEPTIONS
      ID                      = 1
      LANGUAGE                = 2
      NAME                    = 3
      NOT_FOUND               = 4
      OBJECT                  = 5
      REFERENCE_CHECK         = 6
      WRONG_ACCESS_TO_ARCHIVE = 7
      OTHERS                  = 8.
  IF SY-SUBRC = 0.
    CLEAR P_REMARKS.
    LOOP AT LINES WHERE TDLINE NE ''.
      CONCATENATE P_REMARKS LINES-TDLINE INTO P_REMARKS SEPARATED BY SPACE.
    ENDLOOP.
  ENDIF.

ENDFORM.                    "get_remark

*&---------------------------------------------------------------------*
*&      Form  add_nama_barang
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM ADD_NAMA_BARANG USING WA_ITEM-ZNAMA_BARANG.
  DATA: ICHARAC TYPE CUXE1CUVAL OCCURS 0 WITH HEADER LINE.
  DATA: VSPLIT1(100), VSPLIT2(100), VSPLIT3(100), VSPLIT4(100).

  CLEAR VBRP.
  SELECT SINGLE * INTO VBRP FROM VBRP WHERE VBELN = WA_LB_T_BIL_IT_GEN-BIL_NUMBER AND POSNR = WA_LB_T_BIL_IT_GEN-ITM_NUMBER.

  IF VBRP-AUBEL EQ ''.  "get PO from DO
    WA_ITEM-ZNAMA_BARANG = LIPS-KDMAT.
  ENDIF.

  SPLIT I_ITEM-ZNAMA_BARANG AT SPACE INTO VSPLIT1 VSPLIT2.
  "Add by J. Budi at 16 May 2025 for Subcontracting Laminate
  IF IT_VBRPI-FKART EQ 'ZDSI'.
    IF I_ITEM-ZNAMA_BARANG CS 'SUBCONT'.
      SPLIT I_ITEM-ZNAMA_BARANG AT SPACE INTO VSPLIT1 VSPLIT2 VSPLIT3 VSPLIT4.
      CONCATENATE VSPLIT1 VSPLIT2 VSPLIT3 INTO I_ITEM-ZNAMA_BARANG SEPARATED BY SPACE.
      VSPLIT2 = VSPLIT4.
    ELSEIF I_ITEM-ZNAMA_BARANG+0(4) EQ 'SBC '.
      SPLIT I_ITEM-ZNAMA_BARANG AT SPACE INTO VSPLIT1 VSPLIT2 VSPLIT3.
      CONCATENATE VSPLIT1 VSPLIT2 INTO I_ITEM-ZNAMA_BARANG SEPARATED BY SPACE.
      VSPLIT2 = VSPLIT3.
    ELSE.
      SPLIT I_ITEM-ZNAMA_BARANG AT SPACE INTO VSPLIT1 VSPLIT2.
      I_ITEM-ZNAMA_BARANG = VSPLIT1.
    ENDIF.
    "End by J. Budi at 16 May 2025 for Subcontracting Laminate
  ELSEIF WA_ITEM-ZNAMA_BARANG NE ''.
    CONCATENATE VSPLIT1 '( Cust mat:' WA_ITEM-ZNAMA_BARANG ')' INTO I_ITEM-ZNAMA_BARANG SEPARATED BY SPACE.
  ELSE.
    I_ITEM-ZNAMA_BARANG = VSPLIT1.
  ENDIF.
  WA_ITEM-ZNAMA_BARANG = VSPLIT2.
  SPLIT I_ITEM-ZNAMA_BARANG AT SPACE INTO VSPLIT1 VSPLIT2.

  CALL FUNCTION 'MILL_SE_GET_CHAR_AND_VALUE'
    EXPORTING
      INSTANCE                = LIPS-CUOBJ
    TABLES
      ET_VALUE                = ICHARAC
    EXCEPTIONS
      MATERIAL_HAS_NO_PROFIL  = 1
      NO_CONFIGURATION_PARAMS = 2
      FATAL_ERROR             = 3
      OTHERS                  = 4.

  LOOP AT ICHARAC.
    CONDENSE ICHARAC-VALUE_TXT.

    CASE ICHARAC-CHARC.
      WHEN 'ZZCORE'.
        CONCATENATE WA_ITEM-ZNAMA_BARANG ',' INTO WA_ITEM-ZNAMA_BARANG.
        CONCATENATE WA_ITEM-ZNAMA_BARANG 'Core:' ICHARAC-VALUE INTO WA_ITEM-ZNAMA_BARANG SEPARATED BY SPACE.
      WHEN 'ZZINSIDE'.
        CONCATENATE WA_ITEM-ZNAMA_BARANG ',' INTO WA_ITEM-ZNAMA_BARANG.
        CONCATENATE WA_ITEM-ZNAMA_BARANG 'Inside:' ICHARAC-VALUE_TXT INTO WA_ITEM-ZNAMA_BARANG SEPARATED BY SPACE.
      WHEN 'ZZOUTSIDE'.
        CONCATENATE WA_ITEM-ZNAMA_BARANG ',' INTO WA_ITEM-ZNAMA_BARANG.
        CONCATENATE WA_ITEM-ZNAMA_BARANG 'Outside:' ICHARAC-VALUE_TXT INTO WA_ITEM-ZNAMA_BARANG SEPARATED BY SPACE.
    ENDCASE.
  ENDLOOP.
  CONDENSE WA_ITEM-ZNAMA_BARANG.
  CONDENSE I_ITEM-ZNAMA_BARANG.
ENDFORM.                    "add_nama_barang

*&---------------------------------------------------------------------*
*&      Form  get_ppn_knumv
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM GET_PPN_KNUMV USING V_KNUMV LIKE VBRK-KNUMV V_WAERK LIKE VBRK-WAERK CHANGING V_PPN.
  DATA: V_KWERT LIKE KONV-KWERT,
        V_TOT_KAWRT LIKE KONV-KAWRT.
  CLEAR: V_TOT_KAWRT.
  SELECT KWERT INTO V_KWERT FROM V_KONV_CDS WHERE KNUMV = V_KNUMV AND KSCHL = 'ZPPN'.
    V_TOT_KAWRT = V_TOT_KAWRT + V_KWERT.
  ENDSELECT.
  WRITE V_TOT_KAWRT TO V_PPN CURRENCY V_WAERK NO-GROUPING.
ENDFORM.                    "GET_PPN_KNUMV
