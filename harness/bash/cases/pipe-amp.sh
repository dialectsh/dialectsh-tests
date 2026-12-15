# |& is 2>&1 | with the 2>&1 after the command's own redirections (as bash rewrites it: type shows it)
x() { echo o; echo e >&2; echo o2; }
x |& cat
x 2>&1 >/dev/null |& cat
{ echo a; echo b >&2; } 2>/dev/null |& cat
for i in 1; do echo e >&2; done 2>/dev/null |& wc -l
f() { x |& cat; { :; } 2>/dev/null |& cat; ( : ) |& cat; }
type f
g() { echo ge >&2; } |& cat
g
sleep 5 |& cat & jobs; kill %1; wait
