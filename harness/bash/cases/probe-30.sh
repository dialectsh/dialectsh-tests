trap 'echo "ERR at $LINENO st=$?"' ERR
f() { false; echo "f continues"; }
f
set -E
f
g() { return 3; }
g
false || true
if false; then :; fi
x=$(false)
echo "x st=$?"
(false)
false | true
true | false
! true
echo done
