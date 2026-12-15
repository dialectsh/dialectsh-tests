cap() {
  local i; ST=()
  local limit=$(( ${#FUNCNAME[@]} - ${LIM-0} ))
  for ((i = 2; i < limit ; ++i)); do ST+=("${BASH_LINENO[$((i - 1))]} ${FUNCNAME[$i]} ${BASH_SOURCE[$i]##*/}"); done
}
dbg() { LASTLINENO=(${BASH_LINENO[@]+"${BASH_LINENO[@]}"}); cap; echo "D[$2] ${ST[*]}" >&2; }
err() { echo "E[$1] st=$? ${BASH_LINENO[*]} | ${ST[*]}"; }
setlim() { LIM=$(( ${#FUNCNAME[@]} - 1 )); }
helper() {
  false
}
t1() {
  echo one
  helper
  echo notreached
}
setlim
set -eET
trap 'dbg "$BASH_SOURCE" "$_"' DEBUG
trap 'err "$_"' ERR
( t1 ) || echo "sub rc=$?"
trap - DEBUG
echo "lineno $LINENO ${FUNCNAME[*]-none}"
