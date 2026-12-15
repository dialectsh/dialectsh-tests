# in a UTF-8 locale ? and [...] take a character (trims, substitutions, case, [[ ]], file names); a byte that starts
# no character is one by itself; C locale: bytes
export LC_ALL=C.UTF-8
s=$(printf 'e\303\244\342\202\254\360\235\225\245')
echo "${s#?}|${s#??}|${s#???}|${s#????}|${s%?}|${s%??}|${s##*?}|${s%%??}|${s/?/X}|${s//?/X}|${s/[ä-€]/R}|${s//[!e]/N}"
case ${s:0:2} in ???) echo c3;; ??) echo c2;; esac
case ä in ?) echo one;; esac; [[ ä == ? ]] && echo dbl; case ä in [[:alpha:]]) echo alpha;; esac
b=$(printf 'a\377b\303'); case $b in a?b?) echo invalid bytes;; esac; echo "${b#??}|${b%?}" | od -An -c
d=${TMPDIR:-/tmp}/dsh-case-mbp.$$; mkdir -p $d; cd $d; touch ä e€ x
echo ? / ?? / [ä] / *€ / ?€ / [!x]
LC_ALL=C; case ${s:0:2} in ???) echo C3;; ??) echo C2;; esac; echo ?? / ???
cd /; rm -rf $d
# printf %()T: a time of 128 bytes or more comes out empty
Y=%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y
printf "%(${Y}abc)T" | wc -c; printf "%(${Y}abcd)T" | wc -c
# [[ ]]: a unary operator takes the next word, whatever it is; bash's messages for what does not parse
for t in '[[ -f == ]]; echo $?' '[[ -n -eq ]]; echo $?' '[[ -n ]]' '[[ -n < ]]' '[[ -n && ]]' '[[ a b ]]' '[[ a == b c ]]' '[[ ( a ]]' '[[ a && ]]' '[[ ]]' '[[ a -eq ]]' '[[ a ) ]]' '[[ a =~ ]]' '[[ a
]]' '[[ a ; ]]' '[[ a &&
b ]]; echo $?'; do "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: -c/-c/'; done
