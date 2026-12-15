f() { print -r -- "0=$0 n=$# 1=$1" }
f a b
function g { print -r -- g $0; return 2 }
g; print st=$?
h() print one-line $1
h q
print -r -- $0
