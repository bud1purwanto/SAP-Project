REPORT zcoa_scan_jrprev.
TYPES: BEGIN OF ty_l,
         lot TYPE qals-prueflos, matnr TYPE qals-matnr,
         charg TYPE qals-charg, werk TYPE qals-werk,
       END OF ty_l.
DATA: lt_l TYPE STANDARD TABLE OF ty_l, ls_l TYPE ty_l,
      lv_atn TYPE cabn-atinn, lv_cu TYPE mch1-cuobj_bm,
      lv_ob TYPE ausp-objek, lv_roll TYPE ausp-atwrt,
      lv_th TYPE i, lv_ts TYPE i, lv_tsm TYPE i,
      lv_pre TYPE string, lv_seq TYPE i, lv_s(3) TYPE n,
      lv_r2 TYPE ausp-atwrt, lv_i TYPE i, lv_d TYPE i,
      lv_lot2 TYPE qals-prueflos, lv_ok TYPE i,
      lv_stk TYPE i, lv_pat TYPE ausp-atwrt, lv_out TYPE string,
      lt_p TYPE STANDARD TABLE OF string, lv_p TYPE string,
      lv_n TYPE i, lv_mean TYPE qamr-mittelwert.
DATA: lt_ob TYPE STANDARD TABLE OF ausp-objek, lv_o TYPE ausp-objek.
DATA: lt_ch TYPE STANDARD TABLE OF mch1-charg, lv_c TYPE mch1-charg.
DEFINE cnt.
  SELECT COUNT( * ) INTO &3 FROM qamv AS v INNER JOIN qamr AS r
    ON r~prueflos = v~prueflos AND r~merknr = v~merknr
    WHERE v~prueflos = &1 AND v~verwmerkm LIKE &2
      AND r~anzwertg > 0.
END-OF-DEFINITION.
START-OF-SELECTION.
  SELECT SINGLE atinn INTO lv_atn FROM cabn
    WHERE atnam = 'ZZNOMORROLL'.
  SELECT prueflos matnr charg werk INTO TABLE lt_l FROM qals
    WHERE art IN ('Z02','Z03') AND matnr LIKE 'JR%'
      AND matnr = 'JRAH6I' AND charg = '0033911976'.
  SORT lt_l BY lot DESCENDING.
  DELETE lt_l FROM 3001.
  LOOP AT lt_l INTO ls_l.
    cnt ls_l-lot '____TH00' lv_th.
    IF lv_th = 0. CONTINUE. ENDIF.
    cnt ls_l-lot '____TSMD' lv_ts.
    IF lv_ts > 0. CONTINUE. ENDIF.
    SELECT COUNT( * ) INTO lv_tsm FROM qamv
      WHERE prueflos = ls_l-lot AND verwmerkm LIKE '____TSMD'.
    CLEAR: lv_cu, lv_roll.
    SELECT SINGLE cuobj_bm INTO lv_cu FROM mch1
      WHERE matnr = ls_l-matnr AND charg = ls_l-charg.
    lv_ob = lv_cu.
    SELECT SINGLE atwrt INTO lv_roll FROM ausp
      WHERE objek = lv_ob AND atinn = lv_atn AND klart = '023'.
    IF lv_roll IS INITIAL. CONTINUE. ENDIF.
    SPLIT lv_roll AT space INTO TABLE lt_p.
    DELETE lt_p WHERE table_line IS INITIAL.
    DESCRIBE TABLE lt_p LINES lv_n.
    IF lv_n < 3. CONTINUE. ENDIF.
    READ TABLE lt_p INTO lv_p INDEX lv_n.
    IF lv_p CN '0123456789'. CONTINUE. ENDIF.
    lv_seq = lv_p.
    CLEAR lv_pre.
    LOOP AT lt_p INTO lv_p FROM 1 TO lv_n - 1.
      IF lv_pre IS INITIAL. lv_pre = lv_p.
      ELSE. CONCATENATE lv_pre lv_p INTO lv_pre SEPARATED BY space.
      ENDIF.
    ENDLOOP.
    CLEAR: lv_ok, lv_d, lv_lot2.
    lv_i = lv_seq - 1.
    WHILE lv_i >= 1 AND lv_seq - lv_i <= 20 AND lv_ok = 0.
      lv_s = lv_i.
      CONCATENATE lv_pre lv_s INTO lv_r2 SEPARATED BY space.
      REFRESH lt_ob.
      SELECT objek INTO TABLE lt_ob FROM ausp
        WHERE atinn = lv_atn AND klart = '023' AND atwrt = lv_r2.
      LOOP AT lt_ob INTO lv_o.
        lv_cu = lv_o.
        REFRESH lt_ch.
        SELECT charg INTO TABLE lt_ch FROM mch1
          WHERE cuobj_bm = lv_cu AND matnr = ls_l-matnr.
        LOOP AT lt_ch INTO lv_c.
          SELECT SINGLE prueflos INTO lv_lot2 FROM qals
            WHERE charg = lv_c AND art IN ('Z02','Z03').
          IF lv_lot2 IS INITIAL. CONTINUE. ENDIF.
          cnt lv_lot2 '____TSMD' lv_ts.
          IF lv_ts > 0. lv_ok = 1. lv_d = lv_seq - lv_i. EXIT. ENDIF.
          CLEAR lv_lot2.
        ENDLOOP.
        IF lv_ok = 1. EXIT. ENDIF.
      ENDLOOP.
      lv_i = lv_i - 1.
    ENDWHILE.
    IF lv_ok = 0. CONTINUE. ENDIF.
    CONCATENATE lv_roll ' %' INTO lv_pat.
    SELECT COUNT( * ) INTO lv_stk FROM ausp
      WHERE atinn = lv_atn AND klart = '023' AND atwrt LIKE lv_pat.
    WRITE: / ls_l-lot, ls_l-matnr, ls_l-charg, lv_roll.
    WRITE: / lv_lot2, lv_r2, lv_d, lv_tsm, lv_th.
    SELECT v~verwmerkm r~anzwertg r~mittelwert FROM qamv AS v
      INNER JOIN qamr AS r ON r~prueflos = v~prueflos
        AND r~vorglfnr = v~vorglfnr AND r~merknr = v~merknr
      INTO (lv_pat, lv_stk, lv_mean)
      WHERE v~prueflos = lv_lot2 AND r~anzwertg > 0
        AND ( v~verwmerkm LIKE 'PAH6TS%'
           OR v~verwmerkm LIKE 'PAH6EL%' ).
      WRITE: / lv_pat, lv_stk, lv_mean.
    ENDSELECT.
  ENDLOOP.
