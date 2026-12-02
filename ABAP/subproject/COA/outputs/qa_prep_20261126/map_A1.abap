REPORT ZQA_MAP1.
DATA: LS TYPE ZMAP_COA, LV_N TYPE I.
DEFINE M.
 CLEAR LS. LS-MATNR = 'SRAACI'. LS-MIC = &1. LS-MIC_DESC = &2.
 LS-LOWER_LIMIT = &3. LS-UPPER_LIMIT = &4. LS-UOM = &5.
 LS-METHOD = &6. LS-MAPPING = 'JR Base Film'. LS-SEQ_NO = &7.
 LS-CPUDT = SY-DATUM. LS-CPUTM = SY-UZEIT. LS-USNAM = SY-UNAME.
 INSERT ZMAP_COA FROM LS. IF SY-SUBRC = 0. LV_N = LV_N + 1. ENDIF.
END-OF-DEFINITION.
M 'PAACTH00' 'Thickness'
  '' ''
  'um' 'ASTM D 374' '001'.
M 'PAACTSMD' 'Tensile Strength MD'
  '' ''
  'kg/mm2' 'ASTM D 882' '002'.
M 'PAACTSTD' 'Tensile Strength TD'
  '25.00' '35.00'
  'kg/mm2' 'ASTM D 882' '003'.
M 'PAACELMD' 'Elongation MD'
  '140.00' '230.00'
  '%' 'ASTM D 882' '004'.
M 'PAACELTD' 'Elongation TD'
  '' ''
  '%' 'ASTM D 882' '005'.
M 'PAACSHMD' 'Shrinkage MD'
  '' ''
  '%' 'ASTM D 1204' '006'.
M 'PAACSHTD' 'Shrinkage TD'
  '' '2.00'
  '%' 'ASTM D 1204' '007'.
M 'PAACHZ00' 'Haze'
  '' ''
  '%' 'ASTM D 1003' '008'.
M 'PAACG400' 'Gloss 45'
  '92.00' ''
  '%' 'ASTM D 2457' '009'.
COMMIT WORK.
WRITE: / 'INSERTED', LV_N.
