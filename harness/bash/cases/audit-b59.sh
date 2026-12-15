# jobs -p lists without removing ended jobs, and
# wait -n naming only pids whose statuses were saved gives the one saved first
"$BASH" -c '(exit 7) & p=$!
wait "$p"
wait -np w "$p"; echo "$? $((w==p))"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '(exit 7) & p=$!; wait $p; (exit 4) & q=$!; wait $q; wait -n $p $q; echo $?; wait -n $q $p; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '(exit 4) & q=$!; wait $q; (exit 7) & p=$!; wait $p; wait -n $p $q; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '(exit 7) & p=$!; until ! kill -0 $p 2>/dev/null; do :; done; jobs -p %1 >/dev/null; wait %1; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '(exit 5) & p=$!; until ! kill -0 $p 2>/dev/null; do :; done; jobs -p >/dev/null
wait %1; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
