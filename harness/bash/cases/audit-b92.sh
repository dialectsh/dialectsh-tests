# Config-map idioms: an empty associative key in ${a[$k]:=v} ends the shell; one in key-value pairs is told and
# left out; a readonly assignment under set -e exits where it is (the EXIT trap sees the locals)

"$BASH" -c 'k=; declare -A c=("$k" v a 1); echo n=${#c[@]} ${!c[*]} $?
k=; declare -A c=(a 1 "$k" v b 2); echo n=${#c[@]} ${!c[*]}
set -e; k=; declare -A c=("$k" v a 1); echo n=${#c[@]}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo c:${t-none}:$?'"'"' EXIT; f(){ local t=w; readonly m=1; m=2; echo no; }; f
set -e; trap '"'"'echo c:${t-none}:$?'"'"' EXIT; f(){ local t=w; readonly m=1; read m <<< x; echo no; }; f
set -e; trap '"'"'echo c:${t-none}:$?'"'"' EXIT; f(){ local t=w; readonly m=1; m=2 || echo or; echo after; }; f
trap '"'"'echo c:${t-none}:$?'"'"' EXIT; f(){ local t=w; readonly m=1; m=2; echo yes; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
