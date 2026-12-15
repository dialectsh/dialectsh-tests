# associative arrays list in bash's hash-table order (FNV-1, 1024 buckets growing fourfold, newest first in a
# bucket); @K quotes as declare -p; ${!a[@]op} is indirection through the values
declare -A m
for k in foo bar baz qux quux corge grault garply waldo fred plugh xyzzy thud; do m[$k]=${#k}; done
echo "${!m[@]}"; unset 'm[foo]' 'm[qux]'; m[foo]=1; m[new]=2; echo "${!m[@]}"
declare -p m; echo "${m[@]@K}"; printf '<%s>' "${m[@]@k}"; echo
for k in "${!m[@]}"; do printf '%s=%s ' "$k" "${m[$k]}"; done; echo
declare -A q=(["b c"]="x y" [d]='q"uo' [e]="" ['$f']=$'t\tab'); declare -p q; echo "${q[@]@K}"
declare -A big; for ((i = 1; i <= 2100; i++)); do big[k$i]=$i; done
for ((i = 1; i <= 2100; i += 3)); do unset "big[k$i]"; done; for ((i = 1; i <= 300; i++)); do big[n$i]=1; done
echo "${!big[@]}" | cksum
declare -A ind=([a]=x); x=hello; echo "${!ind[@]:0:2} ${!ind[@]/l/L}"
a=(x); echo "[${!a[0]}]" "[${!a[1]}]"; e=(); echo "[${!e[@]:-empty}]"
(echo "${!nope:-d}"); echo "st=$?"
(set -u; declare -a u; echo "${!u[@]:-d}"; echo "${!u[@]#x}"); echo "st=$?"
