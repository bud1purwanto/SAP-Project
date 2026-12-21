REPORT zcoa_tta_stockread.
DATA m TYPE mchb.
DATA g TYPE mseg.
DATA q TYPE qave.
SELECT * FROM mchb INTO m WHERE matnr = 'JRCZCI'
  AND werks = 'TTA2' AND charg IN ('0000407696','0000411103').
  WRITE: / 'STOCK', m-charg, m-lgort, m-clabs, m-cinsm.
ENDSELECT.
SELECT * FROM mseg INTO g WHERE matnr = 'JRCZCI'
  AND werks = 'TTA2' AND charg IN ('0000407696','0000411103').
  WRITE: / 'MOVEMENT', g-charg, g-bwart, g-mblnr, g-mjahr.
ENDSELECT.
SELECT * FROM qave INTO q WHERE prueflos IN
   ('040000021169','040000018757').
  IF q-vcode <> space. WRITE: / 'UD', q-prueflos, q-vcode. ENDIF.
ENDSELECT.
