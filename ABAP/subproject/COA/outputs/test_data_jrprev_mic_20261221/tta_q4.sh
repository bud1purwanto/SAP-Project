s=$1; d=$2
sed "s/@DO/$d/g" tta_route.tpl > tta_route_$s.abap; timeout 60 node run_data_abap.mjs $s tta_route_$s.abap
timeout 60 node run_data_abap.mjs $s tta_pgi_ic_$s.abap
