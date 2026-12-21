REPORT zcoa_so_b_inc.
DATA: lv_so TYPE vbak-vbeln, rec TYPE vbuv.
SELECT SINGLE vbeln INTO lv_so FROM vbak
  WHERE bstnk = 'COA JRPREV B 20261221'.
WRITE: / lv_so.
IF lv_so IS INITIAL. RETURN. ENDIF.
SELECT * FROM vbuv INTO rec WHERE vbeln = lv_so.
  WRITE: / rec-posnr, rec-etenr, rec-parvw, rec-tbnam,
           rec-fdnam, rec-statg.
ENDSELECT.
