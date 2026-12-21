REPORT zcoa_map_b.
DATA: ls TYPE zmap_coa, n TYPE i, deliveries TYPE i,
      mat TYPE matnr VALUE 'SRAH6I',
      customer TYPE kunnr VALUE '1141000514'.
SELECT COUNT( * ) INTO n FROM zmap_coa WHERE matnr = mat.
IF n <> 0. WRITE: / 'STOP: mapping sudah ada', n. RETURN. ENDIF.
SELECT COUNT( * ) INTO n FROM lips AS i INNER JOIN likp AS h
  ON h~vbeln = i~vbeln WHERE i~matnr = mat AND h~kunag = customer
  AND i~vbeln NOT IN ('0085004999','0085006319').
IF n <> 0. WRITE: / 'STOP: ada delivery lain', n. RETURN. ENDIF.
SELECT COUNT( * ) INTO deliveries FROM lips AS i
  INNER JOIN likp AS h ON h~vbeln = i~vbeln
  WHERE i~matnr = mat AND h~kunag = customer
    AND i~vbeln IN ('0085004999','0085006319')
    AND i~charg = '0033870040'.
IF deliveries <> 1.
  WRITE: / 'STOP: batch DO uji tidak unik', deliveries. RETURN.
ENDIF.
DEFINE add_mic.
  CLEAR ls.
  ls-matnr = mat. ls-kunnr = customer. ls-mic = &1.
  ls-mapping = 'JR Base Film'. ls-seq_no = &2.
  ls-mic_desc = &3. ls-uom = &4.
  ls-usnam = sy-uname. ls-cpudt = sy-datum. ls-cputm = sy-uzeit.
  INSERT zmap_coa FROM ls.
  IF sy-subrc <> 0.
    ROLLBACK WORK. WRITE: / 'ROLLBACK', ls-mic. RETURN.
  ENDIF.
  WRITE: / ls-matnr, ls-kunnr, ls-mic, ls-mapping.
END-OF-DEFINITION.
add_mic 'PAH6TH00' '001' 'Thickness' 'um'.
add_mic 'PAH6TSMD' '002' 'Tensile Strength MD' 'kg/mm2'.
add_mic 'PAH6TSTD' '003' 'Tensile Strength TD' 'kg/mm2'.
add_mic 'PAH6ELMD' '004' 'Elongation MD' '%'.
add_mic 'PAH6ELTD' '005' 'Elongation TD' '%'.
COMMIT WORK AND WAIT.
WRITE: / 'COMMIT 5 MIC'.
