REPORT zcoa_ck.
DATA: a TYPE aufk, k TYPE afko.
SELECT * FROM aufk INTO a WHERE aufnr IN ('100000069415',
  '100000069416','E29000981401').
  SELECT SINGLE * FROM afko INTO k WHERE aufnr = a-aufnr.
  WRITE: / a-aufnr, a-auart, k-gstrp, k-gltrp, k-gstrs, k-gltrs,
    k-terkz, a-erdat.
ENDSELECT.
