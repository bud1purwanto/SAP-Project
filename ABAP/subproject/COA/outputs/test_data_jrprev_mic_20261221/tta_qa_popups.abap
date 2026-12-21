REPORT zcoa_qa_src.
DATA inc TYPE d010inc.
DATA text TYPE string.
DATA code TYPE STANDARD TABLE OF string.
SELECT * FROM d010inc INTO inc WHERE master = 'SAPMQEVA'.
  REFRESH code. READ REPORT inc-include INTO code.
  LOOP AT code INTO text.
    IF text CS 'POPUP_TO_CONFIRM' OR text CS 'POPUP_TO_DECIDE'
      OR text CS 'SAVE_CHANGES'.
      WRITE: / inc-include, sy-tabix, text.
    ENDIF.
  ENDLOOP.
ENDSELECT.
