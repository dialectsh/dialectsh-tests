# a command bash forks for (none, an external
# one, a subshell) keeps neither the descriptor nor the variable, varredir_close closes all but exec's, the descriptor
# and the word are found in turn, a readonly variable fails the redirection, and an expanded dup word is split, names
# the redirected descriptor when bad and may not end in -
"$BASH" -c 'shopt -s varredir_close; : {fd}>/dev/null; echo "$fd"; [[ -e /dev/fd/$fd ]]; echo $?; { :; } {g}>/dev/null; [[ -e /dev/fd/$g ]]; echo $?; exec {h}>/dev/null; [[ -e /dev/fd/$h ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '/bin/true {fd}>/dev/null; echo "${fd-unset}"; {fd}>/dev/null; echo "${fd-unset}"; x=1 {fd}>/dev/null; echo "${fd-unset}"; e=; $e {fd}>/dev/null; echo "${fd-unset}"; [[ -e /dev/fd/10 ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'fd=old; (echo "$fd") {fd}>&1; echo "$fd"; [[ -e /dev/fd/10 ]]; echo $?; a=(1 2); /bin/true {a[1]}>/dev/null; echo "${a[@]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; exec {a}>&1 {b}>&"$a"; echo "$a $b"; exec {c}>/dev/null {c}<&-; echo "$? $c"; [[ -e /dev/fd/$c ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec {fd}>&1; exec {fd}<&- {b}>&1; echo "$b"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec 3>&1; : {fd}>&3-; [[ -e /dev/fd/3 ]]; echo $?; exec {g}>&3-; [[ -e /dev/fd/3 ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly fd; exec {fd}>/dev/null || echo handled; [[ -e /dev/fd/10 ]]; echo $?; { echo no; } {fd}>/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -A a; k=; : {a[$k]}>/dev/null; echo $?; i=(2); : {b[i[0]]}>&1; echo "${b[2]-unset}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'n=" 1 "; echo hi 2>&$n; exec {fd}>&$n; echo "$? $fd"; n="1 2"; exec {g}>&$n; echo $?; echo hi 2>&$n; e=; echo hi 2>&$e; echo hi 2>&"$e"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'n=99; echo hi 2>&$n; echo hi >&$n; exec 7<&"$n"; n=1-; exec 6>&$n; exec {fd}>&$n; n=1; exec 6>&${n}-; echo $? >&2
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec 3>&1; fd=0x3; exec {fd}<&-; [[ -e /dev/fd/3 ]]; echo $?; fd=" +3 "; exec {fd}<&-; [[ -e /dev/fd/3 ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'exec {BASH_XTRACEFD}>/dev/null; exec {BASH_XTRACEFD}>&-; set -x; : 2>&1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
