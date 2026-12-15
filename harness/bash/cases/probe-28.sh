f() { local x=1; export x; env | grep '^x='; }; f; env | grep -c '^x='
g() { local -x Y=2; sh -c 'echo "Y=$Y"'; }; g; echo "Y=${Y-unset}"
h() { declare z=3; }; h; echo "z=${z-unset}"
x=g1; k() { local x; echo "[${x-unset}]"; x=k; kk; }; kk() { echo "kk:$x"; unset x; echo "kk2:${x-unset}"; }; k; echo $x
m() { local -; set -e; }; m; echo "$-" | grep -c e
n() { local a=(1 2 3); local b="${a[*]}"; echo "$b"; }; n
o() { local v=$1 w=$v; echo "$w"; }; o arg
p() { local r; r=$(echo sub) || echo fail; echo $r; local s=$(false); echo $?; }; p
q2() { typeset t=1; echo $t; }; q2; echo ${t-unset}
export PE=1; r() { local PE=2; sh -c 'echo PE=$PE'; }; r; sh -c 'echo PE=$PE'
s() { local IFS; IFS=- ; set -- a b; echo "$*"; }; s
unset -f s; type s 2>/dev/null || echo gone
t() { unset -v x; }; x=1; t; echo ${x-unset}
