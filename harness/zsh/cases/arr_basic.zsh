a=(one two three)
print -r -- $a[1] $a[2] $a[-1] ${a[3]}
print -r -- $#a ${#a} ${#a[1]}
print -r -- ${a[2,3]} ${a[-2,-1]}
a[2]=TWO
print -l -- "${a[@]}"
a+=(four)
print -r -- $a
a[6]=six
print -r -- ${#a} "${a[5]}" ${a[6]}
print -l -- "$a[@]"
x=(); print ${+x} ${+x[1]} ${+x[(r)foo]} ${+x[(r)bar]}
x=(foo); print ${+x} ${+x[1]} ${+x[(r)foo]} ${+x[(r)bar]}
print "<${x[(r)bar]}>" "<$x[(R)bar]>" ${#x[(r)zz]}
