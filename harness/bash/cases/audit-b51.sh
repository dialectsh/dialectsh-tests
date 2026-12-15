# set -e or a fatal error ending a ( ) runs
# its EXIT trap with the functions' locals still there, a $( ) SIGINT killed acts as SIGINT on the shell, a subshell
# drops ignored DEBUG, ERR and RETURN, trap -p there hides an untraced function's DEBUG and RETURN, and a compound
# command a trap runs in a child is no longer the trap's for $BASH_COMMAND
"$BASH" -c 'v=outer; f(){ local v=inner; (set -e; trap '"'"'echo "$v"'"'"' EXIT; false); }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'v=outer; g(){ local v=mid; f; }; f(){ local v=inner; false; }; (set -e; trap '"'"'echo "$v"'"'"' EXIT; g)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'v=outer; f(){ local v=inner; trap '"'"'echo "$v"'"'"' EXIT; : "${missing?}"; }; (f) 2>/dev/null; echo $?; (trap '"'"'echo $v; exit 5'"'"' EXIT; f) 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'v=outer; f(){ local v=inner; false; }; x=$(set -e; trap '"'"'echo "$v"'"'"' EXIT; f); echo $x; set -e; trap '"'"'echo "$v"'"'"' EXIT; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo INT'"'"' INT; x=$(kill -INT "$BASHPID"); echo "$?"; trap '"'"''"'"' INT; x=$(kill -INT "$BASHPID"); echo "$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo T'"'"' EXIT; x=$(kill -INT "$BASHPID"); echo "no $?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"''"'"' DEBUG ERR RETURN INT; (trap : HUP; trap -p); (trap -p DEBUG); set -E; (trap : HUP; trap -p ERR)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap : DEBUG RETURN; f(){ (trap -p DEBUG RETURN); }; f; set -T; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'(echo "$BASH_COMMAND"); x=$(echo "$BASH_COMMAND"); echo $x; echo "$BASH_COMMAND" | cat; { echo "$BASH_COMMAND"; } | cat; { echo "$BASH_COMMAND"; } & wait'"'"' EXIT; true
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
