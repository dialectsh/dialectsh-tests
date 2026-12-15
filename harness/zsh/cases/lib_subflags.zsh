# is-at-least exists once autoloaded; subscript flags on associative arrays and on $functions
is-at-least 5.0; print st=$?
autoload -Uz is-at-least; print ${(k)functions[(I)is-at-least]}
is-at-least 5.0 && print yes; is-at-least 6.0 || print no; print ${(k)functions[(I)is-at-least]}
f(){ :; }; autoload -Uz is-at-least; print ${(ok)functions}; print $+functions[is-at-least] ${(k)functions[(I)f]} ${(k)functions[(I)is-*]}
typeset -A h; h=(ab 1 ac 2 b 3); print ${(k)h[(I)a*]} / ${h[(I)a*]} / ${(k)h[(i)a*]} / ${h[(R)[12]]} / ${(k)h[(r)3]}
