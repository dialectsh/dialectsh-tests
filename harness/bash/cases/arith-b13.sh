# arithmetic: an element's subscript evaluated once (a[i++]++), a compound assignment reads its left side first,
# an associative key with any text, subscripts in a value evaluated recursively, a bad negative subscript is not
# fatal, 19-digit values wrap, CR/VT/FF are no blanks, error texts; for ((;$c;)) with c empty; getopts with a
# local or unset OPTIND, OPTERR as a number; echo -e -n in posix mode; printf %c missing, %#q, %b precision with
# \c, -v into an associative @; read -t 0 with a bad name, a backslash at the end, -d '\'; mapfile -d '' and a
# readonly array; TMOUT for read; printf %f -0
a=(10 20); i=0; ((a[i++]++)); echo "$i ${a[*]}"; b=(0 0); i=0; ((b[i++] += 5)); echo "$i ${b[*]}"
x=2; echo "$((x += x++)) $x"; x=2; ((x = x++ + x)); echo $x
declare -A count=([app.log]=3); k=app.log; ((count[$k]++)); echo "${count[$k]}"
c=(7); i=0; e='c[$i]'; let 'n=e'; echo "${n-unset}"
d=(3); echo "$((d[-2]=7))" 2>&1; echo $?
n=-9223372036854775809; echo "$((n))"
x=$'3\r+1'; echo "$((x))" 2>&1; echo "$((10 + 2#2 + 5))" 2>&1; ((12 / (3-3) + 99)) 2>&1; echo $?
echo "$((2 ** -1 + 3))" 2>&1; let '(2+1' 2>&1; echo $?; let '(2+1 3' 2>&1
c=; for ((;$c;)); do echo body; break; done; for (( ; ; )); do echo inf; break; done; for ((;" ";)); do echo q; break; done
getopts ab o -ab; f() { local OPTIND=1; getopts x inner -x; }; f; getopts ab o -ab; echo "$o $OPTIND"
OPTIND=1; getopts ab o -ab; unset OPTIND; getopts ab o -ab; echo "$o $OPTIND"
OPTIND=1; OPTERR=00; getopts a o -z 2>&1; echo $?; OPTERR=1
(shopt -u xpg_echo; set -o posix; echo -e -n 'a\tb'; echo Z)
printf '<%c><%c>\n' x a z | od -An -c; printf '<%#q><%#Q>\n' 'a b' 'a b'; printf '<%8.2b>rest' 'abcd\c'; echo
declare -A aa; printf -v 'aa[@]' %s x; declare -p aa
read -t 0 'bad-name' <<< x; echo $?
{ read x; s=$?; printf '<%s>\n' "$x"; echo "$s"; } < <(printf 'a\\')
read -d '\' x <<< 'a\b'; s=$?; printf '<%s>\n' "$x"; echo "$s"
mapfile -d '' m < <(printf 'a\0b\0'); echo "${#m[0]} ${#m[1]}"
(readonly ro; { mapfile -n 1 ro 2>&1; s=$?; IFS= read -r x; echo "$x $s"; } <<< $'one\ntwo')
(sleep .3; printf 'late\n') | { TMOUT=.05 read -r x; echo $?; }
printf '%f|%.1f\n' -0 -0.0
