dbg() { LL="$L"; L="${BASH_LINENO[0]} $2"; echo "dbg L=$L" >&2; }
ex() { echo "exit st=$? L=$L LL=$LL"; }
set -T
trap 'dbg "$BASH_SOURCE" "$_"' DEBUG
trap 'ex' EXIT
f() {
  set -u
  echo "$unset_parameter"
}
f
echo notreached
