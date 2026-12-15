x=old; declare -n q=x; readonly q; q=new; echo "x=$x"
declare -n r=y; read -ra r <<< 'one two'; declare -p r y
z=value; unset -n z; echo "${z-unset}"
declare -n w; w='a bad'; echo "st=$?"
declare -n a="b[0]" b="a[0]"; echo "<$a>"
declare -A h=([key]=yes); k=key; declare -n hr='h[$k]'; echo "<$hr>"; hr=new; echo "${h[key]}"
declare -n xr=xv; declare -x xr=5; declare -p xv
