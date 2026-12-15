typeset -A h=(x 1 -y 2)
n=h; k=x
print -r -- ${${(P)n}[$k]} ${(P)n[x]} "${(@kP)n}"
for 2 in "${(@kP)n}"; do print -r -- "k=$2 v=${${(P)n}[$2]}"; done
s='a b c'
print -l $=s
print -r -- $#s ${#s}
set -- p q
print -r -- $+s $+nosuch $#
