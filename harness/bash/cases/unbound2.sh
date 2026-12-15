dbg() { echo "dbg C=$BASH_COMMAND L=${BASH_LINENO[*]} F=${FUNCNAME[*]}" >&2; }
set -eET
trap 'dbg' DEBUG
trap 'echo exit' EXIT
setup() {
  set -u
  echo "$unset_parameter"
}
p() { setup "$1"; }
p x
