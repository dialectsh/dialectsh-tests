# PIPESTATUS
# after a compound command that runs nothing and after a ( )'s failed redirection; a $( ) in a for's words does
# not reach a later empty command; break in a while's condition; set -e off in a ! list run with &; an error in
# a for (( )) header; declare -f of a $( ) with a here-document; $* in a here-document with $@ split by IFS;
# trap with numbers written as bash reads them, a number that is no signal as the action, -p's errors after its
# listing, -p with -P refused first
"$BASH" -c 'case x in y) ;; esac; echo "${#PIPESTATUS[@]}"; for x in; do :; done; echo "${#PIPESTATUS[@]}"; for ((;0;)); do :; done; echo "${#PIPESTATUS[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false; for ((;0;)); do :; done; echo "$? ${PIPESTATUS[0]}"; false|true; for x in; do :; done; echo "${PIPESTATUS[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for x in $(exit 7); do :; done; "$@"; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'true | true; (:) 2>/dev/null </dev/null/x; echo "$? ${PIPESTATUS[@]}"; true | true; { :; } 2>/dev/null </dev/null/x; echo "$? ${PIPESTATUS[@]}"; false | true; (exit 3) </dev/null; echo "$? ${PIPESTATUS[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'while read -r line || break; do false; done <<< one; echo $?; i=0; while [ $i = 0 ] || break; do i=1; (exit 3); done; echo $?; i=0; until [ $i = 1 ] && break; do i=1; (exit 3); done; echo $?; i=0; while [ $i = 1 ] && break || true; do i=1; (exit 3); done; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; ! { false; echo ok; } & wait $!; echo "w=$?"; ! false | { false; echo ok2; } & wait $!; echo "w=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; ! false & wait $!; echo notreached
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap "echo E" ERR; for ((;1/0;)); do :; done 2>/dev/null; echo "c=$?"; set -e; for ((1/0;;)); do :; done 2>/dev/null; echo "c=$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ echo "$(cat <<E
body
E
echo one
echo two
)"; }
eval "$(declare -f f)" && f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'g(){ x=$(cat <<E
b
E
); echo $x; }
declare -f g; g
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS=:; set -- '"'"'a:b'"'"' c
cat <<E
$*|$@
E
IFS='"'"' '"'"'; set -- '"'"''"'"' x '"'"''"'"'
cat <<E
[$*] [$@]
E
IFS='"'"'x '"'"'; set -- '"'"'xax'"'"' '"'"'x'"'"'
cat <<E
[$*] [$@]
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap : INT; trap -p 2 " 2" "+2" "02"; trap 65 TERM; trap -p TERM; trap 15 TERM; trap -p TERM; echo $?; trap 99 TERM; trap -p TERM
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap -lpP TERM; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; trap -pP TERM; echo notreached
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap : EXIT TERM; trap -p -- 00 +15 " 15 " 2>&1; trap -p 15x -15 TERM 2>&1; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
