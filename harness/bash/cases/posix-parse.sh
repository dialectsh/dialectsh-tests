# parser and builtin details from POSIX-suite cases GNU bash passes
d=${TMPDIR:-/tmp}/dsh-case-pparse.$$; mkdir -p $d
# a here-document in backquotes, the script read from standard input a line at a time
printf 'foo=`cat <<EOM\nhello world\nEOM`\necho "$foo"\n' > $d/bq.sh; "$BASH" < $d/bq.sh; cat $d/bq.sh | "$BASH"
eval '`: <<EOF`' 2>/dev/null; echo st$?
# line continuations inside ${v##...}, ${v%%...} and $(( ))
printf 'v=XaaaXbbbX\necho "${v\\\n#\\\n#\\\n*\\\na}.${v\\\n%%\\\n%%\\\nb\\\n*}.${v\\\n:\\\n-d}"\n[ "$(\\\n(\n1\\\n+ 1)\\\n)" = 2 ] && echo arith\n' > $d/lc.sh; "$BASH" $d/lc.sh
# aliases after leading redirections and assignments (not after a redirection that follows an assignment)
printf 'shopt -s expand_aliases\nalias e_=echo\n>/dev/null e_ 1; echo st$?\n2>&1 e_ 2\nx=1 e_ 3\nx=1 2>/dev/null e_ 4\n2>/dev/null 3>/dev/null e_ a\n2>/dev/null x=1 e_ b\nx=1 2>/dev/null y=1 e_ e\n' > $d/al.sh; "$BASH" $d/al.sh 2>&1 | sed 's/^[^:]*: line/line/'
# posix mode: alias lists without the alias prefix (but with -p)
"$BASH" --posix -c 'alias a=b c="d e"; alias; alias -p a'
# NUL bytes: in the first line a binary file; elsewhere dropped
printf 'echo a\necho b\0c\n' > $d/n1.sh; "$BASH" $d/n1.sh; printf '#!/bin/sh\0\necho hi\n' > $d/n3.sh; "$BASH" $d/n3.sh 2>/dev/null; echo st$?
printf 'echo a\0b\nx\0=1; echo $x\n' | "$BASH"
"$BASH" $d 2>/dev/null; echo st$?
# test -t takes an integer
[ -t invalid ] 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; [ -t x ] 2>/dev/null; echo st$?; [[ -t x ]] 2>/dev/null; echo st$?; test -t " 7"; echo st$?
# a builtin's failed write: NAME: write error, status 1
for c in 'type echo' 'set' 'pwd' 'alias' 'trap' 'times' 'ulimit -a' 'declare -p PATH' 'echo x'; do eval "$c" >/dev/full 2>&1; echo "$c: $?"; done
(type echo >/dev/full) 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
# getopts at the end: OPTARG unset, OPTIND back within the arguments; shift's statuses
set --; OPTIND=4; getopts h x; echo "o$OPTIND"; getopts c: x -c1; getopts c: x -c1; echo "[$x] ${OPTARG-unset}"
(shift ZZZ) 2>/dev/null; echo s$?; (shift -1) 2>/dev/null; echo s$?
# eval 'echo >': the end of the text ends the line; in posix mode such an error ends the shell
eval 'echo >' 2>&1 | sed 's/^[^:]*: //'
"$BASH" --posix -c 'eval "echo >"; echo not' 2>/dev/null; echo st$?
"$BASH" --posix -c 'eval "echo \""; echo goes on' 2>/dev/null; echo st$?
printf 'echo >\n' > $d/se.sh; "$BASH" --posix -c ". $d/se.sh; echo not" 2>/dev/null; echo st$?; "$BASH" -c ". $d/se.sh; echo goes on" 2>/dev/null
rm -rf $d
