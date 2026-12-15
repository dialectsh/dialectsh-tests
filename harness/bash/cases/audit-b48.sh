# [[ ]] and (( )) set PIPESTATUS after their
# ERR trap and the EXIT trap set -e runs, a simple command failing in a function sets it before; set -e holds in an
# eval or . run as a pipeline stage or through builtin, in a mapfile callback and in a trap, however tested
"$BASH" -c 'trap '"'"'echo "$?/${PIPESTATUS[*]}"'"'"' ERR; : | :; [[ -z x ]]; echo "${PIPESTATUS[*]}"; : | :; (( 0 )); echo "${PIPESTATUS[*]}"; : | :; false
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo "$?/${PIPESTATUS[*]}"'"'"' EXIT; f(){ : | :; false; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo "$?/${PIPESTATUS[*]}"'"'"' EXIT; f(){ : | :; [[ -z x ]]; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; eval '"'"'false; echo ran'"'"' || :; command eval '"'"'false; echo ran'"'"' || :; : | eval '"'"'false; echo ran'"'"' || :; eval '"'"'false; echo ran'"'"' | cat || :; f(){ eval '"'"'false; echo ran'"'"'; }; : | f || :; echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; builtin eval '"'"'false; echo ran'"'"' || :; echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; ! : | eval '"'"'false; echo ran'"'"'; echo "$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; mapfile -n1 -C '"'"'false; echo ran'"'"' -c 1 x <<< a || :; echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'false; echo ran'"'"' USR1; { kill -USR1 $$; } || :; echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; shopt -s lastpipe; : | eval '"'"'false; echo ran'"'"' || :; echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
