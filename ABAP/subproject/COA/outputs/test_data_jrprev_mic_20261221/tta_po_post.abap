REPORT zcoa_po.
PARAMETERS p_t TYPE c DEFAULT ' '.
DATA: h TYPE bapimepoheader, hx TYPE bapimepoheaderx, e TYPE c,
      i TYPE TABLE OF bapimepoitem WITH HEADER LINE,
      ix TYPE TABLE OF bapimepoitemx WITH HEADER LINE,
      s TYPE TABLE OF bapimeposchedule WITH HEADER LINE,
      sx TYPE TABLE OF bapimeposchedulx WITH HEADER LINE,
      r TYPE TABLE OF bapiret2 WITH HEADER LINE,
      po TYPE ebeln, dd TYPE d, k TYPE ekko, tax TYPE mwskz.
SELECT SINGLE ebeln INTO po FROM ekko WHERE ihrez = 'COAJRPREV'
  AND lifnr = '2132000001'.
IF po IS NOT INITIAL. WRITE: / 'EXISTING PO', po. RETURN. ENDIF.
IF sy-host = 'trsteccdev'. tax = 'V8'. ELSE. tax = 'V1'. ENDIF.
h-comp_code = '9999'. h-doc_type = 'PO21'. h-vendor = '2132000001'.
h-purch_org = 'TPOL'. h-pur_group = 'P99'. h-currency = 'IDR'.
h-pmnttrms = 'Z030'. h-doc_date = sy-datum. h-ref_1 = 'COAJRPREV'.
hx-comp_code = 'X'. hx-doc_type = 'X'. hx-vendor = 'X'.
hx-purch_org = 'X'. hx-pur_group = 'X'. hx-currency = 'X'.
hx-pmnttrms = 'X'. hx-doc_date = 'X'. hx-ref_1 = 'X'.
i-po_item = '00010'. i-material = 'SRCBUO'. i-plant = '2000'.
i-quantity = 1. i-po_unit = 'KG'. i-net_price = 340.
i-price_unit = 1. i-tax_code = tax. APPEND i.
ix-po_item = '00010'. ix-po_itemx = 'X'. ix-material = 'X'.
ix-plant = 'X'. ix-quantity = 'X'. ix-po_unit = 'X'.
ix-net_price = 'X'. ix-price_unit = 'X'. ix-tax_code = 'X'.
APPEND ix.
s-po_item = '00010'. s-sched_line = '0001'. s-quantity = 1.
dd = sy-datum + 60.
CONCATENATE dd+6(2) '.' dd+4(2) '.' dd(4)
  INTO s-delivery_date. APPEND s.
sx-po_item = '00010'. sx-sched_line = '0001'. sx-po_itemx = 'X'.
sx-sched_linex = 'X'. sx-quantity = 'X'. sx-delivery_date = 'X'.
APPEND sx.
CALL FUNCTION 'BAPI_PO_CREATE1'
  EXPORTING poheader = h poheaderx = hx testrun = p_t
  IMPORTING exppurchaseorder = po
  TABLES return = r poitem = i poitemx = ix
         poschedule = s poschedulex = sx.
LOOP AT r. WRITE: / r-type, r-id, r-number, r-message(90).
  IF r-type CA 'EA'. e = 'X'. ENDIF.
ENDLOOP.
IF p_t IS INITIAL AND e IS INITIAL AND po IS NOT INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  SELECT SINGLE * FROM ekko INTO k WHERE ebeln = po.
  WRITE: / 'COMMIT PO', po, 'REL', k-frggr, k-frgsx, k-frgke, k-frgzu.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
