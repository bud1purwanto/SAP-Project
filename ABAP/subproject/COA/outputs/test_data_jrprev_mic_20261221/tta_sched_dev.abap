REPORT zcoa_sched.
DATA: hx TYPE bapisdh1x, e TYPE c, u TYPE vbuv,
      i TYPE TABLE OF bapisditm WITH HEADER LINE,
      x TYPE TABLE OF bapisditmx WITH HEADER LINE,
      s TYPE TABLE OF bapischdl WITH HEADER LINE,
      sx TYPE TABLE OF bapischdlx WITH HEADER LINE,
      r TYPE TABLE OF bapiret2 WITH HEADER LINE.
hx-updateflag = 'U'.
i-itm_number = '000010'. APPEND i.
x-itm_number = '000010'. x-updateflag = 'U'. x-route = 'X'. APPEND x.
s-itm_number = '000010'. s-sched_line = '0001'.
s-req_date = sy-datum. s-req_qty = 1.
s-tp_date = sy-datum. s-ms_date = sy-datum. s-load_date = sy-datum.
s-gi_date = sy-datum. APPEND s.
sx-itm_number = '000010'. sx-sched_line = '0001'. sx-updateflag = 'U'.
sx-req_date = 'X'. sx-req_qty = 'X'. sx-tp_date = 'X'.
sx-ms_date = 'X'. sx-load_date = 'X'. sx-gi_date = 'X'. APPEND sx.
CALL FUNCTION 'BAPI_SALESORDER_CHANGE'
  EXPORTING salesdocument = '0000007248' order_header_inx = hx
  TABLES return = r order_item_in = i order_item_inx = x
         schedule_lines = s schedule_linesx = sx.
LOOP AT r. WRITE: / r-type, r-id, r-number, r-message(80).
  IF r-type CA 'EA'. e = 'X'. ENDIF.
ENDLOOP.
IF e IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE / 'COMMIT SO'.
ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
SELECT * FROM vbuv INTO u WHERE vbeln = '0000007248'.
  WRITE: / 'INC', u-tbnam, u-fdnam.
ENDSELECT.
