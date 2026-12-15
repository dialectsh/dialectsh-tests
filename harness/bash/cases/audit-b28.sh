# a pipeline stage that is one simple
# command is no subshell deeper for BASH_SUBSHELL (a function stage is), [[ ]] at the line it ends on,
# BASH_SUBSHELL taking a plain decimal, SECONDS too until it was looked at, unset _ not stopping $_, EPOCHREALTIME
# with the locale's decimal point; the environment of a command run in a function: the innermost exported and set
# variable of each name; mapfile filling the array as lines come and going on after a trap; time -p --; & keeping
# PIPESTATUS
"$BASH" -c ': | echo "$BASH_SUBSHELL"; (echo $BASH_SUBSHELL) | cat; { echo $BASH_SUBSHELL; } | cat; echo $BASH_SUBSHELL | cat; f(){ echo f$BASH_SUBSHELL; }; f | cat; while :; do echo w$BASH_SUBSHELL; break; done | cat; echo $(echo $BASH_SUBSHELL | cat); trap '"'"'echo "D$BASH_SUBSHELL"'"'"' DEBUG; : | :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ echo f$BASH_SUBSHELL; }; x=$(echo 1) f | cat; g(){ f; }; g | cat; f | f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ ok &&
   $LINENO == 2 ]]; echo $?
[[ $LINENO == 4 &&
 x ]]; echo $?
f(){ [[ x &&
 $LINENO ]] && echo L$LINENO; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'BASH_SUBSHELL=5; echo $BASH_SUBSHELL; (echo $BASH_SUBSHELL); n=1; BASH_SUBSHELL=n++; echo $n $BASH_SUBSHELL
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset _; : next; echo "${_-unset}"; unset _; echo "${_-u2}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=de_DE.utf8; echo "${EPOCHREALTIME//[0-9]/}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for v in 0x40 64 010 '"'"'2+3'"'"' '"'"' 5'"'"' '"'"'5 '"'"' '"'"'-3'"'"' '"'"'x'"'"'; do SECONDS=$v; echo "$v: $SECONDS"; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'SECONDS=2+3; echo $SECONDS; SECONDS=1; SECONDS=0x10; echo $SECONDS
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=g; f(){ local +x x=f; h; }; h(){ local x=h; /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local x; /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local x=(); /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local -a x; /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local x=(1); /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local +x x=local; /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local x=local; /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local x; x=(1); /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local -A x; /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local x=1; unset x; /usr/bin/printenv x || echo none; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'a=old; trap '"'"'echo "during:${a[*]}"'"'"' USR1
p=$$
mapfile -t a < <(echo one; sleep .3; kill -USR1 "$p"; sleep .2; echo two)
echo "after:${a[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf "a\nb\nc" | mapfile -t x; mapfile -t x < <(printf "a\nb\nc"); declare -p x; mapfile -d "" y < <(printf "a\0b\0"); declare -p y; mapfile -s1 -O5 z < <(printf "1\n2\n3\n"); declare -p z; mapfile -n2 w < <(seq 5); declare -p w; mapfile v </dev/null; declare -p v
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'seq 20000 | { mapfile -t a; echo ${#a[@]} ${a[-1]}; }
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'false; : & echo "$?/${PIPESTATUS[*]}"; (exit 3)|true; sleep 0 & echo "${PIPESTATUS[*]}"; wait; true; false & echo "${PIPESTATUS[*]}"; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ time -p -- false; } 2>/dev/null; echo $?; { time -- echo hi; } 2>/dev/null; { time -p -p echo x; } 2>&1 | grep -v '"'"'^[rus][eys][ears]'"'"'; f(){ time -p -- echo in; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
