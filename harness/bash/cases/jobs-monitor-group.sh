# set -m in a script: a program run inside a { ...; } or function job is in the job's process group, so
# a signal to the group (kill -STOP -$!, kill -- -$!) reaches it
set -m
kids() { n=0; while [ $n -lt 100 ] && [ -z "$(ps -o pid= --ppid $1)" ]; do sleep 0.05; n=$((n+1)); done; }
{ /usr/bin/sleep 5; echo tail; } &
j=$!; kids $j
ps -o pgid=,comm= --ppid $j | awk -v j=$j '{print ($1==j ? "same-group" : "other-group"), $2}'
kill -STOP -$j; sleep 0.2; ps -o stat= --ppid $j | cut -c1; kill -CONT -$j; kill -- -$j; wait
f() { /usr/bin/sleep 5; }
f & j=$!; kids $j
ps -o pgid=,comm= --ppid $j | awk -v j=$j '{print ($1==j ? "same-group" : "other-group"), $2}'
kill -- -$j; wait; echo end
