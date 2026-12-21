REPORT zcoa_tta_cltab.
DATA cu TYPE mch1-cuobj_bm.
DATA c TYPE klah.
DATA s TYPE kssk.
DATA n TYPE i.
SELECT SINGLE cuobj_bm INTO cu FROM mch1
  WHERE matnr = 'JRCZCI' AND charg = '0000362440'.
SELECT * FROM kssk INTO s WHERE objek = cu AND klart = '023'.
  SELECT SINGLE * FROM klah INTO c WHERE clint = s-clint.
  WRITE: / c-class, c-klart.
ENDSELECT.
