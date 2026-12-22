REPORT zcoa_comb.
DATA: p TYPE afpo, r TYPE resb, a TYPE aufk, l TYPE afpo.
SELECT * FROM afpo INTO p
  WHERE mill_oc_aufnr_u IN ('E26000981401','E29000981401').
  SELECT SINGLE * FROM aufk INTO a WHERE aufnr = p-aufnr.
  WRITE: / p-aufnr, a-auart, a-objnr, p-mill_oc_aufnr_u.
  SELECT * FROM resb INTO r WHERE aufnr = p-aufnr.
    WRITE: / r-matnr, r-werks, r-lgort, r-bdmng, r-bwart.
  ENDSELECT.
ENDSELECT.
