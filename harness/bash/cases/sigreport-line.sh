# a command killed by a signal is reported at the line of its frame (bash's): where the running top-level command
# ends, or inside a function where the function is defined; for, case and select set their own line while they run.
# Our sh -c and bash -c children are reported too. Reports go to err; pids are masked
exec 3>&2 2>err
:
f() {
  :
  /bin/sh -c 'kill -KILL $$'
  if true; then
    sh -c 'kill -KILL $$'
  fi
  for j in 1; do :; done
  bash -c 'kill -USR1 $$'
  case a in
    a) /bin/sh -c 'kill -KILL $$';;
  esac
}
f
h() {
  :
  f
}
h
for i in 1; do
  /bin/sh -c 'kill -KILL $$'
done
while :; do
  /bin/sh -c 'kill -KILL $$'
  break
done
{
  :
  /bin/sh -c 'kill -KILL $$'
}
sh -c 'kill -TERM $$'
g() { bash -c 'kill -KILL $$'; }

g
cat <<E; /bin/sh -c 'kill -KILL $$'
here
E
eval '/bin/sh -c "kill -KILL \$\$"'
exec 2>&3
sed 's/ [0-9][0-9]* \([A-Z]\)/ PID \1/' err
rm -f err
