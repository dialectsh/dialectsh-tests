# FUNCNAME outside a function is
# unbound for set -u, . through PATH puts the found file in BASH_ARGV, a sourced file's arguments stay for its RETURN
# trap, a command's line is where its first word ends, a body opened on a later line leaves that line, eval gives back
# its own line, [[ ]] and ( ) and a pipeline report at bash's lines, and ( ) >file runs its ERR trap after the redirect
"$BASH" -c 'set -u; echo "${#FUNCNAME[@]}"; echo after
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extdebug; echo '"'"'echo "${BASH_SOURCE##*/}|${BASH_ARGV##*/}|${BASH_ARGV%%/*}"'"'"' > sf; PATH=$PWD; . sf; /bin/rm sf
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extdebug; trap '"'"'echo "${BASH_ARGC[*]}|${BASH_ARGV[*]}|$1"'"'"' RETURN; . /dev/null a b; f(){ . /dev/null c; }; f x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ caller; }
v="a
b" f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f()

{
 trap g RETURN
 :
}
g(){ caller 0 | cut -d" " -f1,2; }
f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ caller; }
trap f ERR
eval '"'"':
false'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ caller; }
trap f DEBUG
[[ a = a
]]
trap - DEBUG; trap '"'"'echo E$LINENO'"'"' ERR
[[ a = b
]]
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo E$LINENO'"'"' ERR
(
 false
)
(false) >/dev/null; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'trap '"'"'echo E$LINENO'"'"' ERR
: |
 false
f(){ caller; }
trap f DEBUG
: |
 true
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
