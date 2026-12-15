# monitor mode in a script: jobs in groups of their own are seen stopped and continued; wait returns 128+the stop
# signal and keeps the job; bg works; jobs -l names the stop signal; a subshell's copy shows it too
set -m
# CONT first: a stopped job needs it to take TERM, and both kills then find the job alive (TERM first raced the
# reference bash: a running job could die and be reaped before its CONT, "No such process"). TERM is not reported
end() { kill -CONT "$@"; kill -TERM "$@"; for j; do wait "$j"; done; }
sleep 9 & kill -STOP $!; sleep 0.2; jobs; jobs -l | sed 's/ [0-9][0-9]* / N /'
kill -CONT %1; sleep 0.2; jobs; end %1; echo "st=$?"
sleep 9 & kill -TSTP $!; sleep 0.2; wait $!; echo "wait st=$?"; x=$(jobs); echo "in \$( ): $x"; end %1
{ sleep 9; echo never; } & kill -STOP %1; sleep 0.2; jobs; kill -CONT %1; sleep 0.2; jobs; end %1
sleep 9 & kill -STOP $!; sleep 0.2; wait 2>&1 | sed 's/\[[0-9]*\]/[P]/'; echo "wait all=$?"; wait -n; echo "wait -n=$?"; jobs; end %1
sleep 9 & sleep 9 & kill -STOP %1 %2; sleep 0.2; bg %1 %2 >bg.out; echo "bg=$?"; sed 's/^\(\[[0-9]*\]\)[-+ ]/\1/' bg.out; rm bg.out; # bash's mark here depends on timing jobs; bg %1; end %1 %2
fg %5; bg
set +m
sleep 9 & kill -STOP $!; sleep 0.2; jobs; fg; echo "fg=$?"; kill -KILL $!; wait $! 2>/dev/null; echo "killed=$?"
