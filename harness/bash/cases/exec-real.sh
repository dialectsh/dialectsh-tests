# exec: the shell becomes the command (same pid, descriptors, ignored signals kept, traps reset); bash's -a/-c/-l;
# not found, bad option; in a subshell the command ends the subshell with its status, or its signal
( exec -x true ); echo "bad option: $?"
( exec nosuchcmd ); echo "not found: $?"
( exec /bin/sh -c 'exit 4' ); echo "subshell: $?"
X=1 bash -c 'exec -c /usr/bin/env' | wc -l
bash -c 'exec -a foo /bin/sh -c "ps -o args= -p \$\$ | cut -c1-6"'
bash -c 'trap "echo trapped" TERM; exec /bin/sh -c "kill -TERM \$\$; echo not reached"'; echo "trap reset: $?"
bash -c 'f() { exec /bin/sh -c "echo in a function"; }; f; echo not reached'
exec 3>f3
trap '' INT
echo $$ >pid1
exec /bin/sh -c 'kill -INT $$; echo $$ >pid2; cmp -s pid1 pid2 && echo same pid; rm -f pid1 pid2; echo on three >&3; exec ps -o comm= -p $$'
