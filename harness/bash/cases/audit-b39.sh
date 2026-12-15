# an assignment through a
# function's local reference reaches its target as that function sees it; a list assignment or mapfile to a
# reference with no target makes it an array; a reference loop variable's bad word or readonly reference ends the
# loop with status 1; unset through a reference leaves functions alone; declare +n of a readonly reference is
# refused; a reference's subscript must close at its end; wait's pids are bash's numbers; disown of a job named
# twice; kill %job in $( ); a plain wait forgets ended process substitutions; cd shows the directory a CDPATH entry
# led to, and falls back to the path as written outside posix mode
"$BASH" -c 'outer(){ local x=outer; local -n r=x; inner; echo "$x"; }; inner(){ local x=inner; echo "$r"; r=new; echo "$x"; }; outer
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'outer(){ local -n r=x; inner; echo "${x-u}"; }; inner(){ local x=inner; r=new; read r <<< rd; printf -v r %s pv; echo "$x"; }; x=g; outer
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ local -n r=$1; r=val; }; g(){ local v; f v; echo "$v"; }; g
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r; r=(x); declare -p r; declare -n q; mapfile q <<< "a"; declare -p q
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -nr r=x; x=old; for r in other; do echo in; done; echo "$? $x"; declare -n q; for q in bad-name ok; do echo "in $q"; done; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r=x; x(){ :; }; unset r; declare -F x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -nr r=x; declare +n r; echo "$?"; declare -p r
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n r="a[1][2]"; echo $?; declare -n r="a[b[1]]"; echo $?; declare -n q; q="a[x][y]"; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -n q; for q in "a[1][2]" b; do echo $q; done; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for a in +5 '"'"'5 '"'"' 2147483648 05 -1; do wait -- "$a"; echo $?; done 2>&1 | sed '"'"'s/pid [0-9]*/pid N/'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'sleep .1 & disown %1 %1; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'sleep .1 & x=$(kill -0 %1); echo $?; (kill -0 %1); echo $?; wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c ': <(sleep .1; exit 7); p=$!; wait; wait "$p" 2>/dev/null; echo $?; : <(exit 7); p=$!; : <(exit 3); wait "$p"; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /usr; CDPATH=.; cd bin; cd /tmp; CDPATH=/; cd bin/../share; pwd; CDPATH=/missing/..:/usr; cd bin
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -o posix; cd -L /bin/../share; echo $?; CDPATH=/; cd bin/../share; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
