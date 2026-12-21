REPORT zcoa_release_fixture.
DATA: source TYPE aufnr, combined TYPE aufnr,
      orders TYPE STANDARD TABLE OF bapi_order_key WITH HEADER LINE,
      detail TYPE STANDARD TABLE OF bapi_order_return WITH HEADER LINE,
      result TYPE bapiret2, failed TYPE c.
IF sy-host = 'eccdevlinux'.
  source = 'P29000981401'.
ELSEIF sy-host = 'trsteccdev'.
  source = 'P26000981401'.
ELSE.
  WRITE / sy-host. RETURN.
ENDIF.
SELECT SINGLE aufnr INTO combined FROM afpo
  WHERE mill_oc_aufnr_u = source AND matnr = 'SRAABI'.
IF combined IS INITIAL. WRITE / 'Missing combined order'. RETURN. ENDIF.
orders-order_number = source. APPEND orders.
orders-order_number = combined. APPEND orders.
CALL FUNCTION 'BAPI_PROCORD_RELEASE'
  IMPORTING return = result
  TABLES orders = orders detail_return = detail.
IF result-type CA 'AEX'. failed = 'X'. ENDIF.
WRITE: / source, combined, result-type, result-message.
LOOP AT detail.
  IF detail-type CA 'AEX'. failed = 'X'. ENDIF.
  WRITE: / detail-type, detail-id, detail-number, detail-message.
ENDLOOP.
IF failed IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE / 'COMMIT'.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
