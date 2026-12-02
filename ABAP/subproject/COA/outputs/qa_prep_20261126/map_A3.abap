REPORT ZQA_MAP3.
DATA: LS TYPE ZMAP_COA, LV_N TYPE I.
DEFINE M.
 CLEAR LS. LS-MATNR = 'SRCBUX'. LS-MIC = &1. LS-MIC_DESC = &2.
 LS-LOWER_LIMIT = &3. LS-UPPER_LIMIT = &4. LS-UOM = &5.
 LS-METHOD = &6. LS-MAPPING = &7. LS-SEQ_NO = &8.
 LS-CPUDT = SY-DATUM. LS-CPUTM = SY-UZEIT. LS-USNAM = SY-UNAME.
 INSERT ZMAP_COA FROM LS. IF SY-SUBRC = 0. LV_N = LV_N + 1. ENDIF.
END-OF-DEFINITION.
M 'PCADTH00' 'Thickness'
  '' ''
  'um' 'ASTM D 374'
  'JR Base Film' '001'.
M 'PCADTSMD' 'Tensile Strength MD'
  '' ''
  'kg/mm2' 'ASTM D 882'
  'JR Base Film' '002'.
M 'PCADTSTD' 'Tensile Strength TD'
  '' ''
  'kg/mm2' 'ASTM D 882'
  'JR Base Film' '003'.
M 'PCADELMD' 'Elongation MD'
  '' ''
  '%' 'ASTM D 882'
  'JR Base Film' '004'.
M 'PCADELTD' 'Elongation TD'
  '' ''
  '%' 'ASTM D 882'
  'JR Base Film' '005'.
M 'PCADSHMD' 'Shrinkage MD'
  '' ''
  '%' 'ASTM D 1204'
  'JR Base Film' '006'.
M 'PCADSHTD' 'Shrinkage TD'
  '' ''
  '%' 'ASTM D 1204'
  'JR Base Film' '007'.
M 'PCADHZ00' 'Haze'
  '' ''
  '%' 'ASTM D 1003'
  'JR Base Film' '008'.
M 'PCADG400' 'Gloss 45'
  '' ''
  '%' 'ASTM D 2457'
  'JR Base Film' '009'.
M 'PCADSTNT' 'Surface Tension Untreated Side'
  '' ''
  'dyne/cm' 'ASTM D 2578'
  'SR Base Film' '010'.
COMMIT WORK.
WRITE: / 'INSERTED', LV_N.
