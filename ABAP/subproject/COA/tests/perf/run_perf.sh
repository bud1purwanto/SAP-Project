#!/bin/bash
# usage: run_perf.sh <harness> <server> <label> <outcsv> DO...
H=$1; SRV=$2; LBL=$3; OUT=$4; shift 4
T=$(mktemp -d)
[ -f "$OUT" ] || echo "system;label;do;run;getdata_us;mic_rows;roll_rows;wall_s;ts" > "$OUT"
for d in "$@"; do for run in 1 2 3; do
  sed "s/DEFAULT '0085006278'/DEFAULT '$d'/" $H > $T/h.abap
  t0=$(date +%s.%N)
  r=$(node /data/Projects/SAP/ABAP/subproject/COA/scripts/mt_run_abap.mjs $T/h.abap "$SRV" 2>&1)
  t1=$(date +%s.%N)
  p=$(echo "$r" | grep '^PERF' | head -1 | tr -d ',' | awk '{print $2";"$3";"$4}')
  [ -z "$p" ] && p="ERR;;"
  echo "$SRV;$LBL;$d;$run;$p;$(echo "$t1-$t0"|bc);$(date +%FT%T)" >> "$OUT"
  [ $run = 1 ] && echo "$r" > "${OUT%.csv}_${SRV// /_}_$d.txt"
done; done
