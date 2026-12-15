# grep as GNU grep 3.12: -v -o prints nothing, -m 0 selects nothing, an empty -o
# match selects its line, -l wins over -c, -z counts and -L names end in a newline, a NUL makes binary input (also
# on a pipe; -I skips it), -r skips the symlinks it meets; -P (lib/cmd/grep.lua) the same, -l once, -L's status,
# -m with context once
export LC_ALL=C
printf 'a\nb\n' > ab; printf 'x\nb\nc\n' > xb; mkdir d; printf a > d/f; ln -s f d/l; mkdir e; ln -s ../d e/l
for P in '' -P; do
  echo "== ${P:-basic}"
  printf b | grep $P -vo a; echo "vo $?"; grep $P -vc a ab; grep $P -vo a ab; echo "vo2 $?"
  printf a | grep $P -m0 a; echo "m0 $?"; printf a | grep $P -m0 -L a; echo "m0L $?"
  printf 'ab\n' | grep $P -o '^'; echo "empty $?"; printf 'ab\n' | grep $P -c -o 'x*'; printf 'ab\n' | grep $P -ol '^'
  printf 'a\n' | grep $P -l a; printf b | grep $P -L a; echo "L $?"; grep $P -L a ab; echo "L2 $?"
  grep $P -cl a < /dev/null; echo "cl $?"; grep $P -cl a ab xb
  printf 'a\0' | grep $P -I a; echo "I $?"; printf 'a\0' | grep $P -Ic a; printf 'a\0' | grep $P -c a
  printf 'x\nb\n' | grep $P -m1 -A1 x; grep $P -m1 -C1 x xb
  grep $P -r a d | sort; grep $P -R a d | sort; grep $P -r a d/l; grep $P -r a e; echo "r $?"
done
printf a | grep -zc a; printf a | grep -zL b; printf a | grep -zl a
printf 'a\0' | grep a 2>&1; printf 'x\na\0\n' | grep -o a 2>&1; printf 'a\0b\n' > bin; grep a bin 2>&1; grep -c a bin
printf 'a\0b\n' | grep -a a | od -c
