# a here-string or here-document is a pipe
# up to the pipe's 64 KiB, an empty here-document is /dev/null, and declare -f quotes an apostrophe in a quoted
# delimiter
"$BASH" -c 'printf -v x '"'"'%04096d'"'"' 0; [[ -p /dev/stdin ]] <<<"$x"; echo $?; printf -v x '"'"'%065535d'"'"' 0; [[ -p /dev/stdin ]] <<<"${x:1}"; echo $?; cat <<<"$x" | wc -c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'printf -v x '"'"'%070000d'"'"' 0; [[ -p /dev/stdin ]] <<<"$x"; echo $?; cat <<E | wc -c
$x
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ -c /dev/stdin ]] <<E
E
echo $?; cat <<E | wc -c
E
read x <<E
E
echo $? "[$x]"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'f(){ cat <<"E'"'"'F"
hi
E'"'"'F
}; declare -f f; eval "$(declare -f f)" && f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
