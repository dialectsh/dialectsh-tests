# a function listing
# shows $"..." as "..." and a lone decoded quote as \'; $'\u...' and $'\U...' past ASCII stay escapes in a locale
# that is not UTF-8, decided when the text is read (eval's compiled texts kept apart per kind of locale)
"$BASH" -c 'f(){ : $"hello" $'"'"'\x27'"'"' x$'"'"'\x27'"'"'y $"" $"it'"'"'s" $"a $x" "$'"'"'q'"'"'" '"'"'$"q"'"'"' ${v:-$"d"}; }; declare -f f
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C; printf '"'"'%s\n'"'"' $'"'"'é'"'"' $'"'"'\U0001f600'"'"' $'"'"'\u41'"'"' | od -An -c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C.UTF-8; for l in C C.UTF-8 C; do LC_ALL=$l; eval "echo \$'"'"'\\u00e9'"'"'"; done | od -An -c
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'LC_ALL=C; x='"'"'é\U0001F600'"'"'; echo "${x@E}" | od -An -c; echo -e '"'"'é'"'"'; printf '"'"'é\n'"'"'
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
