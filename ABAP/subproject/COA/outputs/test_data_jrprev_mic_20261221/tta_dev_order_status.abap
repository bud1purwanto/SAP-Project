REPORT zcoa_tta_created.
DATA o TYPE aufk.
DATA a TYPE afpo.
DATA j TYPE jest.
SELECT SINGLE * FROM aufk INTO o WHERE aufnr = '100000073825'.
SELECT SINGLE * FROM afpo INTO a WHERE aufnr = o-aufnr.
WRITE: / o-aufnr, o-auart, o-werks, a-matnr, a-verid, a-lgort,
         a-psmng, a-meins.
SELECT * FROM jest INTO j WHERE objnr = o-objnr AND inact = space.
  WRITE: / j-stat.
ENDSELECT.
