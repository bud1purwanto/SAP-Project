REPORT zcoa_tta_down.
DATA: jr TYPE mch1-charg, gi TYPE aufm, gr TYPE aufm,
      p TYPE afpo, b TYPE mch1, d TYPE lips, mt TYPE mseg,
      s TYPE mchb-clabs, sr TYPE mseg,
      jrs TYPE STANDARD TABLE OF mch1-charg.
APPEND '0000408486' TO jrs. APPEND '0000408485' TO jrs.
APPEND '0000408480' TO jrs. APPEND '0000401980' TO jrs.
APPEND '0000402303' TO jrs. APPEND '0000401979' TO jrs.
LOOP AT jrs INTO jr.
  WRITE: / 'JR', jr.
  SELECT * FROM aufm INTO gi WHERE charg = jr
    AND bwart = '261' AND werks LIKE 'TTA%'.
    SELECT * FROM afpo INTO p WHERE aufnr = gi-aufnr.
      SELECT * FROM aufm INTO gr
        WHERE aufnr = p-mill_oc_aufnr_u AND bwart = '101'.
        IF gr-matnr(2) <> 'SR'. CONTINUE. ENDIF.
        WRITE: / 'SR TTA', gr-matnr, gr-charg, gr-werks.
        SELECT * FROM mch1 INTO b WHERE licha = gr-charg.
          IF b-charg(1) <> '9'. CONTINUE. ENDIF.
          CLEAR s.
          SELECT SUM( clabs ) INTO s FROM mchb
            WHERE matnr = b-matnr AND charg = b-charg.
          WRITE: / 'TRIAS', b-matnr, b-charg, s.
          SELECT * FROM lips INTO d WHERE matnr = b-matnr
                                           AND charg = b-charg.
            WRITE: / 'DO', d-vbeln, d-posnr.
          ENDSELECT.
        ENDSELECT.
        SELECT * FROM mseg INTO sr WHERE charg = gr-charg
          AND bwart IN ('601', '543') AND smbln = space.
          WRITE: / 'TTA MOV', sr-bwart, sr-mblnr, sr-mjahr.
          IF sr-bwart <> '543'. CONTINUE. ENDIF.
          SELECT * FROM mseg INTO mt WHERE mblnr = sr-mblnr
            AND mjahr = sr-mjahr AND bwart = '101'
            AND matnr LIKE 'SR%'.
            WRITE: / 'SUBCON GR', mt-matnr, mt-charg, mt-werks.
          ENDSELECT.
        ENDSELECT.
      ENDSELECT.
    ENDSELECT.
  ENDSELECT.
ENDLOOP.
