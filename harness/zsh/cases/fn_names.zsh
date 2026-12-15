# ${n}() { } and other expanded names in the name() form; autoload of a path that ends in /
n=f; ${n}() { print body }; f
m="a b"; ${=m}() print two; a; b
pre_$n() { print pre }; pre_f
autoload x/; print after=$?
autoload +X nodir/; print st=$?
