# base#number diagnostics, a
# carriage return is no blank, a subscript apart from its name, a compound assignment's error token, a negative
# subscript's message as written and no variable left behind, a[@] and a[*] told at each use, set -u and a missing
# element of a scalar, single-quoted pieces of an associative key, $'...' and $"..." in subscripts and arithmetic,
# an associative assignment with $'...' before a pipeline
"$BASH" -c 'for e in '"'"'08#1'"'"' '"'"'02#'"'"' '"'"'02#1'"'"' '"'"'0#1'"'"' '"'"'2##'"'"' '"'"'2##1'"'"' '"'"'2#1#'"'"' '"'"'2#'"'"'; do echo $(( e )) 2>&1; done 2>&1 | sed '"'"'s/^[^:]*: line [0-9]*: //'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$'"'"'3\r'"'"'; ((x++)); echo "$? ${#x}"; x=" 3 "; echo $((x+1)); ((a [0]=1)); echo $?; ((h[a][b]=1)); echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=1; ((x/=0,5)); ((x%=0 , 3)); ((x/=0+0)); ((a[1]/=0,1)); echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'i=-2; a=(1); ((a[i]=7)); echo $?; let "b[-1]=3"; declare -p b; f(){ local -a q; ((q[-1]=3)); declare -p q; }; f; declare -n r=c; ((r[-3]=1)); declare -p c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(9 8); ((a[@]=3)); echo "$? ${a[*]}"; echo $((a[*]+1)); ((a[@]++)); echo "$? ${a[*]}"; declare -A h=([x]=1); ((h[@]=3)); echo "${h[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=4; set -u; echo $((x[1])); ((x[1]++)); echo "$? ${x[*]}"; y=; echo $((y[2])); echo $((u[1])); echo notreached
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h; ((h[part'"'"' two'"'"']=1)); ((h[x'"'"'$y'"'"']=1)); ((h['"'"'a b'"'"']=1)); for k in "${!h[@]}"; do echo "<$k>"; done | sort
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=([a]=ok); echo "${a[$'"'"'\141'"'"']-miss}:${a[$"a"]-miss}" ${a[$'"'"'\141'"'"']-miss}; echo $((a[$'"'"'\x61'"'"'])); echo $(( $"2" + 1 )); b=(5 6); echo ${b[$'"'"'1'"'"']}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo $(( $'"'"'2'"'"' + 1 )); echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a; a[$'"'"'x\ty'"'"']=1; echo "${!a[@]}" | od -An -c; a[$'"'"'q'"'"']=2; echo "${a[q]}" | cat
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
