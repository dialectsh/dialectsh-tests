# typeset -p in zsh form
s="a b"; a=(l o "c d"); typeset -A h; h=(k v "x y" "1 2"); integer i=3; export e=ex; typeset -r r=ro; typeset -p s a h i e r
f() { local l=1; typeset -p l; local -a la=(1); typeset -p la }; f
typeset -p nosuch; print st=$?
typeset -x -a xa=(1); typeset -p xa; t=""; typeset -p t
a=(); typeset -p a; typeset -A h; typeset -p h; typeset -i n; typeset -p n; x=1; typeset -rx x; typeset -p x
