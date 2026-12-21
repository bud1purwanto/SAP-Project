REPORT zcoa_qa_src.
DATA inc TYPE d010inc.
DATA text TYPE string.
DATA code TYPE STANDARD TABLE OF string.
SELECT * FROM d010inc INTO inc WHERE master = 'SAPLXQEV'.
  REFRESH code. READ REPORT inc-include INTO code.
  LOOP AT code INTO text.
    IF text CS 'NIK' OR text CS 'nk'
      OR text CS 'Work Center' OR text CS 'POPUP_GET_VALUES'.
      WRITE: / inc-include, sy-tabix, text.
    ENDIF.
  ENDLOOP.
ENDSELECT.
