# aliases read from standard input (posix mode turns them on): every use, in backquotes, chained into for
printf 'alias x="echo hi"\necho `x` $(x) "`x`" "$(x)"\nF="`x`"; echo "$F"\nx\nx\nalias a="for " b="i in" f="j " g="in p y"\na b hi; do echo $i; done\na f g; do echo $j; done\nalias c="echo " d="one "\nc d d two\nalias s="select " k="v in"\ns k q; do echo $v; break; done <<< 1\n' | "$BASH" --posix 2>&1
# braces are not counted in ${v op word}; unset dynamic variables are ordinary; getopts into a readonly name
u=x; v=1; echo "1 ${v+a$u{{{\}b} c ${v+d{}} baz"; echo "2 ${v-a$u{{{\}b} c ${v-d{}} baz"
v="{a}"; echo ${v/{a}/x}; echo ${v#{a}}; echo "${v%{a\}}"
(unset RANDOM; RANDOM=3; echo $RANDOM $RANDOM; unset SECONDS; echo "[$SECONDS]"; unset LINENO; echo "[$LINENO]")
(readonly c; set -- -a b; getopts a c; echo $? $OPTIND) 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
