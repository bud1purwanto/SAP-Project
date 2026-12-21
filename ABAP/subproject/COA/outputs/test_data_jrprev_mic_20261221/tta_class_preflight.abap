REPORT zcoa_tta_class_pre.
DATA v TYPE ausp.
DATA k TYPE bapi1003_key-object.
DATA cls TYPE bapi1003_alloc_list.
DATA t TYPE TABLE OF bapi1003_alloc_list.
DATA rr TYPE TABLE OF bapiret2.
DATA r TYPE bapiret2.
DATA n TYPE i.
k(18) = 'JRCZCI'. k+18(10) = '0000362440'.
CALL FUNCTION 'BAPI_OBJCL_GETCLASSES'
  EXPORTING objectkey_imp = k objecttable_imp = 'MCH1'
            classtype_imp = '023'
  TABLES alloclist = t return = rr.
LOOP AT t INTO cls. WRITE: / cls-classnum, cls-classtype. ENDLOOP.
LOOP AT rr INTO r. WRITE: / r-type, r-message. ENDLOOP.
SELECT COUNT( * ) INTO n FROM ausp WHERE klart = '023'
  AND atwrt IN ('Z3 CZC 096 981','Z3 CZC 096 982',
                'Z3 CZC 088 981','Z3 CZC 088 982').
WRITE: / 'SEQ OCCUPIED', n.
