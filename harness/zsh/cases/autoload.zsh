mkdir -p fns
print -r -- 'print "hello from myfn $1"' > fns/myfn
print -r -- 'other() { print "other def $1" }' > fns/other
fpath=($PWD/fns $fpath)
autoload -Uz myfn other
myfn A
myfn B
other C
(( $+functions[myfn] )) && print defined
