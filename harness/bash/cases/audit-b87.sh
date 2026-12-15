# IFS whitespace that starts an unquoted list's
# word takes the separator after it; GLOBSORT orders pathname expansion; a stopped job stays the current one (%%,
# disown); the last of jobs -l and -p wins; wait -n in posix mode takes the status; a pipeline that is a job itself
# has its stages at the job's BASH_SUBSHELL. The jobs cases wait until the shell has seen the stop (and the
# continue) rather than sleep; kill -TERM to a stopped job's pid leaves it stopped, so the kill -CONT after it finds
# it; kill -TERM %% continues it itself, so the cleanup kill -CONT after that may find it gone (in bash too)
# kill to the pid of a stopped job, or kill -INT by its job spec, leaves it stopped until a kill -CONT

"$BASH" -c 'IFS='"'"': '"'"'; set -- '"'"' '"'"' x; set -- $@; printf '"'"'<%s>'"'"' "$@"; echo " $#"
set -- '"'"' '"'"' '"'"' '"'"' x; set -- $@; printf '"'"'<%s>'"'"' "$@"; echo " $#"
set -- '"'"' :'"'"' x; set -- $@; printf '"'"'<%s>'"'"' "$@"; echo " $#"
set -- y '"'"' '"'"' x; set -- $@; printf '"'"'<%s>'"'"' "$@"; echo " $#"
a=('"'"' '"'"' x); set -- ${a[@]}; echo $#; set -- '"'"' '"'"' x; set -- $*; echo $#; v='"'"' :x'"'"'; set -- $v; echo $#
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'IFS='"'"' :'"'"'; set -- '"'"' :'"'"' :b; set -- ""$@; printf '"'"'<%s>'"'"' "$@"; echo
set -- '"'"' :'"'"' :b; set -- $@; printf '"'"'<%s>'"'"' "$@"; echo
set -- '"'"'  :  '"'"' '"'"' : '"'"' c; set -- $@; printf '"'"'<%s>'"'"' "$@"; echo
set -- '"'"' a :'"'"' '"'"' :b'"'"'; set -- a$@; printf '"'"'<%s>'"'"' "$@"; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'mkdir gs && cd gs || exit; printf xx >a; printf x >c; : >b; touch -d 2020-01-01 c; touch -d 2021-01-01 a; touch -d 2022-01-01 b; : >10 >9 >2 >07 >x1; touch -d 2023-01-01 10 9 2 07 x1
for g in name -name size -size mtime -mtime numeric -numeric bogus -bogus '"'"' size'"'"' SIZE +mtime; do GLOBSORT=$g; echo "$g: " *; done
GLOBSORT=size; echo [abc]; GLOBSORT=; echo [abc]; unset GLOBSORT; echo [abc]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -m; sleep 2 & a=$!; kill -STOP $a; until [[ $(jobs %1) == *Stopped* ]]; do sleep .01; done; sleep 2 & b=$!; jobs; sleep 3 & jobs; kill -CONT $a; until [[ $(jobs %1) != *Stopped* ]]; do sleep .01; done; jobs; kill $a $b %3 2>/dev/null; wait 2>/dev/null
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -m; sleep 3 & a=$!; kill -STOP "$a"; until [[ $(jobs %1) == *Stopped* ]]; do sleep .01; done; sleep .4 & b=$!; kill -TERM %%; kill -CONT "$a" 2>/dev/null; wait -f "$b" 2>/dev/null; echo "newer=$?"; wait -f "$a" 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -m; sleep 3 & a=$!; kill -STOP "$a"; until [[ $(jobs %1) == *Stopped* ]]; do sleep .01; done; sleep .4 & b=$!; disown 2>/dev/null; [[ $(jobs -p) == "$b" ]]; echo "kept-running=$?"; kill -TERM "$a"; kill -CONT "$a"; wait "$b"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'sleep .2 & p=$!; a=$(jobs -lp); b=$(jobs -pl); [[ $a == $p ]]; echo $?; [[ $b == $p ]]; echo $?; c=$(jobs -p -l); [[ $c == $p ]]; echo $?; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; (sleep .06; exit 7) & p=$!; wait -n "$p"; echo "next=$?"; wait "$p" 2>/dev/null; echo $?
(sleep .06; exit 7) & p=$!; wait -n; echo "next=$?"; wait "$p" 2>/dev/null; echo $?
set +o posix; (sleep .06; exit 7) & p=$!; wait -n "$p"; echo "next=$?"; wait "$p" 2>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f() { echo "$BASH_SUBSHELL"; }; f & wait; : | f & wait; : | { echo "$BASH_SUBSHELL"; } & wait; { echo $BASH_SUBSHELL; } | cat & wait; (echo $BASH_SUBSHELL) & wait; : | (echo $BASH_SUBSHELL) & wait; : | (echo $BASH_SUBSHELL) | cat; : | f | cat
! : | echo $BASH_SUBSHELL & wait; : | echo $BASH_SUBSHELL | cat & wait; : | echo $BASH_SUBSHELL
g() { : | echo $BASH_SUBSHELL; }; g & wait; : | { : | echo $BASH_SUBSHELL; } & wait; x=$(echo $BASH_SUBSHELL | cat & wait); echo $x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -m; for s in TERM INT; do sleep 3 & a=$!; kill -STOP "$a"; until [[ $(jobs %%) == *Stopped* ]]; do sleep .01; done; kill -$s "$a"; sleep .1; kill -CONT "$a"; echo "pid $s=$?"; wait "$a" 2>/dev/null; done
sleep 3 & a=$!; kill -STOP "$a"; until [[ $(jobs %%) == *Stopped* ]]; do sleep .01; done; kill -INT %%; sleep .1; kill -CONT "$a"; echo "spec INT=$?"; wait "$a" 2>/dev/null; :
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
