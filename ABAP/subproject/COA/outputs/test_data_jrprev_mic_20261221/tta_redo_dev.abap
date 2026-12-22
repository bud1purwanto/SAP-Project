REPORT zcoa_redo.
DATA: vk TYPE vbkok, hx TYPE bapisdh1x, l TYPE likp, n TYPE i,
      vp TYPE TABLE OF vbpok, pr TYPE TABLE OF prott WITH HEADER LINE,
      i TYPE TABLE OF bapisditm WITH HEADER LINE,
      x TYPE TABLE OF bapisditmx WITH HEADER LINE,
      r TYPE TABLE OF bapiret2 WITH HEADER LINE, e TYPE c.
SELECT SINGLE * FROM likp INTO l WHERE vbeln = '0085006320'
  AND ernam = sy-uname AND erdat = sy-datum.
IF sy-subrc = 0.
  vk-vbeln_vl = '0085006320'. vk-likp_del = 'X'.
  CALL FUNCTION 'WS_DELIVERY_UPDATE'
    EXPORTING vbkok_wa = vk synchron = 'X' delivery = '0085006320'
              commit = 'X'
    TABLES vbpok_tab = vp prot = pr EXCEPTIONS OTHERS = 1.
  WRITE: / 'DEL DO', sy-subrc.
  LOOP AT pr. WRITE: / pr-msgty, pr-msgid, pr-msgno. ENDLOOP.
  COMMIT WORK AND WAIT.
ENDIF.
SELECT COUNT( * ) INTO n FROM likp WHERE vbeln = '0085006320'.
WRITE: / 'SISA', n. IF n > 0. RETURN. ENDIF.
hx-updateflag = 'U'.
i-itm_number = '000010'. i-store_loc = '2306'. i-route = '103016'.
APPEND i.
x-itm_number = '000010'. x-updateflag = 'U'. x-store_loc = 'X'.
x-route = 'X'. APPEND x.
CALL FUNCTION 'BAPI_SALESORDER_CHANGE'
  EXPORTING salesdocument = '0000007248' order_header_inx = hx
  TABLES return = r order_item_in = i order_item_inx = x.
LOOP AT r. WRITE: / r-type, r-id, r-number, r-message(80).
  IF r-type CA 'EA'. e = 'X'. ENDIF.
ENDLOOP.
IF e IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE / 'COMMIT SO'.
ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
