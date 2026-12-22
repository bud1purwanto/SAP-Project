REPORT zcoa_xmov.
* GI 261 SRCBUO + GR 101 SRCBUX 9000* + klasifikasi Z3
DATA: h TYPE bapi2017_gm_head_01, c TYPE bapi2017_gm_code,
      doc TYPE bapi2017_gm_head_ret, f TYPE c, n TYPE i, i TYPE i,
      it TYPE TABLE OF bapi2017_gm_item_create WITH HEADER LINE,
      ms TYPE TABLE OF bapiret2 WITH HEADER LINE,
      lt_n TYPE TABLE OF bapi1003_alloc_values_num WITH HEADER LINE,
      lt_c TYPE TABLE OF bapi1003_alloc_values_char WITH HEADER LINE,
      lt_u TYPE TABLE OF bapi1003_alloc_values_curr WITH HEADER LINE,
      cl TYPE TABLE OF bapi1003_alloc_list WITH HEADER LINE,
      cn TYPE bapi1003_key-classnum VALUE 'ZZSRBOPET',
      lv_k TYPE bapi1003_key-object, m TYPE ausp-atwrt,
      p TYPE ausp-atwrt, r TYPE ausp-atwrt, li TYPE mch1-licha,
      o1 TYPE aufnr, o2 TYPE aufnr, au TYPE aufnr, b TYPE mch1,
      x TYPE charg_d, bs TYPE TABLE OF mch1.
DEFINE ch.
  clear lt_c. lt_c-charact = &1.
  lt_c-value_char = &2. lt_c-value_neutral = &2. append lt_c.
END-OF-DEFINITION.
DEFINE post.
  refresh ms. clear: f, doc.
  h-pstng_date = sy-datum. h-doc_date = sy-datum.
  h-header_txt = 'One Step'.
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
    write: / 'COMMIT', &1, doc-mat_doc, doc-doc_year.
  else.
    call function 'BAPI_TRANSACTION_ROLLBACK'. return.
  endif.
END-OF-DEFINITION.
CASE sy-host.
  WHEN 'trsteccdev'. m = '096'.
    o1 = '100000073828'. o2 = '100000073829'.
    SELECT * FROM mch1 INTO TABLE bs WHERE matnr = 'SRCBUO'
      AND licha IN ('0000407698','0000407699').
  WHEN 'eccdevlinux'. m = '088'.
    o1 = '100000069417'. o2 = '100000069418'.
    SELECT * FROM mch1 INTO TABLE bs WHERE matnr = 'SRCBUO'
      AND licha IN ('0000411105','0000411106').
  WHEN OTHERS. RETURN.
ENDCASE.
SORT bs BY licha.
LOOP AT bs INTO b.
  i = sy-tabix.
  IF i = 1. au = o1. p = '01'. ELSE. au = o2. p = '02'. ENDIF.
  CONCATENATE '9000' b-licha+4(6) INTO x.
  SELECT COUNT( * ) INTO n FROM mseg WHERE matnr = 'SRCBUX'
    AND charg = x AND bwart = '101'.
  IF n > 0. WRITE: / 'GR ADA', x. CONTINUE. ENDIF.
  SELECT COUNT( * ) INTO n FROM mseg WHERE aufnr = au
    AND bwart = '261'.
  IF n = 0.
  REFRESH it. CLEAR it. c-gm_code = '03'.
  it-material = 'SRCBUO'. it-batch = b-charg. it-plant = '2000'.
  it-stge_loc = '2804'. it-move_type = '261'.
  it-entry_qnt = '0.5'. it-entry_uom = 'KG'. it-orderid = au.
  APPEND it.
  post 'GI261'.
  ENDIF.
  REFRESH ms. CLEAR f.
  SELECT COUNT( * ) INTO n FROM mcha WHERE matnr = 'SRCBUX'
    AND charg = x AND werks = '2000'.
  IF n = 0.
  CALL FUNCTION 'BAPI_BATCH_CREATE'
    EXPORTING material = 'SRCBUX' batch = x plant = '2000'
    TABLES return = ms.
  LOOP AT ms WHERE type CA 'EA'. f = 'X'.
    WRITE: / ms-type, ms-id, ms-number, ms-message(60).
  ENDLOOP.
  IF f = 'X'. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'. RETURN.
  ENDIF.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  ENDIF.
  WAIT UP TO 2 SECONDS.
  REFRESH it. CLEAR it. c-gm_code = '02'.
  it-material = 'SRCBUX'. it-batch = x. it-plant = '2000'.
  it-stge_loc = '2804'. it-move_type = '101'. it-mvt_ind = 'F'.
  it-entry_qnt = '0.5'. it-entry_uom = 'KG'. it-orderid = au.
  APPEND it.
  post 'GR101'.
  WRITE: x.
  CONCATENATE 'Z3 CZC' m '982 9K 03' p INTO r SEPARATED BY space.
  lv_k = 'SRCBUX'. lv_k+18(10) = x.
  REFRESH: lt_c, lt_n, ms. CLEAR f.
  ch 'ZZCODE' 'CBU'.
  ch 'ZZINSIDE' 'CO'.
  ch 'ZZOUTSIDE' 'NO'.
  ch 'ZZTREATMENT' 'CONO'.
  ch 'ZZGRADE' '9K'.
  ch 'ZZCRITERIA' '1'.
  ch 'ZZCORE' '3'.
  ch 'ZZDERIVATIVEMS' '03'.
  ch 'ZZPOSITIONMS' p.
  ch 'ZZLABEL' 'SB01'.
  ch 'ZZPACKING' 'SP'.
  ch 'ZZPRODLINE' 'Z3'.
  ch 'ZZMONTHYEAR' m.
  ch 'ZZSEQUENCENBR' '982'.
  ch 'ZZNOMORROLL' r.
  CLEAR lt_n. lt_n-charact = 'ZZLENGTH'.
  lt_n-value_from = 10000. APPEND lt_n.
  CLEAR lt_n. lt_n-charact = 'ZZWIDTH'.
  lt_n-value_from = 2400. APPEND lt_n.
  CALL FUNCTION 'BAPI_OBJCL_CHANGE'
    EXPORTING objectkey = lv_k objecttable = 'MCH1'
              classnum = cn classtype = '023'
    TABLES allocvaluesnumnew = lt_n allocvaluescharnew = lt_c
           allocvaluescurrnew = lt_u return = ms.
  LOOP AT ms WHERE type CA 'EAS'.
    WRITE: / ms-type, ms-number, ms-message(60).
    IF ms-type CA 'EA'. f = 'X'. ENDIF.
  ENDLOOP.
  IF f IS INITIAL.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
    WRITE: / 'KLAS', x, r.
  ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  ENDIF.
ENDLOOP.
