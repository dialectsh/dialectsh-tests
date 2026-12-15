# kill -PIPE $$ ends the shell (after its EXIT trap) or runs its PIPE trap; a signal raised
# in the EXIT trap ends the shell with it; $BASH_COMMAND in a trap is the command it interrupted
bash -c 'trap "echo exit" EXIT; kill -PIPE $$; echo survived'; echo "rc=$?"
bash -c 'kill -PIPE $$; echo survived'; echo "rc=$?"
bash -c 'trap "echo trapped" PIPE; kill -PIPE $$; echo survived'; echo "rc=$?"
bash -c '( kill -PIPE $$ ); echo survived'; echo "rc=$?"
bash -c 'trap "kill -TERM \$\$; echo after" EXIT; exit 3'; echo "rc=$?"
bash -c 'trap "echo t" TERM; trap "kill -TERM \$\$; echo after" EXIT; exit 3'; echo "rc=$?"
x=$(bash -c 'trap "kill -KILL \$\$" EXIT; exit 0'); echo "rc=$?"
trap 'echo "[$BASH_COMMAND]"; echo "[$BASH_COMMAND]"' USR1; x=1; kill -USR1 $$; echo "[$BASH_COMMAND]"
bash -c 'trap '"'"'echo "[$BASH_COMMAND]"'"'"' EXIT; echo hi'
