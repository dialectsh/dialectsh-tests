# a - right after a [:class:] in an extended
# pattern's bracket is a character; a [:class:] of no known name is an empty set, the rest of its bracket kept
"$BASH" -c 'shopt -s extglob; for c in q - a z 5; do [[ $c == @([a[:digit:]-z]) ]] && printf 1 || printf 0; done; echo; for c in q - a 5 z; do [[ $c == @([[:digit:]-z]) ]] && printf 1 || printf 0; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob; for c in q - a 5 z ]; do [[ $c == @([][:digit:]-z]) ]] && printf 1 || printf 0; done; echo; for c in q - a 5 z b; do [[ $c == @([a-c[:digit:]-]) ]] && printf 1 || printf 0; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for c in '"'"'D]'"'"' D '"'"':]'"'"' '"'"'['"'"' 1; do [[ $c == [[:Digit:]] ]] && printf 1 || printf 0; done; echo; for c in x f '"'"':]'"'"' 1; do [[ $c == [[:foo:]x] ]] && printf 1 || printf 0; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'for c in x f 1; do [[ $c == [![:foo:]] ]] && printf 1 || printf 0; [[ $c == [![:foo:]x] ]] && printf 1 || printf 0; [[ $c == [[:foo:][:digit:]] ]] && printf 1 || printf 0; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'shopt -s extglob; for c in x 1 '"'"'~'"'"'; do [[ $c == @([[:foo:]x]|1) ]] && printf 1 || printf 0; case $c in [[:Digit:]]) printf 1;; *) printf 0;; esac; done; echo; x=xfx1; echo "${x//[[:foo:]x]/-}" "${x#[[:Digit:]]}" "${x//[[:foo:]]/-}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
