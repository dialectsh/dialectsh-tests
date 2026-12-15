# exec of a utility of ours after ulimit replaces the shell, as for an external (the pid is the program's); in a job,
# a process of its own
{ ulimit -v 4000000; exec env /usr/bin/ps -o comm= -p $BASHPID; } & wait
{ ulimit -u 9000; exec timeout 5 /usr/bin/ps -o comm= -p $BASHPID; } & wait
{ ulimit -v 4000000; exec ps -o comm= -p $BASHPID; } & wait
{ exec ps -o comm= -p $BASHPID; } & wait
# a signal taken while a command's words are expanded: its trap runs after the command (bash)
bash -c 'trap "echo T" USR1; echo "$(kill -USR1 $$; echo x)"; echo after'
bash -c 'trap "exit 7" USR1; /usr/bin/printf "%s\n" "$(kill -USR1 $$; echo x)"'; echo "status $?"
bash -c 'trap "echo T" USR1; cat <<END
$(kill -USR1 $$; echo x)
END'
bash -c 'trap "echo T" USR1; a=$(kill -USR1 $$; echo x); echo $a'
# wait -n and a stopped job (monitor mode): it waits on while another job runs, which may continue it
bash -c 'set -m; sleep .3 & p=$!; kill -STOP $p; sleep .05; (sleep .05; kill -CONT $p) & wait -n -p e $p; echo "$? $([ "$e" = "$p" ] && echo pid)"'
bash -c 'set -m; sleep .3 & p=$!; kill -STOP $p; sleep .05; (sleep .05; kill -CONT $p) & wait -fn $p; echo $?'
bash -c 'set -m; sleep 3 & p=$!; kill -STOP $p; sleep .05; sleep .2 & wait -n $p; echo $?; kill -9 $p'
bash -c 'set -m; sleep 3 & p=$!; kill -STOP $p; sleep .05; wait -n; echo $?; kill -9 $p'
