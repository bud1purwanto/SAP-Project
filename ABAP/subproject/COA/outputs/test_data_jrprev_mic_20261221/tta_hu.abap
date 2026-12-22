REPORT zcoa_hu.
DATA: t TYPE t001l, l TYPE likp, p TYPE lips, b TYPE mchb, m TYPE mseg,
      w TYPE t320, k TYPE vbuk, h TYPE mkpf, n TYPE i.
SELECT * FROM t001l INTO t WHERE werks = 'TTA2'
  AND lgort IN ('2306','2305','2801','2813','2804','2812').
  WRITE: / 'SL', t-lgort, t-lgobe, t-xhupf.
  SELECT * FROM t320 INTO w WHERE werks = 'TTA2' AND lgort = t-lgort.
    WRITE: / '  WM', w-lgnum.
  ENDSELECT.
ENDSELECT.
SELECT * FROM likp INTO l WHERE vbeln IN ('0140000175','0140000133',
  '0085006320','0085005000').
  SELECT SINGLE * FROM vbuk INTO k WHERE vbeln = l-vbeln.
  WRITE: / l-vbeln, l-lfart, l-erdat, l-ernam, l-route, k-wbstk,
    k-kostk, k-uvall.
  SELECT * FROM lips INTO p WHERE vbeln = l-vbeln.
    WRITE: / '   ', p-posnr, p-matnr, p-charg, p-lgort, p-umlgo,
      p-lfimg, p-bwart.
  ENDSELECT.
ENDSELECT.
SELECT * FROM mchb INTO b WHERE matnr = 'SRCZCI' AND ersda >=
  '20261222' AND werks = 'TTA2'.
  WRITE: / 'STK', b-lgort, b-charg, b-clabs, b-cinsm.
ENDSELECT.
SELECT * FROM mseg INTO m WHERE charg = '0000402354'
  AND werks = 'TTA2'.
  WRITE: / 'REF', m-bwart, m-mblnr, m-lgort, m-umlgo, m-vbeln_im,
    m-shkzg, m-sobkz.
ENDSELECT.
