REPORT zcoa_xref.
DATA: b TYPE mch1, a TYPE ausp, c TYPE cabn, o TYPE ausp-objek,
      p TYPE afpo, k TYPE afko, t TYPE aufk, m TYPE mseg, e TYPE ekko.
SELECT * FROM mch1 INTO b WHERE charg IN ('9000384096','9000409879').
  WRITE: / b-matnr, b-charg, b-licha, b-lwedt.
  o = b-cuobj_bm.
  SELECT * FROM ausp INTO a WHERE objek = o AND klart = '023'.
    SELECT SINGLE * FROM cabn INTO c WHERE atinn = a-atinn.
    WRITE: / '  ', c-atnam, a-atwrt(24), a-atflv.
  ENDSELECT.
  SELECT * FROM mseg INTO m WHERE charg = b-charg AND bwart = '101'.
    SELECT * FROM mseg INTO m WHERE aufnr = m-aufnr.
      WRITE: / 'MOV', m-bwart, m-matnr, m-charg, m-lgort, m-mblnr,
        m-menge.
    ENDSELECT.
    SELECT SINGLE * FROM afko INTO k WHERE aufnr = m-aufnr.
    WRITE: / k-aufnr, k-gamng, k-gmein, k-terkz.
  ENDSELECT.
ENDSELECT.
SELECT * FROM ekko INTO e WHERE ebeln IN ('4520001435','4520001055').
  WRITE: / e-ebeln, e-frggr, e-frgsx, e-frgke, e-frgzu, e-memory,
    e-ekgrp, e-ihrez, e-unsez.
ENDSELECT.
