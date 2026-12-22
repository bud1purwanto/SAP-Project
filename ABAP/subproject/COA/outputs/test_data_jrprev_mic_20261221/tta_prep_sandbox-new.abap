REPORT zcoa_prep.
DATA: h TYPE bapi2017_gm_head_01, c TYPE bapi2017_gm_code,
      doc TYPE bapi2017_gm_head_ret,
      it TYPE TABLE OF bapi2017_gm_item_create WITH HEADER LINE,
      ms TYPE TABLE OF bapiret2 WITH HEADER LINE,
      b TYPE mchb, f TYPE c, lp TYPE lips,
      vk TYPE vbkok, vp TYPE TABLE OF vbpok WITH HEADER LINE,
      pr TYPE TABLE OF prott WITH HEADER LINE, v TYPE vbuk.
SELECT * FROM mchb INTO b WHERE matnr = 'SRCZCI' AND werks = 'TTA2'
  AND lgort = '2306' AND clabs > 0
  AND charg IN ('0000411105','0000411106').
  it-material = 'SRCZCI'. it-plant = 'TTA2'. it-stge_loc = '2306'.
  it-batch = b-charg. it-move_type = '311'. it-move_stloc = '2813'.
  it-move_batch = b-charg. it-entry_qnt = b-clabs.
  it-entry_uom = 'KG'. APPEND it.
ENDSELECT.
IF it[] IS NOT INITIAL.
  h-pstng_date = '20280831'. h-doc_date = '20280831'. c-gm_code = '04'.
  h-header_txt = 'UJI COA JRPREV TTA'.
  CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
    EXPORTING goodsmvt_header = h goodsmvt_code = c
    IMPORTING goodsmvt_headret = doc
    TABLES goodsmvt_item = it return = ms.
  LOOP AT ms. WRITE: / ms-type, ms-id, ms-number, ms-message(80).
    IF ms-type CA 'AEX'. f = 'X'. ENDIF.
  ENDLOOP.
  IF f IS INITIAL.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
    WRITE: / '311', doc-mat_doc, doc-doc_year.
  ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'. RETURN.
  ENDIF.
ENDIF.
vk-vbeln_vl = '0085005000'. vk-route = '103016'.
SELECT * FROM lips INTO lp WHERE vbeln = '0085005000'
  AND charg <> space.
  vp-vbeln_vl = lp-vbeln. vp-posnr_vl = lp-posnr.
  vp-vbeln = lp-vbeln. vp-posnn = lp-posnr. vp-matnr = lp-matnr.
  vp-charg = lp-charg. vp-werks = lp-werks. vp-lgort = lp-lgort.
  vp-pikmg = lp-lfimg. vp-lfimg = lp-lfimg. vp-meins = lp-meins.
  vp-vrkme = lp-vrkme. vp-umvkz = 1. vp-umvkn = 1.
  APPEND vp.
ENDSELECT.
CALL FUNCTION 'WS_DELIVERY_UPDATE'
  EXPORTING vbkok_wa = vk synchron = 'X' delivery = '0085005000'
            update_picking = 'X' commit = 'X'
  TABLES vbpok_tab = vp prot = pr
  EXCEPTIONS OTHERS = 1.
WRITE: / 'PICK', sy-subrc.
LOOP AT pr. WRITE: / pr-msgty, pr-msgid, pr-msgno, pr-msgv1. ENDLOOP.
COMMIT WORK AND WAIT.
SELECT SINGLE * FROM vbuk INTO v WHERE vbeln = '0085005000'.
WRITE: / 'STAT', v-kostk, v-wbstk, v-uvall, v-uvk01.
