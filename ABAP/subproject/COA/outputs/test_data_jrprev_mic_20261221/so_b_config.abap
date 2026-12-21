REPORT zcoa_so_b_cfg.
DATA: item TYPE vbap, vals TYPE TABLE OF conf_out,
      val TYPE conf_out.
SELECT * FROM vbap INTO item UP TO 1 ROWS
  WHERE matnr = 'SRAH6I' AND cuobj <> '000000000000000000'
  ORDER BY vbeln DESCENDING.
ENDSELECT.
WRITE: / item-vbeln, item-posnr, item-cuobj, item-posex.
IF item-cuobj IS INITIAL. RETURN. ENDIF.
CALL FUNCTION 'VC_I_GET_CONFIGURATION'
  EXPORTING instance = item-cuobj
  TABLES configuration = vals
  EXCEPTIONS OTHERS = 1.
WRITE: / 'VC RC', sy-subrc.
LOOP AT vals INTO val.
  WRITE: / val-atnam, val-atwrt.
ENDLOOP.
