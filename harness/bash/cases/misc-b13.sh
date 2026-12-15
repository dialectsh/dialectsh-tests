# [[ ]]: -v expands a quoted subscript, an empty indexed one is none, a signed positional; -t with a bad number is
# status 2 only when it decides; PIPESTATUS after [[ ]] and (( )); -N; a bad regex is told; BASH_REMATCH keeps its
# attributes and goes through a reference; quoted text in a bracket expression; $* joins with IFS; ~ on the right
# of =~; && over a backslash-newline; a bare > is no operand; compat40 [[ < ]]; -o interactive-comments; test's
# ( one-argument ) groups and its `)' message; errexit and traps: exit/return in an ERR or EXIT trap, time, ! over a
# pipeline, assignments with redirections, PIPESTATUS in ERR/EXIT/DEBUG traps and after an if, $(< file) and $?,
# DEBUG set in a function or a sourced file, ${ } and errexit, RETURN trap's return and BASH_COMMAND, continue in a
# while condition, case ;;& status, lastpipe, ! with &; posix mode's shopts and POSIXLY_CORRECT; exec only runs
# utilities, keeps -c's exports when it fails; wait PID twice; local -p NAME; FUNCNEST; . FILE ARGS with set --
declare -A a=([x]=1); k=x; [[ -v 'a[$k]' ]]; echo "v $?"; b=(x); [[ -v 'b[]' ]]; echo "e $?"
set -- p; [[ -v +1 ]]; echo "p $?"; [[ -v ' 1' ]]; echo "p2 $?"; set --
[[ -t bad || -n x ]] 2>&1; echo "t1 $?"; [[ -t bad && -n x ]] 2>&1; echo "t2 $?"; [[ ! -t bad ]] 2>&1; echo "t3 $?"
false | true; [[ -n x ]]; echo "ps ${PIPESTATUS[*]}"; false | true; ((1)); echo "ps ${PIPESTATUS[*]}"
re='['; [[ x =~ $re ]] 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "re ${PIPESTATUS[0]}"
export BASH_REMATCH=keep; [[ x =~ x ]]; declare -p BASH_REMATCH; unset BASH_REMATCH
f() { declare -n BASH_REMATCH=m; [[ xy =~ (x) ]]; echo "ref ${m[1]-missing}"; }; f
p='[\+]'; [[ '\' =~ [\+] ]]; echo "br $?"; [[ '\' =~ $p ]]; echo "br2 $?"
set -- a b; IFS=:; [[ a:b =~ $* ]]; echo "star $?"; IFS=$' \t\n'; set --
HOME=/usr; [[ /usr =~ ~ ]]; echo "tilde $?"
[[ -n x &\
& -n y ]]; echo "cont $?"
(shopt -s compat40; LC_ALL=en_US.UTF-8; [[ a < B ]]; echo "c40 $?")
(shopt -u interactive_comments; [[ -o interactive-comments ]]; echo "ic $?")
test '(' -n ')' -a x; echo "grp $?"; [ x -a '(' y z ] 2>&1; echo "found $?"
"$BASH" -c "trap ':; exit' ERR; false"; echo "err-exit $?"
"$BASH" -c "f(){ trap ':; return' ERR; false; }; f"; echo "err-return $?"
"$BASH" -c "f(){ trap 'false; return' EXIT; exit 7; }; f"; echo "exit-return $?"
"$BASH" -c 'set -e; TIMEFORMAT=; time { false; echo kept; }'; echo "time $?"
"$BASH" -c 'set -e; ! : | { false; echo kept; }'; echo "neg $?"
"$BASH" -c 'set -e; v=$(false) </dev/null; echo kept'
"$BASH" -c 'trap "echo E" ERR; x=1 2>/dev/null </dev/null/x'
"$BASH" -c 'trap '\''echo "$?/${PIPESTATUS[*]}"'\'' EXIT; f(){ set -eo pipefail; false | :; }; f'
"$BASH" -c 'trap '\''echo "$?/${PIPESTATUS[*]}"'\'' ERR; : | :; false'
"$BASH" -c 'set -o pipefail; trap '\''echo "$BASH_SUBSHELL/$?"'\'' ERR; false | :'
"$BASH" -c 'trap "echo d" DEBUG; . /dev/stdin <<< ":"'
"$BASH" -c 'set -E; trap "echo E" ERR; false & wait "$!" || :'
"$BASH" -c 'set -e; trap "false; echo bad" EXIT; f(){ exit 7; }; if f; then :; fi'; echo "exit-cond $?"
"$BASH" -c 'shopt -s lastpipe; set -e; : | (false; echo survived)'; echo "lastpipe $?"
"$BASH" -c 'trap ":" DEBUG; : | false; echo "$?/${PIPESTATUS[*]}"'
if false; then :; fi; echo "if $?/${PIPESTATUS[*]}"
false; echo "slurp $(< /dev/null)$?"
"$BASH" -c 'f(){ trap "echo debug" DEBUG; :; }; f'
"$BASH" -c 'set -e; v=${ false; echo kept; }; echo "$v"'
"$BASH" -c 'f(){ trap "trap - RETURN; return 9" RETURN; return 3; }; f'; echo "ret-trap $?"
"$BASH" -c 'set -T; trap '\''echo "$?/$BASH_COMMAND"'\'' RETURN; f(){ false; return 3; }; f'
i=0; while (( ++i == 1 )) && continue; do :; done; echo "while $i"
case x in x) false ;;& "$(true)") :;; esac; echo "case $?"
"$BASH" -c 'shopt -s lastpipe; false | set -o pipefail'; echo "pf $?"
! false & wait "$!"; echo "bgneg $?"
"$BASH" -c 'shopt -u interactive_comments; set -o posix; shopt -p inherit_errexit shift_verbose interactive_comments; set +o posix; shopt -p shift_verbose; echo "${POSIXLY_CORRECT-unset}"'
"$BASH" -c 'set -o posix; unset POSIXLY_CORRECT; shopt -qo posix; echo "pc $?"; POSIXLY_CORRECT=1; shopt -qo posix; echo "pc $?"'
"$BASH" --posix -c 'true; a=$(false) b=$?; echo "$?:$b"; ulimit -Sf 128; ulimit -Sf; eval(){ echo fn; }; type -t eval' 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
"$BASH" -c '(exec :) 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; (exec(){ :; }; exec >/dev/null; echo shadow); export V=1; shopt -s execfail; exec -c probe_missing 2>/dev/null; /usr/bin/printenv V'
(exit 7) & p=$!; wait "$p"; echo "w $?"; wait "$p" 2>/dev/null; echo "w $?"
"$BASH" --posix -c '(exit 7) & p=$!; wait "$p"; echo "w $?"; wait "$p" 2>/dev/null; echo "w $?"'
x=global; f(){ local -p x 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; }; f
"$BASH" -c 'f(){ echo in; f; }; FUNCNEST=1 f || echo handled; echo next' 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
set -- outer; . /dev/stdin inner <<'E'
set -- changed
E
echo "src $1"
