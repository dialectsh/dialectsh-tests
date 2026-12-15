# W7-39: (U) (L) (C) :u :l change non-ASCII letters too
s='élan ÉCOLE straße ÿ'
print -r -- ${(U)s} / ${(L)s} / ${(C)s} / ${s:u} / ${s:l}
a=(été hÔtel); print -r -- ${(U)a} ${a:u}
w='hello wORLD-foo_bar 3x'; print -r -- ${(C)w}
