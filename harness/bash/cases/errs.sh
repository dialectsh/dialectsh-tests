echo start
echo $((1+))
echo after
set -e
f() { false; echo notreached; }
trap 'echo "ERR at $LINENO rc=$?"' ERR
false || true
if false; then :; fi
f
echo never
