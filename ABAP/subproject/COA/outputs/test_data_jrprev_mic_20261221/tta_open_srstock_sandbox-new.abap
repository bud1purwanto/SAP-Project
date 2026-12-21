REPORT zcoa_tta_stock.
DATA r TYPE mchb.
DEFINE ck.
  SELECT * FROM mchb INTO r WHERE matnr = &2 AND charg = &3
    AND werks = 'TTA2' AND ( clabs > 0 OR cinsm > 0 ).
    WRITE: / &1, r-matnr, r-charg, r-lgort, r-clabs, r-cinsm.
  ENDSELECT.
END-OF-DEFINITION.
