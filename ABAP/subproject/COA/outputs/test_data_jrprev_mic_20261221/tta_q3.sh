s=$1; d=$2; dt=$3
sed "s/@DO/$d/g" tta_pick.tpl > tta_pick_$s.abap; timeout 60 node run_data_abap.mjs $s tta_pick_$s.abap
sed "s/@DO/$d/g" tta_udz05.tpl > tta_udz05_$s.abap; timeout 60 node run_data_abap.mjs $s tta_udz05_$s.abap
sed "s/@DO/$d/;s/@DATE/$dt/" tta_pgi.tpl > tta_pgi_ic_$s.abap; timeout 60 node run_data_abap.mjs $s tta_pgi_ic_$s.abap
