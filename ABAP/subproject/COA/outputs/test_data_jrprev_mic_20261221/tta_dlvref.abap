REPORT zcoa_dlvref.
DATA: l TYPE likp, q TYPE qals, a TYPE qave, i TYPE lips, u TYPE vbup,
      n TYPE i, v TYPE qamv.
SELECT * FROM likp INTO l WHERE vbeln IN ('0085006320','0085005000',
  '0085006179','0085004643','0085003992').
  WRITE: / l-vbeln, l-route, l-vsart, l-lfart, l-wadat_ist, l-lgnum,
    l-kunnr, l-inco1.
  SELECT * FROM qals INTO q WHERE ls_vbeln = l-vbeln.
    CLEAR a.
    SELECT SINGLE * FROM qave INTO a WHERE prueflos = q-prueflos.
    WRITE: / '  LOT', q-prueflos, q-art, q-stat35,
      a-vcode, a-vauswahlmg, a-vwerks, q-werk.
    n = 0.
    SELECT * FROM qamv INTO v WHERE prueflos = q-prueflos.
      n = n + 1. ENDSELECT.
    WRITE: n.
  ENDSELECT.
ENDSELECT.
SELECT * FROM likp INTO l UP TO 5 ROWS WHERE vkorg = '1701'
  AND kunnr = '1141000441' AND route <> space.
  WRITE: / 'R', l-vbeln, l-route.
ENDSELECT.
SELECT * FROM qals INTO q WHERE prueflos = '100000010485'.
  WRITE: / q-prueflos, q-art, q-matnr, q-ls_vbeln, q-herkunft,
    q-losmenge, q-stat35.
ENDSELECT.
