REPORT zcoa_tta_msg.
DATA t TYPE t100-text.
SELECT SINGLE text INTO t FROM t100 WHERE sprsl = 'E'
  AND arbgb = 'GP' AND msgnr = '626'.
WRITE: / t.
