# lastpipe runs its last stage in this shell, which goes on; ERR traps around it
( shopt -s lastpipe; printf x | /bin/cat; echo after )
( shopt -s lastpipe; echo y | read v; echo "v=$v" )
shopt -s lastpipe; trap 'echo ERR' ERR
: | :; false; echo done
: | false; echo "st=$?"
trap - ERR
[[ -O /etc/passwd ]]; echo "O=$?"; touch own; [[ -O own ]]; echo "O=$?"; [[ -G own ]]; echo "G=$?"
touch -a -d 2000-01-01 own; [[ -N own ]]; echo "N=$?"
# a trapped signal during a foreground command: the trap runs when the command is done; wait is interrupted
trap 'echo trap' USR1
(sleep 0.2; kill -USR1 $$) & /bin/sh -c 'sleep 0.8; echo cmd-done'
(sleep 0.2; kill -USR1 $$) & x=$(sleep 0.8; echo subst-done); echo "$x"
(sleep 0.2; kill -USR1 $$) & sleep 0.8 & wait $! 2>/dev/null; echo "wait=$?" # (bash itself sometimes reports the job as not its child here)
wait 2>/dev/null
