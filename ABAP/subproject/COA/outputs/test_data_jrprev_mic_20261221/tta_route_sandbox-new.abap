REPORT zcoa_route.
DATA: h TYPE bapiobdlvhdrchg, c TYPE bapiobdlvhdrctrlchg, e TYPE c,
      r TYPE TABLE OF bapiret2 WITH HEADER LINE, l TYPE likp,
      q TYPE qals, a TYPE qave.
h-deliv_numb = '0085005001'. h-route = '103016'.
c-deliv_numb = '0085005001'. c-route_flg = 'X'.
CALL FUNCTION 'BAPI_OUTB_DELIVERY_CHANGE'
  EXPORTING header_data = h header_control = c delivery = '0085005001'
  TABLES return = r.
LOOP AT r. WRITE: / r-type, r-id, r-number, r-message(80).
  IF r-type CA 'EA'. e = 'X'. ENDIF.
ENDLOOP.
IF e IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
SELECT SINGLE * FROM likp INTO l WHERE vbeln = '0085005001'.
WRITE: / 'ROUTE', l-route.
SELECT * FROM qals INTO q WHERE ls_vbeln = '0085005001'.
  CLEAR a.
  SELECT SINGLE * FROM qave INTO a WHERE prueflos = q-prueflos.
  WRITE: / 'LOT', q-prueflos, q-art, a-vcode, a-vauswahlmg.
ENDSELECT.
