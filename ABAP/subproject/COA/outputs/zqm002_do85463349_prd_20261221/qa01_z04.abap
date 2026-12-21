REPORT zcoa_qa01_fixture.
DATA: src2 TYPE aufnr, b TYPE charg_d, lot TYPE qals-prueflos,
      bdc TYPE TABLE OF bdcdata WITH HEADER LINE,
      msg TYPE TABLE OF bdcmsgcoll WITH HEADER LINE, t(100).
DEFINE dyn. CLEAR bdc. bdc-program = &1. bdc-dynpro = &2.
  bdc-dynbegin = 'X'. APPEND bdc. END-OF-DEFINITION.
DEFINE fld. CLEAR bdc. bdc-fnam = &1. bdc-fval = &2. APPEND bdc.
END-OF-DEFINITION.
CASE sy-host.
  WHEN 'eccdevlinux'. src2 = 'P29000981403'.
  WHEN 'trsteccdev'. src2 = 'P26000981403'.
  WHEN OTHERS. RETURN.
ENDCASE.
SELECT SINGLE charg INTO b FROM mch1
  WHERE matnr = 'SRAABI' AND licha = src2.
IF b IS INITIAL. WRITE / 'Missing roll B'. RETURN. ENDIF.
SELECT SINGLE prueflos INTO lot FROM qals
  WHERE charg = b AND art = 'Z04'.
IF lot IS NOT INITIAL. WRITE: / 'LOT EXISTS', b, lot. RETURN. ENDIF.
dyn 'SAPLQPL1' '0100'.
fld 'BDC_OKCODE' '/00'. fld 'QALS-MATNR' 'SRAABI'.
fld 'QALS-WERK' '2000'. fld 'QALS-HERKUNFT' '05'.
dyn 'SAPMSSY0' '0120'.
fld 'BDC_CURSOR' '04/03'. fld 'BDC_OKCODE' '=NSEL'.
dyn 'SAPLSDH4' '0200'.
fld 'BDC_OKCODE' '=GOON'. fld 'DDSHF4CTRL-MAXRECORDS' ' 500'.
fld 'G_SELFLD_TAB-LOW(01)' 'z04'.
dyn 'SAPMSSY0' '0120'.
fld 'BDC_CURSOR' '04/07'. fld 'BDC_OKCODE' '=ENTR'.
dyn 'SAPLQPL1' '0200'.
fld 'BDC_OKCODE' '=VORG'. fld 'QALS-CHARG' b.
fld 'QALS-LOSMENGE' '10'.
dyn 'SAPLQPL1' '0200'. fld 'BDC_OKCODE' '=PS'.
dyn 'SAPLCPSE' '2110'.
fld 'BDC_CURSOR' 'PLKO-PLNAL(01)'. fld 'BDC_OKCODE' '=MARK'.
dyn 'SAPLCPSE' '2110'. fld 'BDC_OKCODE' '=PICK'.
dyn 'SAPLQPL1' '0200'. fld 'BDC_OKCODE' '=STIP'.
dyn 'SAPLQPL1' '0200'. fld 'BDC_OKCODE' '=DYNA'.
dyn 'SAPLQPL1' '0200'. fld 'BDC_OKCODE' '=BU'.
CALL TRANSACTION 'QA01' USING bdc MODE 'N' UPDATE 'S'
  MESSAGES INTO msg.
WRITE: / 'SUBRC', sy-subrc, 'ROLL B', b.
LOOP AT msg.
  MESSAGE ID msg-msgid TYPE 'S' NUMBER msg-msgnr
    WITH msg-msgv1 msg-msgv2 msg-msgv3 msg-msgv4 INTO t.
  WRITE: / msg-msgtyp, msg-msgid, msg-msgnr, t(80).
ENDLOOP.
SELECT SINGLE prueflos INTO lot FROM qals
  WHERE charg = b AND art = 'Z04'.
WRITE: / 'LOT', lot.
