# >&word is
# expanded after the redirections before it; env -u keeps exported functions; imported functions are read once
# -O and -p are applied; export -f and unset -f edges; declare -f layout of for names, (( ; ; )), dup
# redirections, $( ) in assignments, coproc names, |&, condition lists and name+= functions; @A words and IFS,
# @A of RANDOM, @a of a missing element under set -u, @E's \c\, @P's octal escapes
"$BASH" -c '{ printf ok 2>/dev/null >&$(echo early >&2; echo 1); } 2>&1; echo; x=out; echo a >&$x; cat out; x="a b"; echo a >&$x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ :; }; export -f f; env -u UNUSED /usr/bin/printenv "BASH_FUNC_f%%"; env -u "BASH_FUNC_f%%" /usr/bin/printenv "BASH_FUNC_f%%"; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob
f(){ case a in @(a|b)) echo m;; esac; }; export -f f; "$BASH" -O extglob -c '"'"'type -t f; f'"'"'; g(){ :; }; export -f g; "$BASH" -pc '"'"'type -t g'"'"'; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ :; }; export -f f=v; echo $?; unset -fn f; declare -F f; echo $?; a/b(){ :; }; export -f a/b; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ :; }; declare -ft f; unset -f f; f(){ :; }; declare -pF f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ for '"'"'i'"'"' in x; do :; done; for ((;;)); do :; done; for ((i=0;;i++)); do :; done; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ echo >&$fd; echo >&"$fd"; echo >& file; echo 2>&$fd; echo <&"$fd"; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ x=$( echo ok ); local y=$( echo a ); z[1]=$( echo b ); echo x=$( echo c ); w+=$( echo d ) v=a$( echo e ); }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ coproc { :; }; coproc N { :; }; coproc sleep 1; coproc ( : ); g |& cat; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ while read x; [[ $x ]]; do :; done; if a; b; then :; elif c; d; then :; fi; until a; b; c; do :; done; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'function a+=b { :; }; declare -f a+=b
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for i in '"'"'unset IFS'"'"' '"'"'IFS='"'"' '"'"'IFS=$'"'"'"'"'"'"'"'"'\t'"'"'"'"'"'"'"'"''"'"' '"'"'IFS=:'"'"'; do eval "$i"; a=(1); set -- x y; declare -i n; printf '"'"'<%s>'"'"' "${a[@]@A}" "${@@A}" "${n[@]@A}"; echo; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'RANDOM=1; echo "${RANDOM@A}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; declare -A d=([ok]=v); echo "${d[ok]@a}"; echo "${d[missing]@a}"; echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x='"'"'\c\\n'"'"'; printf '"'"'%q\n'"'"' "${x@E}"; x='"'"'\cA\c\'"'"'; printf '"'"'%q\n'"'"' "${x@E}"; p='"'"'\12x'"'"'; printf '"'"'%s\n'"'"' "${p@P}"; p='"'"'\012x'"'"'; printf '"'"'%q\n'"'"' "${p@P}"; p='"'"'\1x'"'"'; printf '"'"'%s\n'"'"' "${p@P}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
