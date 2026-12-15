# set -v shows the text as it is read (standard input, -c, eval, source); errors defining a function name its last line
d=${TMPDIR:-/tmp}/dsh-case-vd.$$; mkdir -p $d; printf 'echo s\n' > $d/s.sh
printf 'set -v\necho a\nf() {\n echo b\n}\nf\nset +v\necho c\n' | "$BASH" 2>&1
"$BASH" -c 'set -v; eval "echo x
echo y"; eval "echo z;echo w"; . "$1"; echo a; echo b
echo c; f() { echo in; }; f
cat <<E
body
E
set +v
echo no' _ $d/s.sh 2>&1
printf 'f() { :; }\nreadonly -f f\nf() (\n:\n)\nf() if :\nthen :\nfi\nf() [[ a ]]\nf() ((\n1 ))\nf() { :; } >/dev/null\nf()\n{\n echo\n}   \n\nf() { :; }; echo s\nf() { :; }' | "$BASH" 2>&1 | sed 's/^[^:]*: //'
printf 'eval()\n{\n echo\n}\n' | "$BASH" --posix 2>&1 | sed 's/^[^:]*: //'
rm -rf $d
