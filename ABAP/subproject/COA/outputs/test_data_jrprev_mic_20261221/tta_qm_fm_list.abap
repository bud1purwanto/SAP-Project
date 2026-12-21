REPORT zcoa_qm_fm.
DATA f TYPE tfdir.
SELECT * FROM tfdir INTO f
  WHERE funcname LIKE 'QEVA%' OR funcname LIKE 'QEVAC%'.
  WRITE: / f-funcname.
ENDSELECT.
