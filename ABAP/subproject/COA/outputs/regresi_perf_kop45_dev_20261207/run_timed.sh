#!/bin/bash
# usage: run_timed.sh harness out
H=$1; OUT=$2; S=$(dirname $H); : > $OUT
for d in 0085006234 0085006235 0085006240 0085006241 0085006242 0085006243 0085006244 0085006245 0085006270 0085006271 0085006272 0085006276 0085006277 0085006278 0085006279 0085006280 0085006281 0085006282 0085006284 0085006285 0085006286 0085003757 0085003759 0085006288; do
  f=$S/run_$(basename $H .abap)_$d.abap
  sed "s/DEFAULT '0085006278'/DEFAULT '$d'/" $H > $f
  t0=$(date +%s.%N)
  r=$(node /data/Projects/SAP/ABAP/subproject/COA/scripts/mt_run_abap.mjs $f "Development AIX" 2>&1)
  t1=$(date +%s.%N)
  echo "### $d" >> $OUT; echo "$r" >> $OUT
  echo "$d $(echo "$t1-$t0"|bc)" >> $OUT.time
done
