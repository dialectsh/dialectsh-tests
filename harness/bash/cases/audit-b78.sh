# an ERR trap runs for a command only when it was there as
# the command began (a function, eval or source that sets one is not trapped for its own status), set -E too; a
# command substitution in a function sees the RETURN trap the function set itself
"$BASH" -c 'set -E; f() { trap "echo ERR:\$?" ERR; false; }; f; trap - ERR; trap "echo ERR:\$?" ERR; g() { false; }; g; trap - ERR; h() { trap "echo E" ERR; g; }; h
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'eval '"'"'trap "echo E" ERR; false'"'"'; echo end; trap - ERR; set -E; eval '"'"'trap "echo E" ERR; false'"'"'; echo end; trap - ERR; trap "echo E0" ERR; f() { trap "echo E1" ERR; false; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '. /dev/stdin <<< '"'"'trap "echo E:\$BASH_COMMAND" ERR; false'"'"'; echo end; trap "echo E" ERR; eval false; echo end; trap - ERR; set -E; f() { trap "echo ERR" ERR; return 3; }; f; f; echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f() { trap "echo R" RETURN; saved=$(trap -p RETURN); printf "<%s>\n" "$saved"; }; f; trap - RETURN; trap "echo R" RETURN; f() { x=$(trap -p RETURN); echo "<$x>"; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
