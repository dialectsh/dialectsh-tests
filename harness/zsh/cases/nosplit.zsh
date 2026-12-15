x="a b  c"
for w in $x; do print -r -- "[$w]"; done
for w in ${=x}; do print -r -- "<$w>"; done
setopt shwordsplit
for w in $x; do print -r -- "{$w}"; done
unsetopt shwordsplit
print -r -- $(echo p q)
for w in $(echo p q); do print -r -- "($w)"; done
str1='one word'
print -l $str1 ${=str1} "split ${=str1}wise"
print -l "${$(print one word)}" "${=$(print two words)}"
