for i in 1 2 3; do print -n $i; done; print
a=(x y z)
for e in $a; do print -n "[$e]"; done; print
for e in "$a[@]"; do print -n "<$e>"; done; print
for ((i=1; i<=3; i++)); do print -n $i; done; print
for f in *.txt; do print -r -- $f; done
for f in *.none(N); do print never; done
print end
