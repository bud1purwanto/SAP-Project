REPORT zcoa_qa_src.
DATA inc TYPE d010inc.
DATA text TYPE string.
DATA code TYPE STANDARD TABLE OF string.
SELECT * FROM d010inc INTO inc WHERE master = 'SAPLSPO4'.
  REFRESH code. READ REPORT inc-include INTO code.
  LOOP AT code INTO text.
    IF text CS 'WHEN' OR text CS 'P100_CODE'
      OR text CS 'OK_CODE'.
      WRITE: / inc-include, sy-tabix, text.
    ENDIF.
  ENDLOOP.
ENDSELECT.
