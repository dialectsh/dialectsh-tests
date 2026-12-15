# command_not_found_handle, an assignment
# with redirections takes its status from command substitutions (0 when it redirects the input), kill: RTMIN+N,
# -l --, pids; associative ( key value ) words as assignment values, [k]+= in one, a=(x)>file, a=(<(cmd)); read trims
# a rest of several fields, mapfile and read -N -a, a builtin before a hashed path, posix special builtins before
# functions, a function named command, the EXIT trap while it runs, {var} assigned when made, here-document delimiters
T=$(mktemp -d) || exit 1; trap 'rm -rf "$T"' EXIT; cd "$T" || exit 1
"$BASH" -c 'command_not_found_handle() { echo "h:$* $#"; x=1; return 42; }; no_such_tool arg "b c"; echo "rc=$? x=${x-unset}"
f=1 nosuch; echo $?; ( nosuch3 ); echo $?; x=$(nosuch5 q); echo "$x"; unset -f command_not_found_handle; nosuch4; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for r in '"'"'<<<x'"'"' '"'"'<>/dev/null'"'"' '"'"'3</dev/null'"'"' '"'"'<&0'"'"' '"'"'>/dev/null </dev/null'"'"' '"'"'>/dev/null 0<&-'"'"' '"'"'2>/dev/null'"'"' '"'"'>$(exit 3)/dev/null'"'"'; do eval "v=\$(false) $r"; echo "$? [$r]"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'kill -l RTMIN+30 RTMIN+31 RTMAX-30 RTMIN+0 RTMAX-0 RTMIN+016 '"'"'RTMIN+ 1'"'"'; echo $?; kill -l -- 15 TERM
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'v="alpha beta"; set -- p q; declare -A a=(key $v k2 * j "$@" m); declare -p a; declare -A f=(k {1,2}); declare -p f
x=(a b); declare -A g=(k ${x[@]} z); declare -p g; HOME=/h; declare -A h=(~ v); declare -p h; v2="x y z"; declare -A d=($v2); declare -p d
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(old); a=([0]=new [0]+=x); echo "${a[0]}"; declare -A b=([k]=old); b=([k]=new [k]+=x [j]=1 [j]+=2); declare -p b; declare -A c; c=([k]=n [k]+=x); declare -p c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(x)>/dev/null; echo "$a"; b=(<(echo hi)); echo "${#b[@]}"; c=(x)&>/dev/null; echo $c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'read x <<< "ab cd\\ "; echo "<$x>"; read x <<< "ab\\ "; echo "<$x>"; read x y <<< "p ab cd\\ "; echo "<$y>"; read x <<< "ab cd\\  "; echo "<$x>"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'hash -p /bin/false true; true; echo $?; function : { echo fn; }; set -o posix; :; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'command() { echo fn "$@"; }; command exec >/dev/null; echo alive
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'trap -p EXIT; (:; exit); echo $?'"'"' EXIT; exit 7
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec 3>&1; exec >&3-; echo restored; unset fd; : {fd}>&-; echo rc=$?; fd=abc; : {fd}>&-; echo rc=$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'fd=" 7"; : 2>/dev/null {fd}>/dev/null/x; echo "$? $fd"; unset g; : {g}>/dev/null >/nonexist/x; echo "$? ${g-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -a a; mapfile -t a </dev/null; declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'read x <<< '"'"'ab cd\ '"'"'; printf '"'"'<%s>'"'"' "$x"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'read -N1 -a a </dev/null; printf '"'"'%s/%s'"'"' "$?" "${#a[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(old); readarray -u3 a 3>/dev/null; printf '"'"'%s/<%s>'"'"' "$?" "$a"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -a a; mapfile -t a <<<line; set -u; echo "${#a[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'v="alpha beta"; declare -Au a=(key $v); echo "${#a[@]} ${a[key]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -a a; set -a; a=x; declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(<(true)); echo "${#a[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a=([k]=old); a=([k]=new [k]+=x); echo "${a[k]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=(x)>/dev/null; echo "$a"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo E'"'"' ERR; set -e; x=$(false) 2>/dev/null; echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'trap -p EXIT'"'"' EXIT; exit 7
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'(:; exit); echo $?'"'"' EXIT; exit 7
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'kill -l -- TERM
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'kill -0 "$$.0" 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'kill -l RTMIN+16
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo NOREPRO
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo NOREPRO
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'command_not_found_handle() { echo "$*"; return 42; }; no_such_tool arg
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo NOREPRO
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'echo NOREPRO
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'command() { :; }; command exec >/dev/null; echo alive
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'function : { echo fn; }; set -o posix; :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'hash -p /bin/false true; true
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
