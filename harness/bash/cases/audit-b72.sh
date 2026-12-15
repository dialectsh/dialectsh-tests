# in arithmetic under set -u, a missing
# element of one of the shell's arrays that is there (PIPESTATUS, GROUPS, FUNCNAME in a function) is 0; a mapfile
# callback that starts with - is a command, not an option
"$BASH" -c 'set -u; true; echo $((PIPESTATUS[1])) $((BASH_SOURCE[3])) $((GROUPS[9])) $((BASH_ARGV[3])) $((DIRSTACK[3])) $((BASH_VERSINFO[9])); f(){ echo $((FUNCNAME[3])); }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -u; ( echo $((FUNCNAME[3])) ) 2>&1; ( echo $((BASH_REMATCH[3])) ) 2>&1; echo "${PIPESTATUS[1]-u}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'command_not_found_handle(){ echo "tried $1"; }; mapfile -tc1 -C -cb a <<<x; f(){ echo "cb $*"; }; mapfile -tc1 -C f a <<<$'"'"'x\ny'"'"'; declare -p a
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
