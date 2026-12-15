print -r -- ${$(echo abc def)[1]}
print -r -- "${$(echo abc def)[1]}"
print -r -- ${$(echo abc def)[-1]} ${#$(echo abc def)} "${#$(echo abc def)}"
print -r -- ${${$(echo abc def)[2]}[1]} ${(U)$(echo abc def)[1]}
print -r -- ${$(printf 'x\ny z')[2]} ${$(echo '*' b)[1]}
print -r -- ${$(md5sum c.txt)[1]}
print -r -- ${${(f)"$(printf 'a b\nc d\n')"}[2]}
print -r -- ${(s: :)$(echo abc def)}
a=(${(s: :)$(echo abc def)}); print -r -- $#a $a[2]
a=(${$(echo abc def)}); b=("${$(echo abc def)}"); print -r -- $#a $#b
x=${$(echo a b)[2]}; print -r -- $x ${$(echo a b c)/b/X} "${$(echo a b c)/b/X}"
IFS=:; print -r -- ${$(echo a:b c)[1]}; unset IFS
