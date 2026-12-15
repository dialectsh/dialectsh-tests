# a key/value list's [k]=v word is that text; a key an
# expansion gives keeps its control bytes (\001, \002); an indexed array's element written @ or * is a bad subscript
"$BASH" -c 'declare -A a=(foo [x]=bar); declare -p a; declare -A b=(foo [x]=bar k2 v2); declare -p b; declare -A c=(k v); c+=(foo [y]+=z); declare -p c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a; k=$'"'"'a\001b'"'"'; a[$k]=hit; echo "${a[$k]-miss}" ${a[$k]-miss} "${a["$k"]-miss}"; v=${a[$k]}; echo "<$v>"; k2=$'"'"'x\002y'"'"'; printf -v "a[$k2]" v; read "a[$k2]" <<< w; echo "${a[$k2]}"; declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=([k]=1); echo $(( a['"'"'k'"'"'] + 1 )); k=k; echo ${a[$k]} ${a[k]}; declare -A b; b[@]=v; b[*]=w; declare -p b
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(x)
a[@]=new
echo "${a[0]} $?"
a[*]+=y
declare a[@]=z; echo $? ${a[0]}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
