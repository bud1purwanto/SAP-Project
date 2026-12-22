REPORT zcoa_srb.
DATA: b TYPE mch1, a TYPE ausp, c TYPE cabn, o TYPE ausp-objek.
SELECT * FROM mch1 INTO b WHERE matnr = 'SRCZCI'
  AND licha IN ('E26000981401','E29000981401').
  WRITE: / b-charg, b-licha, b-ersda.
  o = b-cuobj_bm.
  SELECT * FROM ausp INTO a WHERE objek = o AND klart = '023'.
    SELECT SINGLE * FROM cabn INTO c WHERE atinn = a-atinn.
    WRITE: / '  ', c-atnam, a-atwrt, a-atflv.
  ENDSELECT.
ENDSELECT.
