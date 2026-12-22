REPORT zcoa_cfg.
DATA: v TYPE mkal, z TYPE zmap_coa, m TYPE marc, w TYPE marv,
      e TYPE ekpo, h TYPE ekko, k TYPE stko, s TYPE stpo, x TYPE stas,
      n TYPE i, ma TYPE mast, d TYPE mbew, o TYPE mara.
WRITE: / sy-datum.
SELECT * FROM marv INTO w WHERE bukrs IN ('1000','9000','9701').
  WRITE: / 'PER', w-bukrs, w-lfgja, w-lfmon, w-vmgja, w-vmmon.
ENDSELECT.
SELECT * FROM mara INTO o WHERE matnr IN ('SRCZCI','SRCBUO',
  'SRCBUX','SRCZEI','JRCZCI','SRRAAO','SRRAAX','SRCZCO','SRCZCX').
  WRITE: / 'MARA', o-matnr, o-mtart, o-meins, o-mstae.
ENDSELECT.
SELECT * FROM mkal INTO v WHERE matnr IN ('SRCBUX','SRCZCI',
  'SRRAAX') AND werks IN ('2000','TTA2').
  WRITE: / 'VER', v-matnr, v-werks, v-verid, v-stlal, v-bdatu.
  SELECT SINGLE * FROM mast INTO ma WHERE matnr = v-matnr
    AND werks = v-werks AND stlal = v-stlal.
  SELECT * FROM stas INTO x WHERE stlnr = ma-stlnr
    AND stlty = 'M' AND stlal = v-stlal.
    SELECT * FROM stpo INTO s WHERE stlnr = x-stlnr
      AND stlty = 'M' AND stlkn = x-stlkn.
      WRITE: / '   BOM', s-idnrk, s-menge, s-meins.
    ENDSELECT.
  ENDSELECT.
ENDSELECT.
SELECT * FROM zmap_coa INTO z WHERE matnr IN ('SRCBUX','SRRAAX',
  'SRCZCX').
  WRITE: / 'MAP', z-matnr, z-kunnr, z-mic, z-mapping.
ENDSELECT.
SELECT * FROM ekpo INTO e WHERE matnr IN ('SRCBUO','SRRAAO')
  AND werks = '2000' ORDER BY ebeln DESCENDING.
  n = n + 1. IF n > 4. EXIT. ENDIF.
  SELECT SINGLE * FROM ekko INTO h WHERE ebeln = e-ebeln.
  WRITE: / 'PO', e-ebeln, e-ebelp, h-bsart, h-ekorg, h-ekgrp,
    h-bukrs, h-lifnr, e-matnr, e-menge, e-meins, e-netpr, h-waers.
ENDSELECT.
