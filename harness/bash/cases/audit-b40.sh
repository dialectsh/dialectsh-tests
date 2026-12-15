# a long option after a short one is
# invalid, single-dash long spellings are long options, -e makes an invalid option status 1, a lone + is passed
# over, +i and +r are off, bare -o/+o/-O/+O list the options, -O applies after -o posix and never sets
# restricted_shell, --rcfile needs its operand; a pipe or device script is read a line at a time and found on PATH;
# the reason a script cannot be read; BASH_ARGV0 and BASH_EXECUTION_STRING from the environment
"$BASH" -c '"$BASH" -e --posix -c '"'"'echo ran'"'"' 2>&1 | sed "s|^$BASH|SH|"; echo "${PIPESTATUS[0]}"; "$BASH" -x --norc -c : 2>&1 | head -1 | sed "s|^$BASH|SH|"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" -eZ 2>&1 | sed "s|^$BASH|SH|"; echo "${PIPESTATUS[0]}"; "$BASH" -e -c 2>&1 | sed "s|^$BASH|SH|"; echo "${PIPESTATUS[0]}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" -norc -c '"'"'echo a'"'"'; "$BASH" -noprofile -c '"'"'echo b'"'"'; "$BASH" -posix -c '"'"'echo "c $(set -o | grep ^posix)"'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" -s -1 <<< '"'"'echo ran'"'"' 2>/dev/null; echo $?; "$BASH" -s + arg <<< '"'"'echo "$#:$1"'"'"'; "$BASH" +r -c '"'"'echo r'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" --norc +i -c '"'"'case $- in *i*) echo interactive;; *) echo batch;; esac'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" -o </dev/null | awk '"'"'$1=="pipefail"{print $1,$2}'"'"'; "$BASH" +o </dev/null | grep -Fx '"'"'set +o pipefail'"'"'; "$BASH" -O </dev/null | grep -c '"'"'^extglob'"'"'; "$BASH" +O </dev/null | grep -Fx '"'"'shopt -u extglob'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" +O expand_aliases -o posix -c '"'"'shopt -p expand_aliases'"'"'; "$BASH" -O restricted_shell -c '"'"'shopt -p restricted_shell'"'"'; "$BASH" -O nosuch -o pipefail -c : 2>&1 | sed "s|$BASH|SH|g"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" --rcfile </dev/null 2>&1 | sed "s|^$BASH|SH|"; echo "${PIPESTATUS[0]}"; "$BASH" --init-file </dev/null 2>&1 | sed "s|^$BASH|SH|"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf '"'"'%s\n'"'"' '"'"'read x; echo "<$x>"'"'"' '"'"': payload'"'"' '"'"'echo end'"'"' | "$BASH" /dev/stdin a; printf '"'"'echo a\0b\n'"'"' | "$BASH" /dev/stdin; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd "${TMPDIR:-/tmp}"; PATH=/dev "$BASH" stdin <<< '"'"'echo ok'"'"'; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '"$BASH" /dev/null/x 2>&1 | sed "s|^$BASH|SH|"; echo "${PIPESTATUS[0]}"; "$BASH" -e /nonexistent/x 2>&1 | sed "s|^$BASH|SH|"; echo "${PIPESTATUS[0]}"; "$BASH" /proc/self/mem; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'BASH_ARGV0=init "$BASH" -c '"'"'echo "$0:$BASH_ARGV0:$1"'"'"' label arg; BASH_ARGV0=init "$BASH" -s a <<< '"'"'echo "$0:$BASH_ARGV0:$1"'"'"'; BASH_ARGV0=init "$BASH" -c '"'"'env | grep -c ^BASH_ARGV0='"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'BASH_EXECUTION_STRING=old "$BASH" -c '"'"'echo "$BASH_EXECUTION_STRING"'"'"' tag; BASH_EXECUTION_STRING=old "$BASH" -s <<< '"'"'echo "$BASH_EXECUTION_STRING"'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
