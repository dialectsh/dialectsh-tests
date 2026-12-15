# declare in a function makes a local
# whatever a caller's or global variable is; declare's list for an associative array it does not mark -A is split;
# a failed conversion to an indexed array in a function goes on; local - keeps expand_aliases; [[ -v $ref ]] expands
# the subscript of what it gave
"$BASH" -c 'declare -A a=(); f(){ local s="x y"; declare a=($s); declare -p a; }; f; declare -p a
f(){ local -r a=outer; g; }; g(){ declare a=(new); declare -p a; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly a=1; f(){ local a=(new); echo $?; declare a=(x); echo $?; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A c; s="x y"; c=($s); declare -p c; declare -A b=($s); declare -p b; declare c=($s); declare -p c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A g=([k]=v); f(){ declare -g -a g=(x); echo "g:$?"; declare -p g; }; f; echo after
f(){ local -A a=([k]=v); local -a a=(x) b=2; echo "local:$? $b"; declare -p a; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s expand_aliases; f(){ local -; set -o posix; }; f; shopt -p expand_aliases; shopt -o -p posix
f(){ local -; shopt -u expand_aliases; }; f; shopt -p expand_aliases
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=([x]=1); k=x; ref='"'"'a[$k]'"'"'; [[ -v $ref ]]; echo "$?"; j='"'"'$k'"'"'; [[ -v a[$j] ]]; echo $?; [[ -v a["$j"] ]]; echo $?; [[ -v "$ref" ]]; echo $?; [[ -v a[$k] ]]; echo $?; r2=a[y]; [[ -v $r2 ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
