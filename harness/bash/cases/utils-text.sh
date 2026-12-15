# text utilities as the GNU ones: sed's 0,/re/, first~step and addr,~N; uniq and
# cut keep a NUL inside a line, cut -s drops lines without the delimiter whatever the fields; wc -m counts bytes in
# the C locale; tail -n 0 and -c 0 print nothing; head/tail name standard input; seq refuses a zero increment; od's
# column widths; awk's FILENAME for standard input and comparisons in an unparenthesized print; sort -h and kh
export LC_ALL=C
for a in '0,/a/' '0,/x/' '2~2' '0~3' '1~0' '/b/,~2' '2,~2' '1,~1' '5,~3' '2,~0' '0~4,+1' '2~3!'; do
  printf '%s: ' "$a"; printf 'a\nb\na\nc\nd\na\ne\n' | sed -n "${a}p" | tr '\n' ' '; echo; done
printf 'a\na\n' | sed '0,/a/s/a/x/'; seq 6 | sed '0,/[0-9]/s/^/x/'
for a in 0p 0,5p 0~0p; do seq 3 | sed -n "$a" 2>/dev/null; echo "$a $?"; done
printf 'a\0b\na\0b\na\0c\n' | uniq -c | od -c; printf 'a\na' | uniq -c; printf 'a\nA\na\n' | uniq -i
printf 'x a\ny a\nz b\n' | uniq -f1 -c; printf 'ab1\nab2\nac3\n' | uniq -w2 -c; printf 'a\0a\0b\0' | uniq -z | od -c
printf 'x\na:b:c\n\n' | cut -s -d: -f1,2; printf 'x\na:b:c\n' | cut -d: -f1,3; printf 'x\na:b:c\n' | cut -d: -f2-
printf ':\0x\na\0b:c\n' | cut -d: -f2 | od -c; printf 'a\0b:c\n' | cut -d: -f1 | od -c
printf '\303\251 a\n' | wc -m; printf '\303\251 a\n' | wc -w; printf '\303\251\n' | LC_ALL=en_US.UTF-8 wc -m
printf 'a\nb' | tail -n0; printf a | tail -c0; printf '1\n2\n' | tail -n +0; printf '1\n2\n' | tail -c +0
printf '1\n2\n' | tail --lines=+0; printf '1\n2\n' | tail -0; printf '1\n2\n' > f; tail -n 0 f; echo end
# (BASHDIFF_SKIP oldcore: coreutils before 9.12 does not quote 'standard input'; its quoting is taken out there)
q=; case " $BASHDIFF_SKIP " in *" oldcore "*) q="s/'standard input'/standard input/";; esac
{ printf a | head -v; echo; head -v f - < /dev/null; printf b | tail f -; } | sed "$q"
seq 1 0 2 2>/dev/null; echo "seq $?"; seq 2 0 1 2>/dev/null; echo "seq $?"; seq 5 -2 1 | tr '\n' ' '; echo
for t in '-tx2' '-tx4' '-tx2 -tx1' '-tx1 -tx4' '-to2 -tx4' '-tx2 -to4' '-td2 -tx8' '-tc -tx2' '-tu1 -tx2' '-x' '-b'; do
  printf 'abcdefgh' | od -An $t; done
printf 'abcdefghijklmnopq' | od -tx2; printf ab | od -x; printf abcdefgh | od -Ax -tx2 -tx1; printf abc | od -c
printf a | awk '{print FILENAME}'; printf a | awk '{print FILENAME}' -; awk 'END{print "[" FILENAME "]"}' < /dev/null
awk 'BEGIN{print 1==1, 1!=2, 1<=2, 1<2, 2<1; x=5; print x==5 ? "y" : "n"; printf "%d\n", 1==1}'
printf '1K\n2\n1M\n-1K\n-2\n0\n1.5K\n999\n1k\n3G\n-1M\n' > h; sort -h h | tr '\n' ' '; echo; sort -rh h | tr '\n' ' '; echo
printf 'a 1K\nb 2\nc 1M\nd 512\n' | sort -k2,2h; printf 'a 1K\nb 2\nc 1M\nd 512\n' | sort -k2,2hr
