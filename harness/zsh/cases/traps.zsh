# traps: EXIT set in a function runs at its return, TRAPZERR and TRAPEXIT functions, ZERR, ERR_RETURN
f() { trap "print f-exit" EXIT; print in-f }; f; print after-f
TRAPZERR() { print zerr }; false; unfunction TRAPZERR
trap "print zerr2" ZERR; false; trap - ZERR
g() { setopt localoptions errreturn; print before; false; print after }; g; print st=$?
TRAPEXIT() { print final }
