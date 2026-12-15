# read's last name keeps a delimiter
# that stripped whitespace other than a blank or newline (\r) uncovers; a compound subscript may hold operators; in a
# single-quoted span of a double-quoted ${x:-word}, \' is a backslash and the quote that ends the span
"$BASH" -c 'for s in $'"'"'a,b,\r'"'"' $'"'"'a,b,\v'"'"' '"'"'a,b, '"'"' $'"'"'a,b,\r\r'"'"' $'"'"'a,b, \r'"'"' $'"'"'a,b,\r '"'"' '"'"'a,b,,'"'"' $'"'"'a,b,\t\t'"'"' $'"'"'a,b\r'"'"'; do printf '"'"'%s\n'"'"' "$s" | { IFS=$'"'"', \r\v\t'"'"' read -r k v; printf '"'"'%s/%s|'"'"' "$k" "$v" | od -An -c | tr -s '"'"' '"'"'; }; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'a,b,\r\n'"'"' | while IFS=$'"'"',\r'"'"' read -r k v; do echo "$k/$v"; done; printf '"'"'a,b,\r\n'"'"' | { IFS=$'"'"',\r'"'"' read -r k; echo "$k" | od -An -c; }
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=([1<<2]=x); echo "${!a[@]}"; a=([1<<2]+=x [ 2 ]=y [(1)]=z); declare -p a; i=3; a=([i>2]=t); declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A h=([a|b]=1 [c;d]=2); declare -p h; a=( [a<b] ); declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%s\n'"'"' "${x:-'"'"'can\'"'"'t}" "${x:-can\'"'"'t}" "${x:-'"'"'a}b'"'"'}" "${x:-'"'"'a\\'"'"'b}"; x=v; printf '"'"'%s\n'"'"' "${x:+'"'"'can\'"'"'t}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
