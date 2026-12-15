# W7-27: TRAPEXIT in a function is its EXIT trap; LOCAL_TRAPS takes a TRAPNAL away
f(){ TRAPEXIT(){ print c $1; }; print in; return 3; }; f; print mid $?; (( $+functions[TRAPEXIT] )) && print still; f; print after
g(){ trap 'print gx' EXIT; print g; }; g; print g2
h(){ setopt localtraps; TRAPINT(){ print int; }; }; h; (( $+functions[TRAPINT] )) && print intstill
TRAPEXIT(){ print top; }; print end
