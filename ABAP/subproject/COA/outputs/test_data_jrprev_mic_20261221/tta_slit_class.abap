REPORT zcoa_slcl.
* ZZNOMORROLL dkk untuk batch SR TTA uji (tiru batch SR TTA lama)
DATA: key TYPE bapi1003_key-object, cls TYPE bapi1003_key-classnum,
      n TYPE TABLE OF bapi1003_alloc_values_num,
      c TYPE TABLE OF bapi1003_alloc_values_char,
      u TYPE TABLE OF bapi1003_alloc_values_curr,
      l TYPE TABLE OF bapi1003_alloc_list WITH HEADER LINE,
      r TYPE bapiret2, msgs TYPE TABLE OF bapiret2,
      v TYPE bapi1003_alloc_values_char,
      b TYPE mch1.
SELECT * FROM mch1 INTO b WHERE matnr = 'SRCZCI'
  AND licha IN ('E26000981401','E29000981401').
  key = 'SRCZCI'. key+18(10) = b-charg.
  REFRESH l. 
  CALL FUNCTION 'BAPI_OBJCL_GETCLASSES'
    EXPORTING objectkey_imp = key objecttable_imp = 'MCH1'
              classtype_imp = '023'
    TABLES alloclist = l return = msgs.
  LOOP AT l. WRITE: / b-charg, l-classnum. cls = l-classnum. ENDLOOP.
ENDSELECT.
