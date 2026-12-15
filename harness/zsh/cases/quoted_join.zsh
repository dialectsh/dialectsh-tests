a=(1 2 3)
print -r -- "${a}"
IFS=,
print -r -- "${a}" "$a[*]"
unset IFS
print -r -- "${(j:+:)a}"
print -r -- "x${a}y"
print -l x${a}y
