REPORT zcoa_tta_sdref.
DATA m TYPE mseg.
DATA l TYPE likp.
DATA i TYPE lips.
DATA a TYPE vbak.
DATA o TYPE aufk.
DATA f TYPE afpo.
DATA p TYPE t001w.
SELECT * FROM mseg INTO m WHERE werks = 'TTA2' AND bwart = '601'
 AND mblnr IN ('4900427429','4900361818','4900389694')
 AND smbln = space.
  SELECT SINGLE * FROM likp INTO l WHERE vbeln = m-vbeln_im.
  SELECT SINGLE * FROM lips INTO i WHERE vbeln = m-vbeln_im
    AND posnr = m-vbelp_im.
  SELECT SINGLE * FROM vbak INTO a WHERE vbeln = i-vgbel.
  WRITE: / m-matnr, m-charg, m-vbeln_im, i-vgbel, l-vstel, l-lfart.
  WRITE: / a-auart, a-vkorg, a-vtweg, a-spart, a-kunnr, a-vkbur.
ENDSELECT.
SELECT * FROM mseg INTO m UP TO 5 ROWS
  WHERE matnr = 'SRCZCI' AND werks = 'TTA2' AND bwart = '101'
    AND aufnr <> space AND smbln = space.
  SELECT SINGLE * FROM aufk INTO o WHERE aufnr = m-aufnr.
  SELECT SINGLE * FROM afpo INTO f WHERE aufnr = m-aufnr.
  WRITE: / 'SR', m-aufnr, o-auart, f-verid, m-charg, m-lgort.
ENDSELECT.
SELECT SINGLE * FROM t001w INTO p WHERE werks = 'TTA2'.
WRITE: / 'PLANT', p-werks, p-kunnr, p-lifnr, p-vkorg, p-vtweg.
