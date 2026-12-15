a=(pear Apple banana cherry)
print -r -- ${(o)a}
print -r -- ${(O)a}
print -r -- ${(oi)a}
print -r -- ${(U)a}
print -r -- ${(L)a}
print -r -- ${(C)${:-hello world}}
n=(10 9 100 1)
print -r -- ${(on)n}
print -r -- ${(On)n}
print -r -- ${(Oa)a}
u=(a b a c b)
print -r -- ${(u)u}
