REPORT zcoa_grpo.
* Stok awal 561: SRCBUO, vendor batch = batch SR TTA
PARAMETERS p_t TYPE c DEFAULT ' '.
DATA: h TYPE bapi2017_gm_head_01, c TYPE bapi2017_gm_code,
      doc TYPE bapi2017_gm_head_ret, e TYPE c, po TYPE ebeln,
      it TYPE TABLE OF bapi2017_gm_item_create WITH HEADER LINE,
      ms TYPE TABLE OF bapiret2 WITH HEADER LINE, m TYPE mseg,
      b TYPE mch1, n TYPE i, k TYPE ekko.
SELECT COUNT( * ) INTO n FROM mch1 WHERE matnr = 'SRCBUO'
  AND licha IN ('0000411105','0000411106').
IF n > 0. WRITE / 'BATCH ADA'. RETURN. ENDIF.
DEFINE itm.
  clear it. it-material = 'SRCBUO'. it-plant = '2000'.
  it-stge_loc = '2804'. it-move_type = '561'.
  it-entry_qnt = '0.5'.
  it-entry_uom = 'KG'. it-vendrbatch = &1. append it.
END-OF-DEFINITION.
itm '0000411105'.
itm '0000411106'.
h-pstng_date = sy-datum. h-doc_date = sy-datum.
h-ref_doc_no = 'COAJRPREV'. h-header_txt = 'UJI COA JRPREV TTA'.
c-gm_code = '05'.
CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
  EXPORTING goodsmvt_header = h goodsmvt_code = c testrun = p_t
  IMPORTING goodsmvt_headret = doc
  TABLES goodsmvt_item = it return = ms.
LOOP AT ms. WRITE: / ms-type, ms-id, ms-number, ms-message(90).
  IF ms-type CA 'AEX'. e = 'X'. ENDIF.
ENDLOOP.
IF p_t IS INITIAL AND e IS INITIAL AND doc-mat_doc IS NOT INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE: / 'COMMIT 561', doc-mat_doc, doc-doc_year.
  SELECT * FROM mseg INTO m WHERE mblnr = doc-mat_doc
    AND mjahr = doc-doc_year.
    SELECT SINGLE * FROM mch1 INTO b WHERE matnr = m-matnr
      AND charg = m-charg.
    WRITE: / m-bwart, m-charg, m-lgort, m-insmk, b-licha.
  ENDSELECT.
ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
