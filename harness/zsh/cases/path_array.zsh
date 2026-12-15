print -r -- ${#path} ${path[1]}
p=(${(s.:.)PATH})
print -r -- $(( ${#p} == ${#path} ))
