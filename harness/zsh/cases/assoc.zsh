typeset -A h
h=(k1 v1 k2 v2)
h[k3]=v3
print -r -- $h[k1] ${h[k2]} ${h[k3]}
print -r -- ${(o)${(k)h}}
print -r -- ${(o)${(v)h}}
print -r -- ${#h}
print -r -- ${(okv)h}
for k in ${(ok)h}; do print -r -- "$k=$h[$k]"; done
(( ${+h[k1]} )) && print has k1
(( ${+h[nope]} )) || print no nope
unset 'h[k1]'
print -r -- ${(ok)h}
