# a RETURN trap a function sets itself is its own,
# shown by trap -p and removed by trap -, which gives back the caller's; a local PATH empties the command hash
"$BASH" -c 'f(){ trap "echo x" RETURN; trap -p RETURN; trap - RETURN; trap -p RETURN; }; f; echo end; trap -p RETURN; f(){ trap "echo x" RETURN; trap -p; }; f; trap - RETURN
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap "echo outer" RETURN; f(){ trap -p; trap "echo in" RETURN; trap - RETURN; }; f; echo end; trap -p RETURN; trap - RETURN; f(){ trap "echo x" RETURN; g; }; g(){ trap -p RETURN; trap - RETURN; }; f; echo end; trap -p RETURN
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'hash -p /bin/echo say; f(){ local PATH; say hit 2>/dev/null || echo miss; }; f; f(){ local PATH=$PATH; ls / >/dev/null && echo ok; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
