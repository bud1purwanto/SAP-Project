REPORT zcoa_qa12_md.
DATA t TYPE tstc.
DATA f TYPE tfdir.
DATA s TYPE string.
DATA code TYPE STANDARD TABLE OF string.
DATA name TYPE progname.
SELECT SINGLE * FROM tstc INTO t WHERE tcode = 'QA12'.
WRITE: / 'QA12', t-pgmna, t-dypno.
SELECT SINGLE * FROM tfdir INTO f WHERE funcname = 'QEVA_UD_POSTING'.
WRITE: / f-pname, f-include.
name = f-pname.
IF name IS NOT INITIAL.
  CONCATENATE 'L' f-pname+4(4) 'U' f-include INTO name.
  READ REPORT name INTO code.
  LOOP AT code INTO s.
    IF s CS 'POST' OR s CS 'BUDAT' OR s CS 'FUNCTION'.
      WRITE: / s.
    ENDIF.
  ENDLOOP.
ENDIF.
