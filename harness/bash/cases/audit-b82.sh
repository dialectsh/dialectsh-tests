# an integer variable only declared is 0 in its own
# assignment under set -u (an integer array's element is not), declare -gi expands a subscript's $i where it runs,
# and a single-quoted subscript in (( )) may hold a ]
"$BASH" -c 'set -u; declare -i n; n=n+1; echo $n; declare -i m=m+2; echo $m; f(){ local -i c=c+5; echo $c; }; f; declare -i k; j=k+3; k=j; echo $k
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; declare -ia a; a[1]=a[1]+1; echo ${a[1]-unset}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; declare -iA a; a[k]=a[k]+1; echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; declare -ia a; a[1]=7; a[0]=a+1; a[1]+=2; declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(4 5); i=1; f(){ declare -gi n='"'"'a[$i]'"'"'; local i=0; declare -gi m='"'"'a[$i]'"'"'; }; f; echo $n $m
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a; ((a['"'"'x]y'"'"']++)); echo "${a['"'"'x]y'"'"']-missing}" $((a['"'"'x]y'"'"']+1)); ((a['"'"'k'"'"']=2, a['"'"'[x'"'"']=3)); declare -p a; echo $((a['"'"'k'"'"']*a['"'"'[x'"'"']))
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
