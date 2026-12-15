g() { echo "${FUNCNAME[@]}" "${BASH_LINENO[@]}"; caller 0; }
h() { g; }
h
echo "$LINENO"
t() { echo in t; }
declare -F t; declare -f t >/dev/null && echo has
type -t t echo if ls
command -v echo
unset -f t; type -t t || echo gone
set -- a b c; shift; echo "$@" $#
x=1; inc() { (( x++ )); }; inc; inc; echo $x
r() { return 7; }; r; echo $?
cnt=0; trap 'cnt=$((cnt+1))' DEBUG; : ; : ; trap - DEBUG; echo "dbg $cnt"
