REPORT zcoa_tta_apply_class.
DATA key TYPE bapi1003_key-object.
DATA n TYPE TABLE OF bapi1003_alloc_values_num.
DATA c TYPE TABLE OF bapi1003_alloc_values_char.
DATA u TYPE TABLE OF bapi1003_alloc_values_curr.
DATA r TYPE bapiret2.
DATA messages TYPE TABLE OF bapiret2.
DATA v TYPE bapi1003_alloc_values_char.
DATA err TYPE c.
DATA atn TYPE cabn-atinn.
DATA obj TYPE ausp-objek.
DATA batch TYPE mch1-charg VALUE '0000411104'.
DATA lot TYPE qals-prueflos VALUE '040000018758'.
DATA roll TYPE ausp-atwrt VALUE 'Z3 CZC 088 981'.
DATA mth TYPE ausp-atwrt VALUE '088'.
DATA seq TYPE ausp-atwrt VALUE '981'.
DATA confirmed TYPE qals-prueflos.
SELECT SINGLE prueflos INTO confirmed FROM qals
  WHERE prueflos = lot AND charg = batch AND matnr = 'JRCZCI'
    AND werk = 'TTA2' AND art = 'Z02'.
IF confirmed IS INITIAL. RETURN. ENDIF.
SELECT SINGLE atinn INTO atn FROM cabn WHERE atnam = 'ZZNOMORROLL'.
SELECT SINGLE objek INTO obj FROM ausp WHERE atinn = atn
  AND klart = '023' AND atwrt = roll.
IF obj IS NOT INITIAL. WRITE: / 'SEQUENCE EXISTS', roll. RETURN. ENDIF.
key(18) = 'JRCZCI'. key+18(10) = '0000362440'.
CALL FUNCTION 'BAPI_OBJCL_GETDETAIL'
   EXPORTING objectkey = key objecttable = 'MCH1'
             classnum = 'ZZJRBOPET' classtype = '023'
   TABLES allocvaluesnum = n allocvalueschar = c
          allocvaluescurr = u return = messages.
LOOP AT messages INTO r WHERE type CA 'EAX'.
  WRITE: / r-type, r-id, r-number, r-message. err = 'X'.
ENDLOOP.
IF err = 'X' OR c IS INITIAL. RETURN. ENDIF.
DEFINE replace_c.
  DELETE c WHERE charact = &1.
  CLEAR v. v-charact = &1. v-value_char = &2. v-value_neutral = &2.
  APPEND v TO c.
END-OF-DEFINITION.
replace_c 'ZZNOMORROLL' roll.
replace_c 'ZZMONTHYEAR' mth.
replace_c 'ZZSEQUENCENBR' seq.
key+18(10) = batch.
REFRESH messages.
CALL FUNCTION 'BAPI_OBJCL_CHANGE'
   EXPORTING objectkey = key objecttable = 'MCH1'
             classnum = 'ZZJRBOPET' classtype = '023'
   TABLES allocvaluesnumnew = n allocvaluescharnew = c
          allocvaluescurrnew = u return = messages.
LOOP AT messages INTO r.
  WRITE: / r-type, r-id, r-number, r-message.
  IF r-type CA 'EAX'. err = 'X'. ENDIF.
ENDLOOP.
IF err IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE: / 'COMMIT', batch, roll.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
