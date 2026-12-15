setopt ksharrays
a=(x y z)
print -r -- ${a[0]} ${a[1]} $a
unsetopt ksharrays
print -r -- ${a[1]}
setopt NO_NOMATCH
print -r -- *.qq
setopt nomatch
f() { setopt localoptions shwordsplit; s="1 2"; for w in $s; do print w=$w; done }
f
s="1 2"; for w in $s; do print after=$w; done
g() { emulate -L zsh; setopt shwordsplit; }
g
for w in $s; do print g=$w; done
