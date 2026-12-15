# a [[ =~ ]] regex takes ranges from the script's
# LC_COLLATE (LC_ALL, LANG) and classes from its LC_CTYPE, and a newline inside one of its groups is part of it
"$BASH" -c 'unset LC_ALL LANG; LC_CTYPE=C.UTF-8; for LC_COLLATE in C en_US.utf8; do [[ café =~ ^([a-z]+)$ ]]; printf "<%s>" "${BASH_REMATCH[1]}"; done; echo
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'unset LC_ALL LANG; LC_ALL=en_US.UTF-8; [[ B =~ ^[a-c]$ ]]; echo $?; [[ é =~ ^[a-z]$ ]]; echo $?; LC_ALL=C; [[ é =~ ^[a-z]$ ]]; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ $'"'"'a\nb'"'"' =~ (a
b) ]] && printf %s "${BASH_REMATCH[1]}" | od -An -c; echo $LINENO
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c '[[ ab =~ (a
b|ab) ]]; echo $? $LINENO; f(){ [[ x =~ (x
y) ]]; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
