a=(x "" y)
print -l -- $a
print -- "--"
print -l -- "$a"
print -- "--"
print -l -- "${a[@]}"
print -- "--"
print -l -- "${(@)a}"
e=
print -l -- a $e b
print -l -- a "$e" b
