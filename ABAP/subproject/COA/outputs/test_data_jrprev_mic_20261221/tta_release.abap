REPORT zcoa_tta_rel.
DATA: src1 TYPE aufnr, comb TYPE aufnr,
      orders TYPE STANDARD TABLE OF bapi_order_key WITH HEADER LINE,
      detail TYPE STANDARD TABLE OF bapi_order_return
        WITH HEADER LINE,
      result TYPE bapiret2, failed TYPE c.
CASE sy-host.
  WHEN 'eccdevlinux'. src1 = 'E29000981401'.
  WHEN 'trsteccdev'. src1 = 'E26000981401'.
  WHEN OTHERS. WRITE / sy-host. RETURN.
ENDCASE.
SELECT SINGLE aufnr INTO comb FROM afpo WHERE mill_oc_aufnr_u = src1.
IF comb IS INITIAL. WRITE / 'Missing combined'. RETURN. ENDIF.
WRITE: / 'COMBINED', comb.
orders-order_number = src1. APPEND orders.
orders-order_number = comb. APPEND orders.
CALL FUNCTION 'BAPI_PROCORD_RELEASE'
  IMPORTING return = result
  TABLES orders = orders detail_return = detail.
IF result-type CA 'AEX'. failed = 'X'. ENDIF.
LOOP AT detail.
  IF detail-type CA 'AEX'. failed = 'X'. ENDIF.
  WRITE: / detail-type, detail-message(80).
ENDLOOP.
IF failed IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE / 'COMMIT'.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
