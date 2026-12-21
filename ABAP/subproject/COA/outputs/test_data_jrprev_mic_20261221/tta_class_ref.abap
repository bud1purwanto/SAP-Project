REPORT zcoa_tta_cls.
DATA cu TYPE mch1-cuobj_bm.
DATA a TYPE ausp.
DATA c TYPE cabn.
SELECT SINGLE cuobj_bm INTO cu FROM mch1
  WHERE matnr = 'JRCZCI' AND charg = '0000362440'.
SELECT * FROM ausp INTO a WHERE objek = cu AND klart = '023'.
  SELECT SINGLE * FROM cabn INTO c WHERE atinn = a-atinn.
  IF c-atnam = 'ZZCODE' OR c-atnam = 'ZZNOMORROLL'
     OR c-atnam = 'ZZWIDTH' OR c-atnam = 'ZZLENGTH'
     OR c-atnam = 'ZZPRODLINE' OR c-atnam = 'ZZTREATMENT'
     OR c-atnam = 'ZZMONTHYEAR'.
    WRITE: / c-atnam, a-atwrt, a-atflv.
  ENDIF.
ENDSELECT.
