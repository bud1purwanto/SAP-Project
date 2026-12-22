REPORT zcoa_tta_rel.
DATA: orders TYPE STANDARD TABLE OF bapi_order_key WITH HEADER LINE,
      detail TYPE STANDARD TABLE OF bapi_order_return
        WITH HEADER LINE,
      result TYPE bapiret2, failed TYPE c.
IF sy-host <> 'eccdevlinux'. RETURN. ENDIF.
orders-order_number = 'E29000981401'. APPEND orders.
CALL FUNCTION 'BAPI_PROCORD_RELEASE'
  IMPORTING return = result
  TABLES orders = orders detail_return = detail.
LOOP AT detail.
  IF detail-type CA 'AEX'. failed = 'X'. ENDIF.
  WRITE: / detail-type, detail-message(80).
ENDLOOP.
IF failed IS INITIAL AND NOT result-type CA 'AEX'.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE / 'COMMIT'.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
