REPORT zcoa_ref2.
DATA: b TYPE mch1, m TYPE mseg, h TYPE mkpf, a TYPE aufk, p TYPE afpo,
      n TYPE i, z TYPE afko.
WRITE: / 'SRCBUX 9*'.
SELECT * FROM mch1 INTO b WHERE matnr = 'SRCBUX' AND charg LIKE '9%'
  ORDER BY charg DESCENDING.
  n = n + 1. IF n > 4. EXIT. ENDIF.
  WRITE: / b-charg, b-licha, b-lifnr, b-ersda.
  SELECT * FROM mseg INTO m WHERE matnr = b-matnr
      AND charg = b-charg.
    WRITE: / m-bwart, m-mblnr, m-mjahr, m-werks, m-lgort, m-ebeln,
             m-aufnr, m-menge.
  ENDSELECT.
ENDSELECT.
WRITE: / 'CHAIN SR 377404'.
SELECT * FROM mseg INTO m WHERE charg = '0000377404'.
  SELECT SINGLE * FROM mkpf INTO h WHERE mblnr = m-mblnr
     AND mjahr = m-mjahr.
  WRITE: / m-bwart, m-mblnr, m-werks, m-lgort, m-aufnr, m-menge,
           m-meins, h-bktxt.
ENDSELECT.
WRITE: / 'SRCZCI ORDERS'. CLEAR n.
SELECT * FROM mseg INTO m WHERE matnr = 'SRCZCI' AND bwart = '101'
  AND werks = 'TTA2' AND aufnr <> space ORDER BY mblnr DESCENDING.
  n = n + 1. IF n > 4. EXIT. ENDIF.
  SELECT SINGLE * FROM aufk INTO a WHERE aufnr = m-aufnr.
  SELECT SINGLE * FROM afpo INTO p WHERE aufnr = m-aufnr.
  WRITE: / m-charg, m-aufnr, a-auart, p-verid, m-lgort, m-menge,
           m-meins.
  SELECT * FROM afpo INTO p WHERE mill_oc_aufnr_u = m-aufnr.
    SELECT SINGLE * FROM aufk INTO a WHERE aufnr = p-aufnr.
    WRITE: / '  COMB', p-aufnr, a-auart, p-matnr.
  ENDSELECT.
ENDSELECT.
