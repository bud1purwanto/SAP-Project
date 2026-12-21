REPORT zcoa_split_fields.
DATA r TYPE dd03l.
SELECT * FROM dd03l INTO r
  WHERE tabname IN ('BAPIOBDLVITEMCTRLCHG','/SPE/BAPIOBDLVITEMCHG')
    AND as4local = 'A'.
  WRITE: / r-tabname, r-fieldname.
ENDSELECT.
