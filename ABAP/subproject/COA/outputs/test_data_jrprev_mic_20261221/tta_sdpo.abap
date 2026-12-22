REPORT zcoa_sdpo.
DATA: m TYPE mchb, k TYPE t001k, w TYPE marv, a TYPE vbak, i TYPE vbap,
      n TYPE i, v TYPE vbpa, d TYPE vbkd, e TYPE ekko, p TYPE ekpo,
      l TYPE lips, q TYPE qals, c TYPE konv, g TYPE mseg, s TYPE mbew,
      kn TYPE knvv, mv TYPE mvke, u TYPE vbup, ek TYPE eket.
SELECT * FROM mchb INTO m WHERE matnr = 'SRCZCI' AND ersda >=
  '20261222'.
  WRITE: / 'STK', m-werks, m-lgort, m-charg, m-clabs, m-cinsm.
  SELECT * FROM qals INTO q WHERE charg = m-charg.
    WRITE: / ' LOT', q-prueflos, q-art.
  ENDSELECT.
ENDSELECT.
SELECT * FROM t001k INTO k WHERE bwkey IN ('2000','TTA2').
  SELECT SINGLE * FROM marv INTO w WHERE bukrs = k-bukrs.
  WRITE: / 'BUK', k-bwkey, k-bukrs, w-lfgja, w-lfmon, w-vmmon.
ENDSELECT.
SELECT * FROM mvke INTO mv WHERE matnr IN ('SRCZCI','SRCBUX')
  AND vkorg IN ('1701','1000').
  WRITE: / 'MVKE', mv-matnr, mv-vkorg, mv-vtweg, mv-vmsta, mv-mtpos.
ENDSELECT.
SELECT * FROM vbap INTO i WHERE matnr LIKE 'SR%I' AND werks = 'TTA2'
  ORDER BY vbeln DESCENDING.
  SELECT SINGLE * FROM vbak INTO a WHERE vbeln = i-vbeln.
  IF a-vkorg <> '1701'. CONTINUE. ENDIF.
  n = n + 1. IF n > 4. EXIT. ENDIF.
  SELECT SINGLE * FROM vbup INTO u WHERE vbeln = i-vbeln
    AND posnr = i-posnr.
  WRITE: / 'SO', i-vbeln, a-auart, a-vtweg, a-spart, a-kunnr, a-vkbur,
    i-matnr, i-pstyv, i-cuobj, a-waerk, i-netpr, u-lfsta, i-lgort.
  SELECT SINGLE * FROM vbkd INTO d WHERE vbeln = i-vbeln.
  WRITE: / '   ', d-zterm, d-inco1, d-bstkd.
  SELECT * FROM konv INTO c WHERE knumv = a-knumv AND kposn = i-posnr.
    WRITE: / '   K', c-kschl, c-kbetr, c-waers.
  ENDSELECT.
ENDSELECT.
CLEAR n.
SELECT * FROM ekpo INTO p WHERE matnr IN ('SRCBUO','SRRAAO')
  AND bukrs <> space ORDER BY ebeln DESCENDING ebelp.
  SELECT SINGLE * FROM ekko INTO e WHERE ebeln = p-ebeln.
  IF e-bsart <> 'PO21' OR e-lifnr <> '2132000001'. CONTINUE. ENDIF.
  n = n + 1. IF n > 2. EXIT. ENDIF.
  SELECT SINGLE * FROM eket INTO ek WHERE ebeln = p-ebeln.
  WRITE: / 'PO', p-ebeln, p-ebelp, e-ekorg, e-ekgrp, e-bukrs, e-waers,
    e-zterm, p-matnr, p-menge, p-meins, p-netpr, p-peinh, p-mwskz,
    p-lgort, p-knttp, p-pstyp, p-bstae, p-webre, p-insmk, e-frgke,
    ek-eindt, p-werks, p-elikz, p-idnlf.
ENDSELECT.
