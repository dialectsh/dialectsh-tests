x=$'l1\nl2\nl3'
print -l -- ${(f)x}
print -r -- ${#${(f)x}}
a=(${(s:,:)${:-a,b,,c}})
print -r -- $#a $a
print -l -- "${(@s:,:)${:-a,b,,c}}"
print -r -- ${(j:-:)a}
print -r -- "${(j:/:)a}"
print -r -- ${(j: :)${(s:.:)${:-1.2.3}}}
lines=("${(@f)x}")
print -r -- $#lines $lines[2]
