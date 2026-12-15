# Traps: a trap that interrupts wait -n sees the wait's status; kill to this shell among other targets

"$BASH" -c 'trap "echo trap:\$?" USR1; (sleep .2; kill -USR1 $$; sleep .2) & false; wait -n; echo "wait:$?"; wait
trap "echo trap:\$?" USR1; (sleep .2; kill -USR1 $$; sleep .2) & false; wait $!; echo "wait:$?"; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
