a=(1 2 3); b=(x y)
print -r -- ${a:^b}
print -r -- ${a:^^b}
print -r -- "<"${^b}">" x${^a}y
print -r -- "${(@)a:^b}"
c=(${a:^b}); print $#c
