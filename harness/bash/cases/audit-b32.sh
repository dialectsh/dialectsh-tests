# $* in a here-document joined
# by IFS's first character unless the document expands $@ too, ${*op} there likewise; a negative substring length
# told by its text; set -n with -- after it; "$@" as a redirection target in posix mode; a huge substring length
"$BASH" -c 'set -- '"'"'a '"'"' b; IFS='"'"':'"'"'; cat <<E
[$*] [$*${u:+$@}] [${*: -2}] [${*/a/z}] [${*#a}] [${*^}] [${*-x}]
E
cat <<E
[$*|$@] [${*}|$@]
E
cat <<E
[${*: -2}|$@] [${*/a/z}$@]
E
cat <<E
[${*: -2}${u:-$@}] [$*${u-$@}]
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- '"'"'a '"'"' b; IFS='"'"''"'"'; cat <<E
[$*] [$*${u:+$@}] [${*: -2}] [${*/a/z}] [${*#a}] [${*^}] [${*-x}]
E
cat <<E
[$*|$@] [${*}|$@]
E
cat <<E
[${*: -2}|$@] [${*/a/z}$@]
E
cat <<E
[${*: -2}${u:-$@}] [$*${u-$@}]
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- '"'"'a '"'"' b; IFS='"'"' '"'"'; cat <<E
[$*] [$*${u:+$@}] [${*: -2}] [${*/a/z}] [${*#a}] [${*^}] [${*-x}]
E
cat <<E
[$*|$@] [${*}|$@]
E
cat <<E
[${*: -2}|$@] [${*/a/z}$@]
E
cat <<E
[${*: -2}${u:-$@}] [$*${u-$@}]
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- '"'"'a '"'"' b; IFS='"'"': '"'"'; cat <<E
[$*] [$*${u:+$@}] [${*: -2}] [${*/a/z}] [${*#a}] [${*^}] [${*-x}]
E
cat <<E
[$*|$@] [${*}|$@]
E
cat <<E
[${*: -2}|$@] [${*/a/z}$@]
E
cat <<E
[${*: -2}${u:-$@}] [$*${u-$@}]
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- '"'"'a '"'"' b; unset IFS; cat <<E
[$*] [$*${u:+$@}] [${*: -2}] [${*/a/z}] [${*#a}] [${*^}] [${*-x}]
E
cat <<E
[$*|$@] [${*}|$@]
E
cat <<E
[${*: -2}|$@] [${*/a/z}$@]
E
cat <<E
[${*: -2}${u:-$@}] [$*${u-$@}]
E
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -- a b; n=-1; echo "${@:1:n}" 2>&1; x=abc; echo "${x:1:n}"; echo "${x:1: -5}"; echo "${@:1:1-3}"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -n -- item; echo "$1"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set -n - item; echo "$1"
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
"$BASH" -c 'set --; set -o posix; true < "$@"; echo $?; set -- a b; true < "$@"; echo $?; set -- /dev/null; cat < "$@"; echo $?; set -- "a  b" c; true < x"$@"y; echo $?
' 2>&1 | sed "s/^[^:]*: line [0-9]*: //"; echo "rc=${PIPESTATUS[0]}"
