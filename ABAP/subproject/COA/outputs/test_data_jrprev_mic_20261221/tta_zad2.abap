REPORT zcoa_zad2.
DATA: a TYPE aufk, k TYPE afko, p TYPE afpo, n TYPE i, h TYPE mkpf,
      m TYPE mseg, t TYPE t003o, r TYPE resb, j TYPE jest, v TYPE mkal.
SELECT * FROM aufk INTO a WHERE auart = 'ZAD2' AND werks = '2000'
  ORDER BY aufnr DESCENDING.
  SELECT SINGLE * FROM afpo INTO p WHERE aufnr = a-aufnr.
  IF p-matnr NP 'SR*X'. CONTINUE. ENDIF.
  n = n + 1. IF n > 3. EXIT. ENDIF.
  SELECT SINGLE * FROM afko INTO k WHERE aufnr = a-aufnr.
  WRITE: / a-aufnr, a-ernam, a-erdat, p-matnr, p-verid, p-lgort,
    k-gamng, k-gmein, p-charg, k-plnbez, k-plnnr, k-plnal, k-stlal.
  SELECT * FROM jest INTO j WHERE objnr = a-objnr AND inact = space.
    WRITE: j-stat.
  ENDSELECT.
  SELECT * FROM mseg INTO m WHERE aufnr = a-aufnr.
    SELECT SINGLE * FROM mkpf INTO h WHERE mblnr = m-mblnr
      AND mjahr = m-mjahr.
    WRITE: / '  ', m-bwart, m-matnr, m-charg, h-tcode2, h-bktxt,
      h-usnam, m-menge.
  ENDSELECT.
ENDSELECT.
SELECT * FROM mkal INTO v WHERE matnr = 'SRCBUX' AND werks = '2000'
  AND verid < '0003'.
  WRITE: / v-verid, v-plnty, v-plnnr, v-alnal, v-stlal, v-text1,
    v-bstmi, v-bstma, v-adatu.
ENDSELECT.
