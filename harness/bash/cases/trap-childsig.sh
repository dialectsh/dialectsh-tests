# a trapped signal sent to the shell before its command died of a signal: the trap still runs (it is queued, not
# dropped while the shell looks at how the command ended), before the shell goes on. PIPE: a death bash does not report
trap 'echo trapped TERM' TERM
sh -c 'kill -TERM $PPID; kill -PIPE $$'
echo "after $?"
trap 'echo trapped USR1' USR1
f() { /bin/sh -c 'kill -USR1 $PPID; kill -PIPE $$'; echo "in f $?"; }
f
( trap 'echo trapped in subshell' USR2; sh -c 'kill -USR2 $PPID; kill -PIPE $$'; echo "sub $?" )
echo end
# bats' timeout: another process signals the shell and its foreground command in one kill. The trap runs before the
# shell goes on from the command (its status is the command's). The death reports are not compared (stderr dropped).
# Twice: the shell itself, and a subshell (a strand here, as bats' test shell is)
round() { trap 'echo trapped TERM' TERM; me=$BASHPID
  i=0; while [ $i -lt 20 ]; do i=$((i+1)); rm -f pidf
    ( while [ ! -s pidf ]; do :; done; kill -TERM $me "$(cat pidf)" ) &
    sh -c 'echo $$ > pidf; exec sleep 5'; echo "after $?"; wait
  done > log 2>/dev/null
  uniq -c log; rm -f pidf log; }
round
( round )
