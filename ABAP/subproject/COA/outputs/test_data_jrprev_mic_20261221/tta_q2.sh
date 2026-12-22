s=$1; old=$2
sed "s/@SO/$old/g" tta_delso.tpl > tta_delso_$s.abap; timeout 60 node run_data_abap.mjs $s tta_delso_$s.abap
timeout 60 node run_data_abap.mjs $s tta_so_ic2.abap > tta_so_ic2_$s.txt; tail -2 tta_so_ic2_$s.txt
so=$(grep -oE "(COMMIT|EXISTING) SO +[0-9]+" tta_so_ic2_$s.txt | grep -oE "[0-9]+$"); [ -z "$so" ] && exit; so=$(printf %010d $so)
sed "s/@SO/$so/;s/@MAT/SRCZCI/;s/@CODE/CZC/;s/@TYPE/ZEM/" tta_cfg_so.tpl > tta_cfg_ic_$s.abap
timeout 60 node run_data_abap.mjs $s tta_cfg_ic_$s.abap | tail -1
sed "s/@SO/$so/g" tta_do.tpl > tta_do_ic_$s.abap
timeout 60 node run_data_abap.mjs $s tta_do_ic_$s.abap | tee tta_do_ic_$s.txt
d=$(grep "COMMIT DO" tta_do_ic_$s.txt | awk '{print $3}'); [ -z "$d" ] && exit; d=$(printf %010d $d)
sed "s/@DO/$d/;s/@MAT/SRCZCI/g;s/@B1/$3/;s/@B2/$4/;s/@LG/2306/g" tta_split0.tpl > tta_split_ic_$s.abap; timeout 60 node run_data_abap.mjs $s tta_split_ic_$s.abap
sed "s/@DO/$d/g" tta_dochk.tpl > tta_dochk_$s.abap; timeout 60 node run_data_abap.mjs $s tta_dochk_$s.abap
