# a redirection of descriptor 0 or a {var} one leaves
# status 0 after a substitution, set -e leaving a function undoes the call's own redirections before the EXIT trap,
# a tested eval sets an ERR trap it changed back and gives back its own line and text, and a redirection's words are
# expanded without a tested command's exemption from set -e
"$BASH" -c '$(exit 7) </dev/null; echo $?; $(exit 7) {fd}>/dev/null; echo $?; $(exit 7) >/dev/null; echo $?; x=$(exit 7) {fd}<&0; echo $?; x=$(exit 7) 3</dev/null; echo $?; $(exit 7) 0>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; $(exit 7) </dev/null; x=$(exit 7) {fd}>/dev/null; echo kept
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo cleanup'"'"' EXIT; f(){ false; }; f >/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo cleanup'"'"' EXIT; f(){ g; }; g(){ false; }; f >/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo cleanup'"'"' EXIT; f(){ { false; } >/dev/null; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo cleanup'"'"' EXIT; f(){ exit 3; }; f >/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo old'"'"' ERR; eval '"'"'trap - ERR'"'"' || :; false; eval '"'"'trap "echo new" ERR'"'"' && :; trap -p ERR; trap - ERR; eval '"'"'trap "echo new" ERR'"'"' || :; trap -p ERR
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo "$BASH_COMMAND"'"'"' ERR; eval '"'"'false && :'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; while read v < <(false; echo data); do echo "$v"; break; done; if cat <(false; echo data); then :; fi; if cat < <(false; echo data); then :; fi; echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; shopt -s inherit_errexit; read v <<< "$(false; echo data)" && echo "[$v]"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
