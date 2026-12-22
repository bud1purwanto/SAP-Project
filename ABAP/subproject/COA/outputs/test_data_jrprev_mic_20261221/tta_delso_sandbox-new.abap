REPORT zcoa_delso.
DATA: hx TYPE bapisdh1x, e TYPE c, a TYPE vbak, n TYPE i,
      r TYPE TABLE OF bapiret2 WITH HEADER LINE.
SELECT SINGLE * FROM vbak INTO a WHERE vbeln = '0000005694'
  AND bstnk = 'COA JRPREV TTA IC' AND ernam = sy-uname.
IF sy-subrc <> 0. WRITE / 'BUKAN SO UJI'. RETURN. ENDIF.
SELECT COUNT( * ) INTO n FROM vbfa WHERE vbelv = '0000005694'.
IF n > 0. WRITE: / 'ADA LANJUTAN', n. RETURN. ENDIF.
hx-updateflag = 'D'.
CALL FUNCTION 'BAPI_SALESORDER_CHANGE'
  EXPORTING salesdocument = '0000005694' order_header_inx = hx
  TABLES return = r.
LOOP AT r. WRITE: / r-type, r-id, r-number, r-message(80).
  IF r-type CA 'EA'. e = 'X'. ENDIF.
ENDLOOP.
IF e IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
