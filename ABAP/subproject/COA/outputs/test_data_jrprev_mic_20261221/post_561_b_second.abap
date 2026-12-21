REPORT zcoa_candidate_b.
DATA: lm TYPE zmap_coa,
      lr TYPE qamr, lv TYPE qamv, li TYPE bapi2017_gm_item_create,
      lh TYPE bapi2017_gm_head_01, ret TYPE bapiret2,
      items TYPE TABLE OF bapi2017_gm_item_create,
      msgs TYPE TABLE OF bapiret2.
DATA: doc TYPE bapi2017_gm_head_ret,
      stock TYPE mchb-clabs, errors TYPE c, posted TYPE mseg-mblnr.
SELECT SINGLE m~mblnr FROM mseg AS m INNER JOIN mkpf AS h
  ON h~mblnr = m~mblnr AND h~mjahr = m~mjahr
  INTO posted WHERE m~matnr = 'SRAH6I' AND m~charg = '0033870042'
    AND m~werks = '2000' AND m~lgort = '2302' AND m~bwart = '561'
    AND h~bktxt = 'UJI COA JRPREV NON-TTA'.
IF posted IS NOT INITIAL.
  WRITE: / 'EXISTING 561', posted.
  RETURN.
ENDIF.
SELECT SINGLE clabs INTO stock FROM mchb WHERE matnr = 'SRAH6I'
  AND charg = '0033870042' AND werks = '2000' AND lgort = '2302'.
IF stock > 0. WRITE: / 'STOP: stok berubah', stock. RETURN. ENDIF.
lh-pstng_date = sy-datum.
lh-doc_date = sy-datum.
lh-header_txt = 'UJI COA JRPREV NON-TTA'.
li-material = 'SRAH6I'.
li-plant = '2000'.
li-stge_loc = '2302'.
li-batch = '0033870042'.
li-move_type = '561'.
li-entry_qnt = '0.5'.
li-entry_uom = 'KG'.
APPEND li TO items.
CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
  EXPORTING goodsmvt_header = lh goodsmvt_code = '05'
  IMPORTING goodsmvt_headret = doc
  TABLES goodsmvt_item = items return = msgs.
LOOP AT msgs INTO ret.
  WRITE: / ret-type, ret-id, ret-number, ret-message.
  IF ret-type CA 'EAX'. errors = 'X'. ENDIF.
ENDLOOP.
IF errors IS INITIAL AND doc-mat_doc IS NOT INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE: / 'COMMIT 561', doc-mat_doc, doc-doc_year.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
