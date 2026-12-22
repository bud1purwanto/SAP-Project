REPORT zcoa_dochk.
DATA: l TYPE lips, h TYPE likp, v TYPE vbuk.
SELECT SINGLE * FROM likp INTO h WHERE vbeln = '0085005002'.
SELECT SINGLE * FROM vbuk INTO v WHERE vbeln = '0085005002'.
WRITE: / h-vbeln, h-route, v-kostk, v-wbstk, v-uvall.
SELECT * FROM lips INTO l WHERE vbeln = '0085005002'.
  WRITE: / l-posnr, l-charg, l-lgort, l-lfimg.
ENDSELECT.
