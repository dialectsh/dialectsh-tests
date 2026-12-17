# grep's binary input as GNU grep 3.12, toybox and -P (lib/cmd/grep.lua) alike: a NUL in the first 96 KiB from where
# the input stands makes the whole file binary (-I: no match); a later one makes it binary from there on.
# grep -ao goes past a NUL in a line. -P: -f - reads the patterns from standard input; a malformed --include glob
# matches as fnmatch does (only itself), not every file
export LC_ALL=C
{ echo MATCH; head -c 300 /dev/zero | tr '\0' x; printf '\0\n'; } > b300
{ echo HDR; echo MATCH; printf '\0\n'; } > boff
for n in 30000 100000; do { echo M1; yes a | head -n $n; printf '\0MATCH\nMATCH3\n'; } > late$n; done
for P in '' -P; do
  echo "== ${P:-basic}"
  grep $P -I MATCH b300; echo "I $?"; grep $P MATCH b300; echo "plain $?"
  { read -r _; grep $P -I MATCH; echo "off $?"; } < boff
  { read -r _; grep $P MATCH; echo "off2 $?"; } < boff
  for n in 30000 100000; do grep $P M late$n; echo "late$n $?"; grep $P -c M late$n; done
  grep $P -I M late30000; echo "lateI $?"
done
printf 'bar\0bar\n' | grep -ao bar; echo "ao $?"
printf 'ab\0ab\n' | grep -aob ab
printf 'hit\nmiss\n' > a.txt
printf 'hit\n' | grep -P -f - a.txt; echo "f- $?"
printf 'hit\n' > 'a['
grep -P --include='a[' hit a.txt; echo "inc $?"; grep -P --include='a[' hit 'a['; echo "inc2 $?"
mkdir d d/sub; echo hit > d/b.c; echo hit > d/sub/c.c; echo hit > d/e.h
grep -rP --include='*.c' hit d | sort; grep -rP --exclude='[!e]*' --exclude-dir='s[!x]b' hit d | sort
# a pipe's first buffer is looked at before any line is shown; -rI closes each binary file it skips (64 fds, 100 files)
printf 'hit\nx\0y\n' | grep -I hit; echo "pipeI $?"
printf 'hit\nx\0y\n' | grep hit; echo "pipe $?"
printf 'hit\nx\0y\n' | grep -Ic hit; echo "pipeIc $?"
mkdir manybin; for i in $(seq 100); do printf '%300s\0' '' > manybin/f$i; done
( ulimit -n 64; grep -rI hit manybin; echo "rI $?"; grep -rIL hit manybin | wc -l; grep -rm0 hit manybin; echo "rm0 $?" )
rm -r manybin
# a literal pattern runs to the record's end, past a NUL in it
printf 'a\0b\n' | grep -aoc 'a$'; printf 'a\0b\n' | grep -ac 'a\$'
# -m on seekable input leaves it just after the last selected line, before the trailing context
printf 'a\nb\nc\n' > m3
{ grep -m1 -A1 a; echo rest; cat; } < m3
{ grep -m1 -A1 b; echo rest; cat; } < m3
{ grep -m2 -B1 -A5 '[ac]'; echo rest; cat; } < m3
# without -a a binary file's . does not match NUL, and a literal stops at it; -a and -z keep reading past it
printf 'foo\0bar\nfoo\n' > nul1
for o in '' -a -z; do for p in 'foo.*bar' 'foo$' 'a.b' 'foo'; do grep $o -c "$p" nul1; echo "nul '$o' '$p' $?"; done; done
printf 'a\0b\n' | grep -c 'a.b'; echo "anb $?"
# -I: a NUL past the first buffer abandons the file, and the hits before it do not count (status 1)
{ echo hit; yes a | head -n 100000; printf 'x\0y\n'; } > lateI
grep -Ic hit lateI; echo "lateIc $?"; grep -I hit lateI; echo "lateI2 $?"; grep -Ic hit lateI a.txt; echo "lateIc2 $?"
cat lateI | grep -Ic hit; echo "lateIp $?"
# standard input named twice: read once, never closed under the second reader
printf 'hit\n' | grep hit - -; echo "dash2 $?"
grep hit - - < a.txt; echo "dash2f $?"
printf 'hit\n' | grep -c hit - a.txt -; echo "dash3 $?"
