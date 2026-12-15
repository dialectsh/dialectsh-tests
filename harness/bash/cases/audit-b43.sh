# the target of >&
# or <& ends at an operator (2>&1>file), a descriptor's digits name the unexpected token, a name=( ) list is no
# redirection target, for x then a newline and ; is refused, $( ) and ${ } errors (the closer itself, an end of
# text inside), for (( )) headers quoted, an open " in $(( )), an operator inside a list told whole with status 1,
# an unended quote at the end keeps the last failure; a reference with no target assigned in arithmetic is told
"$BASH" -c '{ declare -n r; ((r=1)); echo $?; echo $((r=2)); echo $?; let r=3; echo $?; declare -n q=x; ((q=4)); echo "$x"
} 2>&1 | sed "s/^.*: line [0-9]*: //;s/^.*bash: //"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ echo x 2>&1>/dev/null; echo a; echo y >&2>/dev/null; echo b; echo z 1>&2<&0 2>/dev/null; echo c; echo w 2>&1<<<q; eval '"'"'cat <<<1>/dev/null'"'"'; eval '"'"': >1>/dev/null'"'"'; echo $?
} 2>&1 | sed "s/^.*: line [0-9]*: //;s/^.*bash: //"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ eval '"'"': > a=(1)'"'"'; echo $?; eval '"'"'for x
; do :; done'"'"'; echo $?; eval '"'"'for x
do :; done'"'"'; echo $?
} 2>&1 | sed "s/^.*: line [0-9]*: //;s/^.*bash: //"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ eval '"'"'x=$(echo >)'"'"'; echo $?
} 2>&1 | sed "s/^.*: line [0-9]*: //;s/^.*bash: //"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ eval '"'"'x=${ fi; }'"'"'; echo $?
} 2>&1 | sed "s/^.*: line [0-9]*: //;s/^.*bash: //"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ eval '"'"'x=$(if
'"'"'; echo $?; eval '"'"'x=$(("1'"'"'; echo $?
} 2>&1 | sed "s/^.*: line [0-9]*: //;s/^.*bash: //"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ eval '"'"'for ((0;1;2;3)); do :; done'"'"'; eval '"'"'for ((0;1)); do :; done'"'"'; echo $?
} 2>&1 | sed "s/^.*: line [0-9]*: //;s/^.*bash: //"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '{ (exit 42); eval '"'"'echo "'"'"'; echo $?; "$BASH" -c '"'"'(exit 42)
echo "'"'"' 2>/dev/null; echo $?; "$BASH" -c '"'"'true
echo "'"'"' 2>/dev/null; echo $?
} 2>&1 | sed "s/^.*: line [0-9]*: //;s/^.*bash: //"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
