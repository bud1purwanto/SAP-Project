REPORT zcoa_srref.
DATA: a TYPE aufk, p TYPE afpo, k TYPE afko, m TYPE mseg, n TYPE i,
      q TYPE afpo, h TYPE mkpf, g TYPE mseg, mc TYPE mch1,
      au TYPE ausp, c TYPE cabn, ob TYPE ausp-objek, l TYPE qals.
SELECT * FROM afpo INTO p WHERE matnr LIKE 'SR%' AND pwerk = 'TTA2'
  AND aufnr LIKE 'E%' ORDER BY aufnr DESCENDING.
  n = n + 1. IF n > 5. EXIT. ENDIF.
  SELECT SINGLE * FROM aufk INTO a WHERE aufnr = p-aufnr.
  SELECT SINGLE * FROM afko INTO k WHERE aufnr = p-aufnr.
  WRITE: / p-aufnr, a-auart, p-matnr, p-verid, k-gamng, k-gmein,
           p-lgort, a-erdat.
ENDSELECT.
CLEAR n.
SELECT * FROM mseg INTO m WHERE bwart = '101' AND werks = 'TTA2'
  AND matnr = 'SRCZCI' AND aufnr LIKE 'E%' ORDER BY mblnr DESCENDING.
  n = n + 1. IF n > 1. EXIT. ENDIF.
  SELECT SINGLE * FROM mkpf INTO h WHERE mblnr = m-mblnr
    AND mjahr = m-mjahr.
  WRITE: / 'GR', m-charg, m-aufnr, h-bktxt, m-lgort, m-menge.
  SELECT * FROM qals INTO l WHERE charg = m-charg.
    WRITE: / 'LOT', l-prueflos, l-art.
  ENDSELECT.
  SELECT * FROM afpo INTO q WHERE mill_oc_aufnr_u = m-aufnr.
    SELECT * FROM mseg INTO g WHERE aufnr = q-aufnr.
      SELECT SINGLE * FROM mkpf INTO h WHERE mblnr = g-mblnr
        AND mjahr = g-mjahr.
      WRITE: / 'COMB', q-aufnr, g-bwart, g-matnr, g-charg, g-lgort,
        g-menge, h-bktxt.
    ENDSELECT.
  ENDSELECT.
  SELECT SINGLE * FROM mch1 INTO mc WHERE matnr = m-matnr
    AND charg = m-charg.
  WRITE: / 'LICHA', mc-licha.
  ob = mc-cuobj_bm.
  SELECT * FROM ausp INTO au WHERE objek = ob AND klart = '023'.
    SELECT SINGLE * FROM cabn INTO c WHERE atinn = au-atinn.
    WRITE: / c-atnam, au-atwrt, au-atflv.
  ENDSELECT.
ENDSELECT.
