# declare -p of a missing function says so (export its own way); readonly -pf NAME makes NAME readonly (-p passed
# over); read -t timing out just after a backslash is a timeout (142), not end of input
"$BASH" -c 'declare -pf missing; echo "st=$?"; declare -pF missing; echo "st=$?"; declare -fx missing; echo "st=$?"
export -pf missing; echo "st=$?"; typeset -pfx missing; echo "st=$?"
f(){ :; }; readonly -pf nope; echo "st=$?"; readonly -pf f; declare -pF f; readonly -fp
{ printf "x\\\\"; sleep 1; } | { read -t .2 v; echo "read st=$?"; }' b95 2>&1
