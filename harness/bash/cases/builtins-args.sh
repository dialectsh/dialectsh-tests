# argument rules of builtins, as bash has them
d=${TMPDIR:-/tmp}/dsh-case-bargs.$$; mkdir -p $d; cd $d; touch nx; touch ex; chmod +x ex
for m in "" --posix; do
  echo "== $m"
  f() { "$BASH" $m -c "$1" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; }
  # cd: options, null directory, too many, a missing directory before .., -P physical
  f 'cd ""; echo $?; cd /tmp /usr; echo $?; cd -x; echo $?; unset OLDPWD; cd -; echo $?; cd -Pe /usr; echo $? $PWD'
  f 'cd nonexist_ZZ/..; echo $?; cd /etc/passwd/..; echo $?; mkdir -p q; ln -sfn /usr/bin l; cd -P l/..; echo $PWD; cd - >/dev/null; cd l/..; [ -d q ] && echo back'
  # command -V and type: a function's text; a path must be an executable file
  f 'g() { echo "a  b"; }; command -V g; command -v ./nx; echo $?; type ./ex; command -V ./ex; PATH=.:$PATH; type nx; echo $?'
  f 'hash; echo $?'
  # read -n/-N counts; -N fills the first name only; read errors
  f 'read -n x; echo $?; read -N -1; echo $?; echo "a b c" | { B=old; read -N 3 A B; echo "[$A][$B]"; }; read x < /; echo $?; mapfile x < /; echo $? ${#x[@]}'
  # kill: names (no SIG prefix in posix mode), numbers, targets
  f 'kill -l SIGUSR1 usr2 10; echo $?; kill -9999 1; echo $?; kill -s SIGTERM 999999999; echo $?; kill foo; echo $?'
  # break/continue with too many arguments end the shell; unalias, getopts, builtin
  f 'for i in 1 2; do continue 1 extra; done; echo not here'
  f 'unalias; echo $?; unalias -x; echo $?; set -- -c foo; getopts "hc:" opt-; echo $? OPTARG=$OPTARG OPTIND=$OPTIND; builtin -- echo hi; builtin -x; echo $?'
  # history and fc in a script: a list only history -s fills; argument errors
  # The dialectsh usage line omits history -n and -p.
  f 'history -s x y; history; history -5; echo $?; history f; echo $?; history -d 9; echo $?; history -w; echo $?; fc -x; echo $?; fc -s; echo $?; fc -s x=echo; fc -l; history' |
    sed '/^history: usage:/s/-anrw \[filename\] or history -ps/-a|-r|-w [filename] or history -s/'
  f 'history 3 4; echo not here'
done
# $'\c\\' is control-backslash; \c before the closing quote stays; \D{ without } formats to the end
printf %s $'\c\\' $'\c\\x' $'a\c' | od -An -c
x=$'\\D{%Y'; [ "${x@P}" = "$(date +%Y)" ] && echo D ok
# kill's status: bash's default 0 when any target was signalled; posix mode 1 when a pid failed
for m in "" --posix; do "$BASH" $m -c 'kill -0 $$ 999999 2>/dev/null; echo $?; kill -0 %9 $$ 2>/dev/null; echo $?; kill -0 foo 2>/dev/null; echo $?; kill -0 999999 999998 2>/dev/null; echo $?'; done
# break/continue/history with too many arguments: a script goes on (status 2), -c ends (status 1)
printf 'for i in 1; do break 1 2; echo n; done\necho next $?\nhistory 3 4\necho next $?\n' > bk.sh
"$BASH" bk.sh 2>&1 | sed 's/^[^:]*: line/line/'; "$BASH" < bk.sh 2>&1 | sed 's/^[^:]*: line/line/'; "$BASH" -c "$(cat bk.sh)" 2>&1 | sed 's/^[^:]*: line/line/'; "$BASH" -c "$(cat bk.sh)" 2>/dev/null; echo "rc=$?"
# a word where a command starts that opens name[ runs to the matching ] (or the input's end is an error)
"$BASH" -c 'a[5 + 3] arg' 2>&1 | sed 's/^[^:]*: line/line/'
"$BASH" -c 'if a[2 + 2]=3; then declare -p a; fi; declare -A h; h[a b]+=1; h[a b]+=2; declare -p h; a[x;echo hi]' 2>&1 | sed 's/^[^:]*: line/line/'
"$BASH" -c 'a[
echo hi' 2>&1 | sed 's/^[^:]*: -c/-c/'
printf 'a[1\necho hi\n' | "$BASH" 2>&1 | sed 's/^[^:]*: line/line/'
# names with control characters in messages: $'...'
"$BASH" -c '"a	b" x; cd "a
b"; pushd "c
d"' 2>&1 | sed 's/^[^:]*: line/line/'
# readonly and export: -a/-A only for names given a value
"$BASH" -c 'readonly -a r; declare -p r; readonly -a u=(1); declare -p u; x=1; readonly -a x; declare -p x; export -a e; declare -p e; export -A h=([k]=v); declare -p h; export -a f=(1 2); declare -p f'
cd /; rm -rf $d
