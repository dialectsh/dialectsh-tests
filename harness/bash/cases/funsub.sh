# ${ list; } and ${| list; } (bash 5.3): the list runs in this shell
x=q; e=1; x=${ echo a; e=2; echo x$e;}; echo 1:y$x,$e,$?.
x=q; e=1; x=${ echo a; typeset e=2; echo x$e;}; echo 2:y$x,$e,$?.
x=q; e=1; x=${ echo a; typeset e=2; return 3; echo x$e;}; echo 3:y$x,$e,$?.
echo "[${ echo a; echo; echo; }]"; x=${ false; }; echo st=$?
set -- p q; y=${ set -- r; echo $#; }; echo "$y $1"
REPLY=keep; w=${| REPLY=in; }; echo "$w $REPLY"; echo ${|echo hi; }
v=${ local L=1; echo $L; }; echo "v=$v L=${L-unset}"
for i in 1 2; do q=${ break; }; echo loop$i; done
echo "${ echo a b;}" ${ echo c d;} "${ echo "in }"; }" ${a:-${ echo nest; }}
f() { echo "${ echo $1; }"; }; f arg
echo ${ cat <<E
here
E
}
"$BASH" -c 'echo ${ exit 3; }; echo no'; echo rc=$?
"$BASH" -c 'echo ${ echo a }' 2>&1 | sed 's/^[^:]*: //'
# assignments without a command: expanded before the redirections, kept when one fails
x=${ echo b >&2; } 2>/dev/null; x=$(echo a >&2) 2>/dev/null
y=1 >/no/such/dir/f; echo "[$y] $?"
# unquoted $@ and $*: joined by IFS's first character, then split
set -- one "" two
for i in ":" "x " "	:" ":	" " "; do IFS=$i; printf "<%s>" $@ $* a$@b; echo; done
IFS=:; set -- "a:" ""; printf "<%s>" $@; echo; unset IFS
g() { echo "[${*:+x}] [${@:+x}] [${*:-d}]" ${*:+x} ${@:+y}; }
g "" ""; g ""; IFS=; g "" ""; IFS=:; g "" ""; unset IFS
# a pattern ending in a lone backslash matches a backslash
x='a\'; [[ $x = $x ]]; echo $?; case $x in $x) echo m;; esac; echo "${x%$x}."
# options the shell does not know
"$BASH" -z -c 'echo z' 2>/dev/null; echo rc=$?
# an empty or unusable TMPDIR: ${ } uses /tmp, as bash
(TMPDIR=; x=${ echo empty; }; echo "[$x]")
(TMPDIR=/nonexistent-dsh-tmpdir; x=${ echo nonex; }; echo "[$x]")
