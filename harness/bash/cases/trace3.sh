err() { echo "E[$1] st=$? L=${BASH_LINENO[*]} F=${FUNCNAME[*]} cmd=$BASH_COMMAND"; }
set -eET
trap 'err "$_"' ERR
a() { [[ 1 -eq 2 ]]; }
b() { ! true; echo "neg ok"; (( 0 )); }
c() { x=$(false); }
d() { local v=$(false); echo "local hides"; }
( a ); echo "a=$?"
( b ); echo "b=$?"
( c ); echo "c=$?"
( d ); echo "d=$?"
( set +e; false; echo "plus e $?" )
f() { return 3; }
( f ); echo "f=$?"
g() { false; }
if g; then echo yes; else echo no; fi
g || echo "or"
h() { g; echo "after g in h"; }
( h ); echo "h=$?"
