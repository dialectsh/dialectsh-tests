# function attributes: listings by attribute, named printing, export -f / readonly -f
unset -f $(declare -F | cut -d" " -f3) 2>/dev/null
h(){ :; }
echo "== -f h"; declare -f h
echo "== -ft h"; declare -ft h
echo "== -fx h"; declare -fx h
echo "== -fp h"; declare -fp h
echo "== -fpt h"; declare -fpt h
echo "== -F h"; declare -F h
echo "== typeset -f h"; typeset -f h
echo "== -f nosuch"; declare -f nosuch; echo $?
f(){ :; }; g(){ echo; }; k(){ :; }
export -f f; readonly -f g; declare -ft k
for o in -fx -fr -ft -F -Fx; do echo "== declare $o"; declare $o; done
echo "== readonly -f"; readonly -f
echo "== export -f"; export -f
export -f nosuch; echo "export nosuch: $?"
export -nf f; declare -F | grep -c 'declare -fx f$'
