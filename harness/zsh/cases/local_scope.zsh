x=global
f() { local x=local; print -r -- $x; g }
g() { print -r -- in-g $x }
f
print -r -- $x
h() { typeset y=1; print -r -- $y }
h; print -r -- ${y-unset}
k() { local -a arr; arr=(1 2 3); print -r -- $#arr }
k
