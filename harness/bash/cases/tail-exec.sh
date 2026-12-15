# bash -c: the string's last command becomes the shell (no fork) when it is a simple command without redirections,
# no trap other than ignored signals is set and no job runs; the process takes the command's name
for t in 'ps -p $$ -o comm=' 'x=1 ps -p $$ -o comm=' 'echo x; ps -p $$ -o comm=' 'true && ps -p $$ -o comm=' \
  'trap "" INT; ps -p $$ -o comm=' 'ps -p $$ -o comm=; :' 'sleep 1 & ps -p $$ -o comm=' \
  'trap "echo t" EXIT; ps -p $$ -o comm=' '{ ps -p $$ -o comm=; }' 'ps -p $$ -o comm= >/dev/stdout' \
  '! ps -p $$ -o comm=' 'f() { ps -p $$ -o comm=; }; f' 'if :; then ps -p $$ -o comm=; fi' \
  'cat /proc/$$/comm' 'echo a; cat /proc/$$/comm' 'false; /bin/sh -c "exit 4"'; do
  printf '%s => ' "$t"; "$BASH" -c "$t" 2>&1 | sed "s|^${BASH##*/}\$|SHELL|" | paste -sd'|'; echo "rc=${PIPESTATUS[0]}"
done
# a job's last command: the job's process takes its name
"$BASH" -c 'sleep 2 & sleep 0.3; cat /proc/$!/comm; kill $!'
# substring offsets: an error names the parameter (or element) being expanded
a=(x y) s=abc
( echo ${s:1:2+} ) 2>&1 | sed 's/^.*: line [0-9]*: //'
( echo ${a[@]:1:2+} ) 2>&1 | sed 's/^.*: line [0-9]*: //'
( echo ${a[1]:1+} ) 2>&1 | sed 's/^.*: line [0-9]*: //'
