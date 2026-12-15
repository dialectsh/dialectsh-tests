set -- -a -b val -c rest
while getopts ":ab:c" o; do echo "o=$o OPTARG=${OPTARG-} OPTIND=$OPTIND"; done; shift $((OPTIND-1)); echo "rest=$*"
OPTIND=1; set -- -x; getopts "a" o; echo "o=$o $?"
OPTIND=1; set -- -ab; while getopts "ab" o; do echo $o; done
f() { local OPTIND; while getopts "q:" o "$@"; do echo "$o $OPTARG"; done; }; f -q 1 -q2
shift 5; echo "shift=$?"
command -v echo ls nosuch; echo "cv=$?"
type -t echo f ls if
echo "$LINENO"
g() { caller 0; echo "${BASH_SOURCE[0]} ${FUNCNAME[0]} ${BASH_LINENO[0]}"; }; g
printf '%s\n' 'echo "src $# $1"; return 4; echo no' > ${TMPDIR:-/tmp}/s2.sh
. ${TMPDIR:-/tmp}/s2.sh a b; echo "rs=$?"
source ${TMPDIR:-/tmp}/s2.sh; echo "rs=$?"
sleep 0.2 & sleep 0.1 & wait -n; echo "wn=$?"; wait
echo $0 | sed 's#.*/##'
hash -r; type -P ls >/dev/null && echo has-ls
command echo cmd; builtin echo bi
enable -n echo 2>/dev/null; echo enabled
