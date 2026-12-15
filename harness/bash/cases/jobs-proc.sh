# & jobs are processes: $! is a real pid (the system's ps and kill know it; its parent is $$), monitor mode puts a
# job in its own process group, and the shell does not wait for jobs when it exits
sleep 3 & p=$!
ps -o ppid= -p $p | awk -v s=$$ '{print ($1==s) ? "parent is $$" : "other parent"}'
ps -o args= -p $p
/bin/kill -TERM $p; wait $p; echo "killed from outside: $?"
( sleep 3; echo not reached ) & q=$!
sleep 0.3; /bin/kill $q; wait $q; echo "compound: $?"
set -m
sleep 3 & r=$!
ps -o pgid= -p $r | awk -v p=$r '{print ($1==p) ? "own group" : "shared group"}'
kill -INT -- -$r; wait $r; echo "group interrupt: $?"
set +m
SECONDS=0; bash -c 'sleep 2 & exit 0'; echo "exit did not wait: $(( SECONDS < 2 ))"
f() { echo "function job $1"; }; f a & wait $!
x=5; { echo "state crossed: $x"; } & wait
sleep 3 & p=$!
kill -0 $p 999999 2>/dev/null; echo "kill mixed: $?"
kill -0 999999 2>/dev/null; echo "kill none: $?"
kill -0 %9 $$ 2>/dev/null; echo "kill bad job and self: $?"
kill $p; wait $p 2>/dev/null
# a TERM to a job's pid while it waits for an external command: the job ends at once (only INT waits for the command)
SECONDS=0; (/usr/bin/sleep 3; echo not reached) & sleep 0.5; kill $!; wait $!; echo "pid-only TERM: $? fast: $(( SECONDS < 2 ))"
SECONDS=0; bash -c 'trap "echo exittrap" EXIT; /usr/bin/sleep 3; echo after' & sleep 0.5; kill $!; wait $!; echo "with EXIT trap: $? fast: $(( SECONDS < 2 ))"
