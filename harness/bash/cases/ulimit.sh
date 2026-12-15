# ulimit: bash's options, values and messages; the limits reach every process the shell starts (externals, jobs,
# subshells' children, utilities of ours, exec), a subshell's stay in it; signals of limits are reported
ulimit -a | grep -v -e 'pending signals' -e 'max user processes'
ulimit -n; ulimit -Hn
ulimit -n 100; ulimit -n; ulimit -Hn; sh -c 'ulimit -n'; grep 'open files' /proc/self/limits
(ulimit -n 50; ulimit -n; grep 'open files' /proc/self/limits); ulimit -n
ulimit -Sn 40; ulimit -n; ulimit -Hn
grep 'open files' /proc/self/limits & wait
cat /proc/self/limits | grep 'open files'
x=$(grep 'open files' /proc/self/limits); echo "$x"
env grep 'open files' /proc/self/limits
bash -c 'ulimit -n; ulimit -n 30; grep "open files" /proc/self/limits'
ulimit -n 999999999; echo "st=$?"
ulimit -n abc; ulimit -n 0x10; ulimit -n -5; ulimit -b; echo "st=$?"
ulimit -n 10 -n 20; ulimit -n
ulimit -t 3 -n 5; ulimit -t; ulimit -n
ulimit -tn; ulimit -t -n; ulimit -p; ulimit -p 8; ulimit -c 10
# no core files from the signals below (a core_pattern that writes files names them by pid)
ulimit -c 0
ulimit -n hard; ulimit -n
ulimit 100; ulimit; ulimit -H
# -f in a subshell whose output goes to small files only: bash's own process is limited too (ours is not), and
# bash dies writing past the limit itself
( ulimit -f 1
  head -c 5000 /dev/zero > big; echo "st=$?" > st1
  env head -c 5000 /dev/zero > big2; echo "st=$?" >> st1
  (exec grep 'file size' /proc/self/limits > fs)
) 2> errs
cat st1 fs; sed 's/: [0-9]* /: N /' errs; wc -c < big; rm errs
{ (ulimit -n 50; env /bin/sh -c 'kill -USR1 $$'; (exec env sh -c 'kill -USR1 $$'); echo "st=$?")
  /bin/sh -c 'kill -25 $$'; /bin/sh -c 'kill -24 $$'; /bin/sh -c 'kill -40 $$'; } 2> errs
sed 's/: [0-9]* /: N /' errs; rm errs
