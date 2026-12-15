# an empty array in
# arithmetic under set -u; a single-quoted key of an associative array in (( )); a subscript in an integer
# variable's value; let with an empty associative key; the right side of a[i]=v before its subscript;
# PIPESTATUS after a case or for that runs no command; a tilde after = in a case word; name[ as a case word
"$BASH" -c 'set -u; a=(); ((a+1)); echo $?; declare -A h=(); echo $((h+1)); a=([1]=7); echo $((a+1))
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; declare -a a; echo $((a+1)); echo notreached
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h; ((h['"'"'one'"'"']=3)); echo "${h[one]-missing}"; ((h["two"]=4)); echo "${h[two]-missing}"; echo $(( h['"'"'one'"'"'] + h["two"] ))
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h; h[one]=1; echo $(( h['"'"'one'"'"'] )); k="'"'"'one'"'"'"; h[$k]=9; echo $(( h[$k] )) ${!h[@]}; h['"'"'a b'"'"']=3; echo $(( h['"'"'a b'"'"'] * 2 )); ((h['"'"'x'"'"']=1, h['"'"'y'"'"']=2)); echo $(( h['"'"'x'"'"']+h['"'"'y'"'"'] ))
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(5 6); echo $(( a['"'"'1'"'"'] )) 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(0 7); i=1; declare -i n=2; n+='"'"'a[$i]'"'"'; echo "$n"; declare -i m='"'"'a[$i]'"'"'; echo "$m"; m='"'"'a[$i]+1'"'"'; echo $m; p=k; k=1; declare -i p; p+=k++; echo "$p"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h; k=; let '"'"'h[$k]=1'"'"' 2>/dev/null; echo "$? ${#h[@]}"; k=a; let '"'"'h[$k]=1'"'"'; echo "$? ${!h[@]}"; let '"'"'h[$k]++'"'"'; echo ${h[a]}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '((a[i]=++i)); echo "${!a[@]}"; j=0; ((b[j++]=j)); echo "${!b[@]} ${b[@]}"; j=0; ((c[j++]+=j)); echo "${!c[@]} ${c[@]} $j"; j=0; ((d[j++]=d[j++]=5)); echo "${!d[@]} ${d[@]} $j"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false; case x in y) :;; esac; echo "$? ${PIPESTATUS[0]}"; false; case x in x) ;; esac; echo "$? ${PIPESTATUS[0]}"; case x in x) false | true;& y) ;; esac; echo "$? ${PIPESTATUS[@]}"; false; for i in; do :; done; echo "$? ${PIPESTATUS[0]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'HOME=/h; case path=~ in path=/h) echo hit;; esac; case path=~:~ in path=/h:/h) echo hit;; esac; case ~ in /h) echo t;; esac; case a~ in a~) echo n;; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'case tag[ in *) echo ok;; esac; case a[b in a[b) echo ok2;; esac; case a[1] in a\[1\]) echo ok3;; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
