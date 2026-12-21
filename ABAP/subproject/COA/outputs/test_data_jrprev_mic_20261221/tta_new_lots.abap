REPORT zcoa_tta_new_lots.
DATA m TYPE mseg.
DATA l TYPE qals.
DATA v TYPE qamv.
DATA j TYPE jest.
SELECT * FROM mseg INTO m WHERE aufnr IN
  ('100000073825','100000069415') AND bwart = '101'
  AND matnr = 'JRCZCI' AND werks = 'TTA2'.
  WRITE: / 'GR', m-mblnr, m-mjahr, m-aufnr, m-charg, m-menge.
  SELECT * FROM qals INTO l WHERE charg = m-charg
    AND matnr = m-matnr AND werk = 'TTA2'.
    WRITE: / 'LOT', l-prueflos, l-art, l-stat35.
    SELECT * FROM jest INTO j WHERE objnr = l-objnr
       AND inact = space.
      WRITE: / 'STATUS', j-stat.
    ENDSELECT.
    SELECT * FROM qamv INTO v WHERE prueflos = l-prueflos
      AND verwmerkm <> space.
      WRITE: / 'MIC', v-vorglfnr, v-merknr, v-verwmerkm.
    ENDSELECT.
  ENDSELECT.
ENDSELECT.
