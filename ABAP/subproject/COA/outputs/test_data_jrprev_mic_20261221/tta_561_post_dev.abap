REPORT zcoa_tta561.
DATA: li TYPE bapi2017_gm_item_create,
      lh TYPE bapi2017_gm_head_01, ret TYPE bapiret2,
      items TYPE TABLE OF bapi2017_gm_item_create,
      msgs TYPE TABLE OF bapiret2.
DATA: doc TYPE bapi2017_gm_head_ret, e TYPE c,
      posted TYPE mseg-mblnr, s TYPE mchb.
SELECT SINGLE mblnr FROM mseg INTO posted
  WHERE matnr = 'JRCZCI'
  AND charg = '0000407696' AND bwart = '561'.
IF posted IS NOT INITIAL. WRITE: / 'EXISTING', posted. RETURN. ENDIF.
lh-pstng_date = '20261222'. lh-doc_date = '20261222'.
lh-header_txt = 'UJI COA JRPREV TTA'.
li-material = 'JRCZCI'. li-plant = 'TTA2'. li-stge_loc = 'Z100'.
li-batch = '0000407696'. li-move_type = '561'.
li-entry_qnt = '1'. li-entry_uom = 'KG'. APPEND li TO items.
CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
  EXPORTING goodsmvt_header = lh goodsmvt_code = '05'
  IMPORTING goodsmvt_headret = doc
  TABLES goodsmvt_item = items return = msgs.
LOOP AT msgs INTO ret.
  WRITE: / ret-type, ret-id, ret-number, ret-message(80).
  IF ret-type CA 'EAX'. e = 'X'. ENDIF.
ENDLOOP.
SELECT * FROM mchb INTO s WHERE matnr = 'JRCZCI'
  AND charg = '0000407696'.
  WRITE: / s-werks, s-lgort, s-clabs, s-cinsm, s-cspem.
ENDSELECT.
WRITE: / 'DOC', doc-mat_doc, doc-doc_year, sy-datum.
IF 'X' = 'X' AND e IS INITIAL AND doc-mat_doc IS NOT INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE: / 'COMMIT'.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  WRITE: / 'ROLLBACK'.
ENDIF.
