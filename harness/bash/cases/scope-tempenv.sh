# assignments before a function or builtin are a scope: unset peels it and shows what it hid; local over a
# function's own temporary binding is the same variable
unlocal() { unset -v "$1"; }
f() { unset v; echo "own unset: ${v-(unset)}"; }; v=global; v=t f; echo "after: $v"
f() { g; echo "by callee: ${v-(unset)}"; }; g() { unset v; }; v=t f
f() { v=t2 g; }; g() { unset v; echo "peel 1: ${v-(unset)}"; unset v; echo "peel 2: ${v-(unset)}"; }; v=global; v=t f
f() { local v=l; v=t g; echo "local stays: ${v-(unset)}"; }; g() { unset v; echo "under: ${v-(unset)}"; }; f
v=global; v=t eval 'unset v; echo "eval: ${v-(unset)}"'; echo "after eval: ${v-(unset)}"
f() { v=t1 eval 'v=t2 eval "unset v; echo \"nested: \${v-(unset)}\"; unset v; echo \"nested: \${v-(unset)}\""'; }; v=g; f
f() { local v; echo "local inherits: ${v-(unset)}"; }; v=t f
f() { local v; v=2; unlocal v; echo "unlocal: ${v-(unset)}"; }; v=global; v=t f
f() { local v=l; unset v; echo "own local: ${v-(unset)}"; }; v=global; v=t f; echo "after: $v"
f() { unset v; v=n; }; v=g; v=t f; echo "assigned after peel: $v"
f() { unset v; unset v; echo "twice: ${v-(unset)}"; }; v=g; v=t f; echo "after twice: ${v-(unset)}"
f() { v=x; unset v; echo "changed then unset: ${v-(unset)}"; }; v=g; v=t f
f() { (unset v; echo "subshell: ${v-(unset)}"); }; v=g; v=t f
f() { declare -p v; }; v=t f
