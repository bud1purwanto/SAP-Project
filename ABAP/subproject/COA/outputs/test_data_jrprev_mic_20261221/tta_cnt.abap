REPORT zcoa_tta_cnt.
DATA: lt TYPE STANDARD TABLE OF qals, ls TYPE qals, th TYPE i,
      ts TYPE i, tsm TYPE i, s TYPE string, n TYPE i.
START-OF-SELECTION.
  SELECT * INTO TABLE lt FROM qals WHERE werk LIKE 'TTA%'
    AND art IN ('Z02','Z03').
  DESCRIBE TABLE lt LINES n. WRITE: / 'lots', n.
  LOOP AT lt INTO ls.
    SELECT COUNT( * ) INTO th FROM qamv AS v INNER JOIN qamr AS r
      ON r~prueflos = v~prueflos AND r~merknr = v~merknr
      WHERE v~prueflos = ls-prueflos AND v~verwmerkm LIKE '____TH00'
      AND r~anzwertg > 0.
    SELECT COUNT( * ) INTO ts FROM qamv AS v INNER JOIN qamr AS r
      ON r~prueflos = v~prueflos AND r~merknr = v~merknr
      WHERE v~prueflos = ls-prueflos AND v~verwmerkm LIKE '____TSMD'
      AND r~anzwertg > 0.
    SELECT COUNT( * ) INTO tsm FROM qamv
      WHERE prueflos = ls-prueflos AND verwmerkm LIKE '____TSMD'.
    s = |{ ls-prueflos } { ls-matnr } { ls-charg } { ls-werk } | &&
        |TH={ th } TS={ ts } TSMIC={ tsm } { ls-enstehdat }|.
    WRITE / s.
  ENDLOOP.
