REPORT zcoa_podel.
DATA: i TYPE TABLE OF bapimepoitem WITH HEADER LINE, e TYPE c,
      ix TYPE TABLE OF bapimepoitemx WITH HEADER LINE,
      r TYPE TABLE OF bapiret2 WITH HEADER LINE, k TYPE ekko, n TYPE i.
SELECT SINGLE * FROM ekko INTO k WHERE ihrez = 'COAJRPREV'
  AND lifnr = '2132000001' AND ernam = sy-uname.
IF sy-subrc <> 0. RETURN. ENDIF.
SELECT COUNT( * ) INTO n FROM ekbe WHERE ebeln = k-ebeln.
IF n > 0. WRITE / 'ADA HISTORI'. RETURN. ENDIF.
i-po_item = '00010'. i-delete_ind = 'L'. APPEND i.
ix-po_item = '00010'. ix-po_itemx = 'X'. ix-delete_ind = 'X'.
APPEND ix.
CALL FUNCTION 'BAPI_PO_CHANGE'
  EXPORTING purchaseorder = k-ebeln
  TABLES return = r poitem = i poitemx = ix.
LOOP AT r. WRITE: / r-type, r-id, r-number, r-message(80).
  IF r-type CA 'EA'. e = 'X'. ENDIF.
ENDLOOP.
IF e IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
