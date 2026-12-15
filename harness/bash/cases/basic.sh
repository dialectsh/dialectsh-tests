echo hello world
x=5; echo "$x" ${x} "${x}y"
echo $((x*2+1)) $((x>3?7:8)) $(( 2**10 )) $((0x10)) $((8#17)) $((-7/2)) $((-7%2))
a=(one two "three four"); echo ${#a[@]} "${a[2]}" "${a[@]:1}" ${!a[@]}
a+=(five); a[10]=ten; echo "${a[@]}" ${#a[@]} "${!a[@]}"
declare -A m=([k]=v [x y]=z); m[q]=r; echo "${m[k]}" "${m[x y]}" ${#m[@]}
s="hello world"; echo ${s#h*o} ${s##*o} ${s%o*} ${s%%o*} ${s/o/0} ${s//o/0} ${s^^} ${s^} ${#s} ${s:2:3} ${s: -3} ${s::4}
f() { local y=inner; echo "f:$1:$#:$y"; return 3; }
y=outer; f a b; echo "rc=$? y=$y"
for i in 1 2 3; do echo -n "$i "; done; echo
for ((i=0;i<3;i++)); do echo "i=$i"; done
i=0; while [[ $i -lt 3 ]]; do ((i++)); done; echo $i
case foo in f*) echo matched;; *) echo no;; esac
[[ abc == a* ]] && echo glob; [[ abc =~ ^a(b)c$ ]] && echo "re ${BASH_REMATCH[1]}"
[[ -n x && ! -z x ]] && echo nz
echo {a,b}{1,2} {1..5} {05..10..2} {a..e}
printf '%s-%d-%5.2f|%-4s|%q\n' str 42 3.14159 ab "a b'c"
printf -v out '%03d' 7; echo "$out"
read -r q w <<< "first second third"; echo "$q|$w"
mapfile -t L < <(printf 'l1\nl2\n'); echo "${L[@]}" ${#L[@]}
echo "$(echo sub $(echo nested))" `echo back`
x=; echo "${x:-empty}" "${x-unset}" "${u:-u}" "${u+set}"
: ${z:=assigned}; echo $z
echo $'tab\there' "$(( 1 << 4 ))"
e=(); IFS=,; printf '[%s]' "${e[*]-}" "${e[*]}" "${e[@]-}" "${u-}" "${u+x}" "${e[*]:-d}"; echo; unset IFS
set --; printf '[%s]' "$@" "${@-}" "$*"; echo
e=(); f=(1 2); printf '<%s>' "${e[@]+${e[@]}}" "${f[@]+${f[@]}}" "${e[*]+x}" "${e[@]:+y}" "${e[*]:-z}"; echo
printf 'a\nb\n' > "${TMPDIR:-/tmp}/lf.$$"
[[ $(wc -l <"${TMPDIR:-/tmp}/lf.$$") -lt 3 ]] && echo cond-csub
[[ x =~ $(echo "(x)") ]] && echo cond-rx
rm -f "${TMPDIR:-/tmp}/lf.$$"
x="a\"b&c"; echo "${x//\"/&quot;}" "${x//\"/\&quot;}" "${x//\"/"&quot;"}" ${x//\"/&q} ${x//\"/\&q}
r="&quot;"; echo "${x//\"/$r}" "${x//\"/"$r"}"
y=a; echo "${y/a/\\}" "${y/a/\\&}" "${y/a/x\y}" "${y/a/'\&'}"
[[ test_another < test_a_passing ]] && echo coll-lt || echo coll-ge
[ a_b \< aB ] && echo test-lt || echo test-ge
