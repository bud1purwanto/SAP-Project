import sys
src, dst = sys.argv[1], sys.argv[2]
L = open(src).read().split('\n')
anchor = '    " 09/12/2026 (no.15): simpan lot tahap mapping (setelah TTA/multi-level)'
i = L.index(anchor)
assert L.count(anchor) == 1
block = '''    " 21/12/2026 (no.26): MIC Base Film/Converting lintas material
    " (non-TTA), mis. SRAPHI dari JR JRATBI: PAPH* -> PATB* di lot.
    IF GV_TTA <> 'X' AND INS IS NOT INITIAL AND
       LV_QMIC = IT_ZMAP-MIC AND
       ( IT_ZMAP-MAPPING CS 'SR Base Film'  OR
         IT_ZMAP-MAPPING CS 'JR Base Film'  OR
         IT_ZMAP-MAPPING CS 'SR Converting' OR
         IT_ZMAP-MAPPING CS 'JR Converting' ).
      PERFORM XMAT_MAP_MIC USING IT_ZMAP-MIC INS
                           CHANGING LV_QMIC.
    ENDIF.
'''.rstrip('\n').split('\n')
L[i:i] = block
end = L.index('ENDFORM.                    " TTA_MAP_MIC')
form = '''*&---------------------------------------------------------------------*
*&      Form  XMAT_MAP_MIC
*&---------------------------------------------------------------------*
* 21/12/2026 (tracker no.26, DO PRD 0085463349): roll tahap mapping
* dibuat dari material lain (SRAPHI <- JR JRATBI). MIC mapping PAPH*
* tidak ada di lot (PATB*) -> terjemahkan dengan material lot aktual
* (aturan TTA_MAP_MIC: RULE/SUFFIX/DESC, hasil wajib ada di lot).
* Hanya bila MIC persis tidak ada di lot, MIC bukan barrier, dan tipe
* film lot (MATNR+2(3)) beda dengan tipe film MIC (MIC+1(3)).
*----------------------------------------------------------------------*
FORM XMAT_MAP_MIC USING    P_MIC
                           P_LOT
                  CHANGING P_QMIC.
  TYPES: BEGIN OF TY_XMC,
           MIC  TYPE QPMK-MKMNR,
           LOT  TYPE QALS-PRUEFLOS,
           QMIC TYPE QPMK-MKMNR,
         END OF TY_XMC.
  STATICS: ST_XMC TYPE HASHED TABLE OF TY_XMC
             WITH UNIQUE KEY MIC LOT.
  DATA: LS_XMC TYPE TY_XMC,
        LV_MIC TYPE QPMK-MKMNR,
        LV_MAT TYPE MARA-MATNR,
        LV_MK  TYPE QAMV-MERKNR.
  P_QMIC = P_MIC.
  CHECK P_LOT IS NOT INITIAL.
  LV_MIC = P_MIC.
  READ TABLE ST_XMC INTO LS_XMC
    WITH TABLE KEY MIC = LV_MIC LOT = P_LOT.
  IF SY-SUBRC = 0.
    P_QMIC = LS_XMC-QMIC.
    RETURN.
  ENDIF.
  LS_XMC-MIC  = LV_MIC.
  LS_XMC-LOT  = P_LOT.
  LS_XMC-QMIC = LV_MIC.
  DO 1 TIMES.
    CHECK STRLEN( LV_MIC ) = 8.
    " Barrier tetap lewat jalur MVTR/OTR di GET_MIC
    CHECK NOT ( LV_MIC CS 'MVTR' OR LV_MIC CS 'WVTR' OR
                LV_MIC CS 'OTR'  OR LV_MIC CS 'O2TR' ).
    SELECT SINGLE MERKNR INTO LV_MK FROM QAMV
      WHERE PRUEFLOS  = P_LOT
        AND VERWMERKM = LV_MIC.
    CHECK SY-SUBRC <> 0.
    SELECT SINGLE MATNR INTO LV_MAT FROM QALS
      WHERE PRUEFLOS = P_LOT.
    CHECK STRLEN( LV_MAT ) >= 5.
    " Tipe film sama = masalah mapping/plan, biarkan as-is
    CHECK LV_MIC+1(3) <> LV_MAT+2(3).
    PERFORM TTA_MAP_MIC USING LV_MIC LV_MAT P_LOT
                        CHANGING LS_XMC-QMIC.
  ENDDO.
  INSERT LS_XMC INTO TABLE ST_XMC.
  P_QMIC = LS_XMC-QMIC.
ENDFORM.                    " XMAT_MAP_MIC'''.split('\n')
L[end+1:end+1] = form
open(dst,'w').write('\n'.join(L))
