# a descriptor number past what one can be: bad, named as bash names it; <&- and >&- end there (>&-x: the word x is an argument)
SH=$BASH
for t in 'echo hi >&20000000000000000000000' 'echo hi 2>&99999999999' 'echo hi 1>&99999999999' 'echo hi 2>&2147483648' 'echo hi 2>&2147483647' 'echo hi 2>&4294967297' 'echo hi 2>&99999999999999999999' 'cat <&99999999999999999999' 'echo x 3>&99999999999999999999-' 'echo x 3>&99-' 'echo hi 5>&2147483648' 'echo hi 0>&2147483648' 'echo hi 2<&2147483648' 'echo hi 2>&"99999999999999999999"' 'x=2147483648; echo hi 2>&$x' 'echo hi 2>&" 2147483648 "' 'echo hi 2>&-x' 'echo hi 2>&-x >&2' 'echo hi >&-1' 'f() { echo hi 2>&-x; cat <&-y; }; declare -f f'; do
  "$SH" -c "$t; echo \"e \$?\"" 2>&1 | sed 's/^[^:]*: line 1: //'; done
# a utility with its standard output closed fails to write (as a process of its own would)
env echo hi >&- 2>/dev/null; echo "closed: $?"; env printf hi >&- 2>/dev/null; echo "closed: $?"
