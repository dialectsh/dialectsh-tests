# posix mode: export -p and readonly -p print export and readonly commands (an array keeps -a or -A); declare and
# typeset alone list what set lists (functions too, not in posix mode); declare name[N] declares an indexed array;
# arithmetic errors in subscripts, integer assignments and substrings, a negative substring length and an invalid
# indirect expansion end the command, not the shell; a base with a leading 0 is an invalid number; a here
# document's expansions are at its command's line; an array value given to a command's environment is its text;
# unknown -o and -O names refuse to start the shell; a syntax error quotes the line as it was read
d=${TMPDIR:-/tmp}/dsh-case-pl.$$; mkdir -p $d; cd $d
unset BASH_FUNC_mc%% 2>/dev/null
# (GNU env 9.12 quotes what it prints in shell-escape style; the literal style is what every other env prints)
export QUOTING_STYLE=literal
for m in "" --posix; do
  for t in 'f(){ echo hi; }; set | grep -v ^_= | tail -4' 'f(){ echo hi; }; declare | grep -v ^_= | tail -4' 'f(){ echo hi; }; typeset | grep -v ^_= | tail -3' \
    'x=1; export x; export -p | grep " x="' 'readonly y=2; readonly -p | grep " y="' 'readonly y=2; readonly | grep " y="' \
    'a=(1 2); export a; readonly a; export -p | grep " a="' 'export z; export | grep " z"' \
    'declare -Ai h=([k]=1); export h; readonly h; readonly -p | grep " h="' 'declare -l s=A; readonly s; readonly -p | grep " s="' \
    'typeset -i xxx[4]; declare -p xxx' 'declare xxx[4]; declare -p xxx' 'x=5; declare x[2]; declare -p x' \
    'declare -A h; declare h[k]; declare -p h' 'f(){ local y[3]; declare -p y; }; f' \
    'echo $((02#0110))' 'echo $((0x10#1))' 'echo $((0#1))' 'echo ${LINENO[0]} ${SECONDS[0]} ${#SECONDS[@]}' \
    'echo ${!arz[0]}; echo 2' 'arz=(); echo ${!arz[0]}x' 'echo ${!RANDOM[0]}x' \
    'foo=(a "b c" *.zzz) env | grep ^foo' 'foo=([1]=a [k]=$HOME) env | grep ^foo=' 'foo=() env | grep ^foo' \
    'f(){ echo "[$foo]"; }; foo=(x) f'; do
    echo "-- $m $t"; "$BASH" $m -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
  done
  for s in 'x=abc; echo ${x:1:1/0}\necho 2' 'x=abc; echo ${x:1:-5}\necho 2' 'typeset -i i; i=2#\necho 2' 'a[1/0]=1\necho 2' \
    'echo ${!arz}\necho 2' 'x=; echo ${!x}\necho 2' 'echo $((1/0))\necho 2' \
    'cat <<EOF\na\n$(nocmd)\nEOF' 'echo x\ncat <<EOF\n$(echo $LINENO)\n$(nocmd2)\nEOF' 'cat <<A <<B\n$(n1)\nA\n$(n2)\nB' \
    'cat << EOF\nhi\nthere' 'echo\ncat <<EOF\nhi' 'cat <<A <<B\nx\nA\ny' '(cat <<EOF\nsome text\nEOF)\necho end' \
    "shopt -s expand_aliases\nalias foo='echo makro'\nfoo() {\n echo f\n}"; do
    echo "-- $m $s"; printf "$s\n" | "$BASH" $m 2>&1 | sed 's/^[^:]*: line/line/'
  done
done
for a in '-o sh' '-o bogus' '+o bogus' '-O bogus' '-o posix' '-O extglob'; do
  echo "-- $a"; "$BASH" $a -c 'echo ran' 2>&1 | sed 's/^[^:]*: line 0: [^:]*:/line 0:/; s/^[^:]*: line 0: /line 0: /'; done
cd /; rm -rf $d
# a script with #! alone runs as one without the line; a missing interpreter is a bad interpreter (126); set -o
# with an unknown name in posix mode after posix mode is turned off is not fatal
d=${TMPDIR:-/tmp}/dsh-case-pl2.$$; mkdir -p $d; cd $d
printf '#!\necho ran\n' > e1; printf '#! \necho ran2\n' > e2; printf '#!/nonexist/x -y\necho no\n' > e3; chmod +x e1 e2 e3
"$BASH" -c './e1; ./e2; ./e3; echo $?' 2>&1 | sed 's/^[^:]*: \.\//.\//'
"$BASH" --posix -c 'set +o posix +o sh; echo after' 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
"$BASH" --posix -c 'set -o sh; echo after' 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
cd /; rm -rf $d
# a bad substitution is told with the text that holds it; a pattern is not expanded when there is nothing to apply it to
for t in 'x=a; echo ${#x}/${%x}' 'echo a"b${%x}"c' 'echo ${x:-${%y}}z' 'echo $(( 1 + ${%y} ))' 'x=(a${%x}b)' 'y=1${%x}' \
  'declare v=w${%x}' 'echo ${x[${%y}]}' 'cat <<E
a ${%x} b
E' 'echo ${x#$(echo p)}k' 'x=; echo ${x^^$(echo p)}k' 'echo ${x/a/$(echo r)}k' 'x=; echo ${x/a/$(echo r)}k' \
  'a=(); echo ${a[@]/a/$(echo r)}k' 'a=(b c); echo ${a[@]/b/$(echo r)}k'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; done
# standard input: a last line without a newline is a line; -n says a here document's warning; a backslash at the end stays
for s in 'echo (' 'echo a |' 'if true; then' 'echo $(' 'cat <<E\nx' 'echo a\\' 'echo b'; do
  for m in "" -n; do echo "-- $m $s"; { printf "$s" | "$BASH" $m 2>&1; echo "rc=$?"; } | sed 's/^[^:]*: line/line/'; done; done
# a here document joins $* with a space whatever IFS starts with; declare -p lists the dynamic variables too
for t in 'set -- a b; IFS=:; cat <<E
$* "$*" ${*:-x} ${*/a/c} $@
E
a=(a b); cat <<E
${a[*]}
E
IFS=; cat <<E
$*
E' 'declare -p EUID OPTIND UID FUNCNAME; OPTIND=1+1; echo $OPTIND' \
  'declare -p | grep -E "^declare -[-a-zA-Z]* (BASHOPTS|BASH_ARGC|BASH_ARGV|BASH_LINENO|BASH_SOURCE|BASH_VERSINFO|DIRSTACK|EPOCHSECONDS|EUID|FUNCNAME|HISTCMD|LINENO|OPTIND|RANDOM|SECONDS|SHELLOPTS|SRANDOM)\b" | sed "s/VERSINFO=.*/VERSINFO/"' \
  'f(){ declare -p | grep -E " (FUNCNAME|BASH_ARGC|BASH_ARGV)="; }; f a b'; do
  echo "-- $t"; "$BASH" -c "$t" 2>&1; done
# BASH_ARGC and BASH_ARGV: the arguments the shell began with, reversed (not a function's without extdebug)
"$BASH" -c 'echo "${BASH_ARGC[@]}|${BASH_ARGV[@]}"; set -- q; f(){ echo "${BASH_ARGC[@]}|${BASH_ARGV[@]}"; }; f m n; declare -p BASH_ARGV' x a b c
"$BASH" -c 'echo "${BASH_ARGC[@]}|${BASH_ARGV[@]}"'
echo 'echo "${BASH_ARGC[@]}|${BASH_ARGV[@]}"' | "$BASH" -s a b
