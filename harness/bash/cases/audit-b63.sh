# [[ -v ]] expands a subscript only for a word that had
# no expansion of its own; one that had is taken as it expanded to (a key holding $( ) is not run)
"$BASH" -c 'declare -A a; key='"'"'$(echo RAN >&2)'"'"'; [[ -v a[$key] ]]; echo $?; [[ -v "a[$key]" ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=(['"'"'$k'"'"']=1); key='"'"'$k'"'"'; k=x; [[ -v a[$key] ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=([x]=1); k=x; [[ -v a[$k] ]]; echo $?; [[ -v a[x] ]]; echo $?; [[ -v "a[$k]" ]]; echo $?; [[ -v '"'"'a[$k]'"'"' ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(1 2); i=1; [[ -v a[$i] ]]; echo $?; [[ -v a[i] ]]; echo $?; [[ -v a[i+5] ]]; echo $?; [[ -v '"'"'a[$i]'"'"' ]]; echo $?; [[ -v a[-1] ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=(["a b"]=1); k="a b"; [[ -v a[$k] ]]; echo $?; [[ -v a[@] ]]; echo $?; [[ -v "a[a b]" ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
