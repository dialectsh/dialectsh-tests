unset u; e=; s=set
print -r -- ${u:-def} ${e:-def} ${s:-def}
print -r -- ${u-def} "${e-def}" ${s-def}
print -r -- ${u:+alt} ${s:+alt}
print -r -- ${u:=assigned}; print -r -- $u
x=hello.world.txt
print -r -- ${x#*.} ${x##*.} ${x%.*} ${x%%.*}
print -r -- ${x/o/0} ${x//o/0} ${x/#hello/HI} ${x/%txt/TXT}
print -r -- ${x:2} ${x:2:3} ${x: -3}
a=(apple banana cherry)
print -r -- ${a/a/A}
print -r -- ${a//a/A}
print -r -- ${a#*a}
print -r -- ${a:#b*}
print -r -- ${(M)a:#b*}
b=(banana)
print -r -- ${a:|b}
print -r -- ${a:*b}
