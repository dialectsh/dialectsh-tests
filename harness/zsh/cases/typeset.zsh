typeset -i n=5
n+=3
print -r -- $n
typeset -a arr=(a b c)
print -r -- $arr[2]
typeset -U u
u=(a b a c b)
print -r -- $u
typeset -l low=ABC
print -r -- $low
typeset -u up=abc
print -r -- $up
integer i=7
print -r -- $((i * 2))
typeset -r ro=1
print -r -- $ro
print -r -- ${(t)arr} ${(t)n} ${(t)low}
typeset -A hh
print -r -- ${(t)hh}
