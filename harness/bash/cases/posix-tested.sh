# posix mode: a special builtin's error in a tested context or through command; eval syntax errors; command export
f() { "$BASH" --posix -c "$1"' ; echo next $?' 2>&1 | sed 's/^[^:]*: //' | tr '\n' ' '; echo; }
f 'set -Z || true'; f 'if set -Z; then :; fi'; f 'set -Z && true'; f '! set -Z'; f 'command set -Z'
f 'shift x || :'; f 'command shift x'; f '. /nofile || :'; f 'command . /nofile'; f 'g(){ return x; }; g || :'
f 'x=$(command eval shift x; echo in); echo "[$x]"'; f 'if x=$(shift x; echo in); then :; fi; echo "[$x]"'
# eval: a syntax error ends the shell even when tested; not through command (at any depth)
f 'eval \)'; f 'eval \) || :'; f 'command eval \)'; f 'command eval "eval \)"'; f 'command eval "shift x"'
"$BASH" -c 'eval \); echo next $?' 2>/dev/null
# command export: assignment arguments in posix mode only; builtin export never
for m in "" --posix; do
  "$BASH" $m -c 'w="@ @"; command export v=$w; echo "[$v]"; command command export v2=$w; echo "[$v2]"; builtin export v3=$w; echo "[$v3]"
    HOME=/k; command export v4=x:~; echo "[$v4]"' 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
done
# an asynchronous list ignores SIGINT and SIGQUIT without being trapped: trap lists nothing, trap - INT undoes it
"$BASH" -c '{ trap; echo ---; trap - INT; trap; echo ---; trap "echo hi" INT; trap; kill -INT $BASHPID; } & wait'
"$BASH" -c 'trap "" INT; { (trap) ; } & wait'
"$BASH" --posix -c '{ trap - INT; sleep 5 & wait; exit 4; } & sleep 0.3; kill -INT "$!"; wait "$!"; echo st=$?'
# a trapped signal while read waits (or opens a fifo): the trap runs, the read goes on
d=${TMPDIR:-/tmp}/dsh-case-ptest.$$; mkdir -p $d; cd $d; mkfifo fifo
for sig in TERM USR1; do
  "$BASH" -c 'trap "echo trapped" '$sig'; exec 3<fifo; read x <&3; echo "read st=$? x=$x"' & p=$!
  exec 4>fifo; sleep 0.3; kill -$sig $p; sleep 0.3; echo x >&4; exec 4>&-; wait $p
done
"$BASH" -c 'trap "echo trapped" USR1; read x <fifo; echo "read st=$? x=$x"' & p=$!
sleep 0.3; kill -USR1 $p; sleep 0.3; echo y >fifo; wait $p
{ trap 'exit 5' TERM; read dummy <fifo; exit 4; } &
exec 3>fifo; kill -INT "$!"; kill -TERM "$!"; exec 3>&-; wait "$!"; echo bg st=$?
cd /; rm -rf $d
# a redirection past the open-files limit ulimit set: Bad file descriptor
x=$(exec 3>&1 >&2 2>&3; ulimit -n 9; exec 9<.); echo "[${x##*: }]"
# posix mode: ${!#word} ${!##word} ${!?word} are $! with the operator; otherwise a bad substitution
"$BASH" --posix -c ':& x=$!; [ "${!#}" = "$x" ]; echo a$?; [ "${!#[0-9]}" = "${x#[0-9]}" ]; echo b$?; [ "${!##[0-9]}" = "${x##[0-9]}" ]; echo c$?'
"$BASH" -c ':& echo "${!#[0-9]}"' 2>&1 | sed 's/^.*line 1: //'
