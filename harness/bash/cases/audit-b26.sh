# a process substitution or $( ) in a redirection traced, [[ ]]
# patterns traced with bash's escapes, (( 1 )) for an empty for (( )) clause, for and case headers deparsed,
# RETURN trap one level deeper, assignments of an emptied command traced, array assignments traced as written;
# [[ ]] context not inside $( ), set -o ignoreeof as IGNOREEOF; coproc with a readonly NAME_PID, a bad name under
# set -e, PIPESTATUS kept, a scalar's attributes kept, a nameref name, select after the name
"$BASH" -c 'set -x; : >$(printf /dev/null); cat <<<$(echo hi)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; export E=$(echo 1) >/dev/null; readonly R=2 2>/dev/null; exec 3>/dev/null; echo done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; [[ a == '"'"'a@b'"'"' ]]; [[ a == '"'"'*?[x]'"'"' ]]; [[ a == '"'"'+(x)'"'"' ]]; [[ a =~ '"'"'[ok]'"'"' ]]; [[ a =~ '"'"'.*+?(x){1}|^$'"'"' ]]; [[ a == '"'"'a!b'"'"' ]]; [[ a == '"'"'\x'"'"' ]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; for ((;;)); do break; done; for ((i=0;;i++)); do [ $i = 1 ] && break; done; for ((;i<2;)); do i=2; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; x="1 2"; for i in $x "a b" $'"'"'c\td'"'"' {1..2}; do :; done; case $'"'"'B'"'"' in *) ;; esac; case "a b" in *) ;; esac
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap : RETURN; }; set -x; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -T; trap "echo r" RETURN; f(){ :; }; set -x; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset x; set -x; v=ok w=$(echo 1) $x >/dev/null; echo $v $w; a=; b="x y"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -x; e=() f=(1 2); a=(x) >/dev/null; b=( $(echo q) "r s" ); c+=(t)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ $(test -t bad; echo $?) = 2 ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IGNOREEOF=5; set -o | grep ignoreeof; test -o ignoreeof; echo $?; unset IGNOREEOF; set -o | grep ignoreeof; set -o ignoreeof; echo ${IGNOREEOF-u}; set +o ignoreeof; echo ${IGNOREEOF-u}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly P_PID=old; coproc P { :; }; echo "$? $P_PID"; wait "$!"; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; coproc 123bad { :; }; echo survived $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false; coproc :; echo "$? ${PIPESTATUS[*]}"; wait; (exit 3)|true; coproc :; echo "${PIPESTATUS[*]}"; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -ix P=5; coproc P { read; }; echo "${P@a}"; echo go >&"${P[1]}"; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n P=target; coproc P { read; }; echo "${#target[@]}"; echo go >&"${target[1]}"; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'coproc P select x in y; do exit 7; done 2>/dev/null
echo 1 >&"${P[1]}"; wait "$!"; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
