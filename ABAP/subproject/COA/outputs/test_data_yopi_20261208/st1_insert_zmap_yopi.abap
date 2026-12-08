REPORT ZZST1ZMAPY.
* Step 1: ZMAP_COA customer 1141000506 untuk SRAABI (tanpa PAABTH00)
DATA: LS TYPE ZMAP_COA, LV_N TYPE I.
SELECT COUNT(*) INTO LV_N FROM ZMAP_COA
  WHERE MATNR = 'SRAABI' AND KUNNR = '1141000506'.
IF LV_N > 0.
  WRITE: / 'ABORT: sudah ada', LV_N. EXIT.
ENDIF.
DEFINE ADDM.
  CLEAR LS.
  LS-MATNR = 'SRAABI'. LS-KUNNR = '1141000506'.
  LS-MIC = &1. LS-MAPPING = &2. LS-METHOD = &3. LS-UOM = &4.
  LS-MIC_DESC = &5. LS-LOWER_LIMIT = &6. LS-UPPER_LIMIT = &7.
  LS-SEQ_NO = &8. LS-USNAM = SY-UNAME.
  LS-CPUDT = SY-DATUM. LS-CPUTM = SY-UZEIT.
  INSERT ZMAP_COA FROM LS.
  WRITE: / &1, SY-SUBRC.
END-OF-DEFINITION.
ADDM 'PAABTSMD' 'JR Base Film' 'ASTM D 882' 'kg/mm2'
     'Tensile Strength MD' '11' '18' '001'.
ADDM 'PAABTSTD' 'JR Base Film' 'ASTM D 882' 'kg/mm2'
     'Tensile Strength TD' '22' '35' '002'.
ADDM 'PAABELMD' 'JR Base Film' 'ASTM D 882' '%'
     'Elongation MD' '120' '240' '003'.
ADDM 'PAABELTD' 'JR Base Film' 'ASTM D 882' '%'
     'Elongation TD' '30' '90' '004'.
ADDM 'PAABSHMD' 'JR Base Film' 'ASTM D1204' '%'
     'Shrinkage MD' '3.0' '5.0' '005'.
ADDM 'PAABSHTD' 'JR Base Film' 'ASTM D1204' '%'
     'Shrinkage TD' '0.0' '2.0' '006'.
ADDM 'PAABHZ00' 'JR Base Film' 'ASTM D1003' '%'
     'Haze' '1.5' '3.5' '007'.
ADDM 'PAABG400' 'JR Base Film' 'ASTM D2457' '%'
     'Gloss 45' '85' '95' '008'.
ADDM 'SAABSTTR' 'SR Base Film' 'ASTM D 2578' 'dyne/cm'
     'Surface Tension Treated Side' '38' '42' '009'.
ADDM 'PAABFDNT' 'JR Base Film' 'ASTM D1894' ''
     'COF Untreated Side Dyn' '0.20' '0.35' '010'.
COMMIT WORK.
WRITE: / 'DONE'.