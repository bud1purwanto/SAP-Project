set -e
T="Development AIX"
MAN=manifest_dev.json CH=60 node load.mjs "$T" ins MARA MAKT MARC MARM MVKE CAWN CAWNT MCH1 MCHA INOB KSSK ZBATCHISTORY AFPO QALS QAMV QAMR ZMAP_COA MAPL PLKO PLAS PLPO PLMK QPMK QPMT
MAN=manifest_dev.json CH=40 node load.mjs "$T" ins MKPF AUFM MSEG
MAN=manifest_dev.json CH=30 node load.mjs "$T" ins LIKP LIPS VBUK VBUP VBFA VBAK VBAP VBKD VBPA VEKP VEPO
MAN=manifest_dev.json CH=300 node load.mjs "$T" ins AUSP
MAN=manifest2.json CH=60 node load.mjs "$T" ins MCH1 MCHA INOB KSSK QALS QAMV QAMR QASE AFPO
MAN=manifest2.json CH=40 node load.mjs "$T" ins MKPF AUFM MSEG
MAN=manifest2.json CH=300 node load.mjs "$T" ins AUSP
MAN=manifest3.json CH=40 node load.mjs "$T" ins MKPF AUFM MSEG AFPO
MAN=manifest4.json CH=60 node load.mjs "$T" ins QAMR QAMV
echo DONE
