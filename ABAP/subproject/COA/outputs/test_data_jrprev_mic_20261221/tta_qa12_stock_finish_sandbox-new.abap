REPORT zcoa_qa12_bdc.
DATA t TYPE TABLE OF bdcdata.
DATA x TYPE bdcdata.
DATA msg TYPE bdcmsgcoll.
DATA mt TYPE TABLE OF bdcmsgcoll.
DEFINE screen.
  CLEAR x.
  x-program = 'SAPMQEVA'. x-dynpro = &1. x-dynbegin = 'X'.
  APPEND x TO t.
END-OF-DEFINITION.
DEFINE fld.
  CLEAR x. x-fnam = &1. x-fval = &2. APPEND x TO t.
END-OF-DEFINITION.
screen '0100'.
fld 'QALS-PRUEFLOS' '040000018757'.
fld 'BDC_OKCODE' '/00'.
screen '0200'.
fld 'BDC_OKCODE' '=BB'.
screen '0200'.
fld 'RQEVA-VMENGE01' '1.000'.
fld 'RQEVA-QLGO_VM01' 'Z100'.
fld 'BDC_OKCODE' '=MKPF'.
screen '0125'.
fld 'RQEVA-BUDAT' '31.08.2028'.
fld 'RQEVA-BLDAT' '31.08.2028'.
fld 'RQEVA-BKTXT' 'UJI COA TTA JR QI RELEASE'.
fld 'BDC_OKCODE' '/00'.
screen '0200'.
fld 'BDC_OKCODE' '=BU'.
CLEAR x.
x-program = 'SAPLSPO1'. x-dynpro = '0500'. x-dynbegin = 'X'.
APPEND x TO t.
fld 'BDC_OKCODE' '=OPT1'.
CLEAR x.
x-program = 'SAPLSPO4'. x-dynpro = '0300'. x-dynbegin = 'X'.
APPEND x TO t.
fld 'BDC_OKCODE' '=FURT'.
CALL TRANSACTION 'QA12' USING t MODE 'N' UPDATE 'S' MESSAGES INTO mt.
WRITE: / sy-subrc.
LOOP AT mt INTO msg.
  WRITE: / msg-msgtyp, msg-msgid, msg-msgnr, msg-dyname, msg-dynumb.
  WRITE: / msg-msgv1, msg-msgv2, msg-msgv3, msg-msgv4.
ENDLOOP.
