REPORT zcoa_msg.
DATA: t TYPE t100, d TYPE t001w.
SELECT * FROM t100 INTO t WHERE sprsl = 'E'
  AND ( arbgb = 'C2' AND msgnr = '195' OR arbgb = 'CO' AND
  msgnr IN ('521','520','060') ).
  WRITE: / t-arbgb, t-msgnr, t-text.
ENDSELECT.
