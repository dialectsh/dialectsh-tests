# wait reports a job a signal killed when wait takes its end; a job whose end was taken after a foreground child
# (bash's SIGCHLD handler) is told of before the script's next command, or at its end; under -c, never
d=${TMPDIR:-/tmp}/dsh-case-wrep.$$; mkdir -p $d
cat > $d/s.sh <<'S'
sleep 5 & kill -USR1 $!; wait
sleep 5 & kill -USR1 $!; wait $!
sleep 5 & kill -USR1 $!; sleep 0.3; wait; echo "plain: $?"
sleep 5 & kill -USR1 $!; sleep 0.3; wait $!; echo "by pid: $?"
sleep 5 & kill -USR1 $!; /bin/sleep 0.3; wait; echo "after external: $?"
sleep 5 & kill -USR1 $!; (sleep 0.3); wait; echo "after subshell: $?"
S
"$BASH" $d/s.sh 2>&1 | sed 's/^.*s.sh: line \([0-9]*\): [0-9]* /line \1: N /'
echo "-- stdin"; "$BASH" < $d/s.sh 2>&1 | sed 's/^.*: line \([0-9]*\): [0-9]* /line \1: N /'
echo "-- -c"; "$BASH" -c "$(cat $d/s.sh)" 2>&1 | sed 's/^.*: line \([0-9]*\): [0-9]* /line \1: N /'
rm -rf $d
