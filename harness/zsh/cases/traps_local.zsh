# LOCAL_TRAPS and the trap listing
trap "print outer" INT
f() { setopt localoptions localtraps; trap "print inner" INT; trap }; f; trap
g() { trap "print g-int" INT }; g; trap
trap "print bye" EXIT; trap "print e" ZERR; trap "" TERM; trap
trap "print 'q'" USR1; trap
