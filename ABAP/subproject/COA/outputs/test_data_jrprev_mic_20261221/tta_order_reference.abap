REPORT zcoa_tta_order_ref.
DATA g TYPE mseg.
DATA o TYPE aufk.
DATA i TYPE afpo.
DATA p TYPE afko.
SELECT * FROM mseg INTO g WHERE werks = 'TTA2'
  AND bwart = '101' AND charg IN ('0000408466','0000362440',
      '0000408471','0000402302','0000409793','0000402349')
  AND smbln = space AND aufnr <> space.
  SELECT SINGLE * FROM aufk INTO o WHERE aufnr = g-aufnr.
  SELECT SINGLE * FROM afpo INTO i WHERE aufnr = g-aufnr.
  SELECT SINGLE * FROM afko INTO p WHERE aufnr = g-aufnr.
  WRITE: / g-charg, g-matnr, g-aufnr, o-auart, i-verid, g-lgort.
  WRITE: / p-gamng, p-gmein, p-plnty, p-plnnr, p-plnal.
ENDSELECT.
