# virtual pids across our processes: a job (a process) sees and signals the shell's strands, a nested shell's $$
# from a job, ids unique across the session, a killed foreground utility reported
cat > n1.sh <<'E'
trap 'echo "shell got TERM"; exit 1' TERM
( sh_pid=$$; ( kill -TERM $sh_pid; echo "kill rc=$?" ) ) &
sleep 2; echo "slept through"
E
bash n1.sh; echo "n1 status=$?"
cat > n2.sh <<'E'
trap 'echo "TRAP"; exit 1' TERM
( sleep 0.5; p=$(ps -Ao pid,ppid,args | awk -v p=$$ '$2==p && $3=="sleep" && $4==5 {print $1}'); echo "found sleep: ${p:+yes}"; kill -TERM $$ $p ) &
sleep 5
echo "not reached"
E
bash n2.sh; echo "n2 status=$?"
cat > n3.sh <<'E'
( echo $BASHPID > inner.pid; sleep 3 ) &
j=$!; sleep 0.5
kill -0 "$(cat inner.pid)" && echo "inner alive"
kill -TERM "$(cat inner.pid)"; echo "kill inner rc=$?"
wait $j; echo "job status=$?"
wait "$(cat inner.pid)"; echo "wait foreign=$?"
E
bash n3.sh 2>&1 | sed 's/pid [0-9]*/pid N/'
cat > n4.sh <<'E'
( echo $BASHPID; ( echo $BASHPID ) ) > a.ids &
( echo $BASHPID; ( echo $BASHPID ) ) > b.ids &
wait; sort a.ids b.ids | uniq -d | wc -l
E
bash n4.sh
rm -f n1.sh n2.sh n3.sh n4.sh inner.pid a.ids b.ids
