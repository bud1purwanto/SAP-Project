REPORT zcoa_inc.
DATA: u TYPE vbuv, i TYPE vbap, vals TYPE TABLE OF conf_out,
      v TYPE conf_out, d TYPE dd04t.
SELECT * FROM vbap INTO i
  WHERE vbeln IN ('0000007248','0000005694').
  IF i-matnr <> 'SRCZCI'. CONTINUE. ENDIF.
  WRITE: / i-vbeln, i-posnr, i-lgort, i-route, i-cuobj, i-zdate,
    i-zline, i-posex.
  SELECT * FROM vbuv INTO u WHERE vbeln = i-vbeln.
    WRITE: / 'INC', u-posnr, u-etenr, u-tbnam, u-fdnam, u-statg.
  ENDSELECT.
  CALL FUNCTION 'VC_I_GET_CONFIGURATION'
    EXPORTING instance = i-cuobj TABLES configuration = vals
    EXCEPTIONS OTHERS = 1.
  LOOP AT vals INTO v. WRITE: / v-atnam, v-atwrt. ENDLOOP.
ENDSELECT.
