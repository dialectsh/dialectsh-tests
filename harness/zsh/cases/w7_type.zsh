# W7-40: (t) says float and -unique, -local for arrays; GLOBAL_EXPORT: typeset -x in a function is global
float x=1; typeset -E e=2; typeset -F2 f=3; typeset -Ua u=(a a); integer i=2; typeset -U s=x; typeset -lU l=(A); print ${(t)x} ${(t)e} ${(t)f} ${(t)u} ${(t)i} ${(t)s} ${(t)l}
g(){ local -Ua v; float -x q; typeset -rU w=(a); print ${(t)v} ${(t)q} ${(t)w}; }; g
f(){ typeset -x v=1; local -x w=2; float -x q=1; integer -x i=3; }; f; print -r -- "$v|$w|$q|$i"
