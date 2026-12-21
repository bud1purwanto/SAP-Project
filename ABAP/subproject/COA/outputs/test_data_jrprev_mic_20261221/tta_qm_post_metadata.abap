REPORT zcoa_tta_post_md.
DATA f TYPE fupararef.
DATA r TYPE dd03l.
SELECT * FROM fupararef INTO f WHERE r3state = 'A'
  AND funcname IN ('QEVA_UD_POSTING','QEVA_POSTING_DATE_SET',
                  'QPL1_INSPECTION_LOT_UPDATE').
  WRITE: / f-funcname, f-parameter, f-structure.
ENDSELECT.
SELECT * FROM dd03l INTO r WHERE as4local = 'A'
  AND tabname = 'BAPI2045UD'.
  WRITE: / r-fieldname.
ENDSELECT.
