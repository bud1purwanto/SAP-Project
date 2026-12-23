import re
for s in ('dev','sandbox-new'):
    t=open(f'ZQMI_COA_F01_{s}_orig.abap').read()
    i=t.index('\nFORM ALIAS_APPLY_LIMIT'); j=t.index('ENDFORM',i); b=t[i:j]
    def r(a,c,n=1):
        global b
        assert b.count(a)==n,(a,b.count(a)); b=b.replace(a,c)
    r("        LV_NOINS TYPE QALS-PRUEFLOS.\n","        LV_NOINS TYPE QALS-PRUEFLOS,\n        LS_AML   TYPE TY_AMIC,\n        LV_LMIC  TYPE ZMAP_COA-MIC.\n")
    r("""  " Tanpa lot: spec dari plan""","""  " 23/12/2026 (DO PRD 0085461242): MIC kunci mapping = MIC material
  " asli hasil terjemahan alias (GT_AMIC), bukan MIC lot. BATCH_MIC bisa
  " MIC material lain bila lot lintas material (XMAT/TTA), sehingga
  " limit mapping tidak ketemu dan jatuh ke spec lot.
  LV_LMIC = PS_DATA-BATCH_MIC.
  READ TABLE GT_AMIC INTO LS_AML
    WITH KEY VBELN = PS_DATA-VBELN
             AMAT  = PS_DATA-COA_MAT
             MATNR = PS_DATA-MATNR
             AMIC  = PS_DATA-MIC.
  IF SY-SUBRC = 0 AND LS_AML-BMIC IS NOT INITIAL.
    LV_LMIC = LS_AML-BMIC.
  ENDIF.
  " Tanpa lot: spec dari plan""")
    r("MIC      = PS_DATA-BATCH_MIC","MIC      = LV_LMIC",2)
    open(f'ZQMI_COA_F01_{s}_patch.abap','w').write(t[:i]+b+t[j:])
