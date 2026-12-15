x=1; declare -n r=x; echo "$r ${!r}"; r=5; echo "x=$x"; declare -p r
declare r=7; echo "x=$x"
a=(p q s); declare -n ra=a; echo "${ra[1]} ${#ra[@]} ${ra[*]}"; ra[3]=t; echo "${a[*]}"; ra+=(u); echo "${a[*]}"
f(){ local -n out=$1; out=fromf; }; f res; echo "res=$res"
g(){ local -n arr=$1; arr=(); arr+=(1 2); }; g L; declare -p L
declare -n e=a[1]; echo "e=$e"
unset r; echo "x=[${x-unset}]"; declare -p r
declare -n z=x; unset -n z; declare -p z 2>&1; echo "x=${x-unset}"
declare -n w; w=y; declare -p w; y=9; echo "w=$w"
[[ -R e ]] && echo isref; [[ -v ra ]] && echo set
declare -n bad=1x; echo st=$?
(( r2 = 3 )); declare -n q=n1; (( q = 4 )); echo "n1=$n1"; echo $(( q + 1 ))
h(){ local -n hr=hv; hr=inh; }; h; echo "hv=$hv"
declare -n c1=c2; declare -n c2=c1; echo "[$c1]" 2>&1
read -r q <<< rd; echo "n1=$n1"
printf -v q '%s' pv; echo "n1=$n1"
declare -A m=([k]=v); declare -n rm=m; echo "${rm[k]} ${!rm[@]}"
