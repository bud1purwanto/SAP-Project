REPORT zcoa_verify_b.
DATA: sono TYPE vbak-vbeln, d TYPE lips, m TYPE mchb,
      doc TYPE vbeln_vl, h TYPE likp, st TYPE vbuk, z TYPE zmap_coa.
SELECT SINGLE vbeln INTO sono FROM vbak
  WHERE bstnk = 'COA JRPREV B 20261221'.
WRITE: / 'SO', sono.
IF sono IS INITIAL. RETURN. ENDIF.
SELECT SINGLE vbeln INTO doc FROM lips WHERE vgbel = sono.
SELECT SINGLE * FROM likp INTO h WHERE vbeln = doc.
SELECT SINGLE * FROM vbuk INTO st WHERE vbeln = doc.
WRITE: / 'DO', doc, h-kunag, st-wbstk.
SELECT * FROM lips INTO d WHERE vbeln = doc.
  WRITE: / d-posnr, d-uecha, d-pstyv, d-charg, d-lgort, d-lfimg.
ENDSELECT.
SELECT * FROM mchb INTO m WHERE matnr = 'SRAH6I'
  AND charg IN ('0033870040','0033870042')
  AND werks = '2000' AND lgort = '2302'.
  WRITE: / 'STOCK', m-charg, m-clabs.
ENDSELECT.
SELECT * FROM zmap_coa INTO z WHERE matnr = 'SRAH6I'
  AND kunnr = h-kunag.
  WRITE: / 'MAP', z-mic, z-mapping.
ENDSELECT.
