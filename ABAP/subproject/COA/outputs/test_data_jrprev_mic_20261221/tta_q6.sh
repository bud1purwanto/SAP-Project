s=$1
timeout 60 node run_data_abap.mjs $s tta_so_coa.abap > tta_so_coa_$s.txt; tail -2 tta_so_coa_$s.txt
so=$(grep -oE "(COMMIT|EXISTING) SO +[0-9]+" tta_so_coa_$s.txt | grep -oE "[0-9]+$"); [ -z "$so" ] && exit; so=$(printf %010d $so)
sed "s/@SO/$so/;s/@MAT/SRCBUX/;s/@CODE/CBU/;s/@TYPE/EPX/;s/'TA01'/'SB01'/" tta_cfg_so.tpl > tta_cfg_coa_$s.abap
timeout 60 node run_data_abap.mjs $s tta_cfg_coa_$s.abap | tail -3
sed "s/@SO/$so/g" tta_do.tpl > tta_do_coa_$s.abap
timeout 60 node run_data_abap.mjs $s tta_do_coa_$s.abap | tee tta_do_coa_$s.txt
d=$(grep "COMMIT DO" tta_do_coa_$s.txt | awk '{print $3}'); [ -z "$d" ] && exit; d=$(printf %010d $d)
sed "s/@DO/$d/;s/@MAT/SRCBUX/g;s/@B1/$2/;s/@B2/$3/;s/@LG/2804/g" tta_split0.tpl > tta_split_coa_$s.abap; timeout 60 node run_data_abap.mjs $s tta_split_coa_$s.abap
sed "s/@DO/$d/g" tta_dochk.tpl > tta_dochk_$s.abap; timeout 60 node run_data_abap.mjs $s tta_dochk_$s.abap
f=baseline_b_dev.abap; sed "s/0085006319/$d/" $f > tta_baseline_$s.abap; timeout 90 node run_data_abap.mjs $s tta_baseline_$s.abap > tta_baseline_$s.txt 2>&1; cat tta_baseline_$s.txt
