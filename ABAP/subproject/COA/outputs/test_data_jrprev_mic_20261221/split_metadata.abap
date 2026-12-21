REPORT zcoa_split_meta.
DATA f TYPE fupararef.
DATA msg TYPE t100-text.
SELECT SINGLE text FROM t100 INTO msg WHERE sprsl = 'E'
  AND arbgb = 'VL' AND msgnr = '363'.
WRITE: / msg.
SELECT * FROM fupararef INTO f
  WHERE funcname = 'BAPI_OUTB_DELIVERY_CHANGE' AND r3state = 'A'.
  WRITE: / f-parameter, f-structure.
ENDSELECT.
