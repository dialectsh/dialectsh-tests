# set -e: a fatal expansion error is an exit 1 where it happens (EXIT trap sees the locals); a pipeline that is
# a job takes no ERR trap for its status; lastpipe with a ( ) failing at the end ends the shell there

"$BASH" -c 'set -eu; trap '"'"'echo c:${t:-none}:$?'"'"' EXIT; f(){ local t=1; : $x; }; f
set -u; trap '"'"'echo c:${t:-none}:$?'"'"' EXIT; f(){ local t=1; : $x; }; f
set -eu; trap '"'"'echo c:${t:-none}:$?'"'"' EXIT; f(){ local t=1; : $x; }; f || echo hi
set -e; echo ${x?boom}; echo no
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -eu; trap '"'"'echo c:${t:-none}:$?'"'"' EXIT; f(){ local t=1; ( : $x ); echo in; }; f
set -eu; shopt -s inherit_errexit; f(){ local t=1; : $x; }; v=$(trap '"'"'echo c:${t:-none}:$?'"'"' EXIT; f); echo in:$?
set -eu; trap '"'"'exit 4'"'"' EXIT; : $y
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -E; trap '"'"'echo err:$BASH_SUBSHELL:$?'"'"' ERR; false | false & wait
set -E -o pipefail; trap '"'"'echo err:$BASH_SUBSHELL:$?'"'"' ERR; true | false & wait
set -E; trap '"'"'echo err:$BASH_SUBSHELL:$?'"'"' ERR; true | { false; echo x; } & wait
set -E; trap '"'"'echo err:$BASH_SUBSHELL:$?'"'"' ERR; true | (false; echo y) & wait
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -e; shopt -s lastpipe; trap '"'"'echo err:$?:${PIPESTATUS[*]}'"'"' ERR; echo a | (exit 7); echo z
set -e; shopt -s lastpipe; trap '"'"'echo exit:$?'"'"' EXIT; f(){ local t=1; echo a | (exit 7); echo z; }; f
set -e; shopt -s lastpipe; echo a | (exit 7) || echo or; echo z
set -e; shopt -s lastpipe; f(){ echo a | (exit 7); echo in; }; f || echo or; echo z
shopt -s lastpipe; trap '"'"'echo err:$?:${PIPESTATUS[*]}'"'"' ERR; echo a | (exit 7); echo z
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
