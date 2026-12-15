REPORT ZSETUP_ZSDF_DDIC.

TYPE-POOLS: ABAP.

DATA: GV_TADIR_NAME TYPE TADIR-OBJ_NAME,
      GV_DEVCLASS   TYPE TADIR-DEVCLASS,
      GT_DD03P      TYPE STANDARD TABLE OF DD03P,
      GS_DD03P      TYPE DD03P,
      GS_DD02V      TYPE DD02V,
      GS_DD09V      TYPE DD09V.

START-OF-SELECTION.
  PERFORM F_INSTALL_DTEL USING 'ZINV_STREET' ''       ''  'CHAR' '000160' '000160' '00' '00' '00' '00' 'Invoice Street'.
  PERFORM F_INSTALL_DTEL USING 'ZZJABATAN'   'CHAR50' 'D' 'CHAR' '000050' '000050' '08' '10' '20' '40' 'Jabatan'.
  PERFORM F_INSTALL_DTEL USING 'ZZNAMA'      'CHAR50' 'D' 'CHAR' '000050' '000050' '08' '10' '20' '40' 'Nama'.

  PERFORM F_INSTALL_ZCONV_FLW.
  PERFORM F_INSTALL_ZNAST.
  PERFORM F_INSTALL_ZSIGN.
  PERFORM F_INSTALL_ZSF_INVOICE.

  COMMIT WORK AND WAIT.
  PERFORM F_SEED_ZSIGN.

*&---------------------------------------------------------------------*
*&      Form  F_SET_TADIR
*&---------------------------------------------------------------------*
FORM F_SET_TADIR USING PV_OBJ TYPE CSEQUENCE
                       PV_NAM TYPE CSEQUENCE.
  DATA: LV_RC  TYPE SY-SUBRC,
        LV_OBJ TYPE TADIR-OBJECT.
  LV_OBJ = PV_OBJ.
  GV_TADIR_NAME = PV_NAM.
  CALL FUNCTION 'TR_TADIR_INTERFACE'
    EXPORTING
      WI_TEST_MODUS       = ' '
      WI_TADIR_PGMID      = 'R3TR'
      WI_TADIR_OBJECT     = LV_OBJ
      WI_TADIR_OBJ_NAME   = GV_TADIR_NAME
      WI_TADIR_AUTHOR     = SY-UNAME
      WI_TADIR_DEVCLASS   = '$ZSDF_INV'
      WI_TADIR_MASTERLANG = 'E'
      WI_REMOVE_GENFLAG   = 'X'
      IV_NO_PAK_CHECK     = 'X'
    EXCEPTIONS
      OTHERS              = 1.
  LV_RC = SY-SUBRC.
  CLEAR GV_DEVCLASS.
  SELECT SINGLE DEVCLASS FROM TADIR INTO GV_DEVCLASS
    WHERE PGMID    = 'R3TR'
      AND OBJECT   = LV_OBJ
      AND OBJ_NAME = GV_TADIR_NAME.
  WRITE: / 'TADIR', LV_OBJ, GV_TADIR_NAME(20), 'RC=', LV_RC, 'PKG=', GV_DEVCLASS.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_INSTALL_DTEL
*&---------------------------------------------------------------------*
FORM F_INSTALL_DTEL USING PV_NAME   TYPE CSEQUENCE
                          PV_DOM    TYPE CSEQUENCE
                          PV_REF    TYPE CSEQUENCE
                          PV_DTYPE  TYPE CSEQUENCE
                          PV_LEN    TYPE CSEQUENCE
                          PV_OLEN   TYPE CSEQUENCE
                          PV_HLEN   TYPE CSEQUENCE
                          PV_SL1    TYPE CSEQUENCE
                          PV_SL2    TYPE CSEQUENCE
                          PV_SL3    TYPE CSEQUENCE
                          PV_TEXT   TYPE CSEQUENCE.
  DATA: LV_NAME   TYPE DDOBJNAME,
        LS_DD04V  TYPE DD04V,
        LV_PUT_RC TYPE SY-SUBRC,
        LV_ACT_RC TYPE SY-SUBRC.

  LV_NAME = PV_NAME.
  PERFORM F_SET_TADIR USING 'DTEL' LV_NAME.

  CLEAR LS_DD04V.
  LS_DD04V-ROLLNAME   = LV_NAME.
  LS_DD04V-DDLANGUAGE = 'E'.
  LS_DD04V-DTELMASTER = 'E'.
  LS_DD04V-DOMNAME    = PV_DOM.
  LS_DD04V-REFKIND    = PV_REF.
  LS_DD04V-DATATYPE   = PV_DTYPE.
  LS_DD04V-LENG       = PV_LEN.
  LS_DD04V-DECIMALS   = '000000'.
  LS_DD04V-OUTPUTLEN  = PV_OLEN.
  LS_DD04V-HEADLEN    = PV_HLEN.
  LS_DD04V-SCRLEN1    = PV_SL1.
  LS_DD04V-SCRLEN2    = PV_SL2.
  LS_DD04V-SCRLEN3    = PV_SL3.
  LS_DD04V-DDTEXT     = PV_TEXT.
  IF PV_REF = 'D'.
    LS_DD04V-REPTEXT   = PV_TEXT.
    LS_DD04V-SCRTEXT_S = PV_TEXT.
    LS_DD04V-SCRTEXT_M = PV_TEXT.
    LS_DD04V-SCRTEXT_L = PV_TEXT.
  ENDIF.

  CALL FUNCTION 'DDIF_DTEL_PUT'
    EXPORTING
      NAME              = LV_NAME
      DD04V_WA          = LS_DD04V
    EXCEPTIONS
      DTEL_NOT_FOUND    = 1
      NAME_INCONSISTENT = 2
      DTEL_INCONSISTENT = 3
      PUT_FAILURE       = 4
      PUT_REFUSED       = 5
      OTHERS            = 6.
  LV_PUT_RC = SY-SUBRC.

  CALL FUNCTION 'DDIF_DTEL_ACTIVATE'
    EXPORTING
      NAME        = LV_NAME
      AUTH_CHK    = ' '
    IMPORTING
      RC          = LV_ACT_RC
    EXCEPTIONS
      NOT_FOUND   = 1
      PUT_FAILURE = 2
      OTHERS      = 3.
  IF SY-SUBRC <> 0.
    LV_ACT_RC = SY-SUBRC + 100.
  ENDIF.

  PERFORM F_SET_TADIR USING 'DTEL' LV_NAME.
  WRITE: / 'DTEL', LV_NAME(20), 'PUT_RC=', LV_PUT_RC, 'ACT_RC=', LV_ACT_RC.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_ADD_FLD
*&---------------------------------------------------------------------*
FORM F_ADD_FLD USING PV_TAB  TYPE CSEQUENCE
                     PV_POS  TYPE CSEQUENCE
                     PV_FLD  TYPE CSEQUENCE
                     PV_KEY  TYPE CSEQUENCE
                     PV_NN   TYPE CSEQUENCE
                     PV_ROLL TYPE CSEQUENCE
                     PV_COMP TYPE CSEQUENCE
                     PV_SHLP TYPE CSEQUENCE
                     PV_IT   TYPE CSEQUENCE
                     PV_DT   TYPE CSEQUENCE
                     PV_LEN  TYPE CSEQUENCE
                     PV_ILEN TYPE CSEQUENCE
                     PV_OLEN TYPE CSEQUENCE
                     PV_DEC  TYPE CSEQUENCE
                     PV_TXT  TYPE CSEQUENCE.
  CLEAR GS_DD03P.
  GS_DD03P-TABNAME    = PV_TAB.
  GS_DD03P-FIELDNAME  = PV_FLD.
  GS_DD03P-DDLANGUAGE = 'E'.
  GS_DD03P-POSITION   = PV_POS.
  GS_DD03P-KEYFLAG    = PV_KEY.
  GS_DD03P-NOTNULL    = PV_NN.
  GS_DD03P-ROLLNAME   = PV_ROLL.
  GS_DD03P-COMPTYPE   = PV_COMP.
  GS_DD03P-SHLPORIGIN = PV_SHLP.
  IF PV_IT IS NOT INITIAL.
    GS_DD03P-INTTYPE = PV_IT.
  ENDIF.
  IF PV_DT IS NOT INITIAL.
    GS_DD03P-DATATYPE = PV_DT.
  ENDIF.
  IF PV_LEN IS NOT INITIAL.
    GS_DD03P-LENG = PV_LEN.
  ENDIF.
  IF PV_ILEN IS NOT INITIAL.
    GS_DD03P-INTLEN = PV_ILEN.
  ENDIF.
  IF PV_OLEN IS NOT INITIAL.
    GS_DD03P-OUTPUTLEN = PV_OLEN.
  ENDIF.
  IF PV_DEC IS NOT INITIAL.
    GS_DD03P-DECIMALS = PV_DEC.
  ENDIF.
  IF PV_TXT IS NOT INITIAL.
    GS_DD03P-DDTEXT = PV_TXT.
  ENDIF.
  APPEND GS_DD03P TO GT_DD03P.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_PUT_ACT_TABL
*&---------------------------------------------------------------------*
FORM F_PUT_ACT_TABL USING PV_NAME TYPE CSEQUENCE
                          PV_TECH TYPE CSEQUENCE.
  DATA: LV_NAME   TYPE DDOBJNAME,
        LV_PUT_RC TYPE SY-SUBRC,
        LV_ACT_RC TYPE SY-SUBRC.

  LV_NAME = PV_NAME.
  PERFORM F_SET_TADIR USING 'TABL' LV_NAME.

  IF PV_TECH = 'X'.
    CALL FUNCTION 'DDIF_TABL_PUT'
      EXPORTING
        NAME              = LV_NAME
        DD02V_WA          = GS_DD02V
        DD09L_WA          = GS_DD09V
      TABLES
        DD03P_TAB         = GT_DD03P
      EXCEPTIONS
        TABL_NOT_FOUND    = 1
        NAME_INCONSISTENT = 2
        TABL_INCONSISTENT = 3
        PUT_FAILURE       = 4
        PUT_REFUSED       = 5
        OTHERS            = 6.
  ELSE.
    CALL FUNCTION 'DDIF_TABL_PUT'
      EXPORTING
        NAME              = LV_NAME
        DD02V_WA          = GS_DD02V
      TABLES
        DD03P_TAB         = GT_DD03P
      EXCEPTIONS
        TABL_NOT_FOUND    = 1
        NAME_INCONSISTENT = 2
        TABL_INCONSISTENT = 3
        PUT_FAILURE       = 4
        PUT_REFUSED       = 5
        OTHERS            = 6.
  ENDIF.
  LV_PUT_RC = SY-SUBRC.

  CALL FUNCTION 'DDIF_TABL_ACTIVATE'
    EXPORTING
      NAME        = LV_NAME
      AUTH_CHK    = ' '
      EXCOMMIT    = 'X'
    IMPORTING
      RC          = LV_ACT_RC
    EXCEPTIONS
      NOT_FOUND   = 1
      PUT_FAILURE = 2
      OTHERS      = 3.
  IF SY-SUBRC <> 0.
    LV_ACT_RC = SY-SUBRC + 100.
  ENDIF.

  PERFORM F_SET_TADIR USING 'TABL' LV_NAME.
  WRITE: / 'TABL', LV_NAME(20), 'PUT_RC=', LV_PUT_RC, 'ACT_RC=', LV_ACT_RC.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_INSTALL_ZCONV_FLW
*&---------------------------------------------------------------------*
FORM F_INSTALL_ZCONV_FLW.
  CLEAR: GS_DD02V, GS_DD09V, GT_DD03P.
  GS_DD02V-TABNAME    = 'ZCONV_FLW'.
  GS_DD02V-DDLANGUAGE = 'E'.
  GS_DD02V-MASTERLANG = 'E'.
  GS_DD02V-TABCLASS   = 'TRANSP'.
  GS_DD02V-CONTFLAG   = 'A'.
  GS_DD02V-CLIDEP     = 'X'.
  GS_DD02V-MAINFLAG   = 'X'.
  GS_DD02V-EXCLASS    = '0'.
  GS_DD02V-DDTEXT     = 'Table Conversion Maintenance 3 Digit to 2 Digit - Flow'.

  GS_DD09V-TABNAME    = 'ZCONV_FLW'.
  GS_DD09V-AS4LOCAL   = 'A'.
  GS_DD09V-TABKAT     = '2'.
  GS_DD09V-TABART     = 'APPL1'.
  GS_DD09V-BUFALLOW   = 'N'.
  GS_DD09V-ROWORCOLST = 'C'.

  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0001' 'MANDT'  'X' 'X' 'MANDT'    'E' ''  '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0002' 'VBELN'  'X' 'X' 'VBELN_VA' 'E' ''  '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0003' 'VBELNL' 'X' 'X' 'VBELN_VL' 'E' ''  '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0004' 'VBELNF' ''  ''  'VBELN_VF' 'E' ''  '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0005' 'STDLV'  ''  ''  'FLAG'     'E' 'F' '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0006' 'STINV'  ''  ''  'FLAG'     'E' 'F' '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0007' 'CHGBY'  ''  ''  'UNAME'    'E' ''  '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0008' 'CHGON'  ''  ''  'DATUM'    'E' 'T' '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZCONV_FLW' '0009' 'CHGAT'  ''  ''  'UZEIT'    'E' 'T' '' '' '' '' '' '' ''.

  PERFORM F_PUT_ACT_TABL USING 'ZCONV_FLW' 'X'.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_INSTALL_ZNAST
*&---------------------------------------------------------------------*
FORM F_INSTALL_ZNAST.
  CLEAR: GS_DD02V, GS_DD09V, GT_DD03P.
  GS_DD02V-TABNAME    = 'ZNAST'.
  GS_DD02V-DDLANGUAGE = 'E'.
  GS_DD02V-MASTERLANG = 'E'.
  GS_DD02V-TABCLASS   = 'TRANSP'.
  GS_DD02V-CONTFLAG   = 'A'.
  GS_DD02V-CLIDEP     = 'X'.
  GS_DD02V-MAINFLAG   = 'X'.
  GS_DD02V-EXCLASS    = '0'.
  GS_DD02V-DDTEXT     = 'Message Status'.

  GS_DD09V-TABNAME    = 'ZNAST'.
  GS_DD09V-AS4LOCAL   = 'A'.
  GS_DD09V-TABKAT     = '4'.
  GS_DD09V-TABART     = 'APPL1'.
  GS_DD09V-BUFALLOW   = 'N'.
  GS_DD09V-ROWORCOLST = 'C'.

  PERFORM F_ADD_FLD USING 'ZNAST' '0001' 'MANDT'   'X' 'X' 'MANDT'     'E' '' '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZNAST' '0002' 'OBJKY1'  'X' 'X' 'NA_OBJKEY' 'E' '' '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZNAST' '0003' 'OBJKY2'  'X' 'X' 'NA_OBJKEY' 'E' '' '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZNAST' '0004' 'USER1'   ''  ''  'USER'      'E' '' '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZNAST' '0005' 'USER2'   ''  ''  'USER'      'E' '' '' '' '' '' '' '' ''.
  PERFORM F_ADD_FLD USING 'ZNAST' '0006' 'COUNTER' ''  ''  'COUNT'     'E' '' '' '' '' '' '' '' ''.

  PERFORM F_PUT_ACT_TABL USING 'ZNAST' 'X'.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_INSTALL_ZSIGN
*&---------------------------------------------------------------------*
FORM F_INSTALL_ZSIGN.
  CLEAR: GS_DD02V, GS_DD09V, GT_DD03P.
  GS_DD02V-TABNAME    = 'ZSIGN'.
  GS_DD02V-DDLANGUAGE = 'E'.
  GS_DD02V-MASTERLANG = 'E'.
  GS_DD02V-TABCLASS   = 'TRANSP'.
  GS_DD02V-CONTFLAG   = 'A'.
  GS_DD02V-CLIDEP     = ' '.
  GS_DD02V-MAINFLAG   = 'X'.
  GS_DD02V-EXCLASS    = '0'.
  GS_DD02V-DDTEXT     = 'Invoice Signaturer'.

  GS_DD09V-TABNAME    = 'ZSIGN'.
  GS_DD09V-AS4LOCAL   = 'A'.
  GS_DD09V-TABKAT     = '2'.
  GS_DD09V-TABART     = 'APPL1'.
  GS_DD09V-BUFALLOW   = 'N'.
  GS_DD09V-ROWORCOLST = 'C'.

  PERFORM F_ADD_FLD USING 'ZSIGN' '0001' 'VTWEG'   'X' 'X' 'VTWEG'     'E' 'D' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSIGN' '0002' 'VKBUR'   'X' 'X' 'VKBUR'     'E' ''  ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSIGN' '0003' 'VBTYP'   'X' 'X' 'VBTYP'     'E' 'F' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSIGN' '0004' 'BUKRS'   'X' 'X' 'BUKRS'     'E' 'D' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSIGN' '0005' 'JABATAN' ''  ''  'ZZJABATAN' 'E' ''  ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSIGN' '0006' 'NAMA'    ''  ''  'ZZNAMA'    'E' ''  ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSIGN' '0007' 'SIGN'    ''  ''  ''          ''  ''  'C' 'CHAR' '000070' '000140' '000070' '000000' 'Signature'.

  PERFORM F_PUT_ACT_TABL USING 'ZSIGN' 'X'.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_INSTALL_ZSF_INVOICE
*&---------------------------------------------------------------------*
FORM F_INSTALL_ZSF_INVOICE.
  CLEAR: GS_DD02V, GS_DD09V, GT_DD03P.
  GS_DD02V-TABNAME    = 'ZSF_INVOICE'.
  GS_DD02V-DDLANGUAGE = 'E'.
  GS_DD02V-MASTERLANG = 'E'.
  GS_DD02V-TABCLASS   = 'INTTAB'.
  GS_DD02V-MAINFLAG   = 'X'.
  GS_DD02V-EXCLASS    = '0'.
  GS_DD02V-DDTEXT     = 'Invoice 4 Local form'.

  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0001' 'ZNO'          '' '' 'CHAR5'    'E' '' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0002' 'SURATJ'       '' '' ''         ''  '' 'C' 'CHAR' '000008' '000016' '000008' '000000' 'Surat Jalan'.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0003' 'PONO'         '' '' 'BSTKD'    'E' '' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0004' 'ZQTY'         '' '' 'CHAR15'   'E' '' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0005' 'ZNAMA_BARANG' '' '' 'CHAR100'  'E' '' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0006' 'ZNETWR'       '' '' 'CHAR18'   'E' '' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0007' 'ZKBETR'       '' '' 'CHAR22'   'E' '' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0008' 'SAT'          '' '' 'CHAR5'    'E' '' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0009' 'ZZQTY'        '' '' ''         ''  '' 'F' 'FLTP' '000016' '000008' '000022' '000016' 'Qty FLTP'.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0010' 'VBELN'        '' '' 'VBELN_VF' 'E' '' ''  ''     ''       ''       ''       ''       ''.
  PERFORM F_ADD_FLD USING 'ZSF_INVOICE' '0011' 'POSNR'        '' '' 'POSNR_VF' 'E' '' ''  ''     ''       ''       ''       ''       ''.

  PERFORM F_PUT_ACT_TABL USING 'ZSF_INVOICE' ' '.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_SEED_ZSIGN
*&---------------------------------------------------------------------*
FORM F_SEED_ZSIGN.
  DATA: LR_TAB TYPE REF TO DATA,
        LR_WA  TYPE REF TO DATA,
        LV_TAB TYPE TABNAME VALUE 'ZSIGN'.
  FIELD-SYMBOLS: <LT_TAB> TYPE STANDARD TABLE,
                 <LS_WA>  TYPE ANY.

  TRY.
      CREATE DATA LR_TAB TYPE STANDARD TABLE OF (LV_TAB).
      CREATE DATA LR_WA  TYPE (LV_TAB).
      ASSIGN LR_TAB->* TO <LT_TAB>.
      ASSIGN LR_WA->*  TO <LS_WA>.

      PERFORM F_ADD_ZSIGN USING '01' '0001' 'M' '9999' 'R. NILA ROSIANA' CHANGING <LS_WA> <LT_TAB>.
      PERFORM F_ADD_ZSIGN USING '01' '0001' 'N' '9999' 'R. NILA ROSIANA' CHANGING <LS_WA> <LT_TAB>.
      PERFORM F_ADD_ZSIGN USING '01' '0002' 'M' '9999' 'LUSSY LESTYO'    CHANGING <LS_WA> <LT_TAB>.
      PERFORM F_ADD_ZSIGN USING '01' '0002' 'N' '9999' 'LUSSY LESTYO'    CHANGING <LS_WA> <LT_TAB>.
      PERFORM F_ADD_ZSIGN USING '01' '0003' 'M' '9999' 'LUSSY LESTYO'    CHANGING <LS_WA> <LT_TAB>.
      PERFORM F_ADD_ZSIGN USING '01' '0003' 'N' '9999' 'LUSSY LESTYO'    CHANGING <LS_WA> <LT_TAB>.
      PERFORM F_ADD_ZSIGN USING 'EX' '0002' 'O' '9999' 'HANS CHANDRA'    CHANGING <LS_WA> <LT_TAB>.

      MODIFY (LV_TAB) FROM TABLE <LT_TAB>.
      COMMIT WORK AND WAIT.
      WRITE: / 'ZSIGN_SEED', 'RC=', SY-SUBRC, 'ROWS=', 7.
    CATCH CX_ROOT.
      WRITE: / 'ZSIGN_SEED_FAILED'.
  ENDTRY.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_ADD_ZSIGN
*&---------------------------------------------------------------------*
FORM F_ADD_ZSIGN USING PV_VTWEG TYPE CSEQUENCE
                       PV_VKBUR TYPE CSEQUENCE
                       PV_VBTYP TYPE CSEQUENCE
                       PV_BUKRS TYPE CSEQUENCE
                       PV_NAMA  TYPE CSEQUENCE
              CHANGING CS_WA    TYPE ANY
                       CT_TAB   TYPE STANDARD TABLE.
  FIELD-SYMBOLS: <LV_F> TYPE ANY.
  CLEAR CS_WA.
  ASSIGN COMPONENT 'VTWEG' OF STRUCTURE CS_WA TO <LV_F>. IF SY-SUBRC = 0. <LV_F> = PV_VTWEG. ENDIF.
  ASSIGN COMPONENT 'VKBUR' OF STRUCTURE CS_WA TO <LV_F>. IF SY-SUBRC = 0. <LV_F> = PV_VKBUR. ENDIF.
  ASSIGN COMPONENT 'VBTYP' OF STRUCTURE CS_WA TO <LV_F>. IF SY-SUBRC = 0. <LV_F> = PV_VBTYP. ENDIF.
  ASSIGN COMPONENT 'BUKRS' OF STRUCTURE CS_WA TO <LV_F>. IF SY-SUBRC = 0. <LV_F> = PV_BUKRS. ENDIF.
  ASSIGN COMPONENT 'NAMA'  OF STRUCTURE CS_WA TO <LV_F>. IF SY-SUBRC = 0. <LV_F> = PV_NAMA.  ENDIF.
  APPEND CS_WA TO CT_TAB.
ENDFORM.
