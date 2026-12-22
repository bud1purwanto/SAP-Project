REPORT zcoa_prep.
DATA: h TYPE bapi2017_gm_head_01, c TYPE bapi2017_gm_code,
      doc TYPE bapi2017_gm_head_ret,
      it TYPE TABLE OF bapi2017_gm_item_create WITH HEADER LINE,
      ms TYPE TABLE OF bapiret2 WITH HEADER LINE,
      b TYPE mchb, f TYPE c, lp TYPE lips,
      vk TYPE vbkok, vp TYPE TABLE OF vbpok WITH HEADER LINE,
      pr TYPE TABLE OF prott WITH HEADER LINE, v TYPE vbuk.
vk-vbeln_vl = '0085005001'. vk-route = '103016'.
SELECT * FROM lips INTO lp WHERE vbeln = '0085005001'
  AND charg <> space.
  vp-vbeln_vl = lp-vbeln. vp-posnr_vl = lp-posnr.
  vp-vbeln = lp-vbeln. vp-posnn = lp-posnr. vp-matnr = lp-matnr.
  vp-charg = lp-charg. vp-werks = lp-werks. vp-lgort = lp-lgort.
  vp-pikmg = lp-lfimg. vp-lfimg = lp-lfimg. vp-meins = lp-meins.
  vp-vrkme = lp-vrkme. vp-umvkz = 1. vp-umvkn = 1.
  APPEND vp.
ENDSELECT.
CALL FUNCTION 'WS_DELIVERY_UPDATE'
  EXPORTING vbkok_wa = vk synchron = 'X' delivery = '0085005001'
            update_picking = 'X' commit = 'X'
  TABLES vbpok_tab = vp prot = pr
  EXCEPTIONS OTHERS = 1.
WRITE: / 'PICK', sy-subrc.
LOOP AT pr. WRITE: / pr-msgty, pr-msgid, pr-msgno, pr-msgv1. ENDLOOP.
COMMIT WORK AND WAIT.
SELECT SINGLE * FROM vbuk INTO v WHERE vbeln = '0085005001'.
WRITE: / 'STAT', v-kostk, v-wbstk, v-uvall, v-uvk01.
