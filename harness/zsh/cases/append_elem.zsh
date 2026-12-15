# += on an element
a=(1 2 3); a[2]+=x; print -l $a
typeset -A h; h[k]+=v; h[k]+=w; print $h[k]
b[3]+=z; print -l $b; print $#b
c=(p q); c[1]+=(n m); print -l $c
