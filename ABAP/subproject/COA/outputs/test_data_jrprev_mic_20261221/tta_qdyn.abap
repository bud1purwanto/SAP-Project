REPORT zcoa_qdyn.
DATA f TYPE fupararef.
SELECT * FROM fupararef INTO f WHERE r3state = 'A'
  AND funcname = 'RPY_DYNPRO_READ'.
  WRITE: / f-parameter, f-structure.
ENDSELECT.
