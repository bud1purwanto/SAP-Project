REPORT zcoa_candidate_b.
DATA: lm TYPE zmap_coa,
      lr TYPE qamr, lv TYPE qamv, li TYPE bapi2017_gm_item_create,
      lh TYPE bapi2017_gm_head_01, ret TYPE bapiret2,
      items TYPE TABLE OF bapi2017_gm_item_create,
      msgs TYPE TABLE OF bapiret2.
SELECT * FROM zmap_coa INTO lm WHERE matnr = 'SRAH6I'.
  WRITE: / 'MAP', lm-kunnr, lm-mic, lm-mapping.
ENDSELECT.
SELECT * FROM qamv INTO lv WHERE prueflos = '040001070007'
    AND verwmerkm LIKE 'PAH6%'.
  CLEAR lr.
  SELECT SINGLE * FROM qamr INTO lr
    WHERE prueflos = lv-prueflos AND vorglfnr = lv-vorglfnr
      AND merknr = lv-merknr.
  WRITE: / 'MIC', lv-verwmerkm, lr-anzwertg, lr-mittelwert.
ENDSELECT.
lh-pstng_date = sy-datum.
lh-doc_date = sy-datum.
lh-header_txt = 'UJI COA JRPREV NON-TTA'.
li-material = 'SRAH6I'.
li-plant = '2000'.
li-stge_loc = '2302'.
li-batch = '0033870040'.
li-move_type = '561'.
li-entry_qnt = '1'.
li-entry_uom = 'KG'.
APPEND li TO items.
CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
  EXPORTING goodsmvt_header = lh goodsmvt_code = '05'
            testrun = 'X'
  TABLES goodsmvt_item = items return = msgs.
LOOP AT msgs INTO ret.
  WRITE: / ret-type, ret-id, ret-number, ret-message.
ENDLOOP.
WRITE: / 'SIMULASI 561 SELESAI'.
CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
