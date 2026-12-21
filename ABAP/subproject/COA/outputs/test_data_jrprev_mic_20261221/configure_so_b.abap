REPORT zcoa_configure_b.
DATA: hd TYPE bapisdh1x, it TYPE bapisditm, ix TYPE bapisditmx,
      cfg TYPE bapicucfg, ins TYPE bapicuins, v TYPE bapicuval,
      ri TYPE bapicuref, cfgs TYPE TABLE OF bapicucfg,
      inst TYPE TABLE OF bapicuins, refs TYPE TABLE OF bapicuref,
      vals TYPE TABLE OF bapicuval, its TYPE TABLE OF bapisditm,
      ixs TYPE TABLE OF bapisditmx, ret TYPE bapiret2,
      msgs TYPE TABLE OF bapiret2, err TYPE c.
DEFINE cv.
  v-charc = &1. v-value = &2. APPEND v TO vals.
END-OF-DEFINITION.
hd-updateflag = 'U'.
it-itm_number = '000010'. it-po_itm_no = '000010'.
ix-itm_number = '000010'. ix-updateflag = 'U'.
ix-po_itm_no = 'X'.
APPEND it TO its. APPEND ix TO ixs.
cfg-posex = '000010'. cfg-config_id = '000001'.
cfg-root_id = '00000001'. APPEND cfg TO cfgs.
ins-config_id = cfg-config_id. ins-inst_id = cfg-root_id.
ins-obj_type = 'MARA'. ins-class_type = '300'.
ins-obj_key = 'SRAH6I'. ins-quantity = '1'.
ins-quantity_unit = 'KG'. APPEND ins TO inst.
ri-posex = cfg-posex. ri-config_id = cfg-config_id.
ri-inst_id = cfg-root_id. APPEND ri TO refs.
v-config_id = cfg-config_id. v-inst_id = cfg-root_id.
cv 'ZZCODE' 'AH6'.
cv 'ZZTYPE' 'MSOB4'.
cv 'ZZTHICKNESS' '18.0'.
cv 'ZZCORE' '6'.
cv 'ZZWIDTH' '3275'.
cv 'ZZLENGTH' '15750'.
cv 'ZZTREATMENT' 'CONO'.
cv 'ZZGRADE' 'CC'.
cv 'ZZPACKING' 'SP'.
cv 'ZZLABEL' 'A100'.
CALL FUNCTION 'BAPI_SALESORDER_CHANGE'
  EXPORTING salesdocument = '0000005693' order_header_inx = hd
  TABLES return = msgs order_item_in = its order_item_inx = ixs
         order_cfgs_ref = cfgs order_cfgs_inst = inst
         order_cfgs_value = vals order_cfgs_refinst = refs.
LOOP AT msgs INTO ret.
  WRITE: / ret-type, ret-id, ret-number, ret-message.
  IF ret-type CA 'EAX'. err = 'X'. ENDIF.
ENDLOOP.
IF err IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE: / 'COMMIT CONFIG'.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
