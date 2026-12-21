REPORT zcoa_qa_ok.
DATA s TYPE string.
DATA code TYPE STANDARD TABLE OF string.
READ REPORT 'MQEVAI10' INTO code.
LOOP AT code INTO s.
  IF s CS 'WHEN' OR s CS 'OK_CODE' OR s CS 'FCODE'.
    WRITE: / sy-tabix, s.
  ENDIF.
ENDLOOP.
