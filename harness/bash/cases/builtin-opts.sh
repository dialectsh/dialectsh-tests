# option letters of declare/typeset/local/export/set/trap; a readonly variable a builtin assigns fails the builtin
# (told without its name), the line goes on; ${!!} and ${!$} are bad substitutions, ${!#-word} a default
for t in 'typeset -i4 x=1; echo $? $x' 'typeset -L x' 'declare -i@ x; echo $?' 'local -i4 x; echo $?' \
  'f(){ local -i4 x; echo $?; }; f' 'export -n4 x; echo $?' 'export --x; echo $?' 'declare --x; echo $?' \
  'declare - x; echo $?' 'trap foo; echo $?' 'trap 99; echo $?' 'trap -; echo $?' 'trap 0; echo $?' \
  'trap -- INT; echo $?' 'set -s; echo $?' 'set -vi; echo $?' 'set +r; echo $?' \
  'readonly s; export s=a; echo st=$?' 'readonly s; export s+=a; echo st=$?' 'readonly s; printf -v s x; echo st=$?' \
  'readonly s; getopts a s; echo st=$?' 'readonly s; getopts a s -a; echo st=$?' 'readonly s; read s <<<x; echo st=$?' \
  'readonly s; read -a s <<<x; echo st=$?' 'readonly s; mapfile s <<<x; echo st=$?' \
  'readonly OPTARG; getopts a: o -a x; echo st=$?' 'readonly OPTIND; getopts a s -a; echo st=$? $s' \
  'readonly s; let s=1; echo st=$?' 'readonly s; : $((s=1)); echo st=$?' \
  'set -o posix; readonly s; export s=a; echo st=$?' 'set -o posix; readonly s; printf -v s x; echo st=$?' \
  'echo a ${!!} b' 'echo ${!$}' 'echo ${!$x}' 'set -- a b; echo ${!#-x}' 'echo ${!#x}'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
done
# mapfile's counts and origin are checked; a missing option argument of read, printf or complete is told with the synopsis
for t in 'mapfile -n x a' 'mapfile -n -1 a' 'mapfile -s x a' 'mapfile -O x a' 'mapfile -n -0 a <<< "$(seq 3)"; echo ${#a[@]}' \
  'mapfile -n " 2" a <<< "$(seq 3)"; echo ${#a[@]}' 'read -a' 'read -n' 'read -t' 'read -rd' 'read -dx v <<< ayxb; echo $v' \
  'printf -v' 'complete -F' 'complete -o'; do
  # Only the GNU synopsis includes the ignored line editing options.
  echo "-- $t"; "$BASH" -c "$t" </dev/null 2>&1 |
    sed 's/^[^:]*: line [0-9]*: //; /^read: usage:/ { s/\[-Eers\]/[-rs]/; s/ \[-i text\]//; }'
  echo "rc=${PIPESTATUS[0]}"
done
# test -v: a variable's name or a positional number only; @A of an element, a missing one, the positional
# parameters; ${#^} is no length; an associative array's offset counts from 1
for t in "test -v ''; echo \$?" 'test -v @; echo $?' 'test -v -; echo $?' 'test -v 1; echo $?' \
  'a=(x y); echo "${a@A}" "${a[1]@A}" "${a[@]@A}"' 'declare -A h=([k]=v); echo "${h@A}" "${h[k]@A}" "${h[z]@A}"' \
  'set -- p "q r"; echo "${@@A}" "${*@A}" "[${1@A}]" "[${#@A}]"' 'set --; echo "[${@@A}]"' 'declare -a e; echo "[${e@A}]"' \
  'echo ${#^}' 'echo ${#~~x}' 'declare -A h=([a]=1 [b]=2 [c]=3); echo "${h[@]:0}|${h[@]:1}|${h[@]:2}|${h[@]:1:1}|${h[@]: -1}"'; do
  echo "-- $t"; "$BASH" -c "$t" _ x 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; done
# arithmetic: an empty branch of ?:, ++x--, a[ without its ], let --; an empty subscript, written or (for an
# associative array, or in a compound value) expanded
for t in 'echo $((1?:2))' 'echo $((1?2:))' 'echo $((++x--))' 'a=(1 2); echo $((a[1))' 'echo $((a[]+1)) $?' 'echo $((b[]=1)) $?' \
  'let -- 1+1; echo $?' 'b[]=1; echo $?' 'declare b[]=1; echo $?' 'declare -a "b[]"; echo $?' 'a=(1); echo ${a[]}' \
  'declare -A h; e=; h[$e]=1; echo $?' 'declare -A h; e=; echo ${h[$e]}x' 'e=; b[$e]=1; echo $? ${b[@]}' 'read "a[]" <<< x; echo $?' \
  'a=(x []=1 y); echo $?' 'e=; a=([$e]=1); echo $?' 'declare -A h=([]=1); echo $?' 'f(){ a=([]=1); echo in; }; f; echo $?'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; done
# printf: %n, %a in the long double form, * out of range or negative, empty and non-finite floats, %(..)T of a bad time;
# exit's bad argument outside posix mode; too many arguments under -c; bash's readonly variables; declare's
# conversions and -lu; shopt -s -u; extdebug's declare -F; $'..' for bytes that are no UTF-8
for t in 'printf "ab%ncd%n\n" x y; echo "$x $y"' 'printf "%n%s\n" v hi w; echo "$v $w"' 'printf "%n" 1x; echo $?' \
  'printf "%a %a %.0a %.0a %.1a %#.0a %010a|%-8a|%A\n" 42 0.5 15.9 8.5 15.99 8 1 1 -inf' \
  'printf "%.*f|%*d|\n" -7 1.5 -3 4' 'printf "%*d|\n" 9999999999 5; echo $?' 'printf "%f|%e|\n" "" ""; echo $?' \
  'printf "%f %F %g %f\n" inf nan -Infinity -nan' 'printf "%(%Y)T|\n" ""; echo $?' \
  'exit abc; echo "rc=$?"' 'f(){ exit abc; echo in; }; f; echo "rc=$?"' 'set -o posix; exit abc; echo "rc=$?"' 'shift 1 2; echo no' \
  'SHELLOPTS=x; echo no' 'BASH_VERSINFO[0]=9; echo no' 'unset BASHOPTS; echo $?' 'readonly -p | grep -c "SHELLOPTS\|BASHOPTS\|BASH_VERSINFO"' \
  'declare -A h; declare -a h; echo $?' 'a=(1); declare +a a; echo $?' 'declare -A h; declare +a h; echo $?' 'declare -lu x=Ab; declare -p x' \
  'shopt -s -u; echo $?' 'shopt -s extdebug; f(){ :; }; declare -F f' "v=\$'\\377'; printf '%q\\n' \"\$v\"; declare -p v" \
  "declare -A h=([\$'\\001']=1); declare -p h"; do
  echo "-- $t"; "$BASH" -c "$t" bash 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# ! alone is an empty pipeline, negated; [[ ]] cut short: what bash says, on which line; {a..Z} makes a \ that
# quote removal takes away
for t in '!; echo $?' '! !; echo $?' 'time ! 2>/dev/null; echo $?' 'if !; then echo y; else echo n; fi' '! && echo a' \
  'f(){ !; ! !; }; declare -f f' '[[' '[[ a == b' '[[ -n' '[[ a ==' '[[ a =~' "[[ a == b &&
c" 'printf "[%s]" {a..Z}; echo'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | grep -v '^real\|^user\|^sys' | sed 's/^[^:]*: -c: //'; done
# exec: a path that is not there named whole; execfail goes on; the EXIT trap only after a name not found;
# BASH_ARGV0 sets $0
for t in 'exec /nosuch; echo after' 'cd /; exec ../x' 'shopt -s execfail; exec /nosuch; echo after $?' \
  'shopt -s execfail; exec nosuchcmd; echo after $?' 'shopt -s execfail; exec /etc; echo $?' 'trap "echo T" EXIT; exec nosuch' \
  'trap "echo T" EXIT; exec /etc' 'BASH_ARGV0=zz; echo $0'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# io numbers beyond an int are words; echo under posix with xpg_echo takes no options; hexdump's last line of stdin
for t in 'echo hi 99999999999999999999>&1' 'echo hi 2147483648>/dev/null' 'set -o posix; shopt -s xpg_echo; echo -n "a\tb"' \
  'echo ab | hexdump -C'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# a list given to an array element is refused; a readonly variable fails (( )) and for (( )), not the line
for t in 'a=(1 2); a[0]=(9 9); echo "same line $?"' 'a=(1 2)
a[0]=(9); echo $?; declare -p a' 'a[0]+=(9); echo $?' 'declare a[0]=(9); echo $?' 'readonly r=1; (( r++ )); echo next $?' \
  'readonly r=1; (( r=2 )) || echo or' 'readonly r=1; for ((r=0;;)); do :; done; echo after $?'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# declare -c; an attribute given both ways is off; +p shows; -a/-A refuse a readonly; filters match any attribute
for t in 'declare -c v=hELLO; declare -p v; v+=" wORLD"; echo "$v"' 'declare -cu v=ab; declare -p v' 'declare -c a=(xY zW); declare -p a' \
  'declare -ci n=5; declare -p n' 'declare -x +x v=1; declare -p v' 'v=1; declare -x v; declare -x +x v; declare -p v' 'x=1; declare +p x' \
  'readonly r=1; declare -a r; echo $?; declare -A r; echo $?; declare -p r' \
  'declare -r zro=1; declare -t ztr=2; declare -rt zb=3; zp=4; declare -pr | grep " z"; declare -pt | grep " z"; declare -prt | grep " z"' \
  'regular=p; declare -n ref1=regular; declare -p -n' 'declare s=x; declare -p s=y; echo $?' 'f(){ :; }; declare -p -F f; declare -ft f; declare -pF f' \
  'x="'"'"'"; set | grep ^x='; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# name references: for retargets; a[@] references; depth and circular writes; element references; -na; self references
for t in 'declare -n r=a; a=1; for r in x y; do echo "[$r]"; done; declare -p r' 'declare -n r; x=1; y=2; for r in x y; do r=$((r+5)); done; echo $x $y' \
  'arr=(x "y z"); declare -n ref="arr[@]"; echo "$ref"; echo $ref' 'arr=(x "y z"); declare -n ref="arr[*]"; IFS=:; echo "$ref"' \
  'v=1; declare -n c1=v c2=c1 c3=c2 c4=c3 c5=c4 c6=c5 c7=c6 c8=c7; echo "[$c8]"; declare -n c9=c8; echo "[$c9]"; c9=5; echo $? $v' \
  'declare -n a=b b=a; a=1; echo $?' 'u=1; declare -n m=u t=m; echo ${!t} ${!m}' 'declare -na r=t; declare -p r' 'declare -n s=s; echo $?; declare -p s' \
  'arr=(a b c); declare -n ref="arr[1]"; echo "[${ref[0]}] [${ref[@]}] [${!ref[@]}] [${#ref[@]}]"; ref=(x); echo $?' \
  'export t=v; declare -n r=t; export -n r; declare -p t r'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# BASH_SOURCE, FUNCNAME and caller from standard input: as under -c
echo 'f(){ echo "${FUNCNAME[*]}|${#BASH_SOURCE[@]}|${BASH_LINENO[*]}"; caller 0 | cut -d" " -f1-2; }; f; echo "${#BASH_SOURCE[@]}"; caller; echo $?' | "$BASH"
# nocasematch leaves removal and case patterns alone; substrings past the end; quotes in ${v:-"..."} words
for t in 'shopt -s nocasematch; v=aXb; echo ${v/x/Y} ${v#A} ${v%B} ${v^^x} ${v,,X}' 'arr=(a b c); echo "[${arr[@]:3:-1}]"' 'set -- p q r; echo "[${@:5:-1}]"' \
  'v=1; echo "${v:+"x\xy"}" "${u:-"\x"}" "${v:+"\\x"}" "${u:-"a\"b"}" "${u:-$"\x"}" "${u:-a"\x"b"\y"}"' 'y=; echo "${y:-`echo \"q\"`}"' \
  'u=; cat <<E
${u:-'"'"'a"b'"'"'} ${u:-"a\zb"} `echo \"q\"`
E'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# export goes on past a readonly operand; export -n makes nothing; printf's -v names and options; %q of ~; set's checks
for t in 'readonly r=1; export r=2 y=3; echo "$? y=$y"; declare -p r' 'a=([3]=x); declare a=z; declare -p a' 'export -n nos; echo $?; declare -p nos' \
  'export "e[0]=1"' 'declare -A m=([k]=o); export -a m=n; declare -p m' 'export -an fresh=first; declare -p fresh' \
  'printf -v x -v y "%s" z; echo "x=[$x] y=[$y]"' 'printf -x; echo $?' 'printf "%q\n" "a=~" "x:~" "a~"; printf "<%.5Q>\n" "foo bar"' \
  'printf -v "a[0]]" "%s" x; echo $?' 'x=old; printf -v "a[\]]" -v x "%s" new; echo "rc=$? x=$x"' 'printf -v "a[@]" "%s" v; echo "rc=$?"' \
  'z="a=~"; set | grep ^z=' 'set -f + -Z; echo "st=$? $-"' 'set -f -Z; echo "st=$? $-"' 'set + -uZ; echo "st=$? $-"' 'set -o -e >/dev/null; echo $-' \
  'set a; set -o "" -e >/dev/null; echo "$- $# [$*]"' 'set -o vi -o emacs; set -o | grep -E "^(vi|emacs) "' 'x=$(printf "a\0b"); echo ${#x}' \
  'shopt -s extglob
echo @(a|")"|b)x @(\)) @("(")'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# extdebug: a DEBUG trap ending nonzero skips the command, 2 returns from a function; -T and -E come and go with it
for st in 0 1 2 3; do
  t='shopt -s extdebug; trap "case \$BASH_COMMAND in *k*) (exit '$st');; esac" DEBUG; f(){ echo f1; echo k2; echo f3; }; f; echo after=$?; echo k3; x=k; echo "x=$x"; [[ k ]] && echo k5; (( k=1 )); echo "k=$k"; echo end'
  echo "-- $st"; "$BASH" -c "$t" 2>&1; echo "[$?]"; done
for t in 'shopt -s extdebug; echo $-; shopt -u extdebug; echo $-' 'shopt -s extdebug; trap "echo [\$BASH_COMMAND]" DEBUG; f(){ echo in; }; f; (echo sub)' \
  'x="${FOO-`echo h:i`th:ere}"; IFS=:; set -- ${FOO-`echo h:i`}; echo $# "$x"' 'u=; cat <<E
`echo \"q\"` ${u:-`echo \"r\"`}
E'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# compgen (file names in directory order, sorted here): -o bashdefault gives nothing; -F sees an empty line and its 124 gives nothing; disabled builtins; -X '!(..)' under extglob
d=$(mktemp -d); cd "$d"; touch subfile README; mkdir subdir
for t in 'compgen -o default s | sort' 'compgen -o bashdefault s' 'compgen -W x -o dirnames s' \
  '_c(){ echo "$COMP_POINT|$COMP_CWORD|$COMP_KEY|$COMP_TYPE|${#COMP_WORDS[@]}|$COMP_LINE"; }; compgen -F _c xy 2>/dev/null' \
  '_c(){ COMPREPLY=(a); return 124; }; compgen -F _c m 2>/dev/null; echo $?' 'enable -n caller; compgen -A command caller; echo $?; compgen -b caller' \
  'shopt -s extglob; compgen -f -X "!(README)" READ; compgen -f -X "!(READ)" READ; compgen -f -X "!!(README)" READ; compgen -f -X "!README" READ'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1; echo "[$?]"; done
cd /; rm -rf "$d"
# mapfile/getopts/kill take options as getopt does; OPTIND below 1 or assigned starts over; mapfile through a reference
for t in 'mapfile -tn2 arr <<< $'"'"'a\nb\nc'"'"'; declare -p arr; mapfile -td, arr <<< "a,b"; declare -p arr' 'mapfile -Z arr <<< a; echo "rc=$?"; mapfile -t -O; echo "rc=$?"' \
  'mapfile -n 4294967296 arr < /dev/null; echo $?; mapfile -t -u 99 arr <<< x; echo $?' 'declare -A m; mapfile m <<< a; echo $?' \
  'declare -a t; declare -n r=t; mapfile -t r <<< $'"'"'a\nb'"'"'; declare -p t' 'v=hello; mapfile -t -O 2 v <<< $'"'"'a\nb'"'"'; declare -p v' \
  'getopts -- ab o -a; echo "$? $o"' 'getopts -x o; echo $?' 'OPTIND=0; getopts a: o -a v; echo "$? $o $OPTARG $OPTIND"' \
  'getopts abc o -abc; OPTIND=0; getopts abc o -abc; echo $o' 'getopts h o --help 2>/dev/null; OPTIND=1; getopts ab o -b --help; echo "$? $o"' \
  'while getopts ab: o -a -b v -- -c x; do :; done; echo "$o [${OPTARG-unset}] $OPTIND"' \
  'kill -s; echo $?' 'kill -n0 $$; echo $?; kill -sUSR2 -n 0 $$; echo $?; kill -TERM -s 0 $$; echo $?'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# monitor mode without a prompt: a foreground command that stops is a job
"$BASH" -c 'set -m
python3 -I -c "import os,signal; os.kill(os.getpid(), signal.SIGSTOP); print(\"resumed\")"
echo "st=$?"; jobs | sed "s/  */ /g"; kill -CONT %1; wait %1; echo "w=$?"'
# command takes options as getopt does (the last of -v/-V counts); -p keeps the hash table; no PATH: the current directory only
for t in 'command -v -V echo; command -V -v echo; command -vV echo; command -Vv echo; command -vV -v echo; command -pp echo hi' \
  'command -Z echo hi; echo "rc=$?"; command --v echo; echo "rc=$?"' 'hash -p /nonexistent/cat cat; command -p -v cat; command -p -V cat; type -P cat; type -aP cat | head -1' \
  'hash -p rel/path hp; command -v hp; command -V hp; type -aP hp; echo $?' \
  'unset PATH; cat </dev/null; echo $?; command -v cat; echo $?; type -P cat; echo $?' 'cd "$(/usr/bin/mktemp -d)"; unset PATH; /usr/bin/mkdir dd; dd; echo $?; echo x > f; f; echo $?; /usr/bin/rm -r dd f'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# declare's operands as text: a compound value to an array is parsed and expanded; a subscript is expanded once more
for t in "a=(1); declare 'a=(9 8)' 'a+=(7)'; declare -p a; b=x; declare 'b=(9 8)'; declare -p b" "a=(1); declare 'a[0]=(9 8)'; declare -p a; declare -a 'n[0]=(9 8)'; declare -p n" \
  "a=(1); k=v; x='(\$k z)'; declare a=\$x; declare -p a; export 'a=(2 3)'; declare -p a" "declare -A m; declare 'm=(k v)'; declare -p m" \
  "i=3; declare 'a[\$i]=x' 'b[i+1]=\$i'; declare -p a b; key='\$(echo S)'; declare -A m; declare 'm[\$key]=v'; declare m[\$key]=w; declare -p m" \
  "arr=(g); f() { local arr=s; declare -g 'arr=(n v)'; declare -p arr; }; f; declare -p arr" \
  'declare -x zz=1; zp=2; declare +x | grep "^z"; declare -p -x +x | grep " z"; declare -aA; echo $?; declare -aA b; echo $?' \
  'declare -A m; declare -n r=m; declare r[other]=w; declare -p r m; declare -n q=m; declare q[1]; declare -p q' \
  'echo a b; x=1; echo "[$_]"; echo c d; >/dev/null; echo "[$_]"' 'readonly -- -x; echo $?; readonly -- 1a; echo $?' \
  'declare() { echo "[$*]"; }; declare a=(1 2) b=x'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
# export -a/-A list the exported arrays of that kind; -af lists nothing; export -a parses a compound value given as text
for t in 'export S1=s I1=(x) E1=(); declare -a P1; export -a P1; declare -Ax A1=([k]=v); L1=(u); export -a | grep " [SIEPAL]1"; export -A | grep " [SIEPAL]1"' \
  'f() { :; }; export -f f; export -af; echo $?' "export -a 'q=(1 2)'; declare -p q"; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "[$?]"; done
