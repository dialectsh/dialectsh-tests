# shopt -o with an unknown name in set's
# wording, a failure only when asked about; ignoreeof from a variable of that name too; local - bringing posix mode
# back with POSIXLY_CORRECT and expand_aliases; a ( ) ending a pipeline: its ERR trap in the shell, once more than
# the pipeline's; exit in a function a trap called takes $?, kill's status before a trap for a signal it sent the
# shell; an expansion error in the EXIT trap ends with the status it was leaving with; posix mode: exit and return
# with a bad number end the shell only where untested, not through command, not after an ERR trap; readonly and
# export on a readonly variable always; too many arguments back to the top past eval and RETURN traps; return out of
# a RETURN trap after . and out of time; PIPESTATUS in the EXIT trap; exit's status in a trap kept in $( ) and a
# stage, not in ( ); $(<file)'s error; an empty $( ) and the PIPESTATUS around $( )
"$BASH" -c 'shopt -so bogus; echo $?; shopt -qo bogus; echo $?; shopt -uo bogus; echo $?; shopt -o bogus; echo $?; shopt -po bogus; echo $?; shopt -s bogus; echo $?; shopt -so pipefail bogus; echo $?; shopt -po pipefail
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'ignoreeof=1; set +o | grep " ignoreeof$"; set -o | grep ignoreeof; unset ignoreeof; set -o | grep ignoreeof
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; f(){ local -; set +o posix; }; f; echo "${POSIXLY_CORRECT-unset}"; shopt -p expand_aliases; shopt -oq posix; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local -; set -o posix; }; f; echo "${POSIXLY_CORRECT-unset}"; shopt -oq posix; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap "echo T\$?:\$BASH_SUBSHELL" ERR; : | (exit 7); echo after $?; : | (exit 7) | cat; (exit 3) | (exit 0); if : | (exit 4); then :; fi; ! : | (exit 5); echo end
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap "[ \$BASHPID = \$\$ ] && echo parent\$?:\$BASH_SUBSHELL || echo child; exit" ERR; : | (exit 7); echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o pipefail; trap "echo T\$?" ERR; (exit 2) | (exit 0); : | (exit 6)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap "echo T\$?" ERR; : | (exit 7); echo no
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s lastpipe; trap "echo T\$?:\$BASH_SUBSHELL" ERR; : | (exit 7); echo after $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ :; exit; }; trap f USR1; false; kill -USR1 $$
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ :; exit; }; trap '"'"'false; f'"'"' ERR; false
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo T$?'"'"' USR1; false; kill -USR1 $$; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo T$?'"'"' USR1 USR2; false; kill -USR1 $$; kill -USR2 $$; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; trap '"'"': "$missing"'"'"' EXIT; (exit 3)
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"': "${missing?}"'"'"' EXIT; exit 6
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; exit bad || echo x$?; (exit bad || echo z$?); echo y$?; f(){ return bad || echo in$?; }; f; echo y$?; { exit bad; } || echo x$?; if exit bad; then :; fi; ! exit bad; echo x$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; f(){ return bad; echo in; }; f; echo y$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; f(){ command return bad 2>/dev/null; echo in; }; f; echo "$?"; command exit bad; echo x$?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; trap '"'"'exit 7'"'"' ERR; exit bad
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; trap '"'"'echo E$?'"'"' ERR; exit bad; echo x; shift x; echo y; set -Q 2>/dev/null; echo z
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; trap '"'"'echo E$?'"'"' ERR; . /nonexist; echo x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; readonly q=1; command export q=2; echo x$?; command readonly q=2; echo y$?; (export q=2; echo in); echo z$?; export q=2 || echo t$?; echo no
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; readonly q=1; readonly q=2 || echo t$?; echo no
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'eval '"'"'exit 1 2'"'"'; echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap '"'"'exit 9'"'"' RETURN; return 1 2; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap "echo R" RETURN; echo $((1/0)); }; f; echo x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap '"'"'trap - RETURN; return 9'"'"' RETURN; . /dev/stdin <<< '"'"'return 3'"'"'; echo reached; }; f; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ trap '"'"'trap - RETURN; :; return'"'"' RETURN; . /dev/stdin <<< '"'"'false'"'"'; }; f; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'TIMEFORMAT=timed; f(){ time return 7; }; f; echo $?; g(){ time { return 6; }; }; g; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo "$?/${PIPESTATUS[*]}"'"'"' EXIT; false; exit -1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo "$?/${PIPESTATUS[*]}"'"'"' EXIT; : | :; false
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; trap '"'"'echo "$?/${PIPESTATUS[*]}"'"'"' EXIT; { : | false; }
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"':; x=$(exit); echo in$?'"'"' ERR; false
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"':; (exit); echo in$?; : | exit; echo in$?; x=$(:; exit); echo in$?; x=$( (exit) ); echo in$?'"'"' EXIT; exit 5
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$(</dev/null/x); echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=$(exit 7)$(); echo "$?"; false; x=$( ); echo "$? ${PIPESTATUS[*]}"; true; printf "%s/%s\n" "$(false)$?" "${PIPESTATUS[0]}"; x=$(false); echo "${PIPESTATUS[*]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset cmd; A=$(false) :; $cmd; echo "$?"; A=$(exit 4) true; x=1 $cmd; echo "$?"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
