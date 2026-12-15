# an alias where a list may end: expanded before the closing word is looked for (alias end=})
"$BASH" --posix -c 'alias begin={ end=}
begin
cat <<E
$(echo ok)
E
end
alias fi2=fi
if true; then echo t
fi2'
# after a compound command, a word that is an alias is expanded
"$BASH" --posix -c "alias alias0='| cat >/dev/null'; eval '{ echo bad; } alias0'; eval '(echo bad)alias0'; echo ok"
# line continuations inside \${...}: in a positional parameter's digits too
set -- a b c d e f g h i j
echo "${1\
0\
}" ${1\
0} "${x\
:-d}"
# ${!-word} ${!:-word} ${!+word} ${!:off}: $! with the operator; ${!@} without parameters: nothing
: & p=$!; [ "${!-a}" = "$p" ] && [ "${!:-b}" = "$p" ] && [ "${!+d}" = d ] && [ "${!:1}" = "${p:1}" ] && echo bang ok
set --; echo "[${!@}] [${!*}] [${!@-d}]"
# aliases ending in a blank: nested ones each make the next word a candidate; what one expands to is looked at again
"$BASH" --posix -c "alias Echo='echo ' foo='bar stuff ' bar='Bar1 Bar2 ' stuff=Stuff blah=Blah fooBar=barFoo barFoo=fooBar
Echo foo blah
Echo fooBar
alias foo='bar bar' bar='Bar '
Echo foo blah"
# a reserved word where a command starts is no alias; case WORD and the words after in may be candidates
"$BASH" --posix -c "alias while=While Echo='echo ' X='case ' Y=Z
while false; do echo hi; done; Echo while
X Y in Y) echo is y;; Z) echo is z;; esac
alias FOR1='for ' FOR2='FOR1 ' eye1='i ' eye2='eye1 ' IN='in ' onetwo='\$one \"2\" '; one=1
FOR2 eye2 IN onetwo 3; do echo \$i; done"
# a pattern's last component . or .. matches itself (globskipdots skips only what a pattern matched)
echo /et[c]/. /./et[c]/. /et[c]/..; (GLOBIGNORE=x; echo /et[c]/.)
# an alias whose text starts with newlines where a command starts: skipped like blank lines; lines inside an
# alias's text are not counted (its commands have the alias's line)
"$BASH" --posix -c 'alias e="
echo hi" n="
" l="
echo $LINENO
echo $LINENO"
true && e; if e; then echo t; fi; { e; }; e | cat
if n true; then echo t2; fi
l
echo $LINENO
n'
"$BASH" --posix -c 'alias n="
"
n; echo x' 2>&1 | sed 's/^[^:]*: //'
