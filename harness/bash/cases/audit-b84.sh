# a for (( )) test of a newline is there,
# a quoted ; in its header separates nothing; a break or continue in a ${ } of a for's words is made before the
# body; ${@@A} is a list as other transformations are; a prompt's octal escape of a NUL byte is nothing
"$BASH" -c 'for (( ;
 ; )); do echo multiline; break; done; for (( ;	; )); do echo tab; break; done; for ((;;
)); do echo n3; break; done; echo done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a; for ((a[$'"'"'\x3b'"'"']=1; 0; )); do :; done; for ((a['"'"';'"'"']+=1; 0; )); do :; done; echo reached; declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for x in "${ echo a; break; }"; do echo "loop:$x"; done; echo end $?
for x in a b; do for y in "${ echo a; continue 2; }"; do echo "in:$y"; done; echo after; done; echo end
for y in x "${ echo a; continue; }" b c; do echo "in:$y"; done; echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for I in : '"'"' :'"'"' unset; do if [ "$I" = unset ]; then unset IFS; else IFS=$I; fi; set -- a b; x=${@@A}; y=${*@A}; z="${*@A}"; w="${@@A}"; printf '"'"'<%s>\n'"'"' "$x" "$y" "$z" "$w" ${@@A} ${*@A} "${@@A}"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- "\000X" "\400X" "\101X" "\777Y"; printf "<%s>" "${@@P}" | od -An -c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
