# in an extglob group, a | inside a plain ( ) is a
# character, and a bracket expression may hold a [:class:] before ( ), | or other characters
"$BASH" -c 'shopt -s extglob; for s in '"'"'a(b|c)'"'"' ab ac; do [[ $s == @(a(b|c)) ]]; echo -n "$? "; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob; for s in 8 '"'"'('"'"' '"'"')'"'"' x; do [[ $s == @([[:digit:]()]) ]]; echo -n "$? "; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob; for s in y x - 8 a d; do [[ $s == @([![:digit:]x]) ]]; echo -n "$? "; [[ $s == +([[:digit:]a-c-]) ]]; echo -n "$? "; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob; p='"'"'@([[:alpha:]|]|[[:digit:]\)])'"'"'; for s in a '"'"'|'"'"' 1 '"'"')'"'"' '"'"'('"'"'; do case $s in $p) echo -n "y ";; *) echo -n "n ";; esac; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
