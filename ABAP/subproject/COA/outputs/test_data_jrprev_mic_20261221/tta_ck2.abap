REPORT zcoa_ck2.
DATA: a TYPE aufk, k TYPE afko, n TYPE i.
SELECT * FROM aufk INTO a WHERE aufnr = 'E29000981401'.
  SELECT SINGLE * FROM afko INTO k WHERE aufnr = a-aufnr.
  WRITE: / a-aufnr, a-auart, k-gstrp, k-gltrp, k-gstrs, k-gltrs,
    k-terkz, k-ftrmi.
ENDSELECT.
SELECT * FROM aufk INTO a WHERE auart = 'ZCE2'
  AND erdat > '20280601'
  AND werks = 'TTA2'.
  SELECT SINGLE * FROM afko INTO k WHERE aufnr = a-aufnr.
  WRITE: / a-aufnr, a-erdat, k-gstrp, k-gltrp, k-terkz.
ENDSELECT.
