REPORT zcoa_tta_periods.
DATA m TYPE marv.
DATA t TYPE tka07.
SELECT SINGLE * FROM marv INTO m WHERE bukrs = '9701'.
WRITE: / sy-datum, m-bukrs, m-lfgja, m-lfmon, m-vmgja, m-vmmon.
SELECT * FROM tka07 INTO t WHERE kokrs = 'TACO'
  AND versn = '000' AND gjahr IN ('2026','2028','2029').
  WRITE: / 'CO', t-kokrs, t-versn, t-gjahr.
ENDSELECT.
