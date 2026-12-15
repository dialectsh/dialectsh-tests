# a break or continue with a count out of range
# leaves every loop, which fails as a command does under set -e (no ERR trap); a jump by the ERR trap does not undo
# set -e
"$BASH" -c 'set -e; for x in a; do break 0 2>/dev/null; done; echo survived
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; while :; do continue 0 2>/dev/null; done; echo survived
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for x in a b; do for y in c; do break 0; done; echo in $?; done 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap "echo ERR" ERR; for x in a; do break 0; done 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; if for x in a; do break 0; done 2>/dev/null; then :; fi; echo survived
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap break ERR; for i in a; do false; done; echo survived
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap continue ERR; for i in a b; do false; done; echo survived
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap break ERR; for i in a b; do false; echo no; done; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; f(){ for i in a; do break 0; done; echo in; }; f 2>/dev/null; echo survived
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
