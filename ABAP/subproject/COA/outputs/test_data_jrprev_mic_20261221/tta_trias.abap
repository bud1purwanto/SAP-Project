REPORT zcoa_trias.
DATA: b TYPE mch1, m TYPE mseg, g TYPE mseg, h TYPE mkpf,
      a TYPE aufk, p TYPE afpo, n TYPE i, e TYPE ekko, ep TYPE ekpo.
SELECT * FROM mseg INTO m WHERE bwart = '101' AND werks = '2000'
  AND charg LIKE '9%' AND matnr LIKE 'SR%' AND aufnr <> space
  AND matnr LIKE '%X' ORDER BY mjahr DESCENDING mblnr DESCENDING.
  CLEAR: a, p, h.
  SELECT SINGLE * FROM aufk INTO a WHERE aufnr = m-aufnr.
  SELECT SINGLE * FROM afpo INTO p WHERE aufnr = m-aufnr.
  SELECT SINGLE * FROM mkpf INTO h WHERE mblnr = m-mblnr
    AND mjahr = m-mjahr.
  SELECT * FROM mseg INTO g WHERE aufnr = m-aufnr AND bwart = '261'.
    CLEAR b.
    SELECT SINGLE * FROM mch1 INTO b WHERE matnr = g-matnr
      AND charg = g-charg.
    IF b-licha IS INITIAL. CONTINUE. ENDIF.
    n = n + 1. IF n > 8. EXIT. ENDIF.
    WRITE: / m-matnr, m-charg, m-aufnr, a-auart, p-verid, m-lgort,
             m-menge.
    WRITE: / '  BK', h-bktxt, m-mblnr, m-mjahr.
    WRITE: / '  261', g-matnr, g-charg, g-lgort, g-menge, b-licha.
    SELECT * FROM mseg INTO g WHERE charg = b-charg
      AND matnr = b-matnr AND bwart = '101'.
      SELECT SINGLE * FROM ekko INTO e WHERE ebeln = g-ebeln.
      WRITE: / '  PO', g-ebeln, e-bsart, e-lifnr, g-lgort, g-menge.
    ENDSELECT.
  ENDSELECT.
  IF n > 8. EXIT. ENDIF.
ENDSELECT.
