# a [[ =~ ]] regex takes its classes and characters from the script's LC_CTYPE (LC_ALL, LANG), and a newline inside
# one of its groups is part of it. Ranges are in code-point order on every C library (dialectsh's one regex engine,
# third_party/freebsd-regex), so no case here puts a non-ASCII letter or a capital in a range under en_US, where
# glibc's own regcomp follows the collation
"$BASH" -c 'unset LC_ALL LANG; LC_CTYPE=C.UTF-8; for LC_COLLATE in C en_US.utf8; do [[ café =~ ^([[:alpha:]]+)$ ]]; printf "<%s>" "${BASH_REMATCH[1]}"; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset LC_ALL LANG; LC_ALL=en_US.UTF-8; [[ b =~ ^[a-c]$ ]]; echo $?; [[ é =~ ^[[:lower:]]$ ]]; echo $?; LC_ALL=C; [[ é =~ ^[a-z]$ ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ $'"'"'a\nb'"'"' =~ (a
b) ]] && printf %s "${BASH_REMATCH[1]}" | od -An -c; echo $LINENO
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ ab =~ (a
b|ab) ]]; echo $? $LINENO; f(){ [[ x =~ (x
y) ]]; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
