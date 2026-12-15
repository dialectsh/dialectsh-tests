print -r -- "a b c" | read -A arr
print -r -- $#arr $arr[2]
print -r -- "x y" | read p q
print -r -- $p $q
print -r -- line | read
print -r -- $REPLY
