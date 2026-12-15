# the main shell catches and drops SIGQUIT in any
# mode, also with an EXIT trap set and after trap - QUIT
"$BASH" -c 'trap '"'"'echo cleanup'"'"' EXIT; kill -QUIT $$; echo alive
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'kill -QUIT $$; echo alive; trap '"'"'echo q'"'"' QUIT; kill -QUIT $$; trap - QUIT; kill -QUIT $$; echo alive2
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"''"'"' QUIT; trap; kill -QUIT $$; echo alive; trap '"'"'echo cleanup'"'"' EXIT; kill -TERM $$; echo not
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
