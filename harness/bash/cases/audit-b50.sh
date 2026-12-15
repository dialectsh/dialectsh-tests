# an empty <( ) is nothing, a
# command of assignments closes its substitutions, one in a redirection bash makes in a child is no $!; posix mode
# follows POSIXLY_CORRECT as a prefix assignment or a local of it comes and goes, and type -a lists a special builtin
# before a function there
"$BASH" -c 'echo x<()y; set -- a <() b; echo "$# ${!:-unset}"; cat < <() 2>&1 | sed '"'"'s/^.*line 1: //'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'p=>(cat >/dev/null); wait "$!"; echo drained; f(){ q=>(cat >/dev/null) r=1; wait "$!"; echo drained; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'p=<(echo x); x=1; cat $p 2>/dev/null; echo $?; for p in <(echo one); do x=1; cat $p; done
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '(cat) < <(echo x); echo "${!:-unset}"; < <(:); echo "${!:-unset}"; x=1 < <(:); echo "${!:-unset}"; : < <(:); [[ -n $! ]] && echo set
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set +o posix; function export { :; }; set -o posix; type -at export
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ shopt -qo posix; }; POSIXLY_CORRECT=y f; echo $?; shopt -qo posix; echo $?; POSIXLY_CORRECT=y true; shopt -qo posix; echo $? ${POSIXLY_CORRECT-u}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'POSIXLY_CORRECT=y :; shopt -qo posix; echo $? ${POSIXLY_CORRECT-u}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'POSIXLY_CORRECT=y eval '"'"'shopt -qo posix; echo in$?'"'"'; shopt -qo posix; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local POSIXLY_CORRECT=y; shopt -qo posix; echo in$?; }; f; shopt -qo posix; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; f(){ local POSIXLY_CORRECT; shopt -qo posix; echo in$?; }; f; shopt -qo posix; echo $?; g(){ local POSIXLY_CORRECT; unset POSIXLY_CORRECT; }; g; shopt -qo posix; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
