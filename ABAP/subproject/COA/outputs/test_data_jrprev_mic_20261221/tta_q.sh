s=$1; so=$2
sed "s/@SO/$so/g" tta_sched.tpl > tta_sched_$s.abap; timeout 60 node run_data_abap.mjs $s tta_sched_$s.abap
timeout 60 node run_data_abap.mjs $s tta_cfg_ic_$s.abap | tail -1
timeout 60 node run_data_abap.mjs $s tta_do_ic_$s.abap | tee tta_do_ic_$s.txt
d=$(grep "COMMIT DO" tta_do_ic_$s.txt | awk '{print $3}'); [ -z "$d" ] && exit; d=$(printf %010d $d)
sed "s/@DO/$d/;s/@MAT/SRCZCI/g;s/@B1/$3/;s/@B2/$4/;s/@LG/2306/g" tta_split0.tpl > tta_split_ic_$s.abap; timeout 60 node run_data_abap.mjs $s tta_split_ic_$s.abap
sed "s/@DO/$d/g" tta_dochk.tpl > tta_dochk_$s.abap; timeout 60 node run_data_abap.mjs $s tta_dochk_$s.abap
