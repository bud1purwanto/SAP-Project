REPORT zcoa_tta_qm.
DATA: l TYPE qals, v TYPE qamv, p TYPE qasv, j TYPE jest,
      b TYPE mchb, n TYPE i.
SELECT * FROM qals INTO l WHERE prueflos IN
  ('040000018066','040000018057','040000020061','040000020060').
  WRITE: / 'LOT', l-prueflos, l-matnr, l-charg, l-werk.
  SELECT * FROM jest INTO j WHERE objnr = l-objnr AND inact = space.
    WRITE: / 'STATUS', j-stat.
  ENDSELECT.
  SELECT * FROM qamv INTO v WHERE prueflos = l-prueflos
    AND ( verwmerkm LIKE '____TH00' OR verwmerkm LIKE '____TSMD' ).
    SELECT COUNT( * ) INTO n FROM qasv WHERE prueflos = v-prueflos
      AND vorglfnr = v-vorglfnr AND merknr = v-merknr.
    WRITE: / 'MIC', v-verwmerkm, v-vorglfnr, v-merknr, n.
  ENDSELECT.
ENDSELECT.
SELECT * FROM mchb INTO b WHERE charg IN
  ('0000409793','0000402349','0000402350','0000402351')
  AND matnr LIKE 'SR%'.
  WRITE: / 'SR STOCK', b-charg, b-werks, b-lgort,
           b-clabs, b-cinsm.
ENDSELECT.
