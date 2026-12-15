# what nvm's checks lean on: tr ranges with escaped ends, /dev/stdin seen from a subshell, rm's messages
printf 'check\001sum\n' | LC_ALL=C tr -c '\040-\176' '?'; echo
printf 'a\tb\001c\177\n' | tr '\001-\010\013-\037\177' '??????????????????????????????'
printf 'hello\n' | tr '\150-\154' 'A-E'
printf 'a-b\\c\n' | tr 'a\-' 'xy'
printf 'a=b[c]\n' | tr '[=a=]' 'x'
printf 'x\001y\n' | tr -d '\000-\037'; echo
echo hi > f1
a=$(ls -i f1); a=${a%% *}
same() { { c=$(cat); b=$(command ls -dLi /dev/stdin); } < f1; b=${b%% *}; [ "$a" = "$b" ] && echo same || echo differ; }
same
x=$(same); echo "in \$( ): $x"
( same )
same | cat
( { x=$(stat -L -c %i /dev/stdin); } < f1; [ "$x" = "$a" ] && echo "stat in ( ): same" )
[ -n "$(find ./f1 -prune -type f -links 1 -inum "$a")" ] && echo "find -inum"
mkdir -p ro/bin && touch ro/bin/node && chmod a-w ro/bin
rm -rf ro; echo "rm: $?"
chmod u+w ro/bin; rm -rf ro f1
rm nothing; echo "rm: $?"
rm -f nothing; echo "rm -f: $?"
