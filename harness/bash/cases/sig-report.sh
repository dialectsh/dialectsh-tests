# a foreground command killed by a signal: bash reports it (TERM plainly; others with where and pid; pipelines when the last
# stage was killed; not INT, PIPE, nor inside $( )). Pids differ between engines: only TERM and pipelines print none
# (QUIT is reported, its pid taken out here; not from /bin/sh -c: a bash as sh ignores QUIT, dash dies of it. perl is
# on every Debian and openSUSE)
/bin/sh -c "kill -INT \$\$"; /bin/sh -c "kill -PIPE \$\$"; /bin/sh -c "kill -USR1 \$\$" | cat
if command -v perl >/dev/null; then ulimit -c 0; exec 3>&2 2>qe; perl -e 'kill "QUIT", $$'; echo "quit st=$?"
  exec 2>&3 3>&-; sed 's/: [0-9]* Quit  */: PID Quit /' qe; rm -f qe; fi
( /bin/sh -c "kill -TERM \$\$" )
/bin/sh -c "kill -TERM \$\$"
/bin/sh -c "kill -TERM \$\$"; echo next
/bin/sh -c "kill -USR1 \$\$" | cat
cat </dev/null | /bin/sh -c "kill -TERM \$\$"
if true; then /bin/sh -c "kill -TERM \$\$"; fi
x=$(/bin/sh -c "kill -TERM \$\$"); f() { /bin/sh -c "kill -TERM \$\$"; }; f a
f() { /bin/sh -c "kill -TERM \$\$"; }; f a; echo "st=$?"
bash -c '/bin/sh -c "kill -TERM \$\$"; :'
