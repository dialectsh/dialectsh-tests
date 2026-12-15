# unset of an empty subscript, of
# an index of a scalar, of GLOBIGNORE; what a command's environment carries (a name no variable can have, a local
# hiding nothing, startup IFS/OPTIND/PWD of a nested bash), prefix values kept by declaration builtins, and SHLVL left
# alone for the last command while a job runs
"$BASH" -c 'declare -A A=([k]=1); e=; unset "A[$e]"; echo $?; a=(1 2); unset '"'"'a[]'"'"' 2>&1; echo $? ${#a[@]}
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 's=1; unset '"'"'s[1]'"'"'; echo $?; unset '"'"'s[0]'"'"'; echo "${s-gone}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'true | false; unset PIPESTATUS; echo "${PIPESTATUS[*]-none}"; shopt -s dotglob; GLOBIGNORE=x; unset GLOBIGNORE; shopt -p dotglob
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'readonly r=1; unset -n r; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'env '"'"'build.tag=ok'"'"' bash -c '"'"'env | grep -c "^build.tag=ok$"'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export x=global; f(){ local x; bash -c '"'"'echo "${x-unset}"'"'"'; env | grep '"'"'^x='"'"'; }; f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'cd /; PWD=/bogus bash -c '"'"'echo $PWD'"'"'; IFS=: OPTIND=9 bash -c '"'"'printf %s "$IFS" | od -An -c; echo $OPTIND'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'declare -rx mode=old; env mode=new sh -c '"'"'echo $mode'"'"'; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'x=temp declare -x x; declare -p x; unset x; x=temp typeset -r y; x=temp declare -r x; declare -p x
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export z=old; z=temp command -- export z; declare -p z; w=temp declare w; declare -p w 2>&1
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'export q=before; q(){ :; }; q=temp export -f q; declare -p q
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ x=temp local x; declare -p x; }; f; declare -p x 2>&1; v=g; h(){ v=temp declare -x v; declare -p v; }; h; declare -p v
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'g(){ local x=in; sh -c '"'"'echo $x'"'"'; }; h(){ g; }; x=temp h
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
