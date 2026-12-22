s=$1
sed "s/@SO/$2/g;s/@B1/$3/;s/@B2/$4/;s/@DATE/$5/g" tta_413.tpl > tta_413_$s.abap; timeout 60 node run_data_abap.mjs $s tta_413_$s.abap | tee tta_413_$s.txt
grep -q COMMIT tta_413_$s.txt && timeout 60 node run_data_abap.mjs $s tta_pgi_ic_$s.abap
