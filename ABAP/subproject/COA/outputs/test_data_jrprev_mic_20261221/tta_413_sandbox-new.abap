REPORT zcoa_413.
DATA: h TYPE bapi2017_gm_head_01, c TYPE bapi2017_gm_code,
      doc TYPE bapi2017_gm_head_ret, e TYPE c,
      it TYPE TABLE OF bapi2017_gm_item_create WITH HEADER LINE,
      ms TYPE TABLE OF bapiret2 WITH HEADER LINE, b TYPE mchb,
      mk TYPE mska.
SELECT * FROM mchb INTO b WHERE matnr = 'SRCZCI' AND werks = 'TTA2'
  AND lgort = '2306' AND clabs > 0
  AND charg IN ('0000411105','0000411106').
  CLEAR it.
  it-material = 'SRCZCI'. it-plant = 'TTA2'. it-stge_loc = '2306'.
  it-batch = b-charg. it-move_type = '413'. it-move_stloc = '2306'.
  it-move_mat = 'SRCZCI'. it-move_plant = 'TTA2'.
  it-move_batch = b-charg. it-entry_qnt = b-clabs.
  it-entry_uom = 'KG'. it-sales_ord = '0000005695'.
  it-s_ord_item = '000010'. APPEND it.
ENDSELECT.
IF it[] IS NOT INITIAL.
  h-pstng_date = '20280831'. h-doc_date = '20280831'. c-gm_code = '04'.
  h-header_txt = 'UJI COA JRPREV TTA'.
  CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
    EXPORTING goodsmvt_header = h goodsmvt_code = c
    IMPORTING goodsmvt_headret = doc
    TABLES goodsmvt_item = it return = ms.
  LOOP AT ms. WRITE: / ms-type, ms-id, ms-number, ms-message(80).
    IF ms-type CA 'AEX'. e = 'X'. ENDIF.
  ENDLOOP.
  WRITE: / '413', doc-mat_doc, doc-doc_year.
  IF e IS INITIAL AND doc-mat_doc IS NOT INITIAL.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
    WRITE / 'COMMIT'.
  ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  ENDIF.
ENDIF.
SELECT * FROM mska INTO mk WHERE matnr = 'SRCZCI'
  AND charg IN ('0000411105','0000411106').
  WRITE: / 'SOSTK', mk-vbeln, mk-charg, mk-lgort, mk-kalab, mk-kains.
ENDSELECT.
