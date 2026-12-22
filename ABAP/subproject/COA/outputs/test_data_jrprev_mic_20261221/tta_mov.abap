REPORT zcoa_ttamov.
* GI 261 JR + GR 101 SR TTA
DATA: src TYPE aufnr, comb TYPE aufnr, jr TYPE charg_d, d TYPE d,
      h TYPE bapi2017_gm_head_01, c TYPE bapi2017_gm_code,
      doc TYPE bapi2017_gm_head_ret,
      it TYPE TABLE OF bapi2017_gm_item_create WITH HEADER LINE,
      ms TYPE TABLE OF bapiret2 WITH HEADER LINE,
      bs TYPE TABLE OF charg_d WITH HEADER LINE,
      f TYPE c, ex TYPE mseg-mblnr, n TYPE i.
CASE sy-host.
  WHEN 'eccdevlinux'. src = 'E29000981401'.
    jr = '0000411103'. d = '20280831'.
  WHEN 'trsteccdev'. src = 'E26000981401'.
    jr = '0000407696'. d = '20261222'.
  WHEN OTHERS. RETURN.
ENDCASE.
SELECT SINGLE aufnr INTO comb FROM afpo WHERE mill_oc_aufnr_u = src.
IF comb IS INITIAL. comb = src. ENDIF.
h-pstng_date = d. h-doc_date = d. h-header_txt = comb.
DEFINE post.
  refresh ms. clear: f, doc.
  call function 'BAPI_GOODSMVT_CREATE'
    exporting goodsmvt_header = h goodsmvt_code = c
    importing goodsmvt_headret = doc
    tables goodsmvt_item = it return = ms.
  loop at ms.
    write: / ms-type, ms-id, ms-number, ms-message(80).
    if ms-type ca 'AEX'. f = 'X'. endif.
  endloop.
  if f is initial and doc-mat_doc is not initial.
    call function 'BAPI_TRANSACTION_COMMIT' exporting wait = 'X'.
    write: / 'COMMIT', &1, doc-mat_doc, doc-doc_year, comb.
  else.
    call function 'BAPI_TRANSACTION_ROLLBACK'.
    return.
  endif.
END-OF-DEFINITION.
SELECT SINGLE mblnr INTO ex FROM mseg WHERE aufnr = comb
  AND bwart = '261' AND charg = jr.
IF ex IS NOT INITIAL. WRITE: / 'GI exists', ex. ELSE.
  c-gm_code = '03'.
  it-material = 'JRCZCI'. it-batch = jr. it-plant = 'TTA2'.
  it-stge_loc = 'Z100'. it-move_type = '261'. it-entry_qnt = 1.
  it-entry_uom = 'KG'. it-orderid = comb. APPEND it.
  post 'GI261'.
ENDIF.
CLEAR ex.
SELECT SINGLE mblnr INTO ex FROM mseg WHERE aufnr = src
  AND bwart = '101'.
IF ex IS NOT INITIAL. WRITE: / 'GR exists', ex. RETURN. ENDIF.
REFRESH it. c-gm_code = '02'.
SELECT charg INTO TABLE bs FROM mch1 WHERE matnr = 'SRCZCI'
  AND licha = src.
SORT bs. DESCRIBE TABLE bs LINES n.
IF n <> 2. WRITE: / 'batch', n. RETURN. ENDIF.
LOOP AT bs.
  CLEAR it. it-material = 'SRCZCI'. it-batch = bs.
  it-plant = 'TTA2'. it-stge_loc = '2306'. it-move_type = '101'.
  it-mvt_ind = 'F'. it-entry_qnt = '0.5'. it-entry_uom = 'KG'.
  it-orderid = src. APPEND it.
ENDLOOP.
post 'GR101'.
