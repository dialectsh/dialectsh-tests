# an expansion in a subscript of (( )), $(( )) or
# for (( )) may hold ] or [ (traced with them escaped); an empty subscript assigns nothing; declare -gi tells an error
# under its name; a subscripted name is one error token
"$BASH" -c 'declare -A h; for k in '"'"'a]b'"'"' '"'"'a[b'"'"' '"'"']'"'"' '"'"'a b]'"'"' '"'"'$x'"'"' x; do ((h[$k]++)); ((h["$k"]+=2)); echo -n "$((h[$k]+=1)) "; done; echo; declare -p h
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h; k='"'"'a]b'"'"'; for ((h[$k]=0; h[$k]<3; h[$k]++)); do :; done; echo "${h[$k]}"; a=(1 2 3); i='"'"'1+1'"'"'; echo $((a[$i]))
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h; k='"'"'a]b'"'"'; set -x; ((h[$k]++)); ((h[x$k]++)); set +x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(8); k=; ((++a[$k])); echo $? "${a[0]}"; ((a[$k]++)); echo $? "${a[0]}"; ((a[$k$k]=1)); echo $? "${a[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(8); k=; echo $((a[$k]=1)); echo "${a[*]}"; let "a[$k]=1"; echo $? "${a[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ declare -gi n=1/0; }; f; echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(0); let '"'"'x/=a[0]'"'"'; ((x%=a[a[0]])); echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
