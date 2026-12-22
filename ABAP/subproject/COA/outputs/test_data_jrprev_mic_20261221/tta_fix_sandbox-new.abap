REPORT zcoa_fix.
DATA: lp TYPE lips, l TYPE likp, v TYPE vbuk, vk TYPE vbkok,
      vp TYPE TABLE OF vbpok WITH HEADER LINE,
      pr TYPE TABLE OF prott WITH HEADER LINE, n TYPE i.
* HID buatan uji: hanya bila isinya dua roll uji
SELECT SINGLE * FROM likp INTO l WHERE vbeln = '0140000133'
  AND lfart = 'HID' AND ernam = sy-uname.
IF sy-subrc = 0.
  SELECT COUNT( * ) INTO n FROM lips WHERE vbeln = '0140000133'
    AND NOT charg IN ('0000411105','0000411106').
  IF n <> 0. WRITE / 'HID isi lain'. RETURN. ENDIF.
  vk-vbeln_vl = '0140000133'. vk-likp_del = 'X'.
  CALL FUNCTION 'WS_DELIVERY_UPDATE'
    EXPORTING vbkok_wa = vk synchron = 'X' delivery = '0140000133'
              commit = 'X'
    TABLES vbpok_tab = vp prot = pr EXCEPTIONS OTHERS = 1.
  WRITE: / 'DEL HID', sy-subrc.
  LOOP AT pr. WRITE: / pr-msgty, pr-msgid, pr-msgno. ENDLOOP.
ENDIF.
DO 2 TIMES.
  CLEAR vk. REFRESH: vp, pr. vk-vbeln_vl = '0085005000'.
  SELECT * FROM lips INTO lp WHERE vbeln = '0085005000'
    AND charg <> space.
    CLEAR vp.
    vp-vbeln_vl = lp-vbeln. vp-posnr_vl = lp-posnr.
    vp-vbeln = lp-vbeln. vp-posnn = lp-posnr. vp-matnr = lp-matnr.
    vp-charg = lp-charg. vp-werks = lp-werks.
    vp-meins = lp-meins. vp-vrkme = lp-vrkme.
    vp-umvkz = 1. vp-umvkn = 1. vp-lfimg = lp-lfimg.
    vp-lgort = '2306'. vp-kzlgo = 'X'.
    IF sy-index = 2. vp-pikmg = lp-lfimg. ENDIF.
    APPEND vp.
  ENDSELECT.
  CALL FUNCTION 'WS_DELIVERY_UPDATE'
    EXPORTING vbkok_wa = vk synchron = 'X' delivery = '0085005000'
              update_picking = 'X' commit = 'X'
    TABLES vbpok_tab = vp prot = pr EXCEPTIONS OTHERS = 1.
  WRITE: / 'UPD', sy-index, sy-subrc.
  LOOP AT pr. WRITE: / pr-msgty, pr-msgid, pr-msgno, pr-msgv1.
  ENDLOOP.
  COMMIT WORK AND WAIT.
  IF sy-index = 2. EXIT. ENDIF.
ENDDO.
SELECT * FROM lips INTO lp WHERE vbeln IN ('0085005000','0140000133').
  WRITE: / lp-vbeln, lp-posnr, lp-charg, lp-lgort, lp-lfimg.
ENDSELECT.
SELECT SINGLE * FROM vbuk INTO v WHERE vbeln = '0085005000'.
WRITE: / 'STAT', v-kostk, v-wbstk, v-uvall, v-uvk01.
