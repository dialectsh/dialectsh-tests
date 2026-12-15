# whole seconds are cut, not rounded, at no places,
# %E is %R, time -p uses the locale's decimal point, time ( ) reports from the child as it ends (its TIMEFORMAT, its
# descriptors, also on exit or set -e), and nothing is reported once exec made the shell the command or failed
"$BASH" -c 'TIMEFORMAT='"'"'%0R/%0lR/%0E/%0lE'"'"'; time sleep 0.6
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=de_DE.UTF-8; time -p false
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'TIMEFORMAT=outer; { time (TIMEFORMAT=inner; false) 2>&1; } 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'TIMEFORMAT=tag; { time (exit 3) 2>&1; time ! (false) 2>&1; time (set -e; false; echo no) 2>&1; time (false) 2>&1 >/dev/null; } 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'TIMEFORMAT=tag; { time (exec true) 2>&1; time (exec nonexist) 2>&1; } 2>&1 | sed '"'"'s/^.*exec: //'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'TIMEFORMAT=tag; time { false; } 2>&1; { time (false) 2>&1 | cat; } 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
