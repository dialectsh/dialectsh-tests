# messages and statuses of misused builtins, as bash gives them
break; echo "st=$?"; continue 2; echo "st=$?"
f() { break; }; for i in 1; do f; echo in; done; echo "st=$?"
read -u 9 x; echo "st=$?"; read -u x y; echo "st=$?"; mapfile -u 9 a; echo "st=$?"
getopts; echo "st=$?"; getopts a; echo "st=$?"
hash -r -p; echo "st=$?"
alias a=b; alias -p nosuch x=y; echo "st=$?"; alias x; echo "st=$?"; unalias -a
g() { g; }; ( FUNCNEST=5 g ); echo "st=$?"
( set -u; a=(); echo "${#a[@]}" "${#@}"; echo ${undefined[@]} "${undefined[@]}" ${!undefined[@]}; declare -a b; echo ${#b[@]}; echo no ); echo "st=$?"
( set -u; declare -A c; echo ${#c[@]}; echo no ); echo "st=$?"; ( set -u; echo ${#undefined[*]} ); echo "st=$?"
