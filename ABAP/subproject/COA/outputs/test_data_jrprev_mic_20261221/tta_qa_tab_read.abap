REPORT zcoa_qa_src.
DATA inc TYPE d010inc.
DATA text TYPE string.
DATA code TYPE STANDARD TABLE OF string.
SELECT * FROM d010inc INTO inc WHERE master = 'SAPMQEVA'.
  REFRESH code. READ REPORT inc-include INTO code.
  LOOP AT code INTO text.
    IF text CS 'sub_data_stock' OR text CS 'SUB_DATA_STOCK'
      OR text CS 'STOCK_BAPI' OR text CS 'WHEN ' AND text CS 'STOCK'.
      WRITE: / inc-include, sy-tabix, text.
    ENDIF.
  ENDLOOP.
ENDSELECT.
