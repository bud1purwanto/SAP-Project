REPORT zcoa_map_b_preflight.
DATA: n TYPE i, m TYPE qpmk, fm TYPE tfdir.
SELECT COUNT( * ) INTO n FROM lips AS i INNER JOIN likp AS h
  ON h~vbeln = i~vbeln
  WHERE i~matnr = 'SRAH6I' AND h~kunag = '1141000514'
    AND i~vbeln NOT IN ('0085004999','0085006319')
    AND i~posnr < '900000'.
WRITE: / 'DO LAMA', n.
SELECT * FROM qpmk INTO m WHERE mkmnr LIKE 'PAH6%'
  AND ( mkmnr LIKE '____TS%' OR mkmnr LIKE '____EL%'
        OR mkmnr LIKE '____TH00' ).
  WRITE: / 'MIC MASTER', m-werks, m-mkmnr, m-version.
ENDSELECT.
SELECT * FROM tfdir INTO fm WHERE funcname LIKE 'Z%COA%'.
  WRITE: / 'FM', fm-funcname.
ENDSELECT.
