REPORT zcoa_post_fixture2.
PARAMETERS: p_step TYPE c DEFAULT 'G', p_write TYPE c DEFAULT space.
DATA: src1 TYPE aufnr, src2 TYPE aufnr, comb TYPE aufnr,
      jr TYPE matnr, jr_batch TYPE charg_d, jr_lg TYPE lgort_d,
      header TYPE bapi2017_gm_head_01, code TYPE bapi2017_gm_code,
      doc TYPE bapi2017_gm_head_ret,
      items TYPE TABLE OF bapi2017_gm_item_create WITH HEADER LINE,
      messages TYPE TABLE OF bapiret2 WITH HEADER LINE,
      batches TYPE TABLE OF charg_d WITH HEADER LINE,
      failed TYPE c, test TYPE c, n TYPE i,
      existing TYPE mseg-mblnr.
CASE sy-host.
  WHEN 'eccdevlinux'. src1 = 'P29000981402'. src2 = 'P29000981403'.
    jr = 'JRABRI'. jr_batch = '0000103415'. jr_lg = '2P01'.
  WHEN 'trsteccdev'. src1 = 'P26000981402'. src2 = 'P26000981403'.
    jr = 'JRACBI'. jr_batch = '0000406861'. jr_lg = 'D010'.
  WHEN OTHERS. WRITE / 'Unexpected host'. RETURN.
ENDCASE.
SELECT SINGLE aufnr INTO comb FROM afpo WHERE mill_oc_aufnr_u = src1.
IF comb IS INITIAL. WRITE / 'Missing combined'. RETURN. ENDIF.
header-pstng_date = sy-datum. header-doc_date = sy-datum.
header-header_txt = comb.
IF p_step = 'G'.
  SELECT SINGLE mblnr INTO existing FROM mseg
    WHERE aufnr = comb AND bwart = '261' AND charg = jr_batch.
  IF existing IS NOT INITIAL.
    WRITE: / 'GI exists', existing. RETURN.
  ENDIF.
  code-gm_code = '03'.
  items-material = jr. items-batch = jr_batch.
  items-plant = '2000'. items-stge_loc = jr_lg.
  items-move_type = '261'. items-entry_qnt = '4'.
  items-entry_uom = 'KG'. items-orderid = comb.
  APPEND items.
ELSEIF p_step = 'R'.
  SELECT SINGLE mblnr INTO existing FROM mseg
    WHERE aufnr = src1 AND bwart = '101'.
  IF existing IS NOT INITIAL.
    WRITE: / 'GR exists', existing. RETURN.
  ENDIF.
  code-gm_code = '02'.
  DEFINE gr.
    REFRESH batches.
    SELECT charg INTO TABLE batches FROM mch1
      WHERE matnr = 'SRAABI' AND licha = &1.
    SORT batches.
    LOOP AT batches.
      CLEAR items.
      items-material = 'SRAABI'. items-batch = batches.
      items-plant = '2000'. items-stge_loc = '2302'.
      items-move_type = '101'. items-mvt_ind = 'F'.
      items-entry_qnt = '1'. items-entry_uom = 'KG'.
      items-orderid = &1. APPEND items.
    ENDLOOP.
  END-OF-DEFINITION.
  gr src1. gr src2.
  DESCRIBE TABLE items LINES n.
  IF n <> 4.
    WRITE: / 'Expected 4 rolls, found', n. RETURN.
  ENDIF.
ELSE. RETURN.
ENDIF.
IF p_write IS INITIAL. test = 'X'. ENDIF.
CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
  EXPORTING goodsmvt_header = header goodsmvt_code = code
            testrun = test
  IMPORTING goodsmvt_headret = doc
  TABLES goodsmvt_item = items return = messages.
LOOP AT messages.
  WRITE: / messages-type, messages-id, messages-number,
           messages-message(80).
  IF messages-type CA 'AEX'. failed = 'X'. ENDIF.
ENDLOOP.
IF test IS INITIAL AND failed IS INITIAL
    AND doc-mat_doc IS NOT INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE: / 'COMMIT DOC', doc-mat_doc, doc-doc_year, comb.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  IF failed IS INITIAL. WRITE / 'TEST PASS'. ENDIF.
ENDIF.
