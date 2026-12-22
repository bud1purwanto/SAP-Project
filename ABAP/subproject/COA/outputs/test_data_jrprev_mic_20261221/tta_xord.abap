REPORT zcoa_xord.
* release order ZAD2 uji; tampilkan komponen
DATA: a TYPE aufk, r TYPE resb, p TYPE afpo, k TYPE afko, e TYPE c,
      o TYPE STANDARD TABLE OF bapi_order_key WITH HEADER LINE,
      d TYPE STANDARD TABLE OF bapi_order_return WITH HEADER LINE,
      b TYPE bapiret2.
SELECT * FROM aufk INTO a WHERE auart = 'ZAD2' AND werks = '2000'
  AND erdat = sy-datum AND ernam = sy-uname.
  SELECT SINGLE * FROM afpo INTO p WHERE aufnr = a-aufnr.
  SELECT SINGLE * FROM afko INTO k WHERE aufnr = a-aufnr.
  WRITE: / a-aufnr, p-matnr, p-verid, p-lgort, p-psmng, k-stlnr,
    p-umrez, p-umren.
  SELECT * FROM resb INTO r WHERE aufnr = a-aufnr.
    WRITE: / '   ', r-matnr, r-bdmng, r-meins, r-bwart, r-lgort.
  ENDSELECT.
  IF p-matnr = 'SRCBUX'.
    o-order_number = a-aufnr. APPEND o.
  ENDIF.
ENDSELECT.
CALL FUNCTION 'BAPI_PROCORD_RELEASE'
  IMPORTING return = b TABLES orders = o detail_return = d.
LOOP AT d.
  WRITE: / d-type, d-message(80).
  IF d-type CA 'AEX'. e = 'X'. ENDIF.
ENDLOOP.
IF e IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE / 'COMMIT'.
ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
