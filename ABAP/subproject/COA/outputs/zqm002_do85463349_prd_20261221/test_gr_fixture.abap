REPORT zcoa_post_fixture.
PARAMETERS: p_step TYPE c DEFAULT 'R', p_write TYPE c DEFAULT space.
DATA: source TYPE aufnr, combined TYPE aufnr, jr TYPE matnr,
      jr_batch TYPE charg_d, sr TYPE matnr VALUE 'SRAABI',
      header TYPE bapi2017_gm_head_01, code TYPE bapi2017_gm_code,
      doc TYPE bapi2017_gm_head_ret,
      items TYPE TABLE OF bapi2017_gm_item_create WITH HEADER LINE,
      messages TYPE TABLE OF bapiret2 WITH HEADER LINE,
      batches TYPE TABLE OF charg_d WITH HEADER LINE,
      failed TYPE c, test TYPE c, n TYPE i,
      existing TYPE mseg-mblnr.
CASE sy-host.
  WHEN 'eccdevlinux'.
    source = 'P29000981401'.
    combined = '100000069413'.
    jr = 'JRAADI'. jr_batch = '0000367603'.
  WHEN 'trsteccdev'.
    source = 'P26000981401'.
    combined = '100000073823'.
    jr = 'JRACBI'. jr_batch = '0000406863'.
  WHEN OTHERS.
    WRITE / 'Unexpected host'. RETURN.
ENDCASE.
header-pstng_date = sy-datum.
header-doc_date = sy-datum.
header-header_txt = combined.
IF p_step = 'G'.
  SELECT SINGLE mblnr INTO existing FROM mseg
    WHERE aufnr = combined AND bwart = '261' AND charg = jr_batch.
  IF existing IS NOT INITIAL.
    WRITE: / 'GI exists', existing. RETURN.
  ENDIF.
  code-gm_code = '03'.
  items-material = jr. items-batch = jr_batch.
  items-plant = '2000'. items-stge_loc = 'D010'.
  items-move_type = '261'. items-entry_qnt = '3'.
  items-entry_uom = 'KG'. items-orderid = combined.
  APPEND items.
ELSEIF p_step = 'R'.
  SELECT SINGLE mblnr INTO existing FROM mseg
    WHERE aufnr = source AND bwart = '101'.
  IF existing IS NOT INITIAL.
    WRITE: / 'GR exists', existing. RETURN.
  ENDIF.
  SELECT charg INTO TABLE batches FROM mch1
    WHERE matnr = sr AND licha = source.
  DESCRIBE TABLE batches LINES n.
  IF n <> 3. WRITE: / 'Expected three batches, found', n. RETURN. ENDIF.
  SORT batches.
  code-gm_code = '02'.
  LOOP AT batches.
    CLEAR items.
    items-material = sr. items-batch = batches.
    items-plant = '2000'. items-stge_loc = '2302'.
    items-move_type = '101'. items-mvt_ind = 'F'.
    items-entry_qnt = '1'. items-entry_uom = 'KG'.
    items-orderid = source.
    APPEND items.
  ENDLOOP.
ELSE.
  WRITE / 'Unexpected operation'. RETURN.
ENDIF.
IF p_write IS INITIAL. test = 'X'. ENDIF.
CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
  EXPORTING goodsmvt_header = header goodsmvt_code = code testrun = test
  IMPORTING goodsmvt_headret = doc
  TABLES goodsmvt_item = items return = messages.
LOOP AT messages.
  WRITE: / messages-type, messages-id, messages-number,
           / messages-message.
  IF messages-type CA 'AEX'. failed = 'X'. ENDIF.
ENDLOOP.
IF test IS INITIAL AND failed IS INITIAL
    AND doc-mat_doc IS NOT INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE: / 'COMMIT DOC', doc-mat_doc, doc-doc_year.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  IF failed IS INITIAL. WRITE / 'TEST PASS'. ENDIF.
ENDIF.
