echo -e 'a\tb\c' ; echo; echo -n -e 'x\n'; echo -- -n; echo -ne; echo -E 'a\tb'; echo -en 'q\0101\n'; echo -e '\e[0m' | od -c | head -1
printf '%s|%s\n' a; printf 'x\n' extra; printf '%s %s\n' 1 2 3
printf '%c\n' é; printf '%.1s\n' é; printf '%5s|\n' é
printf '%b' 'a\0b\n' | od -c | head -1
printf '%s\n' "$(printf '\n\n')" | od -c | head -1
printf -- '-%s\n' x
printf '%#x %#o %+d % d\n' 255 8 5 5
printf '%08.3f|%-8.2e|\n' 3.14159 1234.5
printf '%s\n' 0x1F; printf '%d\n' 0x1F 010 -010 ' 5' 
printf '%d\n' 1.5; echo "st=$?"
printf '%z\n'; echo "st=$?"
printf '%5%|\n'
printf '%(%s)T\n' 0
printf '%x\n' -1
printf '☺\n'
printf '%s' ; echo "[none]"
printf '%3$s %1$s\n' a b c 2>&1 | head -1
