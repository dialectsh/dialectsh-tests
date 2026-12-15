# W7-26: an associative array assigned from an expansion takes its words in pairs
typeset -A a b; a=(x X y Y); b=(${(kv)a}); print $b[x] $b[y] ${#b}
typeset -A c; c=("${(@kv)a}"); print $c[x] ${#c}
typeset -A d=(${(kv)a}); print $d[y]
k=(p P q Q); typeset -A e; e=($k); print $e[q]
typeset -A g; g=(${(@)k}); print $g[p]
