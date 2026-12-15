print -r -- {a,b,c}
print -r -- x{1..3}
print -r -- {03..05}
n=4; parts=(a b c)
print a{1..$n..2}b {$n..1} "{1..$n}"
for i in {${#parts}..1}; do print -n $i; done; print
print -l x{1..$n}
