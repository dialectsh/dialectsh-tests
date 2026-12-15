# TRAPNAL functions whose signal name has a digit; a function's EXIT trap; LOCAL_TRAPS; ZERR in functions
TRAPUSR1() { print caught USR1 }; kill -USR1 $$; print after; unfunction TRAPUSR1; trap
x=global; f() { local x=local; trap 'print "exit:$x:$?"' EXIT; return 7 }; f; print f=$?
f2() { trap 'print "exit2:$?"' EXIT; false }; f2; print f2=$?
trap 'print outer' USR2
h() { setopt localtraps; trap 'print inner' USR2; unsetopt localtraps }; h; kill -USR2 $$
k() { trap 'print k' USR2 }; k; kill -USR2 $$
trap 'print k1' USR1; m() { setopt localtraps; trap 'print m' USR1; kill -USR1 $$ }; m; kill -USR1 $$; unsetopt localtraps; trap
trap 'print "zerr:$?"' ZERR
z1() { false; print continued }; z1
z2() { return 3 }; z2
z3() { false }; z3
z4() { false; true }; z4; print end
