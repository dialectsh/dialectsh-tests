[[ abc =~ ^a(b)(c)$ ]] && echo "${BASH_REMATCH[@]} ${#BASH_REMATCH[@]}"
re='^([0-9]+)\.([0-9]+)'; [[ 12.34 =~ $re ]] && echo ${BASH_REMATCH[2]}
[[ "a.c" =~ "a.c" ]] && echo lit; [[ abc =~ "a.c" ]] || echo notlit
[[ abc == a* ]] && echo glob; [[ abc == "a*" ]] || echo q; p='a*'; [[ abc == $p ]] && echo pv; [[ abc == "$p" ]] || echo pq
[[ -v HOME ]] && echo v; unset nn; [[ -v nn ]] || echo nv; a=(1); [[ -v a[0] ]] && echo va; [[ -v a[3] ]] || echo nva
[[ 10 -lt 9 ]] || echo numcmp; [[ 10 < 9 ]] && echo strcmp
[[ -z "" && ! -n "" ]] && echo zn
[ "a" = "a" -a "b" != "c" ] && echo ta
[ -f /etc/passwd ] && [ -r /etc/passwd ] && [ ! -d /etc/passwd ] && echo fe
[ /etc -nt /etc/passwd ]; echo "nt=$?"
test 1 -eq 1 -o 2 -eq 3; echo $?
[ ! ]; echo "bang=$?"; [ "" ]; echo "empty=$?"; [ -n ]; echo "n=$?"
[[ $(echo "a b") == "a b" ]] && echo csub
x="  "; [[ $x ]] && echo nonempty
[[ a < b ]] && echo lt
declare -i i=08 2>/dev/null; echo "i=$i"
[[ 1 -eq 01 ]] && echo oct
[[ 0x10 -eq 16 ]] && echo hex
[ 0x10 -eq 16 ] 2>&1; echo "bt=$?"
[[ -e /tmp && -d /tmp ]] && echo dirs
[[ abc == @(abc|def) ]] && echo extg
shopt -s extglob; [[ abc == !(x*) ]] && echo neg; x=aaab; echo ${x##+(a)}
[ -t 0 ]; echo "t=$?"
[[ "foo" =~ ^f(o)+$ ]]; echo ${BASH_REMATCH[1]}
[[ x =~ (y)? ]]; declare -p BASH_REMATCH
