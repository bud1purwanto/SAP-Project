REPORT zcoa_pgi.
DATA: hd TYPE bapiobdlvhdrcon, hc TYPE bapiobdlvhdrctrlcon,
      dl TYPE TABLE OF bapidlvdeadln WITH HEADER LINE,
      r TYPE TABLE OF bapiret2 WITH HEADER LINE,
      v TYPE vbeln_vl VALUE '0085005001', e TYPE c,
      m TYPE mseg, l TYPE lips,
      u TYPE vbuk, d TYPE d VALUE '20280831', z TYPE tzonref-tzone.
SELECT SINGLE * FROM vbuk INTO u WHERE vbeln = v.
SELECT * FROM lips INTO l WHERE vbeln = v.
  WRITE: / l-posnr, l-pstyv, l-charg, l-lfimg, l-lgort, l-komkz.
ENDSELECT.
WRITE: / 'STAT', u-kostk, u-wbstk, u-uvall.
IF u-wbstk = 'C'. RETURN. ENDIF.
hd-deliv_numb = v. hc-deliv_numb = v. hc-post_gi_flg = 'X'.
CALL FUNCTION 'GET_SYSTEM_TIMEZONE' IMPORTING timezone = z.
dl-deliv_numb = v. dl-timetype = 'WSHDRWADTI'.
CONVERT DATE d TIME '120000' INTO TIME STAMP dl-timestamp_utc
  TIME ZONE z.
dl-timezone = z. APPEND dl.
CALL FUNCTION 'BAPI_OUTB_DELIVERY_CONFIRM_DEC'
  EXPORTING header_data = hd header_control = hc delivery = v
  TABLES header_deadlines = dl return = r.
LOOP AT r.
  WRITE: / r-type, r-id(8), r-number, r-message(90).
  IF r-type CA 'EA'. e = 'X'. ENDIF.
ENDLOOP.
IF e IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE / 'COMMIT PGI'.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'. RETURN.
ENDIF.
SELECT * FROM mseg INTO m WHERE vbeln_im = v.
  WRITE: / m-mblnr, m-mjahr, m-bwart, m-charg, m-menge.
ENDSELECT.
