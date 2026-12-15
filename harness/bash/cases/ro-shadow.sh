# a function's local may shadow a caller's readonly local; a readonly global may not be shadowed
f(){ local -r p=2; echo "f $p"; }
g(){ local -ir p=1; f; echo "g $p"; }
g
readonly q=1
h(){ local q=2; echo "h $q"; }
h 2>&1 | sed 's/^[^:]*: line [0-9]*: //'; echo "q=$q"
