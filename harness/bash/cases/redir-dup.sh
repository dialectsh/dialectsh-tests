# n>&word: a number (blanks around it allowed) is a descriptor; another word is ambiguous, and with no n (or 1) it
# names a file for both outputs; a bad descriptor is named as the word was written. Tildes in ${x-word}: a leading
# one ends at : too, and in an assignment's value each after a : expands. unset NAME that is no variable's name is a
# function's; read -u: a negative descriptor is no specification
d=${TMPDIR:-/tmp}/dsh-case-rd.$$; mkdir -p $d; cd $d
for t in 'exec 3>&x' 'echo a 2>&zz' 'x=" 4"; echo a >&$x' 'echo a 3>&1x' 'echo a >&1x; cat 1x' \
  'echo one 1>&zz1; echo st=$?; cat zz1' 'x=zz4; echo one 1>&$x; echo st=$?; cat zz4' 'fd=100; echo foo >&$fd' \
  'echo foo >&100' 'fd=100; echo foo >&"$fd"' 'echo foo <&$((100))' 'echo a >&""' 'x=; echo a >&$x' \
  'x=2; echo a >&$x' 'fd=100; echo foo 1>&$fd' \
  'HOME=/h; echo ${u-~}' 'HOME=/h; echo ${u-a:~}' 'HOME=/h; x=${u-~:~}; echo $x' 'HOME=/h; echo ${u:=~:~}; echo $u' \
  'HOME=/h; x=1; echo ${x+~:~}' 'HOME=/h; export x=${u-a:~}; echo $x' 'HOME=/h; a=(${u-a:~}); echo $a' \
  'HOME=/h; echo x=${u-a:~}' 'HOME=/h; x=~:${undef-~:~}; echo $x' 'HOME=/h; x=${u-${v-a:~}}; echo $x' \
  'HOME=/h; x=$(echo ${u-a:~}); echo $x' 'HOME=/h; x=${u-$(echo ${v-a:~})}; echo $x' \
  'f() { local y=${u-a:~}; echo $y; }; HOME=/h; f' \
  'unset %; echo st=$?' 'unset -v %; echo st=$?' 'unset 1x; echo st=$?' 'a-b() { echo f; }; unset a-b; a-b' \
  'read -u -3; echo $?'; do
  rm -f zz* 1x; echo "-- $t"; "$BASH" -c "$t" 2>&1 | sed 's/^[^:]*: line [0-9]*: //'
done
cd /; rm -rf $d
