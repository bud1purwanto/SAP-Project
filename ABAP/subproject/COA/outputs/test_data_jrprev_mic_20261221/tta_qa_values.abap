REPORT zcoa_qa_src.
DATA inc TYPE d010inc.
DATA text TYPE string.
DATA code TYPE STANDARD TABLE OF string.
SELECT * FROM d010inc INTO inc WHERE master = 'SAPMQEVA'.
  REFRESH code. READ REPORT inc-include INTO code.
  LOOP AT code INTO text.
    IF text CS 'POPUP_GET_VALUES' OR text CS 'POSTING_DATE'
      OR text CS 'BUDAT' OR text CS 'SVAL'.
      WRITE: / inc-include, sy-tabix, text.
    ENDIF.
  ENDLOOP.
ENDSELECT.
